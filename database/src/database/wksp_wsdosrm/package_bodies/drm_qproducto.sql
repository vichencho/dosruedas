create or replace package body wksp_wsdosrm.drm_qproducto as
    --
    --
    procedure calcula_precios (
        p_invent_id        in number,
        p_tipo_cliente     in number,
        p_divisa_pago      in out varchar2,
        p_cantidad         in number,
        p_invent_prx       out number,
        p_pvp_full_usd     out number,
        p_pvp_full_ves     out number,
        p_pvp_div_usd      out number,
        p_subtotal         out number,
        p_fraccion_usd     out number,
        p_fraccion_ves     out number,
        p_divisa_final     out varchar2,
        p_pctdsct_user     out number,
        p_maximo_descuento out number,
        p_precio_final     out number,
        p_product_state    out varchar2,
        p_otras_sedes      out varchar2,
        p_label_tipocli    out varchar2,
        p_cashea           in varchar2 default 'N'
    ) is
        --
        v_c1                        number := 0;
        v_c2                        number := 0;
        v_c3                        number := 0;
        --
        v_invent_pcosto             number;
        v_invent_tsede              number;
        v_invent_tproducto          number;
        v_invent_aplica_dctoven_ves varchar2 := 'N';
        v_invent_aplica_dctoven_usd varchar2 := 'N';
        v_pctdsct_user_ves          number := 0;
        v_pctdsct_user_usd          number := 0;
        v_invent_aplica_dctoven     number;
        --
        v_invent_prx_org            number;
        v_pct_cashea                number := 0;
        --
    begin
        --
        p_divisa_pago := nvl(p_divisa_pago, 'USD'); -- 20260812 - Comentado
        --
        -- Inicio 20260812
        --
        if p_cashea = 'Y' then
            p_divisa_pago := 'VES';
        end if;
        --
        -- Fin 20260812
        case p_tipo_cliente
            when 1 then
                p_label_tipocli := 'Cliente Normal ($)';
                v_c1 := 1;
            when 2 then
                p_label_tipocli := 'Cliente Mayorista ($)';
                v_c2 := 1;
            when 3 then
                p_label_tipocli := 'Cliente Especial/Promoción ($)';
                v_c3 := 1;
            else
                p_label_tipocli := '';
        end case;
        --                         
        select
            ( nvl(invent_pr1, 0) * v_c1 ) + ( nvl(invent_pr2, 0) * v_c2 ) + ( nvl(invent_pr3, 0) * v_c3 ),
            invent_tproducto,
            invent_pcosto,
            invent_tsede,
            invent_aplica_dctoven_ves,
            invent_aplica_dctoven_usd
        into
            p_invent_prx,
            v_invent_tproducto,
            v_invent_pcosto,
            v_invent_tsede,
            v_invent_aplica_dctoven_ves,
            v_invent_aplica_dctoven_usd
        from
            drm_tinvent
        where
            invent_id = p_invent_id;
        --
        v_invent_prx_org := p_invent_prx;
        --
        if p_cashea = 'Y' then
            v_pct_cashea := drm_qsysapp.get_parametro_empresa_num(1, 'CSHEA', 'NUMBER');
            p_invent_prx := manage_orders.get_monto_incremento(p_invent_prx, v_pct_cashea);
        end if;
        -- 
        if p_tipo_cliente != 2 then
            v_pctdsct_user_ves :=
                case
                    when v_invent_aplica_dctoven_ves = 'S' then
                        manage_orders.get_descuento_max_pro(v_invent_pcosto, p_invent_prx)
                end;
        end if;
        --
        v_pctdsct_user_usd :=
            case
                when v_invent_aplica_dctoven_usd = 'S' then
                    manage_orders.get_descuento_max(v('APP_USER'))
            end;
        --                                            
        p_pvp_full_usd := drm_qsysapp.get_precio_n(p_invent_prx, 1);
        p_pvp_full_ves := drm_qsysapp.get_precio_n(p_invent_prx, 2);
        -- p_pvp_div_usd  := drm_qsysapp.get_precio_n(p_invent_prx,3);
        p_pvp_div_usd := p_invent_prx;
        --
        case p_divisa_pago
            when 'VES' then
                p_divisa_final := 'VES';
                p_precio_final := to_number ( to_char(p_pvp_full_ves, '999G999G999G990D00'),
                '999G999G999G990D00' );
                p_subtotal := p_precio_final * p_cantidad;
                p_fraccion_usd := null;
                p_fraccion_ves := p_subtotal;
                p_pctdsct_user := v_pctdsct_user_ves;
            when 'USD' then
                p_divisa_final := 'USD';
                p_precio_final := to_number ( to_char(p_pvp_div_usd, '999G999G999G990D00'),
                '999G999G999G990D00' );
                p_subtotal := p_precio_final * p_cantidad;
                p_fraccion_usd := p_subtotal;
                p_fraccion_ves := null;
                p_pctdsct_user := 0;    -- v_pctdsct_user_usd
            when 'USD-VES' then
                p_divisa_final := 'USD-VES';
                p_precio_final := to_number ( to_char(p_pvp_div_usd, '999G999G999G990D00'),
                '999G999G999G990D00' );
                p_subtotal := p_precio_final * p_cantidad;
                p_fraccion_usd := null;
                p_fraccion_ves := null;
                p_pctdsct_user := v_pctdsct_user_ves;    -- v_pctdsct_user_ves, v_pctdsct_user_usd
            else
                p_precio_final := null;
                p_subtotal := null;
                p_divisa_final := null;
                p_fraccion_usd := null;
                p_fraccion_ves := null;
                p_pctdsct_user := null;
        end case;
        --
        if p_cashea = 'Y' then
            p_pctdsct_user := 0;
            p_invent_prx := v_invent_prx_org;
        end if;
        --
        p_maximo_descuento := manage_orders.get_monto_descuento(
            p_monto     => p_subtotal,
            p_pct_dscto => p_pctdsct_user
        );
        --
        p_product_state := manage_orders.product_state(p_invent => p_invent_id);
        --
        p_otras_sedes := manage_orders.product_sedes(
            p_invent  => v_invent_tproducto -- Parámetro mal definido
            ,
            p_sede_id => v_invent_tsede
        );
        -- 
        --
    end calcula_precios;
    --
    -- Procedimiento para cálculo de operación de venta a partir del cambio de cantidad
    --
    procedure cierre_subtotal (
        p_invent_id        in number,
        p_tipo_cliente     in number,
        p_divisa_pago      in varchar2,
        p_cantidad         in number       -- Accionar
        ,
        p_invent_prx       in number,
        p_pvp_full_usd     in number,
        p_pvp_full_ves     in number,
        p_pvp_div_usd      in number,
        p_fraccion_usd     in out number       -- Accionar
        ,
        p_fraccion_ves     in out number       -- Accionar
        ,
        p_subtotal         out number,
        p_pctdsct_user     in number,
        p_maximo_descuento in number  
  --    , p_precio_final     OUT NUMBER  
        ,
        p_product_state    out varchar2,
        p_observacion      out varchar2
    ) is
    begin
        null;
    end cierre_subtotal;
    --
    -- 
    function get_producto_producto (
        p_producto_id in number
    ) return varchar2 is
        v_producto_producto drm_tproducto.producto_producto%type;
    begin
        -- 
        select
            producto_producto
        into v_producto_producto
        from
            drm_tproducto
        where
            producto_id = p_producto_id; 
        --
        return v_producto_producto;
        --
    exception
        when no_data_found then
            return null;
        when others then
            return null;
    end get_producto_producto;
    --
    -------------------------------------------------------------- 
    -- Muestra existencia de producto en sedes 
    function get_existencia_invent (
        p_invent_id in number
    ) return number is
        v_sede_existencia number;
    begin
        -- 
        select
            nvl(invent_existencia, 0)
        into v_sede_existencia
        from
            drm_tinvent
        where
            invent_id = p_invent_id; 
        --
        return v_sede_existencia;
        --
    exception
        when no_data_found then
            return null;
        when others then
            return null;
    end get_existencia_invent;
    -- 
    -------------------------------------------------------------- 
    -- Muestra existencia de producto en sedes 
    function get_count_solrepo_invent (
        p_invent_id in number
    ) return number is
        v_count_solrepo number;
    begin
        -- 
        select
            count(1)
        into v_count_solrepo
        from
            drm_tfallainvent
        where
            fallainvent_tinvent = p_invent_id; 
        --
        return v_count_solrepo;
        --
    exception
        when no_data_found then
            return 0;
        when others then
            return null;
    end get_count_solrepo_invent;
    --
    -- 
    procedure registra_solrepo (
        p_fallainvent_tinvent      number,
        p_fallainvent_usuario      varchar2,
        p_fallainvent_exis         number,
        p_fallainvent_exisotrasede varchar2,
        p_fallainvent_obs          varchar2
    ) is
    begin
        insert into drm_tfallainvent (
            fallainvent_tinvent,
            fallainvent_usuario,
            fallainvent_timestamp,
            fallainvent_exis,
            fallainvent_exisotrasede,
            fallainvent_obs
        ) values
            ( p_fallainvent_tinvent,
              p_fallainvent_usuario,
              localtimestamp,
              p_fallainvent_exis,
              p_fallainvent_exisotrasede,
              p_fallainvent_obs );

    end registra_solrepo; 
    -- 
    --
end drm_qproducto;
/


-- sqlcl_snapshot {"hash":"2ef9af9e5fd30906162908f5f09f019c93eca3b7","type":"PACKAGE_BODY","name":"DRM_QPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":""}