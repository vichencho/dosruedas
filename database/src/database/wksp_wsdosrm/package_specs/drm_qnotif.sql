create or replace package wksp_wsdosrm.drm_qnotif as 
    -- 
    -- Procedimiento Principal: Crear Notificación 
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
    ); 
    -- 
    function validar_archivo_notificacion (
        p_nombre_archivo varchar2,
        p_tamanio_bytes  number,
        p_mimetype       varchar2
    ) return varchar2; 
    -- 
    -- Procedimiento: Marcar como Vista 
    procedure marcar_notificacion_vista (
        p_notif_id   in number,
        p_usuario_id in number,
        p_resultado  out varchar2
    ); 
    -- 
    -- Procedimiento: Redirigir Notificación (Solo Gerentes) 
    procedure redirigir_notificacion (
        p_notif_id         in number,
        p_usuario_gerente  in number,
        p_usuario_destino  in number,
        p_nota_redireccion in varchar2 default null,
        p_nueva_notif_id   out number,
        p_resultado        out varchar2
    ); 
    -- 
    -- Procedimiento: Archivar Notificación 
    procedure archivar_notificacion (
        p_notif_id   in number,
        p_usuario_id in number,
        p_resultado  out varchar2
    ); 
    -- 
    -- Procedimiento: Responder Notificación 
    procedure responder_notificacion (
        p_notif_id   in number,
        p_usuario_id in number,
        p_respuesta  in varchar2,
        p_resultado  out varchar2
    ); 
    -- 
    -- Procedimiento: Re-lanzar Notificaciones Pendientes (Para Job) 
    procedure relanzar_notificaciones; 
    -- 
    -- Procedimiento: Limpiar Notificaciones Expiradas 
    procedure limpiar_notificaciones_expiradas; 
    -- 
    -- Procedimiento: Enviar Notificación Stock Bajo 
    procedure notificar_stock_bajo (
        p_invent_id number,
        p_cantidad  number
    ); 
    -- 
    -- Procedimiento: Enviar Notificación Se vendió Moto 
    procedure notificar_venta_moto (
        p_ordendetalle_id number
    );  
    -- 
    -- Procedimiento usado en JOB para Limpieza de Notificaciones Antiguas (Mantenimiento) 
    -- El job limpia notificaciones archivadas mayores a 90 días (opcional, para no acumular datos históricos) 
    procedure limpiar_notif_antiguas (
        p_dias_antiguedad in number default 90
    ); 
    -- 
    -- Procedimiento para generar resumen (Usado en Job JOB_RESUMEN_DIARIO_NOTIF) 
    procedure enviar_resumen_diario; 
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
    ); 
    -- 
end drm_qnotif;
/


-- sqlcl_snapshot {"hash":"e23b7a5349709404fb4ca998877682dd26209a2c","type":"PACKAGE_SPEC","name":"DRM_QNOTIF","schemaName":"WKSP_WSDOSRM","sxml":""}