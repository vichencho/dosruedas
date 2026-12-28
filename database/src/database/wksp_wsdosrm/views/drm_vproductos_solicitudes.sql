create or replace force editionable view wksp_wsdosrm.drm_vproductos_solicitudes (
    fallainvent_id,
    fallainvent_tinvent,
    tipo_solicitud,
    producto,
    fecha_hora_solicitud,
    sede_solicitante,
    usuario_solicitante,
    existencia,
    existencia_otras_sedes
) as
    select
        f.fallainvent_id,
        f.fallainvent_tinvent,
        case
            when f.fallainvent_tinvent is not null then
                'REPOSICION'
            else
                'ADQUISICION'
        end                        as tipo_solicitud,
        case
            when f.fallainvent_tinvent is not null then
                p.producto_producto
            else
                f.fallainvent_obs
        end                        as producto,
        f.fallainvent_timestamp    as fecha_hora_solicitud,
        s.sede_sede                as sede_solicitante,
        f.fallainvent_usuario      as usuario_solicitante,
        f.fallainvent_exis         as existencia,
        f.fallainvent_exisotrasede as existencia_otras_sedes
    from
        drm_tfallainvent f
        left join drm_tinvent      i on f.fallainvent_tinvent = i.invent_id
        left join drm_tproducto    p on i.invent_tproducto = p.producto_id
        left join drm_tsede        s on i.invent_tsede = s.sede_id;


-- sqlcl_snapshot {"hash":"bdee545591ab0f2580423be616917c7411c31bf4","type":"VIEW","name":"DRM_VPRODUCTOS_SOLICITUDES","schemaName":"WKSP_WSDOSRM","sxml":""}