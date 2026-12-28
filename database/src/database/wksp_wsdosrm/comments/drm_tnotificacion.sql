comment on table wksp_wsdosrm.drm_tnotificacion is
    'Tabla de notificaciones para gerentes y subgerentes con soporte para PWA push notifications y adjuntos';

comment on column wksp_wsdosrm.drm_tnotificacion.notif_adjunto is
    'Archivo adjunto en formato BLOB (PDF, Excel, Word, TXT, imágenes)';

comment on column wksp_wsdosrm.drm_tnotificacion.notif_adjunto_cargado_por is
    'Usuario que cargó el archivo adjunto (puede ser diferente al creador si se agrega después)';

comment on column wksp_wsdosrm.drm_tnotificacion.notif_adjunto_charset is
    'Conjunto de caracteres del archivo (principalmente para archivos de texto: UTF-8, ISO-8859-1, etc)';

comment on column wksp_wsdosrm.drm_tnotificacion.notif_adjunto_fecha_carga is
    'Fecha y hora cuando se cargó el archivo adjunto';

comment on column wksp_wsdosrm.drm_tnotificacion.notif_adjunto_mimetype is
    'Tipo MIME del archivo. Ejemplos: application/pdf, application/vnd.openxmlformats-officedocument.spreadsheetml.sheet (Excel), text/plain'
    ;

comment on column wksp_wsdosrm.drm_tnotificacion.notif_adjunto_nombre is
    'Nombre original del archivo adjunto con extensión (ej: reporte_ventas.pdf)';

comment on column wksp_wsdosrm.drm_tnotificacion.notif_adjunto_tamanio is
    'Tamaño del archivo adjunto en bytes (para validar límites y mostrar al usuario)';


-- sqlcl_snapshot {"hash":"9094bdbaab7b8c31544c22eebf48e873e39b36cf","type":"COMMENT","name":"DRM_TNOTIFICACION","schemaName":"wksp_wsdosrm","sxml":""}