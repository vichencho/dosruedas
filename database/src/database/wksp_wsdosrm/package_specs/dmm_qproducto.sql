create or replace package wksp_wsdosrm.dmm_qproducto as 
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
    -- Obtiene la existencia de una sede (Aplica para TODAS) 
    --  
    function get_existencia_sede (
        p_tproducto in number,
        p_sede_id   in number
    ) return number; 
    -- 
    -- 
    -- 
end dmm_qproducto;
/


-- sqlcl_snapshot {"hash":"c9010442ecd3f55e99c62e417013492d130e59c1","type":"PACKAGE_SPEC","name":"DMM_QPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":""}