create or replace package wksp_wsdosrm.drm_qcashea as 
  -- 
  -- Procedimiento para obtener los campos de la orden cashea 
  -- 
    procedure calcula_precios (
        p_tasabcv              in number,
        p_total_usd_cashea     in number,
        p_total_ves_cashea     in number,
        p_porcentajeini_cashea in out number,
        p_montoini_cashea      in out number,
        p_fraccion_inicial_usd in out number,
        p_fraccion_inicial_ves in out number,
        p_saldo_cashea         out number
    ); 
  -- 
  -- Procedimiento para obtener los campos de la orden cashea 
  -- 
    procedure calcula_inicial_ves (
        p_tasabcv              in number,
        p_montoini_cashea      in number,
        p_fraccion_inicial_usd in number,
        p_fraccion_inicial_ves out number
    ); 
  -- 
  -- Procedimiento para obtener los campos de la orden cashea 
  -- 
    procedure calcula_inicial_usd (
        p_tasabcv              in number,
        p_montoini_cashea      in number,
        p_fraccion_inicial_ves in number,
        p_fraccion_inicial_usd out number
    );                    
  -------------------------------------------------------------- 
  -- 
  -- Procedimiento para setear campos de orden cashea al cambio de la inicial. 
  -- 
    procedure setea_cambio_inicial (
        p_tasabcv              in number,
        p_total_usd_cashea     in number,
        p_total_ves_cashea     in number,
        p_montoini_cashea      in number,
        p_porcentajeini_cashea out number,
        p_fraccion_inicial_usd out number,
        p_fraccion_inicial_ves out number,
        p_saldo_cashea         out number,
        p_enable_formapago     out varchar2
    );                        
  -------------------------------------------------------------- 
  -- 
  -- Procedimiento para setear campos de orden cashea al cambio de la inicial. 
  -- 
    procedure setea_cambio_fraccion_usd (
        p_tasabcv              in number,
        p_total_ves_cashea     in number,
        p_montoini_cashea      in number,
        p_fraccion_inicial_usd in number,
        p_fraccion_inicial_ves out number,
        p_saldo_cashea         out number,
        p_enable_formapago     out varchar2
    );                      
  -------------------------------------------------------------- 
  -- 
  -- Procedimiento para setear campos de orden cashea al cambio de la inicial. 
  -- 
    procedure setea_cambio_fraccion_ves (
        p_tasabcv              in number,
        p_total_ves_cashea     in number,
        p_montoini_cashea      in number,
        p_fraccion_inicial_ves in number,
        p_fraccion_inicial_usd out number,
        p_saldo_cashea         out number,
        p_enable_formapago     out varchar2
    );

end drm_qcashea;
/


-- sqlcl_snapshot {"hash":"b04cce56d29e8c1a3bb2ad55844385377ac38b5b","type":"PACKAGE_SPEC","name":"DRM_QCASHEA","schemaName":"WKSP_WSDOSRM","sxml":""}