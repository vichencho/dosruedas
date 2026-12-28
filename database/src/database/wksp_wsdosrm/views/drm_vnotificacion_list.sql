create or replace force editionable view wksp_wsdosrm.drm_vnotificacion_list (
    notif_id,
    notif_tipo,
    notif_prioridad,
    notif_categoria,
    notif_titulo,
    notif_mensaje,
    notif_mensaje_corto,
    notif_estatus,
    notif_fecha_creacion,
    notif_fecha_vista,
    notif_fecha_archivada,
    notif_tusuario_destino,
    destino_nombre,
    destino_email,
    destino_rol,
    notif_tusuario_creador,
    creador_nombre,
    creador_email,
    notif_origen,
    notif_proceso_origen,
    notif_redirigida,
    notif_tusuario_redirigida_a,
    redirigida_a_nombre,
    notif_fecha_redirigida,
    notif_nota_redireccion,
    notif_notif_original,
    notif_relanzar,
    notif_frecuencia_minutos,
    notif_fecha_ultimo_relance,
    notif_veces_relanzada,
    notif_max_relances,
    relances_restantes,
    notif_accion_url,
    notif_accion_pagina,
    notif_accion_items,
    notif_requiere_respuesta,
    notif_respuesta,
    notif_fecha_respuesta,
    tiene_adjunto,
    notif_adjunto_nombre,
    notif_adjunto_mimetype,
    notif_adjunto_tamanio,
    adjunto_tamanio_kb,
    adjunto_tamanio_mb,
    notif_adjunto_fecha_carga,
    notif_adjunto_cargado_por,
    adjunto_icono,
    adjunto_tipo_descripcion,
    notif_push_enviada,
    notif_push_fecha_envio,
    notif_push_error,
    notif_fecha_expiracion,
    notif_expirada,
    horas_para_expirar,
    created,
    created_by,
    updated,
    updated_by,
    color_prioridad,
    color_estatus,
    icono_tipo,
    estatus_texto,
    tiempo_transcurrido,
    accion_url_completa,
    es_no_vista,
    pendiente_respuesta,
    esta_expirada,
    puede_relanzar
) as
    select   
    -- Datos principales de la notificación  
        n.notif_id,
        n.notif_tipo,
        n.notif_prioridad,
        n.notif_categoria,
        n.notif_titulo,
        n.notif_mensaje,
        n.notif_mensaje_corto,
        n.notif_estatus,
        n.notif_fecha_creacion,
        n.notif_fecha_vista,
        n.notif_fecha_archivada,  
      
    -- Destinatario  
        n.notif_tusuario_destino,
        u_destino.usuario_nombre                                                 as destino_nombre,
        u_destino.usuario_email                                                  as destino_email,
        r_destino.rol_rol                                                        as destino_rol,  
      
    -- Creador  
        n.notif_tusuario_creador,
        decode(n.notif_tusuario_creador, 1, 'SISTEMA', u_creador.usuario_nombre) as creador_nombre,
        u_creador.usuario_email                                                  as creador_email,
        n.notif_origen,
        n.notif_proceso_origen,  
      
    -- Redirección  
        n.notif_redirigida,
        n.notif_tusuario_redirigida_a,
        u_redirigida.usuario_nombre                                              as redirigida_a_nombre,
        n.notif_fecha_redirigida,
        n.notif_nota_redireccion,
        n.notif_notif_original,  
      
    -- Re-lanzamiento  
        n.notif_relanzar,
        n.notif_frecuencia_minutos,
        n.notif_fecha_ultimo_relance,
        n.notif_veces_relanzada,
        n.notif_max_relances,
        case
            when n.notif_relanzar = 'S'
                 and n.notif_max_relances is not null then
                n.notif_max_relances - n.notif_veces_relanzada
            else
                null
        end                                                                      as relances_restantes,  
      
    -- Acciones  
        n.notif_accion_url,
        n.notif_accion_pagina,
        n.notif_accion_items,
        n.notif_requiere_respuesta,
        n.notif_respuesta,
        n.notif_fecha_respuesta,  
      
    -- Adjunto (SIN el BLOB)  
        case
            when n.notif_adjunto is not null then
                'S'
            else
                'N'
        end                                                                      as tiene_adjunto,
        n.notif_adjunto_nombre,
        n.notif_adjunto_mimetype,
        n.notif_adjunto_tamanio,
        round(n.notif_adjunto_tamanio / 1024, 2)                                 as adjunto_tamanio_kb,
        round(n.notif_adjunto_tamanio / 1024 / 1024, 2)                          as adjunto_tamanio_mb,
        n.notif_adjunto_fecha_carga,
        n.notif_adjunto_cargado_por,
        coalesce(ta.tipo_icono, 'fa-file')                                       as adjunto_icono,
        ta.tipo_descripcion                                                      as adjunto_tipo_descripcion,  
      
    -- Push notifications  
        n.notif_push_enviada,
        n.notif_push_fecha_envio,
        n.notif_push_error,  
      
    -- Expiración (CORREGIDO)  
        n.notif_fecha_expiracion,
        n.notif_expirada,
        case
            when n.notif_fecha_expiracion is not null then
                round((cast(n.notif_fecha_expiracion as date) - sysdate) * 24, 1)
            else
                null
        end                                                                      as horas_para_expirar,  
      
    -- Auditoría  
        n.created,
        n.created_by,
        n.updated,
        n.updated_by,  
      
    -- Campos calculados para UI  
        case n.notif_prioridad
            when 'URGENTE' then
                'u-color-2'
            when 'ALTA'    then
                'u-color-12'
            when 'NORMAL'  then
                'u-color-1'
            when 'BAJA'    then
                'u-color-22'
            else
                'u-color-1'
        end                                                                      as color_prioridad,
        case n.notif_estatus
            when 'NO_VISTA'   then
                'u-color-2'
            when 'VISTA'      then
                'u-color-12'
            when 'REDIRIGIDA' then
                'u-color-9'
            when 'ARCHIVADA'  then
                'u-color-22'
            else
                'u-color-1'
        end                                                                      as color_estatus,
        case n.notif_tipo
            when 'ALERTA'       then
                'fa-exclamation-triangle'
            when 'INFORMACION'  then
                'fa-info-circle'
            when 'TAREA'        then
                'fa-tasks'
            when 'APROBACION'   then
                'fa-check-circle'
            when 'RECORDATORIO' then
                'fa-bell'
            else
                'fa-envelope'
        end                                                                      as icono_tipo,
        case n.notif_estatus
            when 'NO_VISTA'   then
                'No Vista'
            when 'VISTA'      then
                'Vista'
            when 'REDIRIGIDA' then
                'Redirigida'
            when 'ARCHIVADA'  then
                'Archivada'
            else
                n.notif_estatus
        end                                                                      as estatus_texto,  
      
    -- Tiempo transcurrido (CORREGIDO)  
        case
            when ( sysdate - cast(n.notif_fecha_creacion as date) ) < 1 / 24 then
                'Hace '
                || round((sysdate - cast(n.notif_fecha_creacion as date)) * 24 * 60)
                || ' min'
            when ( sysdate - cast(n.notif_fecha_creacion as date) ) < 1      then
                'Hace '
                || round((sysdate - cast(n.notif_fecha_creacion as date)) * 24, 1)
                || ' hrs'
            when ( sysdate - cast(n.notif_fecha_creacion as date) ) < 7      then
                'Hace '
                || round(sysdate - cast(n.notif_fecha_creacion as date))
                || ' días'
            else
                to_char(n.notif_fecha_creacion, 'DD/MM/YYYY')
        end                                                                      as tiempo_transcurrido,  
      
    -- URL completa para acción  
        case
            when n.notif_accion_url is not null then
                n.notif_accion_url
            when n.notif_accion_pagina is not null then
                'f?p=&APP_ID.:'
                || n.notif_accion_pagina
                || ':&APP_SESSION.'
                ||
                case
                    when n.notif_accion_items is not null then
                            ':::'
                            || n.notif_accion_pagina
                            || ':'
                            || n.notif_accion_items
                    else
                        ''
                end
            else
                null
        end                                                                      as accion_url_completa,   
