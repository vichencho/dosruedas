comment on table wksp_wsdosrm.drm_vinvent_monitor is
    'Vista completa de productos por sede con información de inventario y ventas';

comment on column wksp_wsdosrm.drm_vinvent_monitor.conteo_ventas is
    'Hits o número de órdenes de venta (COUNT) que tiene el producto en la tabla drm_tordeninvent (detalle de órdenes). Nulo si no existe el registro asociado en drm_tinvent y Cero (0) si existiendo registro asociado a la tabla drm_tinvent (invent_tproducto y invent_tsede) no existe registro asociado a drm_tordeninvent (ordeninvnt_tinvent)'
    ;

comment on column wksp_wsdosrm.drm_vinvent_monitor.invent_existencia is
    'Existencia del producto en Inventario (Nulo si no existe el registro asociado en drm_tinvent)';

comment on column wksp_wsdosrm.drm_vinvent_monitor.invent_id is
    'ID tabla inventario';

comment on column wksp_wsdosrm.drm_vinvent_monitor.invent_pcosto is
    'Precio de Costo del producto (Nulo si no existe el registro asociado en drm_tinvent)';

comment on column wksp_wsdosrm.drm_vinvent_monitor.invent_pr1 is
    'Precio de Venta del producto (Nulo si no existe el registro asociado en drm_tinvent)';

comment on column wksp_wsdosrm.drm_vinvent_monitor.producto_id is
    'ID del producto';

comment on column wksp_wsdosrm.drm_vinvent_monitor.producto_producto is
    'Descripción del producto';

comment on column wksp_wsdosrm.drm_vinvent_monitor.sede_id is
    'ID de Sede (Independientemente si existe o no el registro asociado en drm_tinvent)';

comment on column wksp_wsdosrm.drm_vinvent_monitor.sede_sede is
    'Nombre de la Sede';


-- sqlcl_snapshot {"hash":"75abcd1aef6731672f2fca3f7f30435508adb7c6","type":"COMMENT","name":"DRM_VINVENT_MONITOR","schemaName":"wksp_wsdosrm","sxml":""}