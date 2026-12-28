create or replace force editionable view wksp_wsdosrm.drm_vproducto_historialventas (
    producto_id,
    producto_producto,
    orden_fecha,
    orden_id,
    sede_id,
    sede_sede,
    usuario_id,
    usuario_usuario,
    ordeninvent_cantidad,
    ordeninvent_quedaron
) as
    select
        p.producto_id,
        p.producto_producto,
        o.orden_fecha,
        o.orden_id,
        s.sede_id,
        s.sede_sede,
        u.usuario_id,
        u.usuario_usuario,
        oi.ordeninvent_cantidad,
        oi.ordeninvent_quedaron
    from
             drm_tordeninvent oi
        join drm_torden    o on oi.ordeninvent_torden = o.orden_id
        join drm_tinvent   i on oi.ordeninvent_tinvent = i.invent_id
        join drm_tproducto p on i.invent_tproducto = p.producto_id
        join drm_tsede     s on o.orden_tsede = s.sede_id
        join drm_tusuario  u on o.orden_tusuario = u.usuario_id;


-- sqlcl_snapshot {"hash":"ee47d534b77334e508d5f8856731e5de876b2c3b","type":"VIEW","name":"DRM_VPRODUCTO_HISTORIALVENTAS","schemaName":"WKSP_WSDOSRM","sxml":""}