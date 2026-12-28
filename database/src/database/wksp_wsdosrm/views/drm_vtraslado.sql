create or replace force editionable view wksp_wsdosrm.drm_vtraslado (
    traslado_id,
    traslado_tclasemov,
    tinvent_env_id,
    tinvent_rec_id,
    traslado_cantidad,
    tusuario_sol_id,
    usuario_solicita,
    usuario_usuario_sol,
    tusuario_env_id,
    usuario_envia,
    usuario_usuario_env,
    tusuario_rec_id,
    usuario_recibe,
    usuario_usuario_rec,
    fecha_solicitado,
    fecha_enviado,
    fecha_recibido,
    observacion_solicitud,
    observacion_enviado,
    observacion_recibido,
    producto_id,
    producto,
    producto_tmarca,
    producto_tcategoria,
    invent_env_id,
    existencia_env,
    disponibilidad_env,
    sede_env_id,
    sede_envia,
    sigla_envia,
    invent_rec_id,
    existencia_rec,
    disponibilidad_rec,
    sede_rec_id,
    sede_solicita,
    sigla_solicita,
    estatus,
    accion,
    created,
    created_by,
    updated,
    updated_by
) as
    select    
    -- IDs principales   
        t.traslado_id,
        t.traslado_tclasemov,
        t.traslado_tinvent_env                                                                                           as tinvent_env_id
        ,
        t.traslado_tinvent_rec                                                                                           as tinvent_rec_id
        ,
        t.traslado_cantidad,   
       
    -- Usuario que solicita   
        t.traslado_tusuario_sol                                                                                          as tusuario_sol_id
        ,
        us.usuario_nombre                                                                                                as usuario_solicita
        ,
        us.usuario_usuario                                                                                               as usuario_usuario_sol
        ,   
       
    -- Usuario que envía   
        t.traslado_tusuario_env                                                                                          as tusuario_env_id
        ,
        ue.usuario_nombre                                                                                                as usuario_envia
        ,
        us.usuario_usuario                                                                                               as usuario_usuario_env
        ,   
       
    -- Usuario que recibe   
        t.traslado_tusuario_rec                                                                                          as tusuario_rec_id
        ,
        ur.usuario_nombre                                                                                                as usuario_recibe
        ,
        us.usuario_usuario                                                                                               as usuario_usuario_rec
        ,   
       
    -- Fechas   
        t.traslado_fecha_sol                                                                                             as fecha_solicitado
        ,
        t.traslado_fecha_env                                                                                             as fecha_enviado
        ,
        t.traslado_fecha_rec                                                                                             as fecha_recibido
        ,   
       
    -- Observaciones   
        t.traslado_observacion_sol                                                                                       as observacion_solicitud
        ,
        t.traslado_observacion_env                                                                                       as observacion_enviado
        ,
        t.traslado_observacion_rec                                                                                       as observacion_recibido
        ,   
       
    -- Información del Producto   
        p.producto_id,
        p.producto_producto                                                                                              as producto,
        p.producto_tmarca,
        p.producto_tcategoria,   
       
    -- Información Inventario Origen (Envía)   
        ie.invent_id                                                                                                     as invent_env_id
        ,
        ie.invent_existencia                                                                                             as existencia_env
        ,
        ie.invent_existencia - ( nvl(ie.invent_enventa, 0) + nvl(ie.invent_apartado, 0) + nvl(ie.invent_entraslado, 0) ) as disponibilidad_env
        ,
        ie.invent_tsede                                                                                                  as sede_env_id
        ,
        se.sede_sede                                                                                                     as sede_envia
        ,
        se.sede_sigla                                                                                                    as sigla_envia
        ,   
       
    -- Información Inventario Destino (Recibe/Solicita)   
        ir.invent_id                                                                                                     as invent_rec_id
        ,
        ir.invent_existencia                                                                                             as existencia_rec
        ,
        ir.invent_existencia - ( nvl(ir.invent_enventa, 0) + nvl(ir.invent_apartado, 0) + nvl(ir.invent_entraslado, 0) ) as disponibilidad_rec
        ,
        ir.invent_tsede                                                                                                  as sede_rec_id
        ,
        sr.sede_sede                                                                                                     as sede_solicita
        ,
        sr.sede_sigla                                                                                                    as sigla_solicita
        ,   
       
    -- Estado y Acción (calculados)   
        case
            when t.traslado_fecha_rec is not null then
                'Completado'
            when t.traslado_fecha_env is not null then
                'En Tránsito'
            when t.traslado_fecha_sol is not null then
                'Esperando Envío'
            else
                'Pendiente'
        end                                                                                                              as estatus,
        case
            when t.traslado_fecha_rec is not null then
                'Ver'
            when t.traslado_fecha_env is not null then
                'Recibir'
            when t.traslado_fecha_sol is not null then
                'Enviar'
            else
                'Solicitar'
        end                                                                                                              as accion,   
       
    -- Auditoría   
        t.created,
        t.created_by,
        t.updated,
        t.updated_by
    from
             drm_ttraslado t   
   
-- Inventario Origen (quien solicita/envía)   
        inner join drm_tinvent   ie on t.traslado_tinvent_env = ie.invent_id
        inner join drm_tsede     se on ie.invent_tsede = se.sede_id   
   
-- Inventario Destino (quien recibe)   
        inner join drm_tinvent   ir on t.traslado_tinvent_rec = ir.invent_id
        inner join drm_tsede     sr on ir.invent_tsede = sr.sede_id   
   
-- Producto   
        inner join drm_tproducto p on ie.invent_tproducto = p.producto_id   
   
-- Usuarios   
        left join drm_tusuario  us on t.traslado_tusuario_sol = us.usuario_id
        left join drm_tusuario  ue on t.traslado_tusuario_env = ue.usuario_id
        left join drm_tusuario  ur on t.traslado_tusuario_rec = ur.usuario_id;


-- sqlcl_snapshot {"hash":"1d3602f890b9108dbe9c666e0381efb66ef57ccf","type":"VIEW","name":"DRM_VTRASLADO","schemaName":"WKSP_WSDOSRM","sxml":""}