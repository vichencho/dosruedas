create or replace package wksp_wsdosrm.drm_qusuario is 
-------------------------------------------------------------- 
-- create procedure for table "DRM_TUSUARIO" 
--------------------------------------------------------------   
    function pass_authentication (
        p_username in varchar2,
        p_password in varchar2
    ) return boolean; 
---------------------------------------------------------------------------------------                           
    procedure ins_drm_tusuario (
        p_usuario_trol            in number default null,
        p_usuario_usuario         in varchar2 default null,
        p_usuario_password        in varchar2 default null,
        p_usuario_salt            in varchar2 default null,
        p_usuario_passfecexp      in date default null,
        p_usuario_nombre          in varchar2 default null,
        p_usuario_telefono        in varchar2 default null,
        p_usuario_image           in blob default null,
        p_usuario_mimetype        in varchar2 default null,
        p_usuario_filename        in varchar2 default null,
        p_usuario_charset         in varchar2 default null,
        p_usuario_lastupdate      in date default null,
        p_usuario_activo          in varchar2 default 'S',
        p_created                 in date,
        p_created_by              in varchar2,
        p_updated                 in timestamp,
        p_updated_by              in varchar2,
        p_usuario_passchangeable  in varchar2 default null,
        p_usuario_debecambiarpass in varchar2 default 'N',
        p_usuario_email           in varchar2 default '*',
        p_usuario_permiso_horario in number default 1,
        p_usuario_fechapassword   in timestamp default localtimestamp,
        p_out_code                out varchar2
    ); 
-------------------------------------------------------------- 
-- update procedure for table "DRM_TUSUARIO" 
-------------------------------------------------------------- 
    procedure upd_drm_tusuario (
        p_usuario_id              in number,
        p_usuario_trol            in number default null,
        p_usuario_usuario         in varchar2 default null,
        p_usuario_password        in varchar2 default null,
        p_usuario_salt            in varchar2 default null,
        p_usuario_passfecexp      in date default null,
        p_usuario_nombre          in varchar2 default null,
        p_usuario_telefono        in varchar2 default null 
     -- , "P_USUARIO_IMAGE"           in blob                            default null 
        ,
        p_usuario_mimetype        in varchar2 default null,
        p_usuario_filename        in varchar2 default null,
        p_usuario_charset         in varchar2 default null 
  --   , "P_USUARIO_LASTUPDATE"      in date                            default null 
        ,
        p_usuario_activo          in varchar2 default 'S',
        p_created                 in date,
        p_created_by              in varchar2 
     -- , "P_UPDATED"                 in date 
        ,
        p_updated_by              in varchar2,
        p_usuario_passchangeable  in varchar2 default null,
        p_usuario_debecambiarpass in varchar2 default 'N',
        p_usuario_email           in varchar2 default '*',
        p_usuario_permiso_horario in number default 1,
        p_usuario_fechapassword   in timestamp,
        p_md5                     in varchar2 default null
    ); 
-------------------------------------------------------------- 
-- delete procedure for table "DRM_TUSUARIO" 
-------------------------------------------------------------- 
    procedure del_drm_tusuario (
        p_usuario_id in number
    ); 
-------------------------------------------------------------- 
-- get procedure for table "DRM_TUSUARIO" 
-------------------------------------------------------------- 
    procedure get_drm_tusuario (
        p_usuario_id              in number,
        p_usuario_trol            out number,
        p_usuario_usuario         out varchar2 
  --  , "P_USUARIO_PASSWORD"        out varchar2 
        ,
        p_usuario_salt            out varchar2,
        p_usuario_passfecexp      out date,
        p_usuario_nombre          out varchar2,
        p_usuario_telefono        out varchar2 
    -- , "P_USUARIO_IMAGE"           out blob 
        ,
        p_usuario_mimetype        out varchar2,
        p_usuario_filename        out varchar2,
        p_usuario_charset         out varchar2 
  --  , "P_USUARIO_LASTUPDATE"      out date 
        ,
        p_usuario_activo          out varchar2,
        p_created                 out date,
        p_created_by              out varchar2 
    -- , "P_UPDATED"                 out date 
        ,
        p_updated_by              out varchar2,
        p_usuario_passchangeable  out varchar2,
        p_usuario_debecambiarpass out varchar2,
        p_usuario_email           out varchar2,
        p_usuario_permiso_horario out number,
        p_usuario_fechapassword   out timestamp
    ); 
