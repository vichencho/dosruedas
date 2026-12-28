create or replace force editionable view wksp_wsdosrm.drm_vsalidaproductos_sedes (
    sede_id,
    sede_sede,
    producto_id,
    producto_producto,
    invent_pcosto,
    precio_normal,
    invent_existencia,
    invent_id,
    salida_hoy,
    salida_ultimos_7_dias,
    salida_ultimos_15_dias,
    salida_ultimos_30_dias,
    salida_ultimos_90_dias
) as
    select   
    -- Campos maestros  
        s.sede_id,
        s.sede_sede,
        p.producto_id,
        p.producto_producto,
        i.invent_pcosto,
        i.invent_pr1 precio_normal,
        i.invent_existencia,
        i.invent_id,  
      
    -- Sumatorias Netas (Ventas - Devoluciones) filtradas por estatus 'ACTIVA'  
        sum(
            case
                when to_char(o.created, 'YYYYMM') = to_char(localtimestamp, 'YYYYMM') 
       -- WHEN TO_DATE(o.CREATED, 'YYYYMMDD') + 0.99999 >= TO_DATE(sysdate, 'YYYYMMDD')  
       -- WHEN trunc(o.CREATED) = trunc(sysdate)  
                 then
                    (od.ordeninvent_cantidad - nvl(nc.notacreoinvent_cantidad, 0))
                else
                    0
            end
        )            as salida_hoy,
        sum(
            case
                when o.created >= trunc(sysdate) - 7 then
                    (od.ordeninvent_cantidad - nvl(nc.notacreoinvent_cantidad, 0))
                else
                    0
            end
        )            as salida_ultimos_7_dias,
        sum(
            case
                when o.created >= trunc(sysdate) - 15 then
                    (od.ordeninvent_cantidad - nvl(nc.notacreoinvent_cantidad, 0))
                else
                    0
            end
        )            as salida_ultimos_15_dias,
        sum(
            case
                when o.created >= trunc(sysdate) - 30 then
                    (od.ordeninvent_cantidad - nvl(nc.notacreoinvent_cantidad, 0))
                else
                    0
            end
        )            as salida_ultimos_30_dias,
        sum(
            case
                when o.created >= trunc(sysdate) - 90 then
                    (od.ordeninvent_cantidad - nvl(nc.notacreoinvent_cantidad, 0))
                else
                    0
            end
        )            as salida_ultimos_90_dias
    from
             drm_tinvent i
        inner join drm_tsede           s on i.invent_tsede = s.sede_id
        inner join drm_tproducto       p on i.invent_tproducto = p.producto_id  
-- Detalle de la orden  
        left join drm_tordeninvent    od on i.invent_id = od.ordeninvent_tinvent  
-- Cabecera para validar estatus  
        left join drm_torden          o on od.ordeninvent_torden = o.orden_id
                                  and o.orden_status = 'ACTIVA'  
-- Notas de Crédito (Devoluciones) relacionadas al detalle de la orden  
        left join drm_tnotacreoinvent nc on od.ordeninvent_id = nc.notacreoinvent_tordeninvent
    group by
        s.sede_id,
        s.sede_sede,
        p.producto_id,
        p.producto_producto,
        i.invent_pcosto,
        i.invent_pr1,
        i.invent_existencia,
        invent_id;


-- sqlcl_snapshot {"hash":"eda1700454b0c31b0ec0a334e40a7bf792f2bb38","type":"VIEW","name":"DRM_VSALIDAPRODUCTOS_SEDES","schemaName":"WKSP_WSDOSRM","sxml":""}