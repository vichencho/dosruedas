create or replace package body wksp_wsdosrm.manage_orders as
  ------------------------------------------------------------------------------------------
    procedure add_product (
        p_invent      in number,
        p_cantidad    in varchar2,
        p_tipocliente in number,
        p_divisa      in varchar2,
        p_pcosto      in number,
        p_punitario   in number,
        p_pdualusd    in number,
        p_pdualves    in number,
        p_ganespvp    in varchar2,
        p_cashea      in varchar2 default 'N'
    ) is
        v_quedan number;
        v_tipo   varchar2 :=
            case
                when p_ganespvp = 'S' then
                    'C'
                else
                    'V'
            end;
    begin
     --
        if not apex_collection.collection_exists(p_collection_name => 'PRODUCTS') then
            apex_collection.create_collection(p_collection_name => 'PRODUCTS');
        end if;
      --   
        apex_collection.add_member(
            p_collection_name => 'PRODUCTS',
            p_c001            => p_divisa,
            p_c002            => p_cantidad,
            p_c003            => p_tipocliente,
            p_n001            => p_invent,
            p_n002            => p_pcosto,
            p_n003            => p_punitario,
            p_n004            => p_pdualusd,
            p_n005            => p_pdualves,
            p_c004            => p_ganespvp,
            p_c005            => p_cashea
        );
      --
        bloquear_existencia(
            p_invent_id => p_invent,
            p_bloquear  => p_cantidad,
            p_tipo      => v_tipo -- V (Venta), A (Apartado), T (Traslado), C (Consignacion)
            ,
            p_quedan    => v_quedan
        );
      --  
        begin
            drm_qaudit.log_collection(
                p_modulo        => 'VENTAS',
                p_proceso       => 'APEX_COLLECTION.ADD_MEMBER',
                p_operacion     => drm_qaudit.o_insert,
                p_mensaje       => 'Agregado a Cesta Producto: '
                             || drm_qsysapp.get_producto_invent(p_invent)
                             || ' ('
                             || to_char(drm_qsysapp.get_producto_id_invent(p_invent))
                             || ')'
                             || ' | Inventario: '
                             || p_invent
                             || ' | Cantidad: '
                             || p_cantidad,
                p_inventario_id => p_invent
                                 --   , p_usuario         IN NUMBER DEFAULT NULL 
            );
        end;
      --
    end add_product;
  ------------------------------------------------------------------------------------------
    procedure remove_product (
        p_invent in number,
        p_divisa in varchar2
    ) is
        l_id       number;
        l_cantidad number;
    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS') then
            select
                seq_id,
                to_number(c002)
            into
                l_id,
                l_cantidad
            from
                apex_collections a
            where
                    collection_name = 'PRODUCTS'
                and a.n001 = p_invent
                and a.c001 = p_divisa;

            apex_collection.delete_member(
                p_collection_name => 'PRODUCTS',
                p_seq             => l_id
            );
        --
            update drm_tinvent
            set
                invent_enventa = decode(nvl(invent_enventa, 0) - l_cantidad,
                                        0,
                                        null,
                                        nvl(invent_enventa, 0) - l_cantidad)
            where
                invent_id = p_invent;
        -- 
        --  
            begin
                drm_qaudit.log_collection(
                    p_modulo        => 'VENTAS',
                    p_proceso       => 'APEX_COLLECTION.DELETE_MEMBER',
                    p_operacion     => drm_qaudit.o_delete,
                    p_mensaje       => 'Eliminado de Cesta Producto: '
                                 || drm_qsysapp.get_producto_invent(p_invent)
                                 || ' ('
                                 || to_char(drm_qsysapp.get_producto_id_invent(p_invent))
                                 || ')'
                                 || ' | Inventario: '
                                 || p_invent
                                 || ' | Cantidad: '
                                 || l_cantidad,
                    p_inventario_id => p_invent
                                 --   , p_usuario         IN NUMBER DEFAULT NULL 
                );
            end;
        --                                  
        end if;
    end remove_product;
  ------------------------------------------------------------------------------------------
    function get_quantity return number is
        l_items number := 0;
    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS') then
            select
                sum(to_number(c002))
            into l_items
            from
                apex_collections a
            where
                collection_name = 'PRODUCTS';

        end if;

        return l_items;
    end get_quantity;
  ------------------------------------------------------------------------------------------
    function get_quantity_casheados return number is
        l_items number := 0;
    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS') then
            select
                nvl(
                    sum(to_number(c002)),
                    0
                )
            into l_items
            from
                apex_collections a
            where
                    collection_name = 'PRODUCTS'
                and nvl(c005, 'N') = 'Y';

        end if;

        return l_items;
    end get_quantity_casheados;
  ------------------------------------------------------------------------------------------
    function get_count_products return number is
        l_items number := 0;
    begin
     -- IF apex_collection.collection_exists (p_collection_name => 'PRODUCTS')
     -- THEN
        select
            count(c002)
        into l_items
        from
            apex_collections a
        where
            collection_name = 'PRODUCTS';
     -- END IF;
        return l_items;
    end get_count_products;
  ------------------------------------------------------------------------------------------
    function get_sede_id return number is
        l_items number := null;
    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS') then
            select
                sum(i.invent_tsede) / count(i.invent_tsede)
            into l_items
            from
                apex_collections a,
                drm_tinvent      i
            where
                    collection_name = 'PRODUCTS'
                and a.n001 = i.invent_id;

        end if;
      --
        return l_items;
    end get_sede_id;
  ------------------------------------------------------------------------------------------
    function get_sede_sede return varchar2 is
        l_sede_sede number := 0;
    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS') then
            select
                sede_sede
            into l_sede_sede
            from
                drm_tsede s
            where
                sede_id = get_sede_id;

        end if;
      --
        return l_sede_sede;
    end get_sede_sede;
  ------------------------------------------------------------------------------------------
    function product_exists (
        p_invent in number,
        p_divisa in varchar2
    ) return number is
        l_quantity number;
    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS') then
            select
                to_number(a.c002)
            into l_quantity
            from
                apex_collections a
            where
                    collection_name = 'PRODUCTS'
                and a.n001 = p_invent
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
    procedure clear_cart is

        cursor c_collection is
        (
            select
                n001                 as invent_id,
                sum(to_number(c002)) as unidades
            from
                apex_collections
            where
                collection_name = 'PRODUCTS'
            group by
                n001
        );

    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS') then
        --
        -- Desbloquear en venta
            for col_rec in c_collection loop
            --
                update drm_tinvent
                set
                    invent_enventa = decode(nvl(invent_enventa, 0) - col_rec.unidades,
                                            0,
                                            null,
                                            nvl(invent_enventa, 0) - col_rec.unidades)
                where
                    invent_id = col_rec.invent_id;
            --  
                begin
                    drm_qaudit.log_collection(
                        p_modulo        => 'VENTAS',
                        p_proceso       => 'APEX_COLLECTION.DELETE_MEMBER',
                        p_operacion     => drm_qaudit.o_delete,
                        p_mensaje       => 'Eliminado de Cesta Producto: '
                                     || drm_qsysapp.get_producto_invent(col_rec.invent_id)
                                     || ' ('
                                     || to_char(drm_qsysapp.get_producto_id_invent(col_rec.invent_id))
                                     || ')'
                                     || ' | Inventario: '
                                     || col_rec.invent_id
                                     || ' | Cantidad: '
                                     || col_rec.unidades,
                        p_inventario_id => col_rec.invent_id
                                     --   , p_usuario         IN NUMBER DEFAULT NULL 
                    );

                end;
            -- 
            end loop;
        --
            apex_collection.truncate_collection(p_collection_name => 'PRODUCTS');
        end if;
    end clear_cart;
  ------------------------------------------------------------------------------------------
    function product_state (
        p_invent in number
    ) return varchar2 is
        v_salida0 varchar2(20);
        v_salida1 varchar2(20);
        v_salida  varchar2(60);
    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS') then
        --
            select
                a.collection_name,
                a.n001,
                'VES:'
                || sum(decode(a.c001, 'VES', 1, 0) * to_number(a.c002))
                || ' / '
                || 'USD:'
                || sum(decode(a.c001, 'USD', 1, 0) * to_number(a.c002))
                || ' / '
                || 'USD-VES:'
                || sum(decode(a.c001, 'USD-VES', 1, 0) * to_number(a.c002))
            into
                v_salida0,
                v_salida1,
                v_salida
            from
                apex_collections a
            where
                    a.collection_name = 'PRODUCTS'
                and a.n001 = p_invent
            group by
                a.collection_name,
                a.n001;
        --
            return v_salida;
        --
        else
        --
            return 'VES: 0 / USD: 0 / USD-VES: 0';
        --
        end if;
    exception
        when others then
            return 'SP';
    end product_state;
  ------------------------------------------------------------------------------------------
    function product_sedes (
        p_invent  in number,
        p_sede_id in number
    ) return varchar2 is
        v_salida varchar2(100);
    begin
    --
        select
            listagg(s.sede_sigla
                    || ':'
                    || i.invent_existencia, ', ') within group(
            order by
                s.sede_sigla
            )
        into v_salida
        from
                 drm_tinvent i
            inner join drm_tsede s on i.invent_tsede = s.sede_id
        where
                i.invent_tproducto = p_invent
            and i.invent_tsede != p_sede_id
        group by
            i.invent_tproducto;
    --
        return v_salida;
    --
    exception
        when others then
            return 'SP';
    end product_sedes;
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
    function valida_monto (
        p_monto in number
    ) return integer is
        v_totalorden number;
    begin
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS') then
        --
            select
                sum(to_number(a.c002) * a.n003)
            into v_totalorden
            from
                apex_collections a
            where
                a.collection_name = 'PRODUCTS';
        --
        end if;
      --
        if
            p_monto > 0
            and v_totalorden = p_monto
        then
        --
            return 1;
        --
        else
        --
            return 0;
        --
        end if;

    exception
        when no_data_found then
            return 0;
    end valida_monto;
  --------------------------------------------------------------
    function get_fraccion_ves (
        p_monto_usd    in number,
        p_fraccion_usd in number
    ) return number is
        v_monto_usdves number := p_monto_usd - p_fraccion_usd;
    begin
      --
        return drm_qsysapp.get_precio_n(v_monto_usdves, 2);
      --
    exception
        when others then
            return 0;
    end get_fraccion_ves;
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
        p_orden_fiscal      in varchar2,
        p_pctcashea         in number,
        p_saldocashea       in number
    ) is
    --
        v_quedaron     number := 0;
    --
        v_productos    varchar2(400) := '';
    --
        v_orden_cashea varchar2(1) := 'N';
    --
        cursor c_collection is
        (
            select
                n001                 as invent_id,
                c004                 as ganespvp
        --  , invent_existencia AS v_ordeninvent_quedaron
                ,
                sum(to_number(c002)) as unidades
            from
                     apex_collections
                join drm_tinvent on n001 = invent_id
            where
                collection_name = 'PRODUCTS'
            group by
                n001,
                c004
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
      -- Verificar y setear variable(s) si la orden es CASHEA
        if verificar_cesta_casheada = 1 then
            v_orden_cashea := 'S';
        end if;
      -- 
      -- Insercion en DRM_TORDEN  
        insert into drm_torden (
            orden_tsede,
            orden_tusuario,
            orden_tclasemov,
            order_observacion,
            orden_tcliente,
            orden_fecha,
            orden_status,
            orden_fiscal,
            orden_tasabcv,
            orden_tasaparalela,
            orden_cashea,
            orden_pctcashea,
            orden_saldocashea
        ) values
            ( manage_orders.get_sede_id,
              drm_qsysapp.get_usuario_id(p_app_user),
              p_orden_tclasemov,
              p_order_observacion,
              p_orden_tcliente,
              localtimestamp,
              'ACTIVA',
              p_orden_fiscal,
              p_tasabcv,
              p_tasaparalela,
              v_orden_cashea,
              p_pctcashea,
              p_saldocashea )
        returning orden_id into p_orden_id;
      --
      --
      -- Insercion en DRM_TORDENINVENT  
        if apex_collection.collection_exists(p_collection_name => 'PRODUCTS') then
            insert into drm_tordeninvent (
                ordeninvent_torden,
                ordeninvent_divisaventa,
                ordeninvent_cantidad,
                ordeninvent_preciocosto,
                ordeninvent_preciounitario,
                ordeninvent_subtotal_usd,
                ordeninvent_subtotal_ves,
                ordeninvent_tasaparalela,
                ordeninvent_tasabcv,
                ordeninvent_numitem,
                ordeninvent_tipocliente,
                ordeninvent_tinvent,
                ordeninvent_gananciaespvp,
                ordeninvent_quedaron
            )
                select
                    p_orden_id,
                    c001,
                    to_number(c002),
                    decode(c004, 'S', 0, n002),
                    decode(c004, 'S', n003 - n002, n003),
                    case c004
                        when 'S' then
                            n004 - n002
                    -- ELSE n004            -- (20260822) Se sustituye linea por la siguienter
                        else
                            (
                                case
                                    when c005 = 'Y' then
                                        null
                                    else
                                        n004
                                end
                            )
                    end,
                    case c004
                        when 'S' then
                            n005 - n002
                        else
                            n005
                    end,
                    p_tasaparalela,
                    p_tasabcv,
                    seq_id,
                    c003,
                    n001,
                    c004,
                    get_quedaron(n001,
                                 decode(c004, 'S', 'C', 'V'),
                                 to_number(c002))
                from
                    apex_collections
                where
                    collection_name = 'PRODUCTS';

        end if;
      --
      -- Insertar en DRM_TORDENFORMAPAGO
        insert into drm_tordenformapago (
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
            -- Descontar Existencia en Inventario
            if col_rec.ganespvp = 'S' then
                --
                update drm_tinvent
                set
                    invent_consignados = invent_consignados - col_rec.unidades,
                    invent_enventa = decode(nvl(invent_enventa, 0) - col_rec.unidades,
                                            0,
                                            null,
                                            nvl(invent_enventa, 0) - col_rec.unidades)
                where
                    invent_id = col_rec.invent_id;
                --
            else 
                --
                update drm_tinvent
                set
                    invent_existencia = invent_existencia - col_rec.unidades,
                    invent_enventa = decode(nvl(invent_enventa, 0) - col_rec.unidades,
                                            0,
                                            null,
                                            nvl(invent_enventa, 0) - col_rec.unidades)
                where
                    invent_id = col_rec.invent_id;
                --
            end if;
            --
            -- Notificación de Stock
            v_quedaron := get_quedaron(col_rec.invent_id, col_rec.ganespvp, 0);
            if v_quedaron = 0 then
                drm_qnotif.notificar_stock_bajo(
                    p_invent_id => col_rec.invent_id,
                    p_cantidad  => v_quedaron
                );
            end if;
            --
            v_productos := v_productos
                           || '('
                           || col_rec.invent_id
                           || ' : '
                           || drm_qsysapp.get_producto_id_invent(col_rec.invent_id)
                           || ' : '
                           || col_rec.unidades
                           || ') ';
            --
        end loop;
      --Eliminar la colección 'PRODUCTS'
        apex_collection.delete_collection(p_collection_name => 'PRODUCTS');
      --
      -- Registrar Auditoría
        drm_qaudit.log_orden_venta(
            p_orden_id => p_orden_id,
            p_log      => 'RESUMEN VENTA (Inventario ID : Producto ID : Unidades) => ' || v_productos
        );
      --
    end create_order;
  --------------------------------------------------------------
    function get_descuento_max (
        p_app_user in varchar2
    ) return number is
        v_descuento number;
    begin
        if drm_qsysapp.is_super_administrator(p_app_user) then
        --
            v_descuento := drm_qsysapp.get_parametro_empresa_num(1, 'DCTGE', 'NUMBER');   
        --                                       
        elsif drm_qsysapp.is_sub_gerente(p_app_user)
        or drm_qsysapp.is_sede_administrator(p_app_user)
        or drm_qsysapp.is_sub_gerente(p_app_user) then
        --
            v_descuento := drm_qsysapp.get_parametro_empresa_num(1, 'DCTVE', 'NUMBER');
        -- 
        else
            v_descuento := 0;
        end if;
    --
        return v_descuento;
    --
    end get_descuento_max;
  --------------------------------------------------------------
  -- Obtiene el descuento máximo de venta en funcion del porcentaje de ganancia del producto
    function get_descuento_max_pro (
        p_pcosto in number,
        p_pventa in number
    ) return number is
        v_pctgan    number;
        v_descuento number;
    begin
    --
        if p_pcosto > 0 then
        -- Fórmula estándar
            v_pctgan := ( ( p_pventa - p_pcosto ) / p_pcosto ) * 100;
        elsif
            p_pcosto = 0
            and p_pventa > 0
        then
        -- Interpretación: Si el costo es 0, la ganancia es "total"
        -- Puedes asignar NULL o 100 según tu política contable
            v_pctgan := 100;
        else
            v_pctgan := 0;
        end if;
    --
    --
        case
            when v_pctgan between 0 and 30.00 then
            --
                v_descuento := drm_qsysapp.get_parametro_empresa_num(1, 'DRAN1', 'NUMBER');   
            -- 
            when v_pctgan between 30.01 and 50.00 then
            --
                v_descuento := drm_qsysapp.get_parametro_empresa_num(1, 'DRAN2', 'NUMBER');   
            --  
            when v_pctgan between 50.01 and 70.00 then
            --
                v_descuento := drm_qsysapp.get_parametro_empresa_num(1, 'DRAN3', 'NUMBER');   
            --  
            when v_pctgan > 70.00 then
            --
                v_descuento := drm_qsysapp.get_parametro_empresa_num(1, 'DRAN4', 'NUMBER');   
            --     

        -- 
            else
                v_descuento := 0;
        end case;
    --
        return v_descuento;
    --
    end get_descuento_max_pro;
  --------------------------------------------------------------
    function get_descuento_ganancia (
        p_subtotal       in number -- P41_SUBTOTAL
        ,
        p_pcosto         in number -- Precio de costo en USD
        ,
        p_cantidad       in number -- Cantidad de articulos
        ,
        p_pct_dscto_user in number  -- P41_PCTDSCT_USER
        ,
        p_divisa         in varchar2  -- P41_DIVISA_PAGO
    ) return number is
        v_ganancia_inicial  number;
        v_ganancia_neta     number;
        v_nuevo_valor_venta number;
        v_pcosto_ves        number;
        v_pcosto_usd        number;
    begin
        --
        -- 0. Calculamos los costos 
        v_pcosto_ves := p_cantidad * drm_qsysapp.get_precio_n(p_pcosto, 2);
        v_pcosto_usd := p_cantidad * p_pcosto;

        -- 1. Calculamos el monto de la ganancia original
        v_ganancia_inicial := p_subtotal -
            case
                when p_divisa = 'USD' then
                    v_pcosto_usd
                else
                    v_pcosto_ves
            end;
        --
        if v_ganancia_inicial <= 0 then
            --
            return 0;
            --RETURN ROUND(p_subtotal, 2);
            --
        elsif p_pct_dscto_user = 0 then
            --
            return round(p_subtotal, 2);
            --
        else       
            -- 
            v_ganancia_neta := v_ganancia_inicial * p_pct_dscto_user / 100;            
            -- 
            --v_nuevo_valor_venta := ROUND(p_subtotal - v_ganancia_neta, -1);
            v_nuevo_valor_venta :=
                case
                    when p_divisa = 'VES'     then
                        round(p_subtotal - v_ganancia_neta, -1)
                    when p_divisa = 'USD-VES' then
                        round(p_subtotal - v_ganancia_neta, -1)
                    else
                        round(p_subtotal - v_ganancia_neta, 2)
                end;
            --
            return v_nuevo_valor_venta;
            --RETURN ROUND(v_nuevo_valor_venta, 0);
            --
        end if;

    exception
        when others then
            return -1;
            --RETURN v_ganancia_inicial;
    end get_descuento_ganancia;
  --------------------------------------------------------------
    function get_monto_descuento (
        p_monto     in number -- P41_SUBTOTAL
        ,
        p_pct_dscto in number  -- P41_PCTDSCT_USER
    ) return number is
        v_nuevo_monto number;
    begin
    --
        v_nuevo_monto := p_monto - round((p_monto * p_pct_dscto) / 100);
        return v_nuevo_monto;
    --
    end get_monto_descuento;
  ------------------------------------------------------------------------
  --------------------------------------------------------------
    function get_monto_incremento (
        p_monto     in number -- P41_SUBTOTAL
        ,
        p_pct_incrm in number  -- P41_PCTDSCT_USER
    ) return number is
        v_nuevo_monto number;
    begin
    --
        v_nuevo_monto := round(p_monto *(1 +(p_pct_incrm / 100)), 2);

        return v_nuevo_monto;
    --
    end get_monto_incremento;
  ------------------------------------------------------------------------
    procedure bloquear_existencia (
        p_invent_id in number,
        p_bloquear  in number,
        p_tipo      in varchar2,
        p_quedan    out number
    ) is
  --
        v_invent_existencia  number;
        v_invent_consignados number;
  --
    begin
    --
        select
            invent_existencia - ( nvl(invent_enventa, 0) + nvl(invent_apartado, 0) + nvl(invent_entraslado, 0) ),
            invent_consignados
        into
            v_invent_existencia,
            v_invent_consignados
        from
            drm_tinvent
        where
            invent_id = p_invent_id;
    --
        if
            ( v_invent_existencia - p_bloquear >= 0 )
            and ( p_tipo in ( 'V', 'A', 'T' ) )
        then
        --
            case p_tipo
                when 'V' then 
                --
                    update drm_tinvent
                    set
                        invent_enventa = nvl(invent_enventa, 0) + p_bloquear
                    where
                        invent_id = p_invent_id;
                --
                    commit;
                when 'A' then 
                --
                    update drm_tinvent
                    set
                        invent_apartado = nvl(invent_apartado, 0) + p_bloquear
                    where
                        invent_id = p_invent_id;
                --
                when 'T' then 
                --
                    update drm_tinvent
                    set
                        invent_entraslado = nvl(invent_entraslado, 0) + p_bloquear
                    where
                        invent_id = p_invent_id;
                --
            end case;
        --
            p_quedan := v_invent_existencia - p_bloquear;
        --
        elsif
            ( v_invent_consignados - p_bloquear >= 0 )
            and ( p_tipo = 'C' )
        then 
        --
            update drm_tinvent
            set
                invent_enventa = nvl(invent_enventa, 0) + p_bloquear
            where
                invent_id = p_invent_id;
        --
            p_quedan := v_invent_consignados - p_bloquear;
        --
        else 
        --  
            begin
                drm_qaudit.log_info(
                    p_modulo  => 'VENTAS',
                    p_proceso => 'bloquear_existencia - ELSE - WHEN',
                    p_mensaje => 'ERROR: Tipo Operación de bloqueo: '
                                 || p_tipo
                                 || ' o cantidad a bloquear'
                                 || p_bloquear
                                 || ' Mayor a la Existencia/Consignados'
                );

            end;
        --
        end if;
    --
    end bloquear_existencia;
  ------------------------------------------------------------------------
    procedure afectar_existencia (
        p_invent_id in number,
        p_afectar   in number,
        p_tipo      in varchar2  -- V (Venta), A (Apartado), T (Traslado)
        ,
        p_quedan    out number
    ) is
  --
        v_invent_existencia number;
  --
    begin
    --
        case p_tipo
            when 'V' then 
            --
                update drm_tinvent
                set
                    invent_enventa = nvl(invent_enventa, 0) - p_afectar,
                    invent_existencia = nvl(invent_existencia, 0) - p_afectar
                where
                    invent_id = p_invent_id;
            --
            when 'A' then 
            --
                update drm_tinvent
                set
                    invent_apartado = nvl(invent_apartado, 0) - p_afectar,
                    invent_existencia = nvl(invent_existencia, 0) - p_afectar
                where
                    invent_id = p_invent_id;
            --
            when 'T' then 
            --
                update drm_tinvent
                set
                    invent_entraslado = nvl(invent_entraslado, 0) - p_afectar,
                    invent_existencia = nvl(invent_existencia, 0) - p_afectar
                where
                    invent_id = p_invent_id;
            --
            else 
            --  
                begin
                    drm_qaudit.log_error(
                        p_modulo    => 'VENTAS',
                        p_proceso   => 'afectar_existencia - ELSE - WHEN',
                        p_error_msg => 'ERROR: Tipo Operación de bloqueo: '
                                       || p_tipo
                                       || ' No Válido'
                    );

                end;
            --
        end case;
    --
        p_quedan := v_invent_existencia - p_afectar;
    --
    end afectar_existencia;   
  -------------------------------------------------------------------------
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
  -------------------------------------------------------------------------
    procedure get_items_entrada_producto (
        p_invent_id      in number    -- Basado en n001
        ,
        p_divisa_pago    out varchar2  -- Basado en c001
        ,
        p_tipos_clientes out varchar2  -- Basado en c003
        ,
        p_cantidad       out number    -- Basado en c002
        ,
        p_fraccion_usd   out number    -- Basado en n004
        ,
        p_fraccion_ves   out number    -- Basado en n005
        ,
        p_cashea         out varchar2  -- Basado en c005
    ) is
    begin
        -- 1. Aseguramos valores por defecto estables desde el inicio
        p_divisa_pago := 'VES';
        p_tipos_clientes := '1';
        p_cantidad := 1;
        p_fraccion_usd := null;
        p_fraccion_ves := null;
        p_cashea := 'Y';

        -- 2. Directo al SELECT. Si la colección no existe o el ID no está, 
        -- disparará NO_DATA_FOUND y mantendrá los valores asignados arriba.
        select
            c001,
            c003,
            to_number(c002),
            n004,
            n005,
            c005
        into
            p_divisa_pago,
            p_tipos_clientes,
            p_cantidad,
            p_fraccion_usd,
            p_fraccion_ves,
            p_cashea
        from
            apex_collections
        where
                collection_name = 'PRODUCTS'
            and n001 = p_invent_id;

    exception
        when no_data_found then
            -- Comportamiento seguro: se preservan los valores por defecto inicializados
            if get_quantity_casheados > 0 then
                p_cashea := 'Y';
            end if;
        when others then
            -- Si hay un error de conversión (ej. to_number), garantizamos el reseteo total de salidas
            p_divisa_pago := 'VES';
            p_tipos_clientes := '1';
            p_cantidad := 1;
            p_fraccion_usd := null;
            p_fraccion_ves := null;
            raise_application_error(-20001, 'Error crítico en Get_Items_Entrada_Producto: ' || sqlerrm);
    end get_items_entrada_producto;      
  -------------------------------------------------------------------------------------------------------
    function sede_aplica_cashea (
        p_sede_id in number
    ) return boolean is
        v_count         number;
        v_codigo_buscar varchar2;
    begin
    --
        case p_sede_id
            when 1 then
                v_codigo_buscar := 'CSSVR';
            when 2 then
                v_codigo_buscar := 'CSSLA';
            when 3 then
                v_codigo_buscar := 'CSSLV';
            when 4 then
                v_codigo_buscar := 'CSSEE';
            else
                v_codigo_buscar := '';
        end case;
    --
        select
            count(1)
        into v_count
        from
            drm_tparamempresa
        where
                paramempresa_codigo = v_codigo_buscar
            and trim(paramempresa_char) = 'S';
    --
        if v_count > 0 then
            return true;
        else
            return false;
        end if;
    --
    exception
        when others then
            return false;
    end sede_aplica_cashea;     
  -------------------------------------------------------------------------------------------------------
    function invent_aplica_cashea (
        p_invent_id in number
    ) return boolean is
        v_pvp     number;
        v_sede_id varchar2;
    begin
    --
        select
            nvl(invent_pr1, 0),
            invent_tsede
        into
            v_pvp,
            v_sede_id
        from
            drm_tinvent
        where
            invent_id = p_invent_id;
    --
        if
            sede_aplica_cashea(v_sede_id)
            and v_pvp >= 15 -- DRM_QSYSAPP.Get   -- Parametrizar este valor
        then
            return true;
        else
            return false;
        end if;
    --
    end invent_aplica_cashea;
  -------------------------------------------------------------------------------------------------------     
    function verificar_cesta_casheada return number is
        v_coleccion_existe boolean;
        v_valor_c005       varchar2(4000);
        v_total_registros  number := 0;
    begin
    -- 1. Verificar si la colección existe en la sesión actual de APEX
        v_coleccion_existe := apex_collection.collection_exists(p_collection_name => 'PRODUCTS');
    
    -- Si no existe, retornamos 0 inmediatamente
        if not v_coleccion_existe then
            return 0;
        end if;

    -- 2. Si existe, consultamos si tiene registros y el valor de c005
    -- Usamos MAX para obtener el valor predominante bajo tu premisa de homogeneidad
        select
            count(1),
            max(c005)
        into
            v_total_registros,
            v_valor_c005
        from
            apex_collections
        where
            collection_name = 'PRODUCTS';

    -- Si la colección existe pero está completamente vacía (cero filas)
        if v_total_registros = 0 then
            return 0;
        end if;

    -- 3. Evaluar el contenido del campo c005 según las reglas del negocio
        if v_valor_c005 = 'Y' then
            return 1;
        else
        -- Retorna -1 si es 'N', está vacío (NULL) o cualquier otro valor que no sea 'Y'
            return -1;
        end if;
    exception
        when others then
        -- Manejo de excepciones por seguridad: ante un error inesperado, asume estado vacío/no creado
            return 0;
    end verificar_cesta_casheada;             
  ------------------------------------------------------------------------------------------------------- 
end manage_orders;
/


-- sqlcl_snapshot {"hash":"50affd5eb92a9d6f31b58637665f963ac29351f7","type":"PACKAGE_BODY","name":"MANAGE_ORDERS","schemaName":"WKSP_WSDOSRM","sxml":""}