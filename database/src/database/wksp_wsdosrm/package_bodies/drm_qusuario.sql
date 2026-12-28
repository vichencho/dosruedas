create or replace package body wksp_wsdosrm.drm_qusuario is
--------------------------------------------------------------
-- create procedure for table "DRM_TUSUARIO"
--------------------------------------------------------------
--
    function pass_authentication (
        p_username in varchar2,
        p_password in varchar2
    ) return boolean is

        l_user                 drm_tusuario.usuario_usuario%type := lower(p_username);
        l_salt                 drm_tusuario.usuario_salt%type;
        l_hash                 drm_tusuario.usuario_password%type;
        l_credenciales_validas boolean;
        l_usuario_activo       varchar2;
    --
        v_mensalida            varchar2 := '';
    begin
    -- 1. Tu lógica original para buscar el salt y hash
        begin
            select
                usuario_salt,
                usuario_password,
                usuario_activo
            into
                l_salt,
                l_hash,
                l_usuario_activo
            from
                drm_tusuario
            where
                usuario_usuario = l_user;

        exception
            when no_data_found then
                l_hash := '-invalid-';
        end;
    --                                  
    -- 2. SI LAS CREDENCIALES SON VÁLIDAS, aplicamos el filtro de horario
        if l_hash = drm_qsysapp.hash_password(
            p_user_name => l_user,
            p_password  => p_password,
            p_salt      => l_salt
        ) then
        -- Se verifica si usuario está en condición activo 'S'
            if upper(l_usuario_activo) != 'S' then
        
            -- Registramos la auditoría de forma independiente
                drm_qaudit.log_warning(
                    p_modulo  => 'SYSTEM',
                    p_proceso => 'AUTENTICACIÓN',
                    p_mensaje => 'Intento de ingreso al sistema de usuario NO ACTIVO: ' || l_user,
                    p_usuario => drm_qsysapp.get_usuario_id(l_user)
                );
            
            -- Seteamos el estatus customizado de APEX (aquí sí se procesa de forma nativa)
                apex_util.set_custom_auth_status(p_status => 'Usuario NO ACTIVO.'                 -- 'Acceso denegado: Se encuentra fuera del horario laboral permitido para su perfil.'
                );
            
            -- Retornamos FALSE para rechazar el login limpiamente
                return false;
            end if;
        --
        ---- Se verifica si usuario está dentro del horario laboral
            if not verificar_horario_laboral(
                p_user      => l_user,
                p_mensalida => v_mensalida
            ) then
        
            -- Registramos la auditoría de forma independiente
                drm_qaudit.log_warning(
                    p_modulo  => 'SYSTEM',
                    p_proceso => 'AUTENTICACIÓN',
                    p_mensaje => 'Intento de ingreso al sistema fuera del horario permitido por el perfil del usuario: ' || l_user,
                    p_usuario => drm_qsysapp.get_usuario_id(l_user)
                );
            
            -- Seteamos el estatus customizado de APEX (aquí sí se procesa de forma nativa)
                apex_util.set_custom_auth_status(p_status => v_mensalida                 -- 'Acceso denegado: Se encuentra fuera del horario laboral permitido para su perfil.'
                );
            
            -- Retornamos FALSE para rechazar el login limpiamente
                return false;
            end if;
        --
            return true;
        --
        else
            return false;
        end if;
    --
    end pass_authentication;
--
--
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
    ) is 
--
        v_out_code varchar2 := null;
