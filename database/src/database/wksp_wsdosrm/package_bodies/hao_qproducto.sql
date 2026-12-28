create or replace package body wksp_wsdosrm.hao_qproducto as
    --
    --
    procedure calcula_precios (
        p_producto_id      in number,
        p_divisa_pago      in out varchar2,
        p_tsede            in number,
        p_cantidad         in number,
        p_producto_prx_des in varchar2 default null,
        p_producto_prx     in out number,
        p_producto_pcosto  out number,
        p_pvp_full_usd     out number,
        p_pvp_full_ves     out number,
        p_pvp_div_usd      out number,
        p_subtotal         out number,
        p_fraccion_usd     out number,
        p_fraccion_ves     out number,
        p_divisa_final     out varchar2,
        p_precio_final     out number,
        p_existencia_sede  out number,
        p_procesa          out varchar2,
        p_observacion      out varchar2
    ) is
        --
    begin
        -- Se determina el precio
        if p_producto_prx_des is not null then
            case p_producto_prx_des
                when 'Normal' then
                    select
                        nvl(producto_pnormal, 0)
                    into p_producto_prx
                    from
                        hao_tproducto
                    where
                        producto_id = p_producto_id;

                when 'Cliente Esp' then
                    select
                        nvl(producto_pcliente, 0)
                    into p_producto_prx
                    from
                        hao_tproducto
                    where
                        producto_id = p_producto_id;

                when 'Gerente' then
                    select
                        nvl(producto_pjefe, 0)
                    into p_producto_prx
                    from
                        hao_tproducto
                    where
                        producto_id = p_producto_id;

            end case;
        end if;
        --
        select
            producto_pcosto
        into p_producto_pcosto
        from
            hao_tproducto
        where
            producto_id = p_producto_id;
        --
        p_observacion := '';
        -- 
        p_procesa := 'S';
        --                                            
        p_pvp_full_usd := drm_qsysapp.get_precio_n(p_producto_prx, 1);
        p_pvp_full_ves := drm_qsysapp.get_precio_n(p_producto_prx, 2);
        -- p_pvp_div_usd  := drm_qsysapp.get_precio_n(p_producto_prx,3);
        p_pvp_div_usd := p_producto_prx;
        --
        case p_divisa_pago
            when 'VES' then
                p_divisa_final := 'VES';
                p_precio_final := to_number ( to_char(p_pvp_full_ves, '999G999G999G990D00'),
                '999G999G999G990D00' );
                p_subtotal := p_precio_final * p_cantidad;
                p_fraccion_usd := null;
                p_fraccion_ves := p_subtotal;
            when 'USD' then
                p_divisa_final := 'USD';
                p_precio_final := to_number ( to_char(p_pvp_div_usd, '999G999G999G990D00'),
                '999G999G999G990D00' );
                p_subtotal := p_precio_final * p_cantidad;
                p_fraccion_usd := p_subtotal;
                p_fraccion_ves := null;
            when 'USD-VES' then
                p_divisa_final := 'USD-VES';
                p_precio_final := to_number ( to_char(p_pvp_div_usd, '999G999G999G990D00'),
                '999G999G999G990D00' );
                p_subtotal := p_precio_final * p_cantidad;
                p_fraccion_usd := null;
                p_fraccion_ves := null;
            else
                p_precio_final := null;
                p_subtotal := null;
                p_divisa_final := null;
                p_fraccion_usd := null;
                p_fraccion_ves := null;
                p_procesa := 'N';
        end case;
        --
        --
        p_existencia_sede := get_disponibilidad_sede(
            p_tproducto => p_producto_id,
            p_sede_id   => p_tsede
        );
        -- 
        --
        if p_cantidad > p_existencia_sede then      -- Cantidad es mayor a la existencia
            p_procesa := 'N';
            p_observacion := 'Cantidad es mayor a la existencia';
        end if;
        if p_tsede = 999
        or nvl(p_tsede, 0) = 0 then -- La sede no está definida
            p_procesa := 'N';
            p_observacion := p_observacion || ', La sede no está definida';
        end if;

        if nvl(p_existencia_sede, 0) = 0 then        -- Existencia es cero o nula
            p_procesa := 'N';
            p_observacion := p_observacion || ', Existencia es nula';
        end if;

        if nvl(p_cantidad, 0) = 0 then                     -- Cantidad es cero o nula
            p_procesa := 'N';
            p_observacion := p_observacion || ', Cantidad es cero o nula';
        end if;
        --
    end calcula_precios;
    -------------------------------------------------------------------------------------------------------------------------
    -- 
    function get_pcosto_sede (
        p_producto_id in number,
        p_sede_id     in number
    ) return number is

        v_categoria number;
        v_unidades  number;
        v_pcosto_la number := 0;
        v_pcosto_vr number := 0;
        v_pcosto_lv number := 0;
        v_pcosto_ee number := 0;
        v_pcosto_to number := 0;
    begin
        --
        select
            producto_tcategoria,
            nvl(producto_existencia_la, 0) * producto_pcosto,
            nvl(producto_existencia_vr, 0) * producto_pcosto,
            nvl(producto_existencia_lv, 0) * producto_pcosto,
            nvl(producto_existencia_ee, 0) * producto_pcosto,
            ( nvl(producto_existencia_la, 0) + nvl(producto_existencia_vr, 0) + nvl(producto_existencia_lv, 0) + nvl(producto_existencia_ee
            , 0) ) * producto_pcosto
        into
            v_categoria,
            v_pcosto_la,
            v_pcosto_vr,
            v_pcosto_lv,
            v_pcosto_ee,
            v_pcosto_to
        from
            hao_tproducto
        where
            producto_id = p_producto_id;
        --
        if v_categoria = 1 then
            select
                count(*)
            into v_unidades
            from
                hao_tunidadmoto
            where
                    unidadmoto_tproducto = p_producto_id
                and unidadmoto_tsede = decode(p_sede_id, 999, unidadmoto_tsede, p_sede_id);

            return v_unidades;
        else
            return
                case p_sede_id
                    when 1   then
                        v_pcosto_vr
                    when 2   then
                        v_pcosto_la
                    when 3   then
                        v_pcosto_lv
                    when 4   then
                        v_pcosto_ee
                    when 999 then
                        v_pcosto_to
                    else
                        null
                end;
        end if;
        --
    end 'GET_PCOSTO_SEDE';
    -------------------------------------------------------------------------------------------------------------------------
    -- 
    function get_exis_sede_stat (
        p_tproducto  in number,
        p_sede_id    in number,
        p_estatus_id in number default 1
    ) return number is

        v_categoria     number;
        v_unidades      number;
        v_existencia_la number := 0;
        v_existencia_vr number := 0;
        v_existencia_lv number := 0;
        v_existencia_ee number := 0;
        v_existencia_to number := 0;
    begin
        --
        select
            producto_tcategoria,
            nvl(producto_existencia_la, 0),
            nvl(producto_existencia_vr, 0),
            nvl(producto_existencia_lv, 0),
            nvl(producto_existencia_ee, 0),
            nvl(producto_existencia_la, 0) + nvl(producto_existencia_vr, 0) + nvl(producto_existencia_lv, 0) + nvl(producto_existencia_ee
            , 0)
        into
            v_categoria,
            v_existencia_la,
            v_existencia_vr,
            v_existencia_lv,
            v_existencia_ee,
            v_existencia_to
        from
            hao_tproducto
        where
            producto_id = p_tproducto;
        --
        if v_categoria = 1 then
            select
                count(*)
            into v_unidades
            from
                hao_tunidadmoto
            where
                    unidadmoto_tproducto = p_tproducto
                and unidadmoto_tsede = decode(p_sede_id, 999, unidadmoto_tsede, p_sede_id)
                and unidadmoto_testatus = case p_estatus_id
                    when 0 then
                        unidadmoto_testatus
                    else
                        p_estatus_id
                                          end;

            return v_unidades;
        else
            return
                case p_sede_id
                    when 1   then
                        v_existencia_vr
                    when 2   then
                        v_existencia_la
                    when 3   then
                        v_existencia_lv
                    when 4   then
                        v_existencia_ee
                    when 999 then
                        v_existencia_to
                    else
                        null
                end;
        end if;
        --
    end 'GET_EXIS_SEDE_STAT';
    -------------------------------------------------------------------------------------------------------------------------
    -- 
    function get_disponibilidad_sede (
        p_tproducto in number,
        p_sede_id   in number
    ) return number is

        v_categoria     number;
        v_unidades      number;
        v_existencia_la number := 0;
        v_existencia_vr number := 0;
        v_existencia_lv number := 0;
        v_existencia_ee number := 0;
        v_existencia_to number := 0;
    begin
        --
        select
            producto_tcategoria,
            nvl(producto_existencia_la, 0),
            nvl(producto_existencia_vr, 0),
            nvl(producto_existencia_lv, 0),
            nvl(producto_existencia_ee, 0),
            nvl(producto_existencia_la, 0) + nvl(producto_existencia_vr, 0) + nvl(producto_existencia_lv, 0) + nvl(producto_existencia_ee
            , 0)
        into
            v_categoria,
            v_existencia_la,
            v_existencia_vr,
            v_existencia_lv,
            v_existencia_ee,
            v_existencia_to
        from
            hao_tproducto
        where
            producto_id = p_tproducto;
        --
        if v_categoria = 1 then
            select
                count(*)
            into v_unidades
            from
                hao_tunidadmoto
            where
                    unidadmoto_tproducto = p_tproducto
                and unidadmoto_tsede = decode(p_sede_id, 999, unidadmoto_tsede, unidadmoto_tsede)
                and unidadmoto_testatus = 1;

            return v_unidades;
        else
            return
                case p_sede_id
                    when 1   then
                        v_existencia_vr
                    when 2   then
                        v_existencia_la
                    when 3   then
                        v_existencia_lv
                    when 4   then
                        v_existencia_ee
                    when 999 then
                        v_existencia_to
                    else
                        null
                end;
        end if;
        --
    end 'GET_DISPONIBILIDAD_SEDE';
    -------------------------------------------------------------------------------------------------------------------------
    -- 
    function get_enventa_sede (
        p_tproducto in number,
        p_sede_id   in number
    ) return number is

        v_categoria  number;
        v_unidades   number;
        v_enventa_la number := 0;
        v_enventa_vr number := 0;
        v_enventa_lv number := 0;
        v_enventa_ee number := 0;
        v_enventa_to number := 0;
    begin
        --
        select
            producto_tcategoria,
            nvl(producto_enventa_la, 0),
            nvl(producto_enventa_vr, 0),
            nvl(producto_enventa_lv, 0),
            nvl(producto_enventa_ee, 0),
            nvl(producto_enventa_la, 0) + nvl(producto_enventa_vr, 0) + nvl(producto_enventa_lv, 0) + nvl(producto_enventa_ee, 0)
        into
            v_categoria,
            v_enventa_la,
            v_enventa_vr,
            v_enventa_lv,
            v_enventa_ee,
            v_enventa_to
        from
            hao_tproducto
        where
            producto_id = p_tproducto;
        --
        if v_categoria = 1 then
            select
                count(*)
            into v_unidades
            from
                hao_tunidadmoto
            where
                    unidadmoto_tproducto = p_tproducto
                and unidadmoto_tsede = decode(p_sede_id, 999, unidadmoto_tsede, unidadmoto_tsede)
                and unidadmoto_testatus = 3;

            return v_unidades;
        else
            return
                case p_sede_id
                    when 1   then
                        v_enventa_vr
                    when 2   then
                        v_enventa_la
                    when 3   then
                        v_enventa_lv
                    when 4   then
                        v_enventa_ee
                    when 999 then
                        v_enventa_to
                    else
                        null
                end;
        end if;
        --
    end 'GET_ENVENTA_SEDE';
    --
    -------------------------------------------------------------------------------------------------------------------------
    -- 
    function get_apartados_sede (
        p_tproducto in number,
        p_sede_id   in number
    ) return number is

        v_categoria    number;
        v_unidades     number;
        v_apartados_la number := 0;
        v_apartados_vr number := 0;
        v_apartados_lv number := 0;
        v_apartados_ee number := 0;
        v_apartados_to number := 0;
    begin
        --
        select
            producto_tcategoria,
            nvl(producto_apartados_la, 0),
            nvl(producto_apartados_vr, 0),
            nvl(producto_apartados_lv, 0),
            nvl(producto_apartados_ee, 0),
            nvl(producto_apartados_la, 0) + nvl(producto_apartados_vr, 0) + nvl(producto_apartados_lv, 0) + nvl(producto_apartados_ee
            , 0)
        into
            v_categoria,
            v_apartados_la,
            v_apartados_vr,
            v_apartados_lv,
            v_apartados_ee,
            v_apartados_to
        from
            hao_tproducto
        where
            producto_id = p_tproducto;
        --
        if v_categoria = 1 then
            select
                count(*)
            into v_unidades
            from
                hao_tunidadmoto
            where
                    unidadmoto_tproducto = p_tproducto
                and unidadmoto_tsede = decode(p_sede_id, 999, unidadmoto_tsede, unidadmoto_tsede)
                and unidadmoto_testatus = 5;

            return v_unidades;
        else
            return
                case p_sede_id
                    when 1   then
                        v_apartados_vr
                    when 2   then
                        v_apartados_la
                    when 3   then
                        v_apartados_lv
                    when 4   then
                        v_apartados_ee
                    when 999 then
                        v_apartados_to
                    else
                        null
                end;
        end if;
        --
    end 'GET_APARTADOS_SEDE';
    --
    -------------------------------------------------------------------------------------------------------------------------
    -- 
    function get_entraslado_sede (
        p_tproducto in number,
        p_sede_id   in number
    ) return number is

        v_categoria     number;
        v_unidades      number;
        v_entraslado_la number := 0;
        v_entraslado_vr number := 0;
        v_entraslado_lv number := 0;
        v_entraslado_ee number := 0;
        v_entraslado_to number := 0;
    begin
        --
        select
            producto_tcategoria,
            nvl(producto_entraslado_la, 0),
            nvl(producto_entraslado_vr, 0),
            nvl(producto_entraslado_lv, 0),
            nvl(producto_entraslado_ee, 0),
            nvl(producto_entraslado_la, 0) + nvl(producto_entraslado_vr, 0) + nvl(producto_entraslado_lv, 0) + nvl(producto_entraslado_ee
            , 0)
        into
            v_categoria,
            v_entraslado_la,
            v_entraslado_vr,
            v_entraslado_lv,
            v_entraslado_ee,
            v_entraslado_to
        from
            hao_tproducto
        where
            producto_id = p_tproducto;
        --
        if v_categoria = 1 then
            select
                count(*)
            into v_unidades
            from
                hao_tunidadmoto
            where
                    unidadmoto_tproducto = p_tproducto
                and unidadmoto_tsede = decode(p_sede_id, 999, unidadmoto_tsede, unidadmoto_tsede)
                and unidadmoto_testatus = 4;

            return v_unidades;
        else
            return
                case p_sede_id
                    when 1   then
                        v_entraslado_vr
                    when 2   then
                        v_entraslado_la
                    when 3   then
                        v_entraslado_lv
                    when 4   then
                        v_entraslado_ee
                    when 999 then
                        v_entraslado_to
                    else
                        null
                end;
        end if;
        --
    end 'GET_ENTRASLADO_SEDE';
    --
    --
end hao_qproducto;
/


-- sqlcl_snapshot {"hash":"a006a0a98831bbe25357316344be5b58472c59e9","type":"PACKAGE_BODY","name":"HAO_QPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":""}