-------------------------------------------------------------- 
-- get procedure for table "DRM_TUSUARIO" 
-------------------------------------------------------------- 
    procedure get_drm_tusuario (
        p_usuario_id              in number,
        p_usuario_trol            out number,
        p_usuario_usuario         out varchar2 
  --  , "P_USUARIO_PASSWORD"        out varchar2 
        ,
        p_usuario_salt            out varchar2,
        p_usuario_passfecexp      out date,
        p_usuario_nombre          out varchar2,
        p_usuario_telefono        out varchar2 
    -- , "P_USUARIO_IMAGE"           out blob 
        ,
        p_usuario_mimetype        out varchar2,
        p_usuario_filename        out varchar2,
        p_usuario_charset         out varchar2 
  --  , "P_USUARIO_LASTUPDATE"      out date 
        ,
        p_usuario_activo          out varchar2,
        p_created                 out date,
        p_created_by              out varchar2 
    -- , "P_UPDATED"                 out date 
        ,
        p_updated_by              out varchar2,
        p_usuario_passchangeable  out varchar2,
        p_usuario_debecambiarpass out varchar2,
        p_usuario_email           out varchar2,
        p_usuario_permiso_horario out number,
        p_usuario_fechapassword   out timestamp,
        p_md5                     out varchar2
    ); 
-------------------------------------------------------------- 
-- build MD5 function for table "DRM_TUSUARIO" 
-------------------------------------------------------------- 
    function build_drm_tusuario_md5 (
        p_usuario_id              in number                     --     default "WKSP_WSDOSRM"."DRM_TUSUARIO_SEQ"."NEXTVAL" 
        ,
        p_usuario_trol            in number default null,
        p_usuario_usuario         in varchar2 default null 
 --   , "P_USUARIO_PASSWORD"        in varchar2                        default null 
        ,
        p_usuario_salt            in varchar2 default null,
        p_usuario_passfecexp      in date default null,
        p_usuario_nombre          in varchar2 default null,
        p_usuario_telefono        in varchar2 default null 
    -- , "P_USUARIO_IMAGE"           in blob                            default null 
        ,
        p_usuario_mimetype        in varchar2 default null,
        p_usuario_filename        in varchar2 default null,
        p_usuario_charset         in varchar2 default null 
 --  , "P_USUARIO_LASTUPDATE"      in date                            default null 
        ,
        p_usuario_activo          in varchar2 default 'S',
        p_created                 in date,
        p_created_by              in varchar2 
    -- , "P_UPDATED"                 in date 
        ,
        p_updated_by              in varchar2,
        p_usuario_passchangeable  in varchar2 default null,
        p_usuario_debecambiarpass in varchar2 default 'N',
        p_usuario_email           in varchar2 default '*',
        p_usuario_permiso_horario in number default 1,
        p_usuario_fechapassword   in timestamp
    ) return varchar2; 
    -- 
    -- 
-------------------------------------------------------------- 
-- Cambair el password del usuario 
-------------------------------------------------------------- 
    procedure cambiar_password (
        p_usuario_id        in number,
        p_password_nuevo    in varchar2,
        p_resultado         out varchar2,
        p_debe_cambiar_pass in varchar2 default 'N'
    ); 
-- 
-- 
-------------------------------------------------------------- 
-- Validar horario para usuarios no gerenciales 2 
-------------------------------------------------------------- 
    function verificar_horario_laboral (
        p_user      in varchar2,
        p_mensalida out varchar2
    ) return boolean; 
-- 
-- 
-- Retorna descripcion del rol del usuario 
-- 
    function get_usuario_rol (
        p_usuario_id drm_tusuario.usuario_id%type
    ) return varchar2; 
-- 
-- 
-- Retorna condición horario del usuario 
-- 
    function get_condicion_horario (
        p_usuario_id in number
    ) return number; 
-- 
end drm_qusuario;
/


-- sqlcl_snapshot {"hash":"c1791ee43b09b35f8f16dd04bbd9f9bb11e81b47","type":"PACKAGE_SPEC","name":"DRM_QUSUARIO","schemaName":"WKSP_WSDOSRM","sxml":""}