--
    begin
    --
        insert into drm_tusuario (
            usuario_trol,
            usuario_usuario,
            usuario_password,
            usuario_salt,
            usuario_passfecexp,
            usuario_nombre,
            usuario_telefono,
            usuario_image,
            usuario_mimetype,
            usuario_filename,
            usuario_charset,
            usuario_lastupdate,
            usuario_activo,
            created,
            created_by,
            updated,
            updated_by,
            usuario_passchangeable,
            usuario_debecambiarpass,
            usuario_email,
            usuario_permiso_horario,
            usuario_fechapassword
        ) values
            ( p_usuario_trol,
              p_usuario_usuario,
              p_usuario_password,
              p_usuario_salt,
              p_usuario_passfecexp,
              p_usuario_nombre,
              p_usuario_telefono,
              p_usuario_image,
              p_usuario_mimetype,
              p_usuario_filename,
              p_usuario_charset,
              p_usuario_lastupdate,
              p_usuario_activo,
              p_created,
              p_created_by,
              p_updated,
              p_updated_by,
              p_usuario_passchangeable,
              p_usuario_debecambiarpass,
              p_usuario_email,
              p_usuario_permiso_horario,
              p_usuario_fechapassword );
    --
        if sqlcode = 0 then
            p_out_code := sqlcode;
            commit;
        else
            p_out_code := '<<'
                          || sqlcode
                          || ': '
                          || sqlerrm
                          || '>>';
        end if;
    --
    end ins_drm_tusuario;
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
    -- , "P_USUARIO_LASTUPDATE"      in date                            default null
        ,
        p_usuario_activo          in varchar2 default 'S',
        p_created                 in date,
        p_created_by              in varchar2
    -- , "P_UPDATED"                 in date
        ,
        p_updated_by              in varchar2,
        p_usuario_passchangeable  in varchar2 default null,
        p_usuario_debecambiarpass in varchar2                        -- default 'N'
        ,
        p_usuario_email           in varchar2 default '*',
        p_usuario_permiso_horario in number default 1,
        p_usuario_fechapassword   in timestamp,
        p_md5                     in varchar2 default null
    ) is 
    --
        l_md5 varchar2(32767) := null;
    --
    begin
    --
        if p_md5 is not null then
        --
            for c1 in ( select
                *
            from
                drm_tusuario
            where
                usuario_id = p_usuario_id
            for update ) loop
            --
                l_md5 := build_drm_tusuario_md5(c1.usuario_id, c1.usuario_trol, c1.usuario_usuario
                                            --   , c1."USUARIO_PASSWORD"
                , c1.usuario_salt, c1.usuario_passfecexp,
                                                c1.usuario_nombre, c1.usuario_telefono
                                               -- , c1."USUARIO_IMAGE"
                                                , c1.usuario_mimetype, c1.usuario_filename, c1.usuario_charset
                                            --   , c1."USUARIO_LASTUPDATE"
                                                ,
                                                c1.usuario_activo, c1.created, c1.created_by
                                              -- , c1."UPDATED"
                                                , c1.updated_by, c1.usuario_passchangeable,
                                                c1.usuario_debecambiarpass, c1.usuario_email, c1.usuario_permiso_horario, c1.usuario_fechapassword
                                                );
            --
            end loop;
        --
        end if;
    --
        if ( p_md5 is null )
        or ( l_md5 = p_md5 ) then 
        --
            update drm_tusuario
            set
                usuario_id = p_usuario_id,
                usuario_trol = p_usuario_trol,
                usuario_usuario = p_usuario_usuario
        --   , "USUARIO_PASSWORD"          = "P_USUARIO_PASSWORD"
                ,
                usuario_salt = p_usuario_salt,
                usuario_passfecexp = p_usuario_passfecexp,
                usuario_nombre = p_usuario_nombre,
                usuario_telefono = p_usuario_telefono
           -- , "USUARIO_IMAGE"             = "P_USUARIO_IMAGE"
                ,
                usuario_mimetype = p_usuario_mimetype,
                usuario_filename = p_usuario_filename,
                usuario_charset = p_usuario_charset
        --   , "USUARIO_LASTUPDATE"        = "P_USUARIO_LASTUPDATE"
                ,
                usuario_activo = p_usuario_activo,
                created = p_created,
                created_by = p_created_by
        --   , "UPDATED"                   = "P_UPDATED"
                ,
                updated_by = p_updated_by,
                usuario_passchangeable = p_usuario_passchangeable,
                usuario_debecambiarpass = p_usuario_debecambiarpass,
                usuario_email = p_usuario_email,
                usuario_permiso_horario = p_usuario_permiso_horario,
                usuario_fechapassword = p_usuario_fechapassword
            where
                usuario_id = p_usuario_id;
        --
        else
            raise_application_error(-20001, 'La versión actual de la base de datos ha cambiado desde que el usuario inicio el proceso de actualización. checksum actual = "'
                                            || l_md5
                                            || '", checksum inicial = "'
                                            || p_md5
                                            || '".');
        end if;
    --
    end upd_drm_tusuario;
