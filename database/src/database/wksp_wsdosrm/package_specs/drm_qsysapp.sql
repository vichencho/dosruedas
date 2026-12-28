create or replace package wksp_wsdosrm.drm_qsysapp as 
    -- 
    function generate_random_string (
        p_length in number
    ) return varchar2; 
    -- 
    -- 
    function genera_salt (
        p_length in number default 20
    ) return varchar2; 
    -- 
    -- 
    function hash_password (
        p_user_name in varchar2,
        p_password  in varchar2,
        p_salt      in varchar2
    ) return varchar2; 
    -- 
    -- 
    function password_is_valid (
        p_password in varchar2,
        p_mensaje  out varchar2
    ) return boolean; 
    -- 
    -- 
    function is_super_administrator (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean; 
    -- 
    function is_sub_gerente (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean; 
    -- 
    function is_sede_administrator (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean; 
    -- 
    function is_super_cajero (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean; 
    -- 
    function is_vendedor (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean; 
    -- 
    function is_depositario (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean; 
    -- 
    function is_gestor_mm (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean; 
    -- 
    function is_gestor_hao (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean; 
    -- 
    function is_developer (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean; 
    -- 
    -- 
    function user_rol (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return number; 
    -- 
    -- Sobrecargada para manejar usuario_id 
    function user_rol (
        p_usuario drm_tusuario.usuario_id%type
    ) return number; 
    -- 
    -- 
    function user_rol_des (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return varchar2; 
    -- 
    function user_sede (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return number; 
    -- 
    -- 
    function get_parametro_empresa (
        p_parametro_empresa drm_tparamempresa.paramempresa_tempresa%type,
        p_parametro_codigo  drm_tparamempresa.paramempresa_codigo%type,
        p_dato_tipodato     varchar2
    ) return number; 
    -- 
    -- 
    function get_parametro_empresa_num (
        p_parametro_empresa number,
        p_parametro_codigo  drm_tparamempresa.paramempresa_codigo%type,
        p_dato_tipodato     varchar2
    ) return number; 
    -- 
    -- 
    function get_parametro_empresa (
        p_parametro_empresa drm_tparamempresa.paramempresa_tempresa%type,
        p_parametro_codigo  drm_tparamempresa.paramempresa_codigo%type,
        p_dato_tipodato     varchar2
    ) return varchar2; 
    -- 
    -- 
    function get_precio_n (
        p_pvusd      drm_tinvent.invent_pcosto%type,
        p_tipoprecio integer
    ) return number; 
    -- 
    -- 
    -- 
    function get_sede_id (
        p_invent_id drm_tinvent.invent_id%type
    ) return number; 
    -- 
    -- 
    function get_sede_id_sede (
        p_sede_sede varchar2
    ) return number; 
    -- 
    -- 
    function get_producto_invent (
        p_invent_id drm_tinvent.invent_id%type
    ) return varchar2; 
    -- 
    -- 
    function get_producto_id_invent (
        p_invent_id drm_tinvent.invent_id%type
    ) return number; 
    -- 
    -- 
    -- 
    function get_usuario_id (
        p_app_user varchar2
    ) return number; 
    -- 
    -- 
    -- 
    function get_usuario_usuario (
        p_usuario_id number
    ) return varchar2; 
    -- 
    -- 
    function get_pct_ganancia (
        p_pcosto in number  -- Precio de Costo 
        ,
        p_pventa in number  -- Precio de Venta 
    ) return number; 
    -- 
    ------------------------------------------------------------------------------------------ 
    function get_sede_sede (
        p_usuario varchar2
    )     -- Sobrecargada 
     return varchar2; 
    -- 
    -------------------------------------------------------------- 
    function get_sede_sede (
        p_sede_id number
    )     -- Sobrecargada 
     return varchar2; 
    -- 
    -------------------------------------------------------------- 
    function get_sede_sigla (
        p_sede_id number
    ) return varchar2; 
    -- 
    -------------------------------------------------------------- 
    -- Insertar comentario 
    procedure submit_comentario (
        p_sede_id in number   -- libronotas_tsede 
        ,
        p_emoji   in number   -- libronotas_emoji (-1, 0, 1) 
        ,
        p_nota    in varchar2 -- libronotas_nota 
    ); 
    -- 
    -------------------------------------------------------------- 
    function fn_generar_query_inventario_pivot return clob; 
    -- 
    -------------------------------------------------------------- 
    -- Crear Vista Materializada 
    procedure sp_crear_vista_inventario_pivot; 
    -- 
    -------------------------------------------------------------- 
    -- Intersepción del error de unicidad  
    function handle_apex_error (
        p_error in apex_error.t_error
    ) return apex_error.t_error_result;

end drm_qsysapp;
/


-- sqlcl_snapshot {"hash":"46a62279a1ab2389f88287ef876f0139ed6818b3","type":"PACKAGE_SPEC","name":"DRM_QSYSAPP","schemaName":"WKSP_WSDOSRM","sxml":""}