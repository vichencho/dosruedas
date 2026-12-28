create or replace package body wksp_wsdosrm.hao_qorders as
  --
  ------------------------------------------------------------------------------------------
    function placa_exists (
        p_placas in number
    ) return number is
        l_quantity number;
    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS_HAO') then
            select
                to_number(a.c002)
            into l_quantity
            from
                apex_collections a
            where
                    collection_name = 'PRODUCTS_HAO'
                and p_placas like '%'
                                  || a.c003
                                  || '%'
        --   a.n003 = p_placa
                                  ;

            return l_quantity;
        else
            return 0;
        end if;
    exception
        when others then
            return 0;
    end placa_exists;
  ------------------------------------------------------------------------------------------
  ------------------------------------------------------------------------------------------
    function product_exists (
        p_producto in number,
        p_divisa   in varchar2
    ) return number is
        l_quantity number;
    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS_HAO') then
            select
                to_number(a.c002)
            into l_quantity
            from
                apex_collections a
            where
                    collection_name = 'PRODUCTS_HAO'
                and to_number(a.c002) = p_producto
                and a.c001 = trim(p_divisa);

            return l_quantity;
        else
            return 0;
        end if;
    exception
        when others then
            return 0;
    end product_exists;
  ------------------------------------------------------------------------------------------
  ------------------------------------------------------------------------------------------
    procedure add_product (
        p_producto   in number,
        p_sede       in number,
        p_cantidad   in varchar2,
        p_placa      in varchar2,
        p_color      in number,
        p_condicion  in number,
        p_dcondicion in varchar2,
        p_divisa     in varchar2,
        p_pcosto     in number,
        p_punitario  in number,
        p_tipopventa in varchar2,
        p_pventa     in number,
        p_pdualusd   in number,
        p_pdualves   in number
    ) is
        v_quedan number;
        v_tipo   varchar2 := 'V'; --CASE WHEN p_ganespvp='S' THEN 'C' ELSE  'V' END;
    begin
     --
        if not apex_collection.collection_exists(p_collection_name => 'PRODUCTS_HAO') then
            apex_collection.create_collection(p_collection_name => 'PRODUCTS_HAO');
        end if;
      --   
        apex_collection.add_member(
            p_collection_name => 'PRODUCTS_HAO',
            p_c001            => p_divisa,
            p_c002            => to_char(p_producto),
            p_c003            => p_cantidad,
            p_c004            => p_placa,
            p_c005            => to_char(p_color),
            p_c006            => to_char(p_condicion),
            p_c007            => p_dcondicion,
            p_c008            => to_char(p_sede),
            p_c009            => p_tipopventa,
            p_n001            => p_pcosto,
            p_n002            => p_punitario,
            p_n003            => p_pventa,
            p_n004            => p_pdualusd,
            p_n005            => p_pdualves
        );      
      --
        bloquear_existencia(
            p_producto_id => p_producto,
            p_sede_id     => p_sede,
            p_placa       => p_placa,
            p_bloquear    => p_cantidad,
            p_tipo        => v_tipo -- V (Venta), A (Apartado), T (Traslado), C (Consignacion)
            ,
            p_quedan      => v_quedan
        );
      --        
        begin
            drm_qaudit.log_info(
                p_modulo  => 'VENTAS',
                p_proceso => 'apex_collection.add_member',
                p_mensaje => 'Producto de Inventario #'
                             || p_producto
                             || ' (Cantidad: '
                             || p_cantidad
                             || ') agregado exitosamente'
            );
        end;
      --
    end add_product;
  ------------------------------------------------------------------------------------------   
  ------------------------------------------------------------------------------------------
    function get_quantity return number is
        l_items number := 0;
    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS_HAO') then
            select
                sum(to_number(c003))
            into l_items
            from
                apex_collections a
            where
                collection_name = 'PRODUCTS_HAO';

        end if;

        return l_items;
    end get_quantity;
  ------------------------------------------------------------------------------------------                       
  -------------------------------------------------------------------------
    procedure get_items_entrada_producto (
        p_producto_id   in number,    -- n001
        p_divisa_pago   out varchar2,  -- c001
        p_tipos_precios out varchar2,  -- c003
        p_cantidad      out number,    -- c002
        p_fraccion_usd  out number,    -- n004
        p_fraccion_ves  out number     -- n005
    ) is
    begin
        -- 1. Aseguramos valores por defecto estables desde el inicio
        p_divisa_pago := 'VES';
        p_tipos_precios := '1';
        p_cantidad := 1;
        p_fraccion_usd := null;
        p_fraccion_ves := null;

        -- 2. Directo al SELECT. Si la colección no existe o el ID no está, 
        -- disparará NO_DATA_FOUND y mantendrá los valores asignados arriba.
        select
            c001,
            c009,
            to_number(c003),
            n004,
            n005
        into
            p_divisa_pago,
            p_tipos_precios,
            p_cantidad,
            p_fraccion_usd,
            p_fraccion_ves
        from
            apex_collections
        where
                collection_name = 'PRODUCTS_HAO'
            and n001 = p_producto_id;

    exception
        when no_data_found then
            -- Comportamiento seguro: se preservan los valores por defecto inicializados
            null;
        when others then
            -- Si hay un error de conversión (ej. to_number), garantizamos el reseteo total de salidas
            p_divisa_pago := 'VES';
            p_tipos_precios := '1';
            p_cantidad := 1;
            p_fraccion_usd := null;
            p_fraccion_ves := null;
            raise_application_error(-20001, 'Error crítico en Get_Items_Entrada_Producto: ' || sqlerrm);
    end get_items_entrada_producto;    
  ------------------------------------------------------------------------
    procedure bloquear_existencia (
        p_producto_id in number,
        p_sede_id     in number,
        p_placa       in varchar2,
        p_bloquear    in number,
        p_tipo        in varchar2,
        p_quedan      out number
    ) is
    --
        v_invent_disponibilidad number;
        v_invent_consignados    number;
        v_tcategoria            number;
        v_placa                 varchar2;
    --    
        v_enventa_actual        number := 0;
        v_entraslado_actual     number := 0;
        v_apartados_actual      number := 0;
        v_columna_sede_v        varchar2(30);
        v_columna_sede_t        varchar2(30);
        v_columna_sede_a        varchar2(30);
    -- Variables para almacenar el registro actual completo
        v_e_vr                  hao_tproducto.producto_existencia_vr%type;
        v_e_la                  hao_tproducto.producto_existencia_la%type;
        v_e_lv                  hao_tproducto.producto_existencia_lv%type;
        v_e_ee                  hao_tproducto.producto_existencia_ee%type;
    --
        v_v_vr                  hao_tproducto.producto_enventa_vr%type;
        v_v_la                  hao_tproducto.producto_enventa_la%type;
        v_v_lv                  hao_tproducto.producto_enventa_lv%type;
        v_v_ee                  hao_tproducto.producto_enventa_ee%type;
    --
        v_t_vr                  hao_tproducto.producto_entraslado_vr%type;
        v_t_la                  hao_tproducto.producto_entraslado_la%type;
        v_t_lv                  hao_tproducto.producto_entraslado_lv%type;
        v_t_ee                  hao_tproducto.producto_entraslado_ee%type;
    --
        v_a_vr                  hao_tproducto.producto_apartados_vr%type;
        v_a_la                  hao_tproducto.producto_apartados_la%type;
        v_a_lv                  hao_tproducto.producto_apartados_lv%type;
        v_a_ee                  hao_tproducto.producto_apartados_ee%type;
    --
    begin
    --
        select
            producto_tcategoria
        into v_tcategoria
        from
            hao_tproducto
        where
            producto_id = p_producto_id;
    --
        if v_tcategoria = 1 then
        --
            begin
                select
                    unidadmoto_placa
                into v_placa
                from
                    hao_tunidadmoto
                where
                        unidadmoto_tproducto = p_producto_id
                    and unidadmoto_placa = p_placa;

            exception
                when no_data_found then
                    raise_application_error(-20004, 'Error: No se encuentra una unidad con placa '
                                                    || p_placa
                                                    || ' en el inventario.');
                when others then
                -- Propagar cualquier otro error interno de Oracle de forma controlada
                    raise;
            end;
        --
            if v_placa != upper(p_placa) then
                raise_application_error(-20005, 'Error: No se encuentra una unidad con placa '
                                                || p_placa
                                                || ' en el inventario.');
            end if;
        --
            update hao_tunidadmoto
            set
                unidadmoto_testatus =
                    case p_tipo
                        when 'V' then
                            3
                        when 'T' then
                            4
                        when 'A' then
                            5
                        when 'C' then
                            6
                    end
            where
                unidadmoto_placa = upper(p_placa);

        else
        -- 1. Obtener las enventa, traslado y apartados actuales de todas las sedes para el producto
            select
                nvl(producto_existencia_vr, 0),
                nvl(producto_existencia_la, 0),
                nvl(producto_existencia_lv, 0),
                nvl(producto_existencia_ee, 0),
                nvl(producto_enventa_vr, 0),
                nvl(producto_enventa_la, 0),
                nvl(producto_enventa_lv, 0),
                nvl(producto_enventa_ee, 0),
                nvl(producto_entraslado_vr, 0),
                nvl(producto_entraslado_la, 0),
                nvl(producto_entraslado_lv, 0),
                nvl(producto_entraslado_ee, 0),
                nvl(producto_apartados_vr, 0),
                nvl(producto_apartados_la, 0),
                nvl(producto_apartados_lv, 0),
                nvl(producto_apartados_ee, 0)
            into
                v_e_vr,
                v_e_la,
                v_e_lv,
                v_e_ee,
                v_v_vr,
                v_v_la,
                v_v_lv,
                v_v_ee,
                v_t_vr,
                v_t_la,
                v_t_lv,
                v_t_ee,
                v_a_vr,
                v_a_la,
                v_a_lv,
                v_a_ee
            from
                hao_tproducto
            where
                producto_id = p_producto_id
            for update; -- Bloqueamos la fila para evitar inconsistencias concurrentes
        --
        -- 2. Identificar las enventa, traslado y apartados de la sede seleccionada mediante un CASE
            case p_sede_id
                when 1 then
                    v_enventa_actual := v_v_vr;
                    v_columna_sede_v := 'PRODUCTO_ENVENTA_VR';
                    v_entraslado_actual := v_t_vr;
                    v_columna_sede_t := 'PRODUCTO_ENTRASLADO_VR';
                    v_apartados_actual := v_a_vr;
                    v_columna_sede_a := 'PRODUCTO_APARTADOS_VR';
                --
                    v_invent_disponibilidad := v_e_vr - ( v_v_vr + v_t_vr + v_a_vr );
                --
                when 2 then
                    v_enventa_actual := v_v_la;
                    v_columna_sede_v := 'PRODUCTO_ENVENTA_LA';
                    v_entraslado_actual := v_t_la;
                    v_columna_sede_t := 'PRODUCTO_ENTRASLADO_LA';
                    v_apartados_actual := v_a_la;
                    v_columna_sede_a := 'PRODUCTO_APARTADOS_LA';
                --
                    v_invent_disponibilidad := v_e_la - ( v_v_la + v_t_la + v_a_la );
                --
                when 3 then
                    v_enventa_actual := v_v_lv;
                    v_columna_sede_v := 'PRODUCTO_ENVENTA_LV';
                    v_entraslado_actual := v_t_lv;
                    v_columna_sede_t := 'PRODUCTO_ENTRASLADO_LV';
                    v_apartados_actual := v_a_lv;
                    v_columna_sede_a := 'PRODUCTO_APARTADOS_LV';
                --
                    v_invent_disponibilidad := v_e_lv - ( v_v_lv + v_t_lv + v_a_lv );
                --
                when 4 then
                    v_enventa_actual := v_v_ee;
                    v_columna_sede_v := 'PRODUCTO_ENVENTA_EE';
                    v_entraslado_actual := v_t_ee;
                    v_columna_sede_t := 'PRODUCTO_ENTRASLADO_EE';
                    v_apartados_actual := v_a_ee;
                    v_columna_sede_a := 'PRODUCTO_APARTADOS_EE';
                --
                    v_invent_disponibilidad := v_e_ee - ( v_v_ee + v_t_ee + v_a_ee );
                --
                else
                -- Control de error si mandan un ID de sede inválido
                    raise_application_error(-20002, 'Error: El ID de Sede ('
                                                    || p_sede_id
                                                    || ') no es válido en el sistema.');
            end case;
        --
            declare
                l_column_to_update varchar2(128);
                l_sql_statement    varchar2(500);
            begin
            -- 1. validación inicial de stock.
                if v_invent_disponibilidad - p_bloquear < 0 then
                    raise_application_error(-20006, 'inconsistencia de inventario: cantidad temporalmente en procesos es superior a existencia en inventario'
                    );
                end if;

            -- 2. determinar dinámicamente la columna a actualizar.
                case p_tipo
                    when 'V' then
                        l_column_to_update := v_columna_sede_v;
                    when 'A' then
                        l_column_to_update := v_columna_sede_a;
                    when 'T' then
                        l_column_to_update := v_columna_sede_t;
                    else
                        raise_application_error(-20005, 'tipo de proceso no válido: ' || p_tipo);
                end case;

            -- 3. construir y ejecutar la sentencia de actualización dinámica con manejo de excepciones.
                begin
                    l_sql_statement := 'update hao_tproducto
                                       set '
                                       || l_column_to_update
                                       || ' = NVL('
                                       || l_column_to_update
                                       || ',0) + :1
                                     where producto_id = :2';
                    execute immediate l_sql_statement
                        using p_bloquear, p_producto_id;

                -- verificar si se actualizó alguna fila
                    if sql%notfound then
                        raise_application_error(-20007, 'el producto_id '
                                                        || p_producto_id
                                                        || ' no fue encontrado para la actualización.');
                    end if;

                -- 4. un solo commit si la operación fue exitosa.
                    commit;
                exception
                    when others then
                    -- registrar o lanzar una excepción más detallada
                        dbms_output.put_line('error en actualización: ' || sqlerrm);
                        raise_application_error(-20008, 'error al actualizar el inventario dinámicamente. sqlcode: '
                                                        || sqlcode
                                                        || ', sqlerrm: '
                                                        || sqlerrm);
                end;

            -- 5. calcular la cantidad restante.
                p_quedan := v_invent_disponibilidad - p_bloquear;
            end;

        end if;
    --
    end bloquear_existencia;
  ------------------------------------------------------------------------  
  ------------------------------------------------------------------------
    procedure actualizar_inventario (
        p_producto_id        in number,
        p_sede_id            in number,
        p_placa              in varchar2,
        p_cantidad           in number,
        p_tipo               in varchar2,
        p_quedan_sede        out number,
        p_quedan_todas_sedes out number
    ) is
    --
        v_invent_disponibilidad number;
        v_invent_consignados    number;
        v_tcategoria            number;
        v_placa                 varchar2;
    --    
        v_existencia_actual     number := 0;
        v_enventa_actual        number := 0;
        v_entraslado_actual     number := 0;
        v_apartados_actual      number := 0;
        v_columna_sede_e        varchar2(30);
        v_columna_sede_v        varchar2(30);
        v_columna_sede_t        varchar2(30);
        v_columna_sede_a        varchar2(30);
    -- Variables para almacenar el registro actual completo
        v_e_vr                  hao_tproducto.producto_existencia_vr%type;
        v_e_la                  hao_tproducto.producto_existencia_la%type;
        v_e_lv                  hao_tproducto.producto_existencia_lv%type;
        v_e_ee                  hao_tproducto.producto_existencia_ee%type;
    --
        v_v_vr                  hao_tproducto.producto_enventa_vr%type;
        v_v_la                  hao_tproducto.producto_enventa_la%type;
        v_v_lv                  hao_tproducto.producto_enventa_lv%type;
        v_v_ee                  hao_tproducto.producto_enventa_ee%type;
    --
        v_t_vr                  hao_tproducto.producto_entraslado_vr%type;
        v_t_la                  hao_tproducto.producto_entraslado_la%type;
        v_t_lv                  hao_tproducto.producto_entraslado_lv%type;
        v_t_ee                  hao_tproducto.producto_entraslado_ee%type;
    --
        v_a_vr                  hao_tproducto.producto_apartados_vr%type;
        v_a_la                  hao_tproducto.producto_apartados_la%type;
        v_a_lv                  hao_tproducto.producto_apartados_lv%type;
        v_a_ee                  hao_tproducto.producto_apartados_ee%type;
    --
    begin
    --
        select
            producto_tcategoria
        into v_tcategoria
        from
            hao_tproducto
        where
            producto_id = p_producto_id;
    --
        if v_tcategoria = 1 then
        --
            begin
                select
                    unidadmoto_placa
                into v_placa
                from
                    hao_tunidadmoto
                where
                        unidadmoto_tproducto = p_producto_id
                    and unidadmoto_placa = p_placa;

            exception
                when no_data_found then
                    raise_application_error(-20004, 'Error: No se encuentra una unidad con placa '
                                                    || p_placa
                                                    || ' en el inventario.');
                when others then
                -- Propagar cualquier otro error interno de Oracle de forma controlada
                    raise;
            end;
        --
            if v_placa != upper(p_placa) then
                raise_application_error(-20005, 'Error: No se encuentra una unidad con placa '
                                                || p_placa
                                                || ' en el inventario.');
            end if;
        --
            update hao_tunidadmoto
            set
                unidadmoto_testatus =
                    case p_tipo
                        when 'V' then
                            7
                        when 'T' then
                            1
                        when 'A' then
                            7
                        when 'C' then
                            7
                    end
            where
                unidadmoto_placa = upper(p_placa);

        else
        -- 1. Obtener las enventa, traslado y apartados actuales de todas las sedes para el producto
            select
                nvl(producto_existencia_vr, 0),
                nvl(producto_existencia_la, 0),
                nvl(producto_existencia_lv, 0),
                nvl(producto_existencia_ee, 0),
                nvl(producto_enventa_vr, 0),
                nvl(producto_enventa_la, 0),
                nvl(producto_enventa_lv, 0),
                nvl(producto_enventa_ee, 0),
                nvl(producto_entraslado_vr, 0),
                nvl(producto_entraslado_la, 0),
                nvl(producto_entraslado_lv, 0),
                nvl(producto_entraslado_ee, 0),
                nvl(producto_apartados_vr, 0),
                nvl(producto_apartados_la, 0),
                nvl(producto_apartados_lv, 0),
                nvl(producto_apartados_ee, 0)
            into
                v_e_vr,
                v_e_la,
                v_e_lv,
                v_e_ee,
                v_v_vr,
                v_v_la,
                v_v_lv,
                v_v_ee,
                v_t_vr,
                v_t_la,
                v_t_lv,
                v_t_ee,
                v_a_vr,
                v_a_la,
                v_a_lv,
                v_a_ee
            from
                hao_tproducto
            where
                producto_id = p_producto_id
            for update; -- Bloqueamos la fila para evitar inconsistencias concurrentes
        --
        -- 2. Identificar las enventa, traslado y apartados de la sede seleccionada mediante un CASE
            case p_sede_id
                when 1 then
                    v_existencia_actual := v_e_vr;
                    v_columna_sede_e := 'PRODUCTO_EXISTENCIA_VR';
                    v_enventa_actual := v_v_vr;
                    v_columna_sede_v := 'PRODUCTO_ENVENTA_VR';
                    v_entraslado_actual := v_t_vr;
                    v_columna_sede_t := 'PRODUCTO_ENTRASLADO_VR';
                    v_apartados_actual := v_a_vr;
                    v_columna_sede_a := 'PRODUCTO_APARTADOS_VR';
                --
                    v_invent_disponibilidad := v_e_vr - ( v_v_vr + v_t_vr + v_a_vr );
                --
                when 2 then
                    v_existencia_actual := v_e_la;
                    v_columna_sede_e := 'PRODUCTO_EXISTENCIA_LA';
                    v_enventa_actual := v_v_la;
                    v_columna_sede_v := 'PRODUCTO_ENVENTA_LA';
                    v_entraslado_actual := v_t_la;
                    v_columna_sede_t := 'PRODUCTO_ENTRASLADO_LA';
                    v_apartados_actual := v_a_la;
                    v_columna_sede_a := 'PRODUCTO_APARTADOS_LA';
                --
                    v_invent_disponibilidad := v_e_la - ( v_v_la + v_t_la + v_a_la );
                --
                when 3 then
                    v_existencia_actual := v_e_lv;
                    v_columna_sede_e := 'PRODUCTO_EXISTENCIA_LV';
                    v_enventa_actual := v_v_lv;
                    v_columna_sede_v := 'PRODUCTO_ENVENTA_LV';
                    v_entraslado_actual := v_t_lv;
                    v_columna_sede_t := 'PRODUCTO_ENTRASLADO_LV';
                    v_apartados_actual := v_a_lv;
                    v_columna_sede_a := 'PRODUCTO_APARTADOS_LV';
                --
                    v_invent_disponibilidad := v_e_lv - ( v_v_lv + v_t_lv + v_a_lv );
                --
                when 4 then
                    v_existencia_actual := v_e_ee;
                    v_columna_sede_e := 'PRODUCTO_EXISTENCIA_EE';
                    v_enventa_actual := v_v_ee;
                    v_columna_sede_v := 'PRODUCTO_ENVENTA_EE';
                    v_entraslado_actual := v_t_ee;
                    v_columna_sede_t := 'PRODUCTO_ENTRASLADO_EE';
                    v_apartados_actual := v_a_ee;
                    v_columna_sede_a := 'PRODUCTO_APARTADOS_EE';
                --
                    v_invent_disponibilidad := v_e_ee - ( v_v_ee + v_t_ee + v_a_ee );
                --
                else
                -- Control de error si mandan un ID de sede inválido
                    raise_application_error(-20002, 'Error: El ID de Sede ('
                                                    || p_sede_id
                                                    || ') no es válido en el sistema.');
            end case;
        --
        -- 3. Validación de Stock vs cantidades temporales en procesos
        --    y Ejecutar la actualización dinámica en base a la columna correspondiente de cantidad a bloquear en proceso.
        --
            if
                ( v_invent_disponibilidad - p_cantidad >= 0 )
                and ( p_tipo in ( 'V', 'A', 'T' ) )
            then 
            --
                declare
                    l_sede_column_name varchar2(128);
                begin
                    case p_tipo
                        when 'V' then
                            l_sede_column_name := v_columna_sede_v;
                        when 'A' then
                            l_sede_column_name := v_columna_sede_a;
                        when 'T' then
                            l_sede_column_name := v_columna_sede_t;
                        else
                        -- opcional: manejar un caso por defecto o lanzar un error si p_tipo no es válido
                            raise_application_error(-20001, 'tipo de sede inválido: ' || p_tipo);
                    end case;

                    execute immediate 'update hao_tproducto
                        set '
                                      || l_sede_column_name
                                      || ' = NVL('
                                      || l_sede_column_name
                                      || ',0) - :1,
                            '
                                      || v_columna_sede_e
                                      || ' = NVL('
                                      || v_columna_sede_e
                                      || ',0) - :2
                      where producto_id = :3'
                        using p_cantidad, p_cantidad, p_producto_id;

                    commit;
                end;
            --
                p_quedan_sede := v_invent_disponibilidad - p_cantidad;
            --             
            -- Calculamos el consolidado de todas las sedes restando la cantidad modificada
                p_quedan_todas_sedes := ( nvl(v_e_vr, 0) + nvl(v_e_la, 0) + nvl(v_e_lv, 0) + nvl(v_e_ee, 0) ) - p_cantidad;

            else
                raise_application_error(-20006, 'Inconsistencia de Inventario: disponibilidad es superior a existencia en inventario '
                );
            end if;

        end if;
    --
    end actualizar_inventario;
  ------------------------------------------------------------------------ 
  ------------------------------------------------------------------------------------------
    procedure clear_cart is

        cursor c_collection is
        (
            select
                to_number(c002)      as produicto_id,
                c004                 as placa,
                c008                 as tsede,
                sum(to_number(c003)) as unidades
            from
                apex_collections
            where
                collection_name = 'PRODUCTS_HAO'
            group by
                c002,
                c004,
                c008
        );

    begin
      --
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS_HAO') then
        --
        -- Desbloquear en venta
            for col_rec in c_collection loop
                begin
                --raise_application_error(-20013, 'Entró al loop');
                --
                    if col_rec.placa is not null then
                    --
                   -- raise_application_error(-20014, 'Entró al if col_rec.placa IS NOT NULL 1');
                        update hao_tunidadmoto
                        set
                            unidadmoto_testatus = 1
                        where
                                unidadmoto_tproducto = col_rec.produicto_id
                            and unidadmoto_placa = col_rec.placa;
                    --
                   -- raise_application_error(-20014, 'Entró al if col_rec.placa IS NOT NULL 2');
                    else            
                    --raise_application_error(-20015, 'Entró al else col_rec.placa IS NOT NULL');
                    --
                        case col_rec.tsede
                            when 1 then
                            --
                                update hao_tproducto
                                set
                                    producto_enventa_vr = decode(nvl(producto_enventa_vr, 0) - col_rec.unidades,
                                                                 0,
                                                                 null,
                                                                 nvl(producto_enventa_vr, 0) - col_rec.unidades)
                                where
                                    producto_id = col_rec.produicto_id;
                            --
                            when 2 then
                            --
                                update hao_tproducto
                                set
                                    producto_enventa_la = decode(nvl(producto_enventa_la, 0) - col_rec.unidades,
                                                                 0,
                                                                 null,
                                                                 nvl(producto_enventa_la, 0) - col_rec.unidades)
                                where
                                    producto_id = col_rec.produicto_id;
                            --
                            when 3 then
                            --
                                update hao_tproducto
                                set
                                    producto_enventa_lv = decode(nvl(producto_enventa_lv, 0) - col_rec.unidades,
                                                                 0,
                                                                 null,
                                                                 nvl(producto_enventa_lv, 0) - col_rec.unidades)
                                where
                                    producto_id = col_rec.produicto_id;
                            --
                            when 4 then
                            --
                                update hao_tproducto
                                set
                                    producto_enventa_ee = decode(nvl(producto_enventa_ee, 0) - col_rec.unidades,
                                                                 0,
                                                                 null,
                                                                 nvl(producto_enventa_ee, 0) - col_rec.unidades)
                                where
                                    producto_id = col_rec.produicto_id;
                            --
                        end case;
                    end if;

                exception
                    when others then
                        raise_application_error(-20010, sqlerrm);
                end;
            end loop;
        --
            apex_collection.truncate_collection(p_collection_name => 'PRODUCTS_HAO');
        --
        else
            raise_application_error(-20020, 'Else principal');
        end if;
    end clear_cart;
  ------------------------------------------------------------------------------------------
  ------------------------------------------------------------------------------------------
    procedure act_existencia (
        p_producto_id        in number,
        p_sede_id            in number,
        p_cantidad           in number,
        p_quedan_sede        out number,
        p_quedan_todas_sedes out number
    ) is

        v_existencia_actual number := 0;
        v_columna_sede      varchar2(30);
        
        -- Variables para almacenar el registro actual completo
        v_ex_vr             hao_tproducto.producto_existencia_vr%type;
        v_ex_la             hao_tproducto.producto_existencia_la%type;
        v_ex_lv             hao_tproducto.producto_existencia_lv%type;
        v_ex_ee             hao_tproducto.producto_existencia_ee%type;
    begin
        -- 1. Obtener las existencias actuales de todas las sedes para el producto
        select
            nvl(producto_existencia_vr, 0),
            nvl(producto_existencia_la, 0),
            nvl(producto_existencia_lv, 0),
            nvl(producto_existencia_ee, 0)
        into
            v_ex_vr,
            v_ex_la,
            v_ex_lv,
            v_ex_ee
        from
            hao_tproducto
        where
            producto_id = p_producto_id -- Ajusta el nombre de la PK si es distinto
        for update; -- Bloqueamos la fila para evitar inconsistencias concurrentes

        -- 2. Identificar la existencia de la sede seleccionada mediante un CASE
        case p_sede_id
            when 2 then
                v_existencia_actual := v_ex_la;
                v_columna_sede := 'PRODUCTO_EXISTENCIA_LA';
            when 3 then
                v_existencia_actual := v_ex_lv;
                v_columna_sede := 'PRODUCTO_EXISTENCIA_LV';
            when 1 then
                v_existencia_actual := v_ex_vr;
                v_columna_sede := 'PRODUCTO_EXISTENCIA_VR';
            when 4 then
                v_existencia_actual := v_ex_ee;
                v_columna_sede := 'PRODUCTO_EXISTENCIA_EE';
            else
                -- Control de error si mandan un ID de sede inválido
                raise_application_error(-20002, 'Error: El ID de Sede ('
                                                || p_sede_id
                                                || ') no es válido en el sistema.');
        end case;

        -- 3. Validación de Stock disponible
        if p_cantidad > v_existencia_actual then
            raise_application_error(-20003, 'Inconsistencia de Inventario: Intenta disminuir '
                                            || p_cantidad
                                            || ' unidades, pero solo quedan '
                                            || v_existencia_actual
                                            || ' en esta sede.');
        end if;

        -- 4. Ejecutar la actualización dinámica en base a la columna correspondiente
        execute immediate 'UPDATE HAO_TPRODUCTO SET '
                          || v_columna_sede
                          || ' = '
                          || v_columna_sede
                          || ' - :1 WHERE PRODUCTO_ID = :2'
            using p_cantidad, p_producto_id;

        -- 5. Calcular los valores de retorno (OUT) reflejando el cambio inmediato
        p_quedan_sede := v_existencia_actual - p_cantidad;
        
        -- Calculamos el consolidado de todas las sedes restando la cantidad modificada
        p_quedan_todas_sedes := ( nvl(v_ex_vr, 0) + nvl(v_ex_la, 0) + nvl(v_ex_lv, 0) + nvl(v_ex_ee, 0) ) - p_cantidad;

    exception
        when no_data_found then
            raise_application_error(-20004, 'Error: El ID de Producto '
                                            || p_producto_id
                                            || ' no existe en el catálogo.');
        when others then
            -- Propagar cualquier otro error interno de Oracle de forma controlada
            raise;
    end act_existencia;
  ------------------------------------------------------------------------------------------
  ------------------------------------------------------------------------------------------
    function customer_exists (
        p_cliente_email in varchar2
    ) return number is
        l_customer drm_tcliente.cliente_id%type;
    begin
        select
            cliente_id
        into l_customer
        from
            drm_tcliente
        where
            cliente_email = p_cliente_email;
      --
        return l_customer;
    exception
        when no_data_found then
            return 0;
    end customer_exists;
  ------------------------------------------------------------------------------------------  
  ------------------------------------------------------------------------------------------  
    function get_quedaron (
        p_invent_id in number,
        p_tipo      in varchar2,
        p_cantidad  in number
    ) return number is
        v_quedaron_v number;
        v_quedaron_c number;
    begin
        select
            invent_existencia,
            invent_consignados
        into
            v_quedaron_v,
            v_quedaron_c
        from
            drm_tinvent
        where
            invent_id = p_invent_id;

        if p_tipo = 'V' then
            return v_quedaron_v - p_cantidad;
        elsif p_tipo = 'C' then
            return v_quedaron_c - p_cantidad;
        else
            return v_quedaron_v;
        end if;

    end get_quedaron;                            
  ------------------------------------------------------------------------------------------
  ------------------------------------------------------------------------------------------
    procedure create_order (
        p_cliente_nombre    in varchar2,
        p_cliente_email     in varchar2,
        p_app_user          in varchar2,
        p_orden_tclasemov   in number,
        p_order_observacion in varchar2,
        p_orden_tcliente    out number,
        p_orden_id          out number,
        p_tasaparalela      in number,
        p_tasabcv           in number,
        p_pdv_ves           in number,
        p_pagomovil_ves     in number,
        p_biopago_ves       in number,
        p_efectivo_ves      in number,
        p_efective_usd      in number,
        p_zelle_usd         in number,
        p_crypto_usd        in number,
        p_orden_fiscal      in varchar2
    ) is
    --
        v_quedan_sede        number := 0;
        v_quedan_todas_sedes number := 0;
        v_ordendetalle_id    number := 0;
    --
        cursor c_collection is
        (
            select
                to_number(c002)      as producto_id,
                producto_tcategoria,
                c004                 as placa,
                to_number(c008)      as producto_tsede
        --  , invent_existencia AS v_ordeninvent_quedaron
                ,
                sum(to_number(c003)) as cantidad
            from
                     apex_collections
                join hao_tproducto on to_number(c002) = producto_id
            where
                collection_name = 'PRODUCTS_HAO'
            group by
                to_number(c002),
                producto_tcategoria,
                c004,
                to_number(c008)
        );

    begin
        p_orden_tcliente := customer_exists(p_cliente_email);
        if p_orden_tcliente = 0 then
            insert into drm_tcliente (
                cliente_nombre,
                cliente_email
            ) values
                ( p_cliente_nombre,
                  p_cliente_email )
            returning cliente_id into p_orden_tcliente;

        end if;
      --
      -- Insercion en DRM_TORDEN  
        insert into hao_torden (
            orden_tsede,
            orden_tusuario,
            orden_tclasemov,
            order_observacion,
            orden_tcliente,
            orden_fecha,
            orden_status,
            orden_fiscal,
            orden_tasabcv,
            orden_tasaparalela
        ) values
            ( hao_qorders.get_sede_id,
              drm_qsysapp.get_usuario_id(p_app_user),
              p_orden_tclasemov,
              p_order_observacion,
              p_orden_tcliente,
              localtimestamp,
              'ACTIVA',
              p_orden_fiscal,
              p_tasabcv,
              p_tasaparalela )
        returning orden_id into p_orden_id;
      --
      --
      -- Insercion en HAO_TORDENDETALLE  
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS_HAO') then
            insert into hao_tordendetalle (
                ordendetalle_torden,
                ordendetalle_tsede,
                ordendetalle_divisaventa,
                ordendetalle_cantidad,
                ordendetalle_placa,
                ordendetalle_tcolor,
                ordendetalle_tcondicion,
                ordendetalle_pcosto,
                ordendetalle_punitario,
                ordendetalle_pventa,
                ordendetalle_subtotal_usd,
                ordendetalle_subtotal_ves,
                ordendetalle_tasaparalela,
                ordendetalle_tasabcv,
                ordendetalle_numitem,
                ordendetalle_tipopventa,
                ordendetalle_tproducto,
                ordendetalle_quedaron
            )
                select
                    p_orden_id,
                    to_number(c008),
                    c001,
                    to_number(c003),
                    c004,
                    to_number(c005),
                    to_number(c006),
                    n001,
                    n002,
                    n003,
                    n004,
                    n005,
                    p_tasaparalela,
                    p_tasabcv,
                    seq_id,
                    c009,
                    to_number(c002),
                    hao_qproducto.get_disponibilidad_sede(
                        p_tproducto => to_number(c002)         -- IN NUMBER 
                        ,
                        p_sede_id   => to_number(c008)         -- IN NUMBER 
                    )
                from
                    apex_collections
                where
                    collection_name = 'PRODUCTS_HAO';

        end if;
      --
      -- Insertar en HAO_TORDENFORMAPAGO
        insert into hao_tordenformapago (
            ordenformapago_torden,
            ordenformapago_tformapago,
            ordenformapago_monto
        )
            select
                p_orden_id      as orden_id,
                fp.formapago_id as forma_pago_id,
                case fp.formapago_id
                    when 1 then
                        p_efectivo_ves
                    when 2 then
                        p_pdv_ves
                    when 3 then
                        p_pagomovil_ves
                    when 4 then
                        p_biopago_ves
                    when 5 then
                        p_efective_usd
                    when 6 then
                        p_zelle_usd
                    when 7 then
                        p_crypto_usd
                    else
                        null -- Si hay otros IDs, se asigna NULL
                end             as monto
            from
                drm_tformapago fp
            where
          -- 1. Se calcula el monto para la forma de pago actual (fp.FORMAPAGO_ID)
                    case fp.formapago_id
                        when 1 then
                            p_efectivo_ves
                        when 2 then
                            p_pdv_ves
                        when 3 then
                            p_pagomovil_ves
                        when 4 then
                            p_biopago_ves
                        when 5 then
                            p_efective_usd
                        when 6 then
                            p_zelle_usd
                        when 7 then
                            p_crypto_usd
                        else
                            null
                    end 
          -- 2. Se verifica que el monto NO SEA NULO Y sea MAYOR que CERO.
                is not null
                    and case fp.formapago_id
                    when 1 then
                        p_efectivo_ves
                    when 2 then
                        p_pdv_ves
                    when 3 then
                        p_pagomovil_ves
                    when 4 then
                        p_biopago_ves
                    when 5 then
                        p_efective_usd
                    when 6 then
                        p_zelle_usd
                    when 7 then
                        p_crypto_usd
                    else
                        null
                        end > 0;
      --
      --
      -- Recorrer Inventario (productos) de la orden
        for col_rec in c_collection loop
            -- Actualizar Inventario
            actualizar_inventario(
                p_producto_id        => col_rec.producto_id    -- IN NUMBER
                ,
                p_sede_id            => col_rec.producto_tsede -- IN NUMBER
                ,
                p_placa              => col_rec.placa          -- IN VARCHAR2
                ,
                p_cantidad           => col_rec.cantidad       -- IN NUMBER
                ,
                p_tipo               => 'V'                    -- IN VARCHAR2
                ,
                p_quedan_sede        => v_quedan_sede          -- OUT NUMBER
                ,
                p_quedan_todas_sedes => v_quedan_todas_sedes   -- OUT NUMBER
            );
            --
            --v_quedaron := Get_Quedaron(col_rec.producto_id, 'V', 0);
            -- Notificación de Stock cero (0) para productos No Venta Motos
            if
                v_quedan_sede = 0
                and col_rec.producto_tcategoria != 1
            then
                drm_qnotif.notificar_stock_bajo(
                    p_invent_id => col_rec.producto_id,
                    p_cantidad  => v_quedan_sede
                );
            end if;
            --
            -- Notificación de Stock cero (0) para productos Venta Motos
            if col_rec.producto_tcategoria = 1 then
                --
                select
                    ordendetalle_id
                into v_ordendetalle_id
                from
                    hao_tordendetalle
                where
                        ordendetalle_torden = p_orden_id
                    and ordendetalle_tproducto = col_rec.producto_id
                    and ordendetalle_placa = col_rec.placa;
                --
                delete hao_tunidadmoto
                where
                        unidadmoto_tproducto = col_rec.producto_id
                    and unidadmoto_placa = col_rec.placa;
                --
                drm_qnotif.notificar_venta_moto(p_ordendetalle_id => v_ordendetalle_id); 
                --                                                
            end if;
            -- 
        end loop;
      --Eliminar la colección 'PRODUCTS_HAO'
        apex_collection.delete_collection(p_collection_name => 'PRODUCTS_HAO');
      --
    end create_order;
  ------------------------------------------------------------------------------------------
  ------------------------------------------------------------------------------------------
    function get_sede_id return number is
        l_sede number := null;
    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS_HAO') then
        --
            if v('SEDE_USUARIO') = 'TODAS' then
                l_sede := 1;
            else
                select
                    sede_id
                into l_sede
                from
                    drm_tsede
                where
                    sede_sede = v('SEDE_USUARIO');

            end if;
        --
            return l_sede;
        --
        end if;
      --
        return l_sede;
      --
    end get_sede_id;
  ------------------------------------------------------------------------------------------
  ------------------------------------------------------------------------------------------
end hao_qorders;
/


-- sqlcl_snapshot {"hash":"9efa9805e7d083a787aa7388f10ccb591662e40d","type":"PACKAGE_BODY","name":"HAO_QORDERS","schemaName":"WKSP_WSDOSRM","sxml":""}