--------------------------------------------------------------
-- delete procedure for table "DRM_TUSUARIO"
--------------------------------------------------------------
    procedure del_drm_tusuario (
        p_usuario_id in number
    ) is 
--
    begin
  --
        delete from drm_tusuario
        where
            usuario_id = p_usuario_id;
  --
    end del_drm_tusuario;
--------------------------------------------------------------
-- get procedure for table "DRM_TUSUARIO"
--------------------------------------------------------------
    procedure get_drm_tusuario (
        p_usuario_id              in number,
        p_usuario_trol            out number,
        p_usuario_usuario         out varchar2
  --  , "P_USUARIO_PASSWORD"        OUT VARCHAR2
        ,
        p_usuario_salt            out varchar2,
        p_usuario_passfecexp      out date,
        p_usuario_nombre          out varchar2,
        p_usuario_telefono        out varchar2
    -- , "P_USUARIO_IMAGE"           OUT BLOB
        ,
        p_usuario_mimetype        out varchar2,
        p_usuario_filename        out varchar2,
        p_usuario_charset         out varchar2
 --   , "P_USUARIO_LASTUPDATE"      OUT DATE
        ,
        p_usuario_activo          out varchar2,
        p_created                 out date,
        p_created_by              out varchar2
    -- , "P_UPDATED"                 OUT DATE
        ,
        p_updated_by              out varchar2,
        p_usuario_passchangeable  out varchar2,
        p_usuario_debecambiarpass out varchar2,
        p_usuario_email           out varchar2,
        p_usuario_permiso_horario out number,
        p_usuario_fechapassword   out timestamp
    ) is
        ignore varchar2(32676);
    begin
        get_drm_tusuario(p_usuario_id, p_usuario_trol, p_usuario_usuario
      --  , "P_USUARIO_PASSWORD"
        , p_usuario_salt, p_usuario_passfecexp,
                         p_usuario_nombre, p_usuario_telefono
        -- , "P_USUARIO_IMAGE"
                         , p_usuario_mimetype, p_usuario_filename, p_usuario_charset
    --    , "P_USUARIO_LASTUPDATE"
                         ,
                         p_usuario_activo, p_created, p_created_by
        -- , "P_UPDATED"
                         , p_updated_by, p_usuario_passchangeable,
                         p_usuario_debecambiarpass, p_usuario_email, p_usuario_permiso_horario, p_usuario_fechapassword, ignore);
    end get_drm_tusuario;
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
    ) is
    begin
        for c1 in (
            select
                *
            from
                drm_tusuario
            where
                usuario_id = p_usuario_id
        ) loop
            p_usuario_trol := c1.usuario_trol;
            p_usuario_usuario := c1.usuario_usuario;
  --   "P_USUARIO_PASSWORD"        := c1."USUARIO_PASSWORD";
            p_usuario_salt := c1.usuario_salt;
            p_usuario_passfecexp := c1.usuario_passfecexp;
            p_usuario_nombre := c1.usuario_nombre;
            p_usuario_telefono := c1.usuario_telefono;
    -- "P_USUARIO_IMAGE"           := c1."USUARIO_IMAGE";
            p_usuario_mimetype := c1.usuario_mimetype;
            p_usuario_filename := c1.usuario_filename;
            p_usuario_charset := c1.usuario_charset;
   --  "P_USUARIO_LASTUPDATE"      := c1."USUARIO_LASTUPDATE";
            p_usuario_activo := c1.usuario_activo;
            p_created := c1.created;
            p_created_by := c1.created_by;
  --   "P_UPDATED"                 := c1."UPDATED";
            p_updated_by := c1.updated_by;
            p_usuario_passchangeable := c1.usuario_passchangeable;
            p_usuario_debecambiarpass := c1.usuario_debecambiarpass;
            p_usuario_email := c1.usuario_email;
            p_usuario_permiso_horario := c1.usuario_permiso_horario;
            p_usuario_fechapassword := c1.usuario_fechapassword;
            p_md5 := build_drm_tusuario_md5(c1.usuario_id, c1.usuario_trol, c1.usuario_usuario
    --  , c1."USUARIO_PASSWORD"
            , c1.usuario_salt, c1.usuario_passfecexp,
                                            c1.usuario_nombre, c1.usuario_telefono
      -- , c1."USUARIO_IMAGE"
                                            , c1.usuario_mimetype, c1.usuario_filename, c1.usuario_charset
    --  , c1."USUARIO_LASTUPDATE"
                                            ,
                                            c1.usuario_activo, c1.created, c1.created_by
   --   , c1."UPDATED"
                                            , c1.updated_by, c1.usuario_passchangeable,
                                            c1.usuario_debecambiarpass, c1.usuario_email, c1.usuario_permiso_horario, c1.usuario_fechapassword
                                            );

        end loop;
    end get_drm_tusuario;
