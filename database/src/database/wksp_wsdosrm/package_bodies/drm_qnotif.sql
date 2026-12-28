create or replace package body wksp_wsdosrm.drm_qnotif as
    --
    procedure crear_notificacion (
        -- Parámetros obligatorios
        p_usuario_destino    in number,
        p_titulo             in varchar2,
        p_mensaje            in varchar2,
        p_usuario_creador    in number,
        
        -- Parámetros opcionales con defaults
        p_tipo               in varchar2 default 'INFORMACION',
        p_prioridad          in varchar2 default 'NORMAL',
        p_categoria          in varchar2 default null,
        p_rol_destino        in number default null,
        p_origen             in varchar2 default 'MANUAL',
        p_proceso_origen     in varchar2 default null,
        
        -- Re-lanzamiento
        p_relanzar           in varchar2 default 'N',
        p_frecuencia_minutos in number default null,
        p_max_relances       in number default null,
        
        -- Acciones
        p_accion_pagina      in number default null,
        p_accion_items       in varchar2 default null,
        p_accion_url         in varchar2 default null,
        p_requiere_respuesta in varchar2 default 'N',
        
        -- Adjunto
        p_adjunto_blob       in blob default null,
        p_adjunto_nombre     in varchar2 default null,
        p_adjunto_mimetype   in varchar2 default null,
        
        -- Expiración
        p_fecha_expiracion   in timestamp default null,
        
        -- Salida
        p_notif_id           out number,
        p_resultado          out varchar2
    ) is
        v_adjunto_tamanio    number;
        v_validacion_archivo varchar2(500);
    begin
        -- Validar parámetros obligatorios
        if p_usuario_destino is null then
            p_resultado := 'ERROR: Usuario destino es obligatorio';
            return;
        end if;
        if p_titulo is null
           or length(trim(p_titulo)) = 0 then
            p_resultado := 'ERROR: Título es obligatorio';
            return;
        end if;

        if p_mensaje is null
           or length(trim(p_mensaje)) = 0 then
            p_resultado := 'ERROR: Mensaje es obligatorio';
            return;
        end if;
        
        -- Validar que el usuario destino existe
        declare
            v_existe number;
        begin
            select
                count(*)
            into v_existe
            from
                drm_tusuario
            where
                usuario_id = p_usuario_destino;

            if v_existe = 0 then
                p_resultado := 'ERROR: Usuario destino no existe';
                return;
            end if;
        end;
        
        -- Validar archivo adjunto si existe
        if p_adjunto_blob is not null then
            v_adjunto_tamanio := dbms_lob.getlength(p_adjunto_blob);
            if p_adjunto_nombre is null then
                p_resultado := 'ERROR: Nombre de archivo es obligatorio cuando hay adjunto';
                return;
            end if;
            if p_adjunto_mimetype is null then
                p_resultado := 'ERROR: MIME type es obligatorio cuando hay adjunto';
                return;
            end if;
            
            -- Validar tipo y tamaño de archivo
            v_validacion_archivo := validar_archivo_notificacion(p_adjunto_nombre, v_adjunto_tamanio, p_adjunto_mimetype);
            if v_validacion_archivo != 'OK' then
                p_resultado := v_validacion_archivo;
                return;
            end if;
        end if;
        
        -- Validar configuración de re-lanzamiento
        if
            p_relanzar = 'S'
            and p_frecuencia_minutos is null
        then
            p_resultado := 'ERROR: Frecuencia de re-lanzamiento es obligatoria cuando está activado';
            return;
        end if;
        
        -- Insertar la notificación
        insert into drm_tnotificacion (
            notif_tipo,
            notif_prioridad,
            notif_categoria,
            notif_titulo,
            notif_mensaje,
            notif_tusuario_destino,
            notif_trol_destino,
            notif_tusuario_creador,
            notif_origen,
            notif_proceso_origen,
            notif_relanzar,
            notif_frecuencia_minutos,
            notif_max_relances,
            notif_accion_url,
            notif_accion_pagina,
            notif_accion_items,
            notif_requiere_respuesta,
            notif_adjunto,
            notif_adjunto_nombre,
            notif_adjunto_mimetype,
            notif_adjunto_tamanio,
            notif_fecha_expiracion,
            created_by
        ) values
            ( p_tipo,
              p_prioridad,
              p_categoria,
              p_titulo,
              p_mensaje,
              p_usuario_destino,
              p_rol_destino,
              p_usuario_creador,
              p_origen,
              p_proceso_origen,
              p_relanzar,
              p_frecuencia_minutos,
              p_max_relances,
              p_accion_url,
              p_accion_pagina,
              p_accion_items,
              p_requiere_respuesta,
              p_adjunto_blob,
              p_adjunto_nombre,
              p_adjunto_mimetype,
              v_adjunto_tamanio,
              p_fecha_expiracion,
              nvl(apex_application.g_user, user) )
        returning notif_id into p_notif_id;

        commit;
        p_resultado := 'SUCCESS';
        
        -- TODO: Aquí se llamaría al procedimiento de envío de push notification
        -- ENVIAR_PUSH_NOTIFICATION(p_notif_id);
        apex_pwa.send_push_notification(
            p_application_id => v('APP_ID'),
            p_user_name      => drm_qsysapp.get_usuario_usuario(p_usuario_destino),
            p_title          => p_titulo,
            p_body           => p_mensaje
        );

    exception
        when others then
            rollback;
            p_resultado := 'ERROR: ' || sqlerrm;
            p_notif_id := null;
    end crear_notificacion;
    --
    --------------------------------------------------------------------------------------------------------------
    --
    function validar_archivo_notificacion (
        p_nombre_archivo varchar2,
        p_tamanio_bytes  number,
        p_mimetype       varchar2
    ) return varchar2 is
        v_extension   varchar2(20);
        v_permitido   varchar2(1);
        v_tamanio_max number;
    begin
        -- Extraer extensión del nombre de archivo
        v_extension := lower(substr(p_nombre_archivo,
                                    instr(p_nombre_archivo, '.', -1) + 1));
        
        -- Verificar si el tipo está permitido
        begin
            select
                tipo_permitido,
                tipo_tamanio_max_mb * 1024 * 1024
            into
                v_permitido,
                v_tamanio_max
            from
                drm_tnotif_tipos_archivo
            where
                    lower(tipo_extension) = v_extension
                and tipo_mimetype = p_mimetype;

            if v_permitido = 'N' then
                return 'ERROR: Tipo de archivo no permitido';
            end if;
            if p_tamanio_bytes > v_tamanio_max then
                return 'ERROR: Archivo excede el tamaño máximo de '
                       || ( v_tamanio_max / 1024 / 1024 )
                       || ' MB';
            end if;

            return 'OK';
        exception
            when no_data_found then
                return 'ERROR: Extensión '
                       || v_extension
                       || ' no permitida';
        end;

    end validar_archivo_notificacion;
    --
    --------------------------------------------------------------------------------------------------------------
    --
    procedure marcar_notificacion_vista (
        p_notif_id   in number,
        p_usuario_id in number,
        p_resultado  out varchar2
    ) is
        v_usuario_destino number;
        v_estatus         varchar2(20);
    begin
        -- Validar que la notificación existe y pertenece al usuario
        begin
            select
                notif_tusuario_destino,
                notif_estatus
            into
                v_usuario_destino,
                v_estatus
            from
                drm_tnotificacion
            where
                notif_id = p_notif_id;

        exception
            when no_data_found then
                p_resultado := 'ERROR: Notificación no encontrada';
                return;
        end;
        
        -- Verificar que el usuario es el destinatario
        if v_usuario_destino != p_usuario_id then
            p_resultado := 'ERROR: No tiene permiso para marcar esta notificación';
            return;
        end if;
        
        -- Solo marcar como vista si está en estado NO_VISTA
        if v_estatus = 'NO_VISTA' then
            update drm_tnotificacion
            set
                notif_estatus = 'VISTA',
                notif_fecha_vista = systimestamp,
                updated = sysdate,
                updated_by = nvl(apex_application.g_user, user)
            where
                notif_id = p_notif_id;

            commit;
            p_resultado := 'SUCCESS';
        else
            p_resultado := 'INFO: Notificación ya fue vista anteriormente';
        end if;

    exception
        when others then
            rollback;
            p_resultado := 'ERROR: ' || sqlerrm;
    end marcar_notificacion_vista;
    --
    --------------------------------------------------------------------------------------------------------------
    --
    procedure redirigir_notificacion (
        p_notif_id         in number,
        p_usuario_gerente  in number,
        p_usuario_destino  in number,
        p_nota_redireccion in varchar2 default null,
        p_nueva_notif_id   out number,
        p_resultado        out varchar2
    ) is
        v_rol_gerente    number;
        v_notif_original drm_tnotificacion%rowtype;
        v_es_gerente     boolean := false;
    begin
        -- Verificar que el usuario que redirige es Gerente
        begin
            select
                usuario_trol
            into v_rol_gerente
            from
                drm_tusuario
            where
                usuario_id = p_usuario_gerente;
            
            -- Verificar si el rol es Gerente (ajusta según tu estructura de roles)
            select
                count(*)
            into v_rol_gerente
            from
                drm_trol
            where
                    rol_id = v_rol_gerente
                and upper(rol_rol) like '%GERENTE%'
                and upper(rol_rol) not like '%SUB%';  -- Excluir Sub-Gerente
            if v_rol_gerente > 0 then
                v_es_gerente := true;
            end if;
        exception
            when no_data_found then
                p_resultado := 'ERROR: Usuario no encontrado';
                return;
        end;

        if not v_es_gerente then
            p_resultado := 'ERROR: Solo los Gerentes pueden redirigir notificaciones';
            return;
        end if;
        
        -- Obtener la notificación original
        begin
            select
                *
            into v_notif_original
            from
                drm_tnotificacion
            where
                notif_id = p_notif_id;

        exception
            when no_data_found then
                p_resultado := 'ERROR: Notificación no encontrada';
                return;
        end;
        
        -- Verificar que el usuario destino existe
        declare
            v_existe number;
        begin
            select
                count(*)
            into v_existe
            from
                drm_tusuario
            where
                usuario_id = p_usuario_destino;

            if v_existe = 0 then
                p_resultado := 'ERROR: Usuario destino no existe';
                return;
            end if;
        end;
        
        -- Marcar la notificación original como redirigida
        update drm_tnotificacion
        set
            notif_estatus = 'REDIRIGIDA',
            notif_redirigida = 'S',
            notif_tusuario_redirigida_a = p_usuario_destino,
            notif_fecha_redirigida = systimestamp,
            notif_nota_redireccion = p_nota_redireccion,
            updated = sysdate,
            updated_by = nvl(apex_application.g_user, user)
        where
            notif_id = p_notif_id;
        
        -- Crear nueva notificación para el usuario destino
        insert into drm_tnotificacion (
            notif_tipo,
            notif_prioridad,
            notif_categoria,
            notif_titulo,
            notif_mensaje,
            notif_tusuario_destino,
            notif_trol_destino,
            notif_tusuario_creador,
            notif_origen,
            notif_proceso_origen,
            notif_relanzar,
            notif_frecuencia_minutos,
            notif_max_relances,
            notif_accion_url,
            notif_accion_pagina,
            notif_accion_items,
            notif_requiere_respuesta,
            notif_adjunto,
            notif_adjunto_nombre,
            notif_adjunto_mimetype,
            notif_adjunto_tamanio,
            notif_fecha_expiracion,
            notif_notif_original,
            created_by
        ) values
            ( v_notif_original.notif_tipo,
              v_notif_original.notif_prioridad,
              v_notif_original.notif_categoria,
              'REDIRIGIDA: ' || v_notif_original.notif_titulo,
              'Nota del Gerente: '
              || nvl(p_nota_redireccion, 'Sin comentarios')
              || chr(10)
              || chr(10)
              || '--- Mensaje original ---'
              || chr(10)
              || v_notif_original.notif_mensaje,
              p_usuario_destino,
              null,
              p_usuario_gerente,
              'REDIRECCION',
              'REDIRIGIR_NOTIFICACION',
              v_notif_original.notif_relanzar,
              v_notif_original.notif_frecuencia_minutos,
              v_notif_original.notif_max_relances,
              v_notif_original.notif_accion_url,
              v_notif_original.notif_accion_pagina,
              v_notif_original.notif_accion_items,
              v_notif_original.notif_requiere_respuesta,
              v_notif_original.notif_adjunto,
              v_notif_original.notif_adjunto_nombre,
              v_notif_original.notif_adjunto_mimetype,
              v_notif_original.notif_adjunto_tamanio,
              v_notif_original.notif_fecha_expiracion,
              p_notif_id,
              nvl(apex_application.g_user, user) )
        returning notif_id into p_nueva_notif_id;

        commit;
        p_resultado := 'SUCCESS';
        
        -- TODO: Enviar push notification al nuevo destinatario        
    exception
        when others then
            rollback;
            p_resultado := 'ERROR: ' || sqlerrm;
            p_nueva_notif_id := null;
    end redirigir_notificacion;
    --
    --------------------------------------------------------------------------------------------------------------
    --
    procedure archivar_notificacion (
        p_notif_id   in number,
        p_usuario_id in number,
        p_resultado  out varchar2
    ) is
        v_usuario_destino number;
    begin
        -- Validar que la notificación existe y pertenece al usuario
        begin
            select
                notif_tusuario_destino
            into v_usuario_destino
            from
                drm_tnotificacion
            where
                notif_id = p_notif_id;

        exception
            when no_data_found then
                p_resultado := 'ERROR: Notificación no encontrada';
                return;
        end;
        
        -- Verificar que el usuario es el destinatario
        if v_usuario_destino != p_usuario_id then
            p_resultado := 'ERROR: No tiene permiso para archivar esta notificación';
            return;
        end if;
        
        -- Archivar la notificación
        update drm_tnotificacion
        set
            notif_estatus = 'ARCHIVADA',
            notif_fecha_archivada = systimestamp,
            notif_relanzar = 'N',  -- Detener re-lanzamientos
            updated = sysdate,
            updated_by = nvl(apex_application.g_user, user)
        where
            notif_id = p_notif_id;

        commit;
        p_resultado := 'SUCCESS';
    exception
        when others then
            rollback;
            p_resultado := 'ERROR: ' || sqlerrm;
    end archivar_notificacion;
    --
    --------------------------------------------------------------------------------------------------------------
    --
    procedure responder_notificacion (
        p_notif_id   in number,
        p_usuario_id in number,
        p_respuesta  in varchar2,
        p_resultado  out varchar2
    ) is
        v_usuario_destino    number;
        v_requiere_respuesta varchar2(1);
    begin
        -- Validar que la notificación existe y pertenece al usuario
        begin
            select
                notif_tusuario_destino,
                notif_requiere_respuesta
            into
                v_usuario_destino,
                v_requiere_respuesta
            from
                drm_tnotificacion
            where
                notif_id = p_notif_id;

        exception
            when no_data_found then
                p_resultado := 'ERROR: Notificación no encontrada';
                return;
        end;
        
        -- Verificar que el usuario es el destinatario
        if v_usuario_destino != p_usuario_id then
            p_resultado := 'ERROR: No tiene permiso para responder esta notificación';
            return;
        end if;
        
        -- Verificar que la notificación requiere respuesta
        if v_requiere_respuesta = 'N' then
            p_resultado := 'ERROR: Esta notificación no requiere respuesta';
            return;
        end if;
        
        -- Validar que hay una respuesta
        if p_respuesta is null
           or length(trim(p_respuesta)) = 0 then
            p_resultado := 'ERROR: La respuesta no puede estar vacía';
            return;
        end if;
        
        -- Guardar la respuesta
        update drm_tnotificacion
        set
            notif_respuesta = p_respuesta,
            notif_fecha_respuesta = systimestamp,
            notif_estatus = 'VISTA',  -- Marcar como vista automáticamente
            notif_fecha_vista = nvl(notif_fecha_vista, systimestamp),
            updated = sysdate,
            updated_by = nvl(apex_application.g_user, user)
        where
            notif_id = p_notif_id;

        commit;
        p_resultado := 'SUCCESS';
        
        -- TODO: Notificar al creador sobre la respuesta        
    exception
        when others then
            rollback;
            p_resultado := 'ERROR: ' || sqlerrm;
    end responder_notificacion;
    --
    --------------------------------------------------------------------------------------------------------------
    -- 
    procedure relanzar_notificaciones is
        v_notificaciones_relanzadas number := 0;
        v_ahora                     timestamp := systimestamp;
    begin
        -- Buscar notificaciones que deben ser relanzadas
        for rec in (
            select
                notif_id,
                notif_frecuencia_minutos,
                notif_veces_relanzada,
                notif_max_relances,
                nvl(notif_fecha_ultimo_relance, notif_fecha_creacion) as ultima_fecha
            from
                drm_tnotificacion
            where
                    notif_relanzar = 'S'
                and notif_estatus in ( 'NO_VISTA', 'VISTA' )  -- No relanzar archivadas o redirigidas
                and notif_expirada = 'N'
                and ( notif_fecha_expiracion is null
                      or notif_fecha_expiracion > v_ahora )
                and (
                -- Primera vez (nunca relanzada)
                 notif_fecha_ultimo_relance is null
                      or 
                -- Ya pasó el tiempo de frecuencia
                       notif_fecha_ultimo_relance + interval '1' minute * notif_frecuencia_minutos <= v_ahora )
                and (
                -- Sin límite de relances
                 notif_max_relances is null
                      or
                -- Aún no alcanza el máximo
                       notif_veces_relanzada < notif_max_relances )
        ) loop
            -- Actualizar contador y fecha de último relance
            update drm_tnotificacion
            set
                notif_fecha_ultimo_relance = v_ahora,
                notif_veces_relanzada = notif_veces_relanzada + 1,
                updated = sysdate,
                updated_by = 'SISTEMA_RELANZAMIENTO'
            where
                notif_id = rec.notif_id;

            v_notificaciones_relanzadas := v_notificaciones_relanzadas + 1;
            
            -- TODO: Aquí iría el envío de push notification
            -- SP_ENVIAR_PUSH_NOTIFICATION(rec.notif_id);
        end loop;

        commit;
        
        -- Log del proceso
        dbms_output.put_line('Notificaciones relanzadas: ' || v_notificaciones_relanzadas);
    exception
        when others then
            rollback;
            dbms_output.put_line('ERROR en re-lanzamiento: ' || sqlerrm);
    end relanzar_notificaciones;
    --
    --------------------------------------------------------------------------------------------------------------
    --
    procedure limpiar_notificaciones_expiradas is
        v_notificaciones_expiradas number := 0;
    begin
        -- Marcar como expiradas las notificaciones que cumplieron su fecha de expiración
        update drm_tnotificacion
        set
            notif_expirada = 'S',
            notif_estatus = 'ARCHIVADA',
            notif_fecha_archivada = systimestamp,
            notif_relanzar = 'N',
            updated = sysdate,
            updated_by = 'SISTEMA_EXPIRACION'
        where
            notif_fecha_expiracion is not null
            and notif_fecha_expiracion <= systimestamp
            and notif_expirada = 'N';

        v_notificaciones_expiradas := sql%rowcount;
        commit;
        dbms_output.put_line('Notificaciones expiradas: ' || v_notificaciones_expiradas);
    exception
        when others then
            rollback;
            dbms_output.put_line('ERROR en limpieza de expiradas: ' || sqlerrm);
    end limpiar_notificaciones_expiradas;
    --
    --------------------------------------------------------------------------------------------------------------
    --
    procedure notificar_stock_bajo (
        p_invent_id number,
        p_cantidad  number
    ) as

        v_producto_id       number;
        v_producto_producto varchar2(200);
        v_sede_sede         varchar2(100);
        v_notif_id          number;
        v_resultado         varchar2;
        v_pagina_accion     number;
        v_accion_items      varchar2(200);
        cursor c_destinos is
        select
            usuario_id,
            usuario_usuario,
            usuario_nombre,
            usuario_email
        from
            drm_tusuario
        where
            drm_qsysapp.is_super_administrator(upper(usuario_usuario))
            or drm_qsysapp.is_depositario(upper(usuario_usuario))
            or drm_qsysapp.is_sub_gerente(upper(usuario_usuario));

    begin
        -- Obtenemos nombres para el mensaje
        select
            invent_tproducto,
            producto_producto,
            sede_sede
        into
            v_producto_id,
            v_producto_producto,
            v_sede_sede
        from
                 drm_tinvent
            join drm_tproducto on invent_tproducto = producto_id
            join drm_tsede on invent_tsede = sede_id
        where
            invent_id = p_invent_id;
        --
        for rec in c_destinos loop
            --
            case drm_qsysapp.user_rol(rec.usuario_id)
                when 12 then
                    v_pagina_accion := 603;
                    v_accion_items := 'P603_PRODUCTO_ID:' || to_char(v_producto_id);
                else
                    v_pagina_accion := 3;
                    v_accion_items := 'P3_PRODUCTO_ID:' || to_char(v_producto_id);
            end case;
            --
            crear_notificacion(
                -- Parámetros obligatorios
                p_usuario_destino    => rec.usuario_id  -- IN NUMBER,
                ,
                p_titulo             => '!!ATENCION!!'
                            || ' Stock Bajo: '
                            || v_producto_producto  -- IN VARCHAR2,
                            ,
                p_mensaje            => 'Sede '
                             || v_sede_sede
                             || ' tiene solo '
                             || p_cantidad
                             || ' unidades de '
                             || v_producto_producto
                             || '. Se requiere reposición.'  -- IN VARCHAR2,
                             ,
                p_usuario_creador    => 1 -- SELECT MAX(USUARIO_ID) FROM DRM_TUSUARIO WHERE USUARIO_TROL = 1  -- IN NUMBER,
                
                -- Parámetros opcionales con defaults
                ,
                p_tipo               => 'ALERTA'                -- IN VARCHAR2 DEFAULT 'INFORMACION',
                ,
                p_prioridad          => 'ALTA'                  -- IN VARCHAR2 DEFAULT 'NORMAL',
                ,
                p_categoria          => null                    -- IN VARCHAR2 DEFAULT NULL,
                ,
                p_rol_destino        => null                    -- IN NUMBER DEFAULT NULL,
                ,
                p_origen             => 'SISTEMA'                 -- IN VARCHAR2 DEFAULT 'MANUAL',
                ,
                p_proceso_origen     => 'NOTIFICAR_STOCK_BAJO'  -- IN VARCHAR2 DEFAULT NULL,
                
                -- Re-lanzamiento
                ,
                p_relanzar           => 'N'   -- IN VARCHAR2 DEFAULT 'N',
                ,
                p_frecuencia_minutos => null  -- IN NUMBER DEFAULT NULL,
                ,
                p_max_relances       => null  -- IN NUMBER DEFAULT NULL,
                
                -- Acciones
                ,
                p_accion_pagina      => v_pagina_accion      -- IN NUMBER DEFAULT NULL,           
                ,
                p_accion_items       => v_accion_items       -- IN VARCHAR2 DEFAULT NULL,
                ,
                p_accion_url         => null  -- IN VARCHAR2 DEFAULT NULL,
                ,
                p_requiere_respuesta => null  -- IN VARCHAR2 DEFAULT 'N',
                
                -- Adjunto
                ,
                p_adjunto_blob       => null  -- IN BLOB DEFAULT NULL,
                ,
                p_adjunto_nombre     => null  -- IN VARCHAR2 DEFAULT NULL,
                ,
                p_adjunto_mimetype   => null  -- IN VARCHAR2 DEFAULT NULL,
                
                -- Expiración
                ,
                p_fecha_expiracion   => null  -- IN TIMESTAMP DEFAULT NULL,
                
                -- Salida
                ,
                p_notif_id           => v_notif_id  -- OUT NUMBER,
                ,
                p_resultado          => v_resultado  -- OUT VARCHAR2
            );
            --
        end loop;

    end notificar_stock_bajo;
    --
    --------------------------------------------------------------------------------------------------------------
    --
    procedure notificar_venta_moto (
        p_ordendetalle_id number
    ) as

        v_producto_id       number;
        v_producto_producto varchar2(200);
        v_sede_sede         varchar2(100);
        v_vendedor          varchar2(100);
        v_placa             varchar2(20);
        v_orden_id          number;
        v_notif_id          number;
        v_resultado         varchar2;
        v_pagina_accion     number;
        v_accion_items      varchar2(200);
        cursor c_destinos is
        select
            usuario_id,
            usuario_usuario,
            usuario_nombre,
            usuario_email
        from
            drm_tusuario
        where
            drm_qsysapp.is_super_administrator(upper(usuario_usuario))
            or drm_qsysapp.is_depositario(upper(usuario_usuario))
            or drm_qsysapp.is_sub_gerente(upper(usuario_usuario))
            or drm_qsysapp.is_developer(upper(usuario_usuario))             -- Sólo para Test, quitar al regular Producción.
            ;

    begin
        -- Obtenemos nombres para el mensaje
        select
            producto_id,
            producto_producto,
            ordendetalle_placa,
            sede_sede,
            orden_tusuario,
            orden_id
        into
            v_producto_id,
            v_producto_producto,
            v_placa,
            v_sede_sede,
            v_vendedor,
            v_orden_id
        from
                 hao_tordendetalle
            join hao_torden on ordendetalle_torden = orden_id
            join hao_tproducto on ordendetalle_tproducto = producto_id
            join drm_tsede on ordendetalle_tsede = sede_id
        where
            ordendetalle_id = p_ordendetalle_id;
        --
        for rec in c_destinos loop
            --
            case drm_qsysapp.user_rol(rec.usuario_id)
                when 12 then
                    v_pagina_accion := 825;
                    v_accion_items := 'P825_ORDEN_ID:' || to_char(v_orden_id);
                else
                    v_pagina_accion := 825;
                    v_accion_items := 'P825_ORDEN_ID:' || to_char(v_orden_id);
            end case;
            --
            crear_notificacion(
                -- Parámetros obligatorios
                p_usuario_destino    => rec.usuario_id  -- IN NUMBER,
                ,
                p_titulo             => '!!INFORMACIÓN!!' || ' Unidad Moto Vendida: ',
                p_mensaje            => ' Se vendió unidad Moto: '
                             || v_producto_producto
                             || ', Placa: '
                             || v_placa
                             || 'en Sede '
                             || v_sede_sede
                             || ' quedando '
                             || ''
                             || ' disponibles .',
                p_usuario_creador    => 1 -- SELECT MAX(USUARIO_ID) FROM DRM_TUSUARIO WHERE USUARIO_TROL = 1  -- IN NUMBER,
                
                -- Parámetros opcionales con defaults
                ,
                p_tipo               => 'INFORMACION'                  -- IN VARCHAR2 DEFAULT 'INFORMACION',
                ,
                p_prioridad          => 'NORMAL'                       -- IN VARCHAR2 DEFAULT 'NORMAL',
                ,
                p_categoria          => null                           -- IN VARCHAR2 DEFAULT NULL,
                ,
                p_rol_destino        => null                           -- IN NUMBER DEFAULT NULL,
                ,
                p_origen             => 'SISTEMA'                      -- IN VARCHAR2 DEFAULT 'MANUAL',
                ,
                p_proceso_origen     => 'ORDEN DE VENTA MD HAOJIN'     -- IN VARCHAR2 DEFAULT NULL,
                
                -- Re-lanzamiento
                ,
                p_relanzar           => 'N'   -- IN VARCHAR2 DEFAULT 'N',
                ,
                p_frecuencia_minutos => null  -- IN NUMBER DEFAULT NULL,
                ,
                p_max_relances       => null  -- IN NUMBER DEFAULT NULL,
                
                -- Acciones
                ,
                p_accion_pagina      => v_pagina_accion      -- IN NUMBER DEFAULT NULL,           
                ,
                p_accion_items       => v_accion_items       -- IN VARCHAR2 DEFAULT NULL,
                ,
                p_accion_url         => null  -- IN VARCHAR2 DEFAULT NULL,
                ,
                p_requiere_respuesta => null  -- IN VARCHAR2 DEFAULT 'N',
                
                -- Adjunto
                ,
                p_adjunto_blob       => null  -- IN BLOB DEFAULT NULL,
                ,
                p_adjunto_nombre     => null  -- IN VARCHAR2 DEFAULT NULL,
                ,
                p_adjunto_mimetype   => null  -- IN VARCHAR2 DEFAULT NULL,
                
                -- Expiración
                ,
                p_fecha_expiracion   => null  -- IN TIMESTAMP DEFAULT NULL,
                
                -- Salida
                ,
                p_notif_id           => v_notif_id  -- OUT NUMBER,
                ,
                p_resultado          => v_resultado  -- OUT VARCHAR2
            );
            --
        end loop;

    end notificar_venta_moto;
    --
    --------------------------------------------------------------------------------------------------------------
    --
    procedure limpiar_notif_antiguas (
        p_dias_antiguedad in number default 90
    ) is
        v_notificaciones_eliminadas number := 0;
    begin
        -- Eliminar notificaciones archivadas con más de X días
        delete from drm_tnotificacion
        where
                notif_estatus = 'ARCHIVADA'
            and notif_fecha_archivada < sysdate - p_dias_antiguedad;

        v_notificaciones_eliminadas := sql%rowcount;
        commit;
        dbms_output.put_line('Notificaciones antiguas eliminadas: ' || v_notificaciones_eliminadas);
    exception
        when others then
            rollback;
            dbms_output.put_line('ERROR en limpieza de antiguas: ' || sqlerrm);
    end limpiar_notif_antiguas;
    --
    --------------------------------------------------------------------------------------------------------------
    --
    procedure enviar_resumen_diario is

        cursor c_gerentes is
        select
            u.usuario_id,
            u.usuario_nombre,
            u.usuario_email
        from
                 drm_tusuario u
            join drm_trol r on u.usuario_trol = r.rol_id
        where
            upper(r.rol_rol) like 'GERENTE%'
            and u.usuario_activo = 'S';

        v_count_pendientes number;
        v_count_urgentes   number;
        v_mensaje          clob;
    begin
        for rec in c_gerentes loop
            -- Contar notificaciones pendientes
            select
                count(*)
            into v_count_pendientes
            from
                drm_tnotificacion
            where
                    notif_tusuario_destino = rec.usuario_id
                and notif_estatus in ( 'NO_VISTA', 'VISTA' )
                and notif_expirada = 'N';
            
            -- Contar urgentes
            select
                count(*)
            into v_count_urgentes
            from
                drm_tnotificacion
            where
                    notif_tusuario_destino = rec.usuario_id
                and notif_estatus = 'NO_VISTA'
                and notif_prioridad = 'URGENTE'
                and notif_expirada = 'N';
            
            -- Si tiene notificaciones pendientes, enviar resumen
            if v_count_pendientes > 0 then
                v_mensaje := 'Estimado/a '
                             || rec.usuario_nombre
                             || ','
                             || chr(10)
                             || chr(10)
                             || 'Tiene '
                             || v_count_pendientes
                             || ' notificación(es) pendiente(s).'
                             || chr(10);

                if v_count_urgentes > 0 then
                    v_mensaje := v_mensaje
                                 || 'De las cuales '
                                 || v_count_urgentes
                                 || ' son URGENTES.'
                                 || chr(10);

                end if;

                v_mensaje := v_mensaje
                             || chr(10)
                             || 'Por favor, revise su módulo de notificaciones.';
                
                -- TODO: Aquí iría el envío de email
                -- APEX_MAIL.SEND(...);
                dbms_output.put_line('Resumen enviado a: ' || rec.usuario_nombre);
            end if;

        end loop;

        commit;
    exception
        when others then
            dbms_output.put_line('ERROR en envío de resumen: ' || sqlerrm);
    end enviar_resumen_diario;
    --
    --
    -- Procedimiento para generar resumen (Usado en Job JOB_RESUMEN_DIARIO_NOTIF)
    procedure enviar_push_notification (
        p_application_id in number    -- => :APP_ID
        ,
        p_user_name      in varchar2  -- => l_subscription.user_name,
        ,
        p_title          in varchar2  -- => '!!ATENCION!!',
        ,
        p_body           in varchar2  -- => 'Se jodi+o esta vaina...' 
    ) is
    begin
        null;
    end enviar_push_notification;
    --
    --------------------------------------------------------------------------------------------------------------
    --
    /*begin
    for l_subscription in ( 
        select distinct user_name
          from apex_appl_push_subscriptions
         where application_id = :APP_ID )
        loop
            apex_pwa.send_push_notification (
                p_application_id => :APP_ID,
                p_user_name      => l_subscription.user_name,
                p_title          => '!!ATENCION!!',
                p_body           => 'Probando Notificación...' );
        end loop;
    end;*/
end drm_qnotif;
/


-- sqlcl_snapshot {"hash":"8c6371b5384925435a38b52b674f33594beb0b98","type":"PACKAGE_BODY","name":"DRM_QNOTIF","schemaName":"WKSP_WSDOSRM","sxml":""}