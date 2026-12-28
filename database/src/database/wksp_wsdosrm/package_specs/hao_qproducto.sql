create or replace package wksp_wsdosrm.hao_qproducto as 
    -- 
    -- Procedimiento cálculo de precios tipocliente-tipodivisa-cantidad 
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
    ); 
    -- 
    -- Obtiene total precio costo una sede (Aplica para TODAS) 
    --  
    function get_pcosto_sede (
        p_producto_id in number,
        p_sede_id     in number
    ) return number; 
    -- 
    -- Obtiene la existencia de un producto de una sede para un status (Aplica para TODAS) 
    --  
    function get_exis_sede_stat (
        p_tproducto  in number,
        p_sede_id    in number,
        p_estatus_id in number default 1
    ) return number; 
    -- 
    -- Obtiene la disponibles de un producto de una sede (Aplica para TODAS) 
    --  
    function get_disponibilidad_sede (
        p_tproducto in number,
        p_sede_id   in number
    ) return number; 
    -- 
    -- 
    -- Obtiene la existencia de una sede (Aplica para TODAS) 
    --  
    function get_enventa_sede (
        p_tproducto in number,
        p_sede_id   in number
    ) return number; 
    -- 
    -- 
    -- Obtiene apartados del producto de una sede (Aplica para TODAS) 
    --  
    function get_apartados_sede (
        p_tproducto in number,
        p_sede_id   in number
    ) return number; 
    -- 
    -- 
    -- Obtiene en traslados del producto de una sede (Aplica para TODAS) 
    --  
    function get_entraslado_sede (
        p_tproducto in number,
        p_sede_id   in number
    ) return number; 
    -- 
    -- 
    -- 
end hao_qproducto;
/


-- sqlcl_snapshot {"hash":"b307d40e9dd30770a26284f01cc0f83f7b65752a","type":"PACKAGE_SPEC","name":"HAO_QPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":""}