--------------------------------------------------------------
-- build MD5 function for table "DRM_TUSUARIO"
--------------------------------------------------------------
    function build_drm_tusuario_md5 (
        p_usuario_id              in number                     --    default "WKSP_WSDOSRM"."DRM_TUSUARIO_SEQ"."NEXTVAL"
        ,
        p_usuario_trol            in number default null,
        p_usuario_usuario         in varchar2 default null
   -- , "P_USUARIO_PASSWORD"        in varchar2                        default null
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
    ) return varchar2 is
    begin
        return apex_util.get_hash(apex_t_varchar2(p_usuario_trol,
                                                  p_usuario_usuario
     --  , "P_USUARIO_PASSWORD"
                                                  ,
                                                  p_usuario_salt,
                                                  to_char(p_usuario_passfecexp, 'yyyymmddhh24:mi:ss'),
                                                  p_usuario_nombre,
                                                  p_usuario_telefono
       -- , NULL  --  , "P_USUARIO_IMAGE"
                                                  ,
                                                  p_usuario_mimetype,
                                                  p_usuario_filename,
                                                  p_usuario_charset
    --   , to_char("P_USUARIO_LASTUPDATE",'yyyymmddhh24:mi:ss')
                                                  ,
                                                  p_usuario_activo,
                                                  to_char(p_created, 'yyyymmddhh24:mi:ss'),
                                                  p_created_by
     --  , to_char("P_UPDATED",'yyyymmddhh24:mi:ss')
                                                  ,
                                                  p_updated_by,
                                                  p_usuario_passchangeable,
                                                  p_usuario_debecambiarpass,
                                                  p_usuario_email,
                                                  p_usuario_permiso_horario,
                                                  to_char(p_usuario_fechapassword, 'yyyymmddhh24:mi:ss')));
    end build_drm_tusuario_md5;   
--
--
    procedure cambiar_password (
        p_usuario_id        in number,
        p_password_nuevo    in varchar2,
        p_resultado         out varchar2,
        p_debe_cambiar_pass in varchar2 default 'N'
    ) is

        v_salt              varchar2(255);
        v_password_hasheado varchar2(128);
        v_passchangeable    varchar2(1);
        v_usuario           varchar2(120);
    begin
    -- Verificar si el usuario puede cambiar su password
        select
            usuario_passchangeable,
            usuario_usuario
        into
            v_passchangeable,
            v_usuario
        from
            drm_tusuario
        where
            usuario_id = p_usuario_id;
    --
        if v_passchangeable = 'N' then
            p_resultado := 'ADVERTENCIA: NO se cambió el password (contraseña) del usuario porque NO está habilitado el permiso para cambiar el password del usuario. Contacte al administrador'
            ;
            return;
        end if;

    -- Generar nuevo salt
        v_salt := drm_qsysapp.genera_salt();
    
    -- Hashear el nuevo password con el salt
        v_password_hasheado := drm_qsysapp.hash_password(
            p_user_name => v_usuario,
            p_password  => p_password_nuevo,
            p_salt      => v_salt
        );
                                            
    --
    -- Actualizar en la base de datos
        update drm_tusuario
        set
            usuario_password = v_password_hasheado,
            usuario_salt = v_salt,
            usuario_passfecexp = sysdate + 90 -- Expira en 90 días
            ,
            usuario_fechapassword = localtimestamp,
            usuario_debecambiarpass = p_debe_cambiar_pass,
            usuario_passchangeable = 'S'
        where
            usuario_id = p_usuario_id;
    --
    -- COMMIT;
        p_resultado := 'Se ha cambiado el password (contraseña) del usuario.';
        return;
    exception
        when others then
            rollback;
            p_resultado := 'ERROR: ' || sqlerrm;
    end cambiar_password;   