/*  
    CASE   
        WHEN n.notif_accion_url IS NOT NULL THEN   
            n.notif_accion_url  
        WHEN n.notif_accion_pagina IS NOT NULL THEN  
            APEX_PAGE.GET_URL (  
                        p_page   => n.notif_accion_pagina,  
                        p_items  => SUBSTR(n.notif_accion_items, 1, (INSTR(n.notif_accion_items, ':')) - 1),  
                        p_values => SUBSTR(n.notif_accion_items, (INSTR(n.notif_accion_items, ':')) + 1),  
                        p_clear_cache => '18'  
                     )  
        ELSE NULL  
    END AS accion_url_completa,  
*/      
    -- Indicadores booleanos  
        case
            when n.notif_estatus = 'NO_VISTA' then
                'S'
            else
                'N'
        end                                                                      as es_no_vista,
        case
            when n.notif_requiere_respuesta = 'S'
                 and n.notif_respuesta is null then
                'S'
            else
                'N'
        end                                                                      as pendiente_respuesta,
        case
            when n.notif_expirada = 'S'
                 or ( n.notif_fecha_expiracion is not null
                      and n.notif_fecha_expiracion <= systimestamp ) then
                'S'
            else
                'N'
        end                                                                      as esta_expirada,
        case
            when n.notif_relanzar = 'S'
                 and ( n.notif_max_relances is null
                       or n.notif_veces_relanzada < n.notif_max_relances ) then
                'S'
            else
                'N'
        end                                                                      as puede_relanzar
    from
        drm_tnotificacion        n
        left join drm_tusuario             u_destino on n.notif_tusuario_destino = u_destino.usuario_id
        left join drm_trol                 r_destino on u_destino.usuario_trol = r_destino.rol_id
        left join drm_tusuario             u_creador on n.notif_tusuario_creador = u_creador.usuario_id
        left join drm_tusuario             u_redirigida on n.notif_tusuario_redirigida_a = u_redirigida.usuario_id
        left join drm_tnotif_tipos_archivo ta on ta.tipo_mimetype = n.notif_adjunto_mimetype;


-- sqlcl_snapshot {"hash":"a0d15b0513cea48f127759cb11bc397fb045a563","type":"VIEW","name":"DRM_VNOTIFICACION_LIST","schemaName":"WKSP_WSDOSRM","sxml":""}