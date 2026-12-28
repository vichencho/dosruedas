create or replace package body wksp_wsdosrm.drm_qsysapp as
    --
    -- Genera una cadena randon para ser usada como salt del usuario
    --
    function generate_random_string (
        p_length in number
    ) return varchar2 is

        v_result     varchar2(4000);
        v_chars      constant varchar2(62) := 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
        v_char_count number := length(v_chars);
    begin
        if p_length > 4000
        or p_length <= 0 then
        -- Maneja el caso de una longitud inválida
            return null;
        end if;
        --
        for i in 1..p_length loop
            v_result := v_result
                        || substr(v_chars,
                                  dbms_random.value(1, v_char_count),
                                  1);
        end loop;
        --
        return v_result;
    end;
    --
    -- Genera una cadena randon para ser usada como salt del usuario
    --
    function genera_salt (
        p_length in number default 20
    ) return varchar2 is
        v_salt varchar2(4000);
    begin
        -- Generar nuevo salt
        v_salt := apex_util.get_hash(apex_t_varchar2(systimestamp,
                                                     dbms_random.string('X', p_length)));
        --
        return v_salt;
    end;
    --
    -- Crea el password hasheado
    --
    function hash_password (
        p_user_name in varchar2,
        p_password  in varchar2,
        p_salt      in varchar2
    ) return varchar2 is
        l_salt            varchar2(255) := p_salt;
        l_hashed_password varchar2(255);
    begin
        -- Hashear el nuevo password con el salt
        l_hashed_password := rawtohex(sys.dbms_crypto.hash(
            sys.utl_raw.cast_to_raw(p_password
                                    || l_salt || lower(p_user_name)),
            sys.dbms_crypto.hash_sh512
        ));

        return l_hashed_password;
    end;
    --
    -- Valida si el password es válido
    --
    function password_is_valid (
        p_password in varchar2,
        p_mensaje  out varchar2
    ) return boolean is
        v_password varchar2(128) := p_password;
    begin
        -- Mínimo 8 caracteres
        if length(v_password) < 8 then
            p_mensaje := 'El password NO puede tener una longitud menor a 8 caracteres';
            return false;
        end if;
        
        -- Al menos una letra mayúscula
        if not regexp_like(v_password, '[A-Z]') then
            p_mensaje := 'El password debe contener al menos una letra mayúscula';
            return false;
        end if;
        
        -- Al menos una letra minúscula
        if not regexp_like(v_password, '[a-z]') then
            p_mensaje := 'El password debe contener al menos una letra minúscula';
            return false;
        end if;
        
        -- Al menos un número
        if not regexp_like(v_password, '[0-9]') then
            p_mensaje := 'El password debe contener al menos un número';
            return false;
        end if;

        p_mensaje := 'El password cumple todas las validaciones';
        return true;
    end password_is_valid;    
    --
    -- Validar si el usuario es un Super Administrador
    --
    function is_super_administrator (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean is
        v_user_role_id number;
    begin
        -- 1. Obtener el rol_id del usuario logueado
        select
            usuario_trol
        into v_user_role_id
        from
            drm_tusuario
        where
            usuario_usuario = lower(p_usuario); -- :APP_USER es una variable de APEX con el usuario actual
        -- 2. Comparar los IDs y retornar TRUE si coinciden, FALSE en caso contrario
        if v_user_role_id = 2 then
            return true; -- El usuario es Super Administrador
        else
            return false; -- El usuario NO es Super Administrador
        end if;
        --
    exception
        when no_data_found then
            -- Manejar el caso en que el usuario no se encuentre en drm_tusuario
            -- o que 'Super Administrador' no exista en drm_rtrol.
            -- En un entorno de producción, podrías querer loggear este error.
            return false;
        when others then
            -- Manejar cualquier otro error inesperado
            -- Loggear el error si es necesario
            return false;
    end is_super_administrator;
    -- Validar si el usuario es un Super Administrador
    --
    function is_sub_gerente (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean is
        v_user_role_id number;
    begin
        -- 1. Obtener el rol_id del usuario logueado
        select
            usuario_trol
        into v_user_role_id
        from
            drm_tusuario
        where
            usuario_usuario = lower(p_usuario); -- :APP_USER es una variable de APEX con el usuario actual
        -- 2. Comparar los IDs y retornar TRUE si coinciden, FALSE en caso contrario
        if v_user_role_id = 9 then
            return true; -- El usuario es Super Administrador
        else
            return false; -- El usuario NO es Super Administrador
        end if;
        --
    exception
        when no_data_found then
            -- Manejar el caso en que el usuario no se encuentre en drm_tusuario
            -- o que 'Super Administrador' no exista en drm_rtrol.
            -- En un entorno de producción, podrías querer loggear este error.
            return false;
        when others then
            -- Manejar cualquier otro error inesperado
            -- Loggear el error si es necesario
            return false;
    end is_sub_gerente;
    --
    -- Validar si el usuario es un Sede Administrador
    --
    function is_sede_administrator (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean is
        v_user_role_id number;
    begin
        -- 1. Obtener el rol_id del usuario logueado
        select
            usuario_trol
        into v_user_role_id
        from
            drm_tusuario
        where
            usuario_usuario = lower(p_usuario); -- :APP_USER es una variable de APEX con el usuario actual
        -- 2. Comparar los IDs y retornar TRUE si coinciden, FALSE en caso contrario
        if v_user_role_id in ( 3, 4, 5, 10 ) then
            return true; -- El usuario es Super Administrador
        else
            return false; -- El usuario NO es Super Administrador
        end if;
        --
    exception
        when no_data_found then
            -- Manejar el caso en que el usuario no se encuentre en drm_tusuario
            -- o que 'Super Administrador' no exista en drm_rtrol.
            -- En un entorno de producción, podrías querer loggear este error.
            return false;
        when others then
            -- Manejar cualquier otro error inesperado
            -- Loggear el error si es necesario
            return false;
    end is_sede_administrator;
    --
    -- Validar si el usuario es un Super Cajero
    --
    function is_super_cajero (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean is
        v_user_role_id number;
    begin
        -- 1. Obtener el rol_id del usuario logueado
        select
            usuario_trol
        into v_user_role_id
        from
            drm_tusuario
        where
            usuario_usuario = lower(p_usuario); -- :APP_USER es una variable de APEX con el usuario actual
        -- 2. Comparar los IDs y retornar TRUE si coinciden, FALSE en caso contrario
        if v_user_role_id in ( 14, 15, 16, 17 ) then
            return true; -- El usuario es Super Cajero
        else
            return false; -- El usuario NO es Super Cajero
        end if;
        --
    exception
        when no_data_found then
            -- Manejar el caso en que el usuario no se encuentre en drm_tusuario
            -- o que 'Super Administrador' no exista en drm_rtrol.
            -- En un entorno de producción, podrías querer loggear este error.
            return false;
        when others then
            -- Manejar cualquier otro error inesperado
            -- Loggear el error si es necesario
            return false;
    end is_super_cajero;
    --
    -- Validar si el usuario es un Vendedor
    --
    function is_vendedor (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean is
        v_user_role_id number;
    begin
        -- 1. Obtener el rol_id del usuario logueado
        select
            usuario_trol
        into v_user_role_id
        from
            drm_tusuario
        where
            usuario_usuario = lower(p_usuario); -- :APP_USER es una variable de APEX con el usuario actual
        -- 2. Comparar los IDs y retornar TRUE si coinciden, FALSE en caso contrario
        if v_user_role_id in ( 6, 7, 8, 11 ) then
            return true; -- El usuario es Super Administrador
        else
            return false; -- El usuario NO es Super Administrador
        end if;
        --
    exception
        when no_data_found then
            -- Manejar el caso en que el usuario no se encuentre en drm_tusuario
            -- o que 'Super Administrador' no exista en drm_rtrol.
            -- En un entorno de producción, podrías querer loggear este error.
            return false;
        when others then
            -- Manejar cualquier otro error inesperado
            -- Loggear el error si es necesario
            return false;
    end is_vendedor;
    --
    -- Validar si el usuario es un Depositario
    --
    function is_depositario (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean is
        v_user_role_id number;
    begin
        -- 1. Obtener el rol_id del usuario logueado
        select
            usuario_trol
        into v_user_role_id
        from
            drm_tusuario
        where
            usuario_usuario = lower(p_usuario); -- :APP_USER es una variable de APEX con el usuario actual
        -- 2. Comparar los IDs y retornar TRUE si coinciden, FALSE en caso contrario
        if v_user_role_id = 12 then
            return true; -- El usuario es Super Administrador
        else
            return false; -- El usuario NO es Super Administrador
        end if;
        --
    exception
        when no_data_found then
            -- Manejar el caso en que el usuario no se encuentre en drm_tusuario
            -- o que 'Super Administrador' no exista en drm_rtrol.
            -- En un entorno de producción, podrías querer loggear este error.
            return false;
        when others then
            -- Manejar cualquier otro error inesperado
            -- Loggear el error si es necesario
            return false;
    end is_depositario;
    --
    -- Validar si el usuario es gestor de MM
    --
    function is_gestor_mm (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean is
        v_user_role_id number;
    begin
        -- 1. Obtener el rol_id del usuario logueado
        select
            usuario_trol
        into v_user_role_id
        from
            drm_tusuario
        where
            usuario_usuario = lower(p_usuario); -- :APP_USER es una variable de APEX con el usuario actual
        -- 2. Comparar los IDs y retornar TRUE si coinciden, FALSE en caso contrario
        if v_user_role_id = 13 then
            return true; -- El usuario es Super Administrador
        else
            return false; -- El usuario NO es Super Administrador
        end if;
        --
    exception
        when no_data_found then
            -- Manejar el caso en que el usuario no se encuentre en drm_tusuario
            -- o que 'Super Administrador' no exista en drm_rtrol.
            -- En un entorno de producción, podrías querer loggear este error.
            return false;
        when others then
            -- Manejar cualquier otro error inesperado
            -- Loggear el error si es necesario
            return false;
    end is_gestor_mm;
    --
    -- Validar si el usuario es gestor de MM
    --
    function is_gestor_hao (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean is
        v_user_role_id number;
    begin
        -- 1. Obtener el rol_id del usuario logueado
        select
            usuario_trol
        into v_user_role_id
        from
            drm_tusuario
        where
            usuario_usuario = lower(p_usuario); -- :APP_USER es una variable de APEX con el usuario actual
        -- 2. Comparar los IDs y retornar TRUE si coinciden, FALSE en caso contrario
        if v_user_role_id = 18 then
            return true; -- El usuario es Super Administrador
        else
            return false; -- El usuario NO es Super Administrador
        end if;
        --
    exception
        when no_data_found then
            -- Manejar el caso en que el usuario no se encuentre en drm_tusuario
            -- o que 'Super Administrador' no exista en drm_rtrol.
            -- En un entorno de producción, podrías querer loggear este error.
            return false;
        when others then
            -- Manejar cualquier otro error inesperado
            -- Loggear el error si es necesario
            return false;
    end is_gestor_hao;
    --
    -- Validar si el usuario es un Developer
    --
    function is_developer (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return boolean is
        v_user_role_id number;
    begin
        -- 1. Obtener el rol_id del usuario logueado
        select
            usuario_trol
        into v_user_role_id
        from
            drm_tusuario
        where
            usuario_usuario = lower(p_usuario); -- :APP_USER es una variable de APEX con el usuario actual
        -- 2. Comparar los IDs y retornar TRUE si coinciden, FALSE en caso contrario
        if v_user_role_id = 1 then
            return true; -- El usuario es Super Administrador
        else
            return false; -- El usuario NO es Super Administrador
        end if;
        --
    exception
        when no_data_found then
            -- Manejar el caso en que el usuario no se encuentre en drm_tusuario
            -- o que 'Super Administrador' no exista en drm_rtrol.
            -- En un entorno de producción, podrías querer loggear este error.
            return false;
        when others then
            -- Manejar cualquier otro error inesperado
            -- Loggear el error si es necesario
            return false;
    end is_developer;
    --
    -- Retorna el rol del usuario
    --
    function user_rol (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return number is
        v_user_role_id number;
    begin
        -- 1. Obtener el rol_id del usuario
        select
            usuario_trol
        into v_user_role_id
        from
            drm_tusuario
        where
            usuario_usuario = lower(p_usuario); 
        -- 
        if v_user_role_id between 1 and 13 then
            return v_user_role_id; -- devuelse el rol del usuario
        else
            return 0; -- El usuario no tiene un rol seguro o no tiene rol
        end if;
        --
    exception
        when no_data_found then
            -- Auditar
            return 0;
        when others then
            -- Auditar
            return 0;
    end user_rol;
    --
    -- Retorna el rol del usuario (Sobrecargada con parametro usuario_id)
    --
    function user_rol (
        p_usuario drm_tusuario.usuario_id%type
    ) return number is
        v_user_role_id number;
    begin
        -- 1. Obtener el rol_id del usuario
        select
            usuario_trol
        into v_user_role_id
        from
            drm_tusuario
        where
            usuario_id = p_usuario; 
        -- 
        if v_user_role_id between 1 and 13 then
            return v_user_role_id; -- devuelse el rol del usuario
        else
            return 0; -- El usuario no tiene un rol seguro o no tiene rol
        end if;
        --
    exception
        when no_data_found then
            -- Auditar
            return 0;
        when others then
            -- Auditar
            return 0;
    end user_rol;
    --
    --
    -- Retorna descripcion del rol del usuario
    --
    function user_rol_des (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return varchar2 is
        v_user_role_des varchar2(50);
    begin
        -- 1. Obtener el rol del usuario
        select
            rol_rol
        into v_user_role_des
        from
            drm_tusuario,
            drm_trol
        where
                usuario_trol = rol_id
            and lower(usuario_usuario) = lower(p_usuario); 
        -- 
        return v_user_role_des; 
        --
    exception
        when no_data_found then
            return null;
        when others then
            return null;
    end user_rol_des;
    --
    --
    -- Retorna la sede del usuario
    --
    function user_sede (
        p_usuario drm_tusuario.usuario_usuario%type
    ) return number is
        v_user_role_id number;
        v_rol_sede_id  number;
    begin
        -- 
        select
            usuario_trol,
            rol_tsede
        into
            v_user_role_id,
            v_rol_sede_id
        from
            drm_tusuario,
            drm_trol
        where
                usuario_trol = rol_id
            and lower(usuario_usuario) = lower(p_usuario); 
        -- 
        if v_user_role_id between 1 and 18 then
            return v_rol_sede_id; -- retorna la sede del rol del usuario
        else
            return 0; -- El usuario no tiene un rol seguro o no tiene rol
        end if;
        --
    exception
        when no_data_found then
            -- Auditar
            return 0;
        when others then
            -- Auditar
            return 0;
    end user_sede;
    --
    -- Función Sobrecargada
    -- Retorna el el valor de parametro de empresa
    -- tipo de precio que se quiera
    --
    function get_parametro_empresa (
        p_parametro_empresa drm_tparamempresa.paramempresa_tempresa%type,
        p_parametro_codigo  drm_tparamempresa.paramempresa_codigo%type,
        p_dato_tipodato     varchar2
    ) return number is
        v_parametro_salida number;
    begin
        -- 
        select
            paramempresa_number
        into v_parametro_salida
        from
            drm_tparamempresa
        where
                paramempresa_tempresa = p_parametro_empresa
            and paramempresa_codigo = p_parametro_codigo; 
        --
        return v_parametro_salida;
        --
    exception
        when no_data_found then
            -- Auditar
            return null;
        when others then
            -- Auditar
            return null;
    end get_parametro_empresa;
    --
    -- Función Sobrecargada
    -- Retorna el el valor de parametro de empresa
    -- tipo de precio que se quiera
    --
    function get_parametro_empresa (
        p_parametro_empresa drm_tparamempresa.paramempresa_tempresa%type,
        p_parametro_codigo  drm_tparamempresa.paramempresa_codigo%type,
        p_dato_tipodato     varchar2
    ) return varchar2 is
        v_parametro_salida varchar2(100);
    begin
        -- 
        select
            paramempresa_char
        into v_parametro_salida
        from
            drm_tparamempresa
        where
                paramempresa_tempresa = p_parametro_empresa
            and paramempresa_codigo = p_parametro_codigo; 
        --
        return v_parametro_salida;
        --
    exception
        when no_data_found then
            -- Auditar
            return null;
        when others then
            -- Auditar
            return null;
    end get_parametro_empresa;
    --
    --
    function get_parametro_empresa_num (
        p_parametro_empresa number,
        p_parametro_codigo  drm_tparamempresa.paramempresa_codigo%type,
        p_dato_tipodato     varchar2
    ) return number is
        v_parametro_salida number;
    begin
        -- 
        select
            paramempresa_number
        into v_parametro_salida
        from
            drm_tparamempresa
        where
                paramempresa_tempresa = p_parametro_empresa
            and paramempresa_codigo = p_parametro_codigo; 
        --
        return v_parametro_salida;
        --
    exception
        when no_data_found then
            -- Auditar
            return null;
        when others then
            -- Auditar
            return null;
    end get_parametro_empresa_num;
    --
    --
    -- Retorna el cálculo de los preciós dado el precio base en USD y un número que determina el 
    -- tipo de precio que se quiera
    --
    function get_precio_n (
        p_pvusd      drm_tinvent.invent_pcosto%type,
        p_tipoprecio integer
    ) return number is

        v_pv_salida      number(12, 2);
        v_tasa_dolar_bcv number(12, 2);
        v_tasa_dolar_par number(12, 2);
    begin
        -- 
        if ( p_tipoprecio not between 1 and 3 )
        or ( p_pvusd <= 0 ) then
            --
            return null;
            --
        else
            --
            select
                paramempresa_number
            into v_tasa_dolar_bcv
            from
                drm_tparamempresa
            where
                paramempresa_codigo = 'TDBCV';
            --
            select
                paramempresa_number
            into v_tasa_dolar_par
            from
                drm_tparamempresa
            where
                paramempresa_codigo = 'TDPAR';
            --
            case
                when p_tipoprecio = 1 then
                    v_pv_salida := round(p_pvusd * v_tasa_dolar_par / v_tasa_dolar_bcv, 2);
                when p_tipoprecio = 2 then
                    v_pv_salida := round(p_pvusd * v_tasa_dolar_par / v_tasa_dolar_bcv, 2) * v_tasa_dolar_bcv; 
                    --v_pv_salida := ROUND(p_pvusd*v_tasa_dolar_par, 2); 
                when p_tipoprecio = 3 then
                    v_pv_salida := p_pvusd;
            end case;
            --
       /*     DRM_QAUDIT.log_info( p_modulo       => 'DEBUG'     --IN VARCHAR2 
                               , p_operacion    => 'DDL'     --IN VARCHAR2 DEFAULT NULL
                               , p_proceso      =>  'v_pv_salida := p_pvusd*v_tasa_dolar_par;'    --IN VARCHAR2
                               , p_mensaje      =>  TO_CHAR((p_pvusd), '999G999G999G990D00')    --IN VARCHAR2 
                               , p_id_tabla     =>  v_pv_salida    --IN NUMBER DEFAULT NULL 
                               , p_usuario      =>  1    --IN NUMBER DEFAULT NULL 
                               ); */
            return round(v_pv_salida, 2);
            --
        end if;
        --
    exception
        when no_data_found then
            -- Auditar
            return 0;
        when others then
            -- Auditar
            return 0;
    end get_precio_n;
    --
    --
    function get_sede_id (
        p_invent_id drm_tinvent.invent_id%type
    ) return number is
        p_sede_id number;
    begin
        -- 
        select
            invent_tsede
        into p_sede_id
        from
            drm_tinvent
        where
            invent_id = p_invent_id; 
        --
        return p_sede_id;
        --
    exception
        when no_data_found then
            -- Auditar
            return null;
        when others then
            -- Auditar
            return null;
    end get_sede_id;
    --
    --
    function get_sede_id_sede (
        p_sede_sede varchar2
    ) return number is
        p_sede_id number;
    begin
        -- 
        select
            sede_id
        into p_sede_id
        from
            drm_tsede
        where
            sede_sede = p_sede_sede; 
        --
        return p_sede_id;
        --
    exception
        when no_data_found then
            return 0;
        when others then
            return 0;
    end get_sede_id_sede;
    --
    -- 
    function get_producto_invent (
        p_invent_id drm_tinvent.invent_id%type
    ) return varchar2 is
        p_producto_producto drm_tproducto.producto_producto%type;
    begin
        -- 
        select
            producto_producto
        into p_producto_producto
        from
            drm_tproducto,
            drm_tinvent
        where
                invent_tproducto = producto_id
            and invent_id = p_invent_id; 
        --
        return p_producto_producto;
        --
    exception
        when no_data_found then
            return null;
        when others then
            return null;
    end get_producto_invent;
    --
    -- 
    function get_producto_id_invent (
        p_invent_id drm_tinvent.invent_id%type
    ) return number is
        p_producto_id number;
    begin
        -- 
        select
            invent_tproducto
        into p_producto_id
        from
            drm_tinvent
        where
            invent_id = p_invent_id; 
        --
        return p_producto_id;
        --
    exception
        when no_data_found then
            return null;
        when others then
            return null;
    end get_producto_id_invent;
    --
    --
    function get_usuario_id (
        p_app_user varchar2
    ) return number is
        v_usuario_id number;
    begin
        -- 
        select
            usuario_id
        into v_usuario_id
        from
            drm_tusuario
        where
            lower(usuario_usuario) = lower(p_app_user); 
        --
        return v_usuario_id;
        --
    exception
        when no_data_found then
            -- Auditar
            return 0;
        when others then
            -- Auditar
            return 0;
    end get_usuario_id;
    --
    --
    function get_usuario_usuario (
        p_usuario_id number
    ) return varchar2 is
        v_usuario_usuario drm_tusuario.usuario_usuario%type;
    begin
        -- 
        select
            upper(usuario_usuario)
        into v_usuario_usuario
        from
            drm_tusuario
        where
            usuario_id = p_usuario_id; 
        --
        return v_usuario_usuario;
        --
    exception
        when no_data_found then
            return null;
        when others then
            return null;
    end get_usuario_usuario;
    --
    function get_pct_ganancia (
        p_pcosto in number  -- Precio de Costo
        ,
        p_pventa in number  -- Precio de Venta
    ) return number is
        v_porcentaje number;
    begin
        -- Validación para evitar división por cero
        if p_pcosto = 0 then
            return 0;
        end if;

        -- Aplicación de la fórmula: ((PV - PC) / PC) * 100
        v_porcentaje := ( ( p_pventa - p_pcosto ) / p_pcosto ) * 100;
        return round(v_porcentaje, 2); -- Retornamos con 2 decimales
    exception
        when others then
            return null; -- En caso de error inesperado
    end get_pct_ganancia;
    ------------------------------------------------------------------------------------------
    function get_sede_sede (
        p_usuario varchar2
    ) return varchar2 is
        l_sede_sede varchar2;
    begin
        select
            sede_sede
        into l_sede_sede
        from
            drm_tsede
        where
            sede_id = user_sede(p_usuario);
      --
        return l_sede_sede;
    end get_sede_sede;
    --
  --------------------------------------------------------------
    function get_sede_sede (
        p_sede_id number
    ) return varchar2 is
        l_sede_sede varchar2;
    begin
        select
            sede_sede
        into l_sede_sede
        from
            drm_tsede
        where
            sede_id = p_sede_id;
      --
        return l_sede_sede;
    end get_sede_sede;
    --
  --------------------------------------------------------------
    function get_sede_sigla (
        p_sede_id number
    ) return varchar2 is
        l_sede_sigla varchar2;
    begin
        select
            sede_sigla
        into l_sede_sigla
        from
            drm_tsede
        where
            sede_id = p_sede_id;
      --
        return l_sede_sigla;
    end get_sede_sigla;
  --------------------------------------------------------------
  -- Insertar comentario
    procedure submit_comentario (
        p_sede_id in number   -- libronotas_tsede
        ,
        p_emoji   in number   -- libronotas_emoji (-1, 0, 1)
        ,
        p_nota    in varchar2 -- libronotas_nota
    ) is
  --
    begin
    --
        insert into drm_tlibronotas (
            libronotas_tsede,
            libronotas_emoji,
            libronotas_nota
        ) values
            ( p_sede_id,
              p_emoji,
              p_nota );
    --
    end submit_comentario; 
  --
  --------------------------------------------------------------
    function fn_generar_query_inventario_pivot return clob is
        v_query      clob;
        v_sigla      varchar2(20);
        v_first_sede boolean := true;
    begin
        -- Iniciar SELECT
        v_query := 'SELECT' || chr(10);
        v_query := v_query
                   || '    producto_id,'
                   || chr(10);
        v_query := v_query || '    producto_producto';
        
        -- Generar columnas por cada sede
        for rec in (
            select
                sede_id
            from
                drm_tsede
            where
                sede_id not in ( 0, 999 )
            order by
                sede_id
        ) loop
            v_sigla := drm_qsysapp.get_sede_sigla(rec.sede_id);
            
            -- INVENT_ID
            v_query := v_query
                       || ','
                       || chr(10);
            v_query := v_query
                       || '    MAX(CASE WHEN sede_id = '
                       || rec.sede_id
                       || ' THEN invent_id END) AS invent_id_'
                       || v_sigla;
            
            -- INVENT_PCOSTO
            v_query := v_query
                       || ','
                       || chr(10);
            v_query := v_query
                       || '    MAX(CASE WHEN sede_id = '
                       || rec.sede_id
                       || ' THEN invent_pcosto END) AS invent_pcosto_'
                       || v_sigla;
            
            -- INVENT_PR1
            v_query := v_query
                       || ','
                       || chr(10);
            v_query := v_query
                       || '    MAX(CASE WHEN sede_id = '
                       || rec.sede_id
                       || ' THEN invent_pr1 END) AS invent_pr1_'
                       || v_sigla;
            
            -- INVENT_EXISTENCIA
            v_query := v_query
                       || ','
                       || chr(10);
            v_query := v_query
                       || '    MAX(CASE WHEN sede_id = '
                       || rec.sede_id
                       || ' THEN invent_existencia END) AS invent_existencia_'
                       || v_sigla;
            
            -- CONTEO_VENTAS
            v_query := v_query
                       || ','
                       || chr(10);
            v_query := v_query
                       || '    MAX(CASE WHEN sede_id = '
                       || rec.sede_id
                       || ' THEN conteo_ventas END) AS conteo_ventas_'
                       || v_sigla;

        end loop;
        
        -- Agregar FROM y GROUP BY
        v_query := v_query
                   || chr(10)
                   || 'FROM drm_vinvent_monitor';
        v_query := v_query
                   || chr(10)
                   || 'GROUP BY producto_id, producto_producto';
        v_query := v_query
                   || chr(10)
                   || 'ORDER BY producto_id';
        return v_query;
    end fn_generar_query_inventario_pivot;
    --
    --------------------------------------------------------------
    procedure sp_crear_vista_inventario_pivot is
        v_query clob;
    begin
        -- Generar el query
        v_query := fn_generar_query_inventario_pivot;
        
        -- Eliminar vista si existe
        begin
            execute immediate 'DROP VIEW DRM_VINVENT_MONITOR_PIVOT';
        exception
            when others then
                null;
        end;
        
        -- Crear la vista dinámica
        execute immediate 'CREATE OR REPLACE VIEW DRM_VINVENT_MONITOR_PIVOT AS ' || v_query;
        dbms_output.put_line('Vista DRM_VINVENT_MONITOR_PIVOT creada exitosamente');
    end sp_crear_vista_inventario_pivot;
   --------------------------------------------------------------
    -- Intersepción del error de unicidad 
    function handle_apex_error (
        p_error in apex_error.t_error
    ) return apex_error.t_error_result is
        l_result apex_error.t_error_result;
    begin
        l_result := apex_error.init_error_result(p_error => p_error);

        -- Interceptamos el Constraint de Unicidad
        if p_error.ora_sqlcode = -1 then -- Código ORA para Unique Constraint
            case
                when p_error.ora_sqlerrm like '%DMM_TUNIDADMOTO_PLACA_UK%' then
                    l_result.message := 'Atención: Esta placa ya existe en otra unidad.';
                    l_result.display_location := apex_error.c_inline_with_field_and_notif;
                when p_error.ora_sqlerrm like '%DMM_TCOLOR_COLOR_UNQ%' then
                    l_result.message := 'Atención: Esta descripción de color ya existe.';
                    l_result.display_location := apex_error.c_inline_with_field_and_notif;
            end case;

        end if;
        --
        return l_result;
    end handle_apex_error; /*
    -- Ejecutar el procedimiento para crear la vista
    BEGIN
        DRM_QSYSAPP.SP_CREAR_VISTA_INVENTARIO_PIVOT;
    END;
    /

    -- Ahora puedes consultar directamente:
    SELECT * FROM VW_INVENTARIO_PIVOT;
    */
end drm_qsysapp;
/


-- sqlcl_snapshot {"hash":"a6eef5255c7e9833f1d60c3a2d3023c06d603579","type":"PACKAGE_BODY","name":"DRM_QSYSAPP","schemaName":"WKSP_WSDOSRM","sxml":""}