-- 
--
-- Retorna descripcion del rol del usuario
--
    function get_usuario_rol (
        p_usuario_id drm_tusuario.usuario_id%type
    ) return varchar2 is
        v_user_role_des varchar2(50);
    begin
    -- 1. Obtener la expresión usuario (rol) del usuario
        select
            usuario_usuario
            || ' ('
            || rol_rol
            || ')'
        into v_user_role_des
        from
            drm_tusuario,
            drm_trol
        where
                usuario_trol = rol_id
            and usuario_id = p_usuario_id; 
    -- 
        return v_user_role_des; 
    --
    exception
        when no_data_found then
            return null;
        when others then
            return null;
    end get_usuario_rol;
------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------
    ----------------------------------------------------------------------------
    -- FUNCIÓN: verificar_horario_laboral (Solo contiene lógica pura)
    ----------------------------------------------------------------------------
    function verificar_horario_laboral (
        p_user      in varchar2,
        p_mensalida out varchar2
    ) return boolean is

        v_hora_actual_num   number;
        v_dia_semana        number;
        v_fecha_hora_local  timestamp with time zone := systimestamp at time zone 'America/Caracas';
        v_condicion_horario number := get_condicion_horario(drm_qsysapp.get_usuario_id(p_user));
    begin
        --
        p_mensalida := 'OK';
        --
        -- 1. Validar roles exceptuados
        if ( drm_qsysapp.is_developer(p_user)
        or drm_qsysapp.is_super_administrator(p_user)
        or drm_qsysapp.is_sub_gerente(p_user) ) then
            return true;
        end if;
        --
        -- Valida la condición de horario del usuario no excepcional (permiso/restricción)
        if v_condicion_horario = 2 then
            return true;
        end if;
        --
        if v_condicion_horario = 3 then
            --
            p_mensalida := 'Usuario con restricción total, no puede acceder al sistema a ninguna hora.';
            --
            return false;
        end if;
        --  

        -- Forzar conversión a la zona horaria de Venezuela / Negocio
        -- 2. Evaluar tiempo actual
        v_dia_semana := to_number ( to_char(v_fecha_hora_local, 'D') );
        --
        v_hora_actual_num := to_number ( to_char(v_fecha_hora_local, 'HH24MI') );
        -- 3. Retornar si está o no dentro del horario permitido
        -- REGLA PARA DOMINGOS: Solo se permite de 07:00 a 14:00
        if v_dia_semana = 1 then
            if v_hora_actual_num not between 0700 and 1400 then
                --
                p_mensalida := 'Acceso denegado: Se encuentra fuera del horario laboral permitido para su perfil.';
                --
                return false;
            end if;            
        -- REGLA PARA LUNES A SÁBADO: Solo se permite de 07:00 a 19:30
        else
            --IF v_hora_actual NOT BETWEEN 0700 AND 1930 THEN
            if v_hora_actual_num not between 0700 and 1915 then
                --
                p_mensalida := 'Acceso denegado: Se encuentra fuera del horario laboral permitido para su perfil.';
                --
                return false;
            end if;
        end if;

        -- Si no entró en ninguna restricción, el acceso está permitido
        return true;
        --
    end verificar_horario_laboral;
------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------
    ----------------------------------------------------------------------------
    -- FUNCIÓN: GET_CONDICION_HORARIO (Solo contiene lógica pura)
    ----------------------------------------------------------------------------
    function get_condicion_horario (
        p_usuario_id number
    ) return number is
        v_permiso number;
    begin
        -- 
        select
            usuario_permiso_horario
        into v_permiso
        from
            drm_tusuario
        where
            usuario_id = p_usuario_id;
        -- 
        return nvl(v_permiso, 1);
        --
    end get_condicion_horario;
    --
end drm_qusuario;
/


-- sqlcl_snapshot {"hash":"f18b727d1becdd8933827ab2c4745566d04e5138","type":"PACKAGE_BODY","name":"DRM_QUSUARIO","schemaName":"WKSP_WSDOSRM","sxml":""}