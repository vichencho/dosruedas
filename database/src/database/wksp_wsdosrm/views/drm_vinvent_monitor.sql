create or replace force editionable view wksp_wsdosrm.drm_vinvent_monitor (
    producto_id,
    producto_producto,
    sede_id,
    sede_sede,
    invent_id,
    invent_pcosto,
    invent_pr1,
    invent_existencia,
    conteo_ventas
) as
    select
        p.producto_id       as producto_id,
        p.producto_producto as producto_producto,
        s.sede_id           as sede_id,
        s.sede_sede         as sede_sede,
        i.invent_id         as invent_id,
        i.invent_pcosto     as invent_pcosto,
        i.invent_pr1        as invent_pr1,
        i.invent_existencia as invent_existencia,
        case
            when i.invent_id is null then
                null
            else
                nvl(v.conteo_ventas, 0)
        end                 as conteo_ventas
    from
             drm_tproducto p
        cross join drm_tsede   s
        left join drm_tinvent i on p.producto_id = i.invent_tproducto
                                   and s.sede_id = i.invent_tsede
        left join (
            select
                ordeninvent_tinvent,
                count(distinct ordeninvent_torden) as conteo_ventas
            from
                drm_tordeninvent
            group by
                ordeninvent_tinvent
        )           v on i.invent_id = v.ordeninvent_tinvent
    where
        s.sede_id not in ( 0, 999 );


-- sqlcl_snapshot {"hash":"88febb7949e9f88dee5ba43de8e9245dd635e3f1","type":"VIEW","name":"DRM_VINVENT_MONITOR","schemaName":"WKSP_WSDOSRM","sxml":""}