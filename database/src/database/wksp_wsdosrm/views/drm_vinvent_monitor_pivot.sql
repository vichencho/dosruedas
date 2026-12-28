create or replace force editionable view wksp_wsdosrm.drm_vinvent_monitor_pivot (
    producto_id,
    producto_producto,
    invent_id_vr,
    invent_pcosto_vr,
    invent_pr1_vr,
    invent_existencia_vr,
    conteo_ventas_vr,
    invent_id_la,
    invent_pcosto_la,
    invent_pr1_la,
    invent_existencia_la,
    conteo_ventas_la,
    invent_id_lv,
    invent_pcosto_lv,
    invent_pr1_lv,
    invent_existencia_lv,
    conteo_ventas_lv,
    invent_id_ee,
    invent_pcosto_ee,
    invent_pr1_ee,
    invent_existencia_ee,
    conteo_ventas_ee
) as
    select
        producto_id,
        producto_producto,
        max(
            case
                when sede_id = 1 then
                    invent_id
            end
        ) as invent_id_vr,
        max(
            case
                when sede_id = 1 then
                    invent_pcosto
            end
        ) as invent_pcosto_vr,
        max(
            case
                when sede_id = 1 then
                    invent_pr1
            end
        ) as invent_pr1_vr,
        max(
            case
                when sede_id = 1 then
                    invent_existencia
            end
        ) as invent_existencia_vr,
        max(
            case
                when sede_id = 1 then
                    conteo_ventas
            end
        ) as conteo_ventas_vr,
        max(
            case
                when sede_id = 2 then
                    invent_id
            end
        ) as invent_id_la,
        max(
            case
                when sede_id = 2 then
                    invent_pcosto
            end
        ) as invent_pcosto_la,
        max(
            case
                when sede_id = 2 then
                    invent_pr1
            end
        ) as invent_pr1_la,
        max(
            case
                when sede_id = 2 then
                    invent_existencia
            end
        ) as invent_existencia_la,
        max(
            case
                when sede_id = 2 then
                    conteo_ventas
            end
        ) as conteo_ventas_la,
        max(
            case
                when sede_id = 3 then
                    invent_id
            end
        ) as invent_id_lv,
        max(
            case
                when sede_id = 3 then
                    invent_pcosto
            end
        ) as invent_pcosto_lv,
        max(
            case
                when sede_id = 3 then
                    invent_pr1
            end
        ) as invent_pr1_lv,
        max(
            case
                when sede_id = 3 then
                    invent_existencia
            end
        ) as invent_existencia_lv,
        max(
            case
                when sede_id = 3 then
                    conteo_ventas
            end
        ) as conteo_ventas_lv,
        max(
            case
                when sede_id = 4 then
                    invent_id
            end
        ) as invent_id_ee,
        max(
            case
                when sede_id = 4 then
                    invent_pcosto
            end
        ) as invent_pcosto_ee,
        max(
            case
                when sede_id = 4 then
                    invent_pr1
            end
        ) as invent_pr1_ee,
        max(
            case
                when sede_id = 4 then
                    invent_existencia
            end
        ) as invent_existencia_ee,
        max(
            case
                when sede_id = 4 then
                    conteo_ventas
            end
        ) as conteo_ventas_ee
    from
        drm_vinvent_monitor
    group by
        producto_id,
        producto_producto
    order by
        producto_id;


-- sqlcl_snapshot {"hash":"03176602ccf101f8544279ee9af7dc6906ffa010","type":"VIEW","name":"DRM_VINVENT_MONITOR_PIVOT","schemaName":"WKSP_WSDOSRM","sxml":""}