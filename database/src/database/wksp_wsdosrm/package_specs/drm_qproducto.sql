create or replace package wksp_wsdosrm.drm_qproducto as 
    -- 
    -- Procedimiento cálculo de precios tipocliente-tipodivisa-cantidad 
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
    ); 
    -- 
    -- 
    -- Procedimiento para cálculo de operación de venta a partir del cambio de cantidad 
    -- 
    procedure cierre_subtotal (
        p_invent_id        in number,
        p_tipo_cliente     in number,
        p_divisa_pago      in varchar2,
        p_cantidad         in number,
        p_invent_prx       in number,
        p_pvp_full_usd     in number,
        p_pvp_full_ves     in number,
        p_pvp_div_usd      in number,
        p_fraccion_usd     in out number,
        p_fraccion_ves     in out number,
        p_subtotal         out number,
        p_pctdsct_user     in number,
        p_maximo_descuento in number   
  --    , p_precio_final     OUT NUMBER   
        ,
        p_product_state    out varchar2,
        p_observacion      out varchar2
    ); 
    -- 
    --  
    function get_producto_producto (
        p_producto_id in number
    ) return varchar2; 
    -------------------------------------------------------------- 
    -- Muestra existencia de producto en sedes 
    function get_existencia_invent (
        p_invent_id in number
    ) return number; 
    -- 
    -------------------------------------------------------------- 
    -- Muestra existencia de producto en sedes 
    function get_count_solrepo_invent (
        p_invent_id in number
    ) return number; 
    -- 
    -- 
    -- Procedimiento para registrar las solicitudes de reposición/adquisición de productos 
    -- 
    procedure registra_solrepo (
        p_fallainvent_tinvent      number,
        p_fallainvent_usuario      varchar2,
        p_fallainvent_exis         number,
        p_fallainvent_exisotrasede varchar2,
        p_fallainvent_obs          varchar2
    ); 
    -- 
    -- 
end drm_qproducto;
/


-- sqlcl_snapshot {"hash":"9ad6c76ead0bc0d6ebbfc0daad6850d0487e815f","type":"PACKAGE_SPEC","name":"DRM_QPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":""}