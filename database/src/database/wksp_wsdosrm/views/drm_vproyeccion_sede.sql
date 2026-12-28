create or replace force editionable view wksp_wsdosrm.drm_vproyeccion_sede (
    sede_id,
    sede,
    cant_productos_distintos,
    total_unidades,
    total_costo_existencia,
    total_venta_existencia,
    ganancia_monto,
    margen_ganancia_pct,
    margen_sobre_costo_pct
) as
    select
        s.sede_id,
        s.sede_sede                                                                                                          as sede, 
        
       -- Cantidad de productos distintos con stock activo (> 0) 
        count(distinct
            case
                when nvl(i.invent_existencia, 0) > 0 then
                    i.invent_tproducto
            end
        )                                                                                                                    as cant_productos_distintos
        , 
 
       -- Total de unidades físicas 
        sum(nvl(i.invent_existencia, 0))                                                                                     as total_unidades
        , 
        
       -- Valor total del inventario a precio de costo 
        sum(nvl(i.invent_existencia, 0) * nvl(i.invent_pcosto, 0))                                                           as total_costo_existencia
        , 
        
       -- Valor total del inventario a precio de venta (PR1) 
        sum(nvl(i.invent_existencia, 0) * nvl(i.invent_pr1, 0))                                                              as total_venta_existencia
        , 
        
       -- Ganancia en monto (Venta Total - Costo Total) 
        sum(nvl(i.invent_existencia, 0) * nvl(i.invent_pr1, 0)) - sum(nvl(i.invent_existencia, 0) * nvl(i.invent_pcosto, 0)) as ganancia_monto
        , 
        
       -- Margen de ganancia porcentual respecto a la venta % (Margen Bruto) 
        round(
            case
                when sum(nvl(i.invent_existencia, 0) * nvl(i.invent_pr1, 0)) > 0 then
                    ((sum(nvl(i.invent_existencia, 0) * nvl(i.invent_pr1, 0)) - sum(nvl(i.invent_existencia, 0) * nvl(i.invent_pcosto
                    , 0))) / sum(nvl(i.invent_existencia, 0) * nvl(i.invent_pr1, 0))) * 100
                else
                    0
            end,
            2)                                                                                                             as margen_ganancia_pct
            , 
 
       -- Porcentaje de ganancia sobre el costo % (Markup) 
        round(
            case
                when sum(nvl(i.invent_existencia, 0) * nvl(i.invent_pcosto, 0)) > 0 then
                    ((sum(nvl(i.invent_existencia, 0) * nvl(i.invent_pr1, 0)) - sum(nvl(i.invent_existencia, 0) * nvl(i.invent_pcosto
                    , 0))) / sum(nvl(i.invent_existencia, 0) * nvl(i.invent_pcosto, 0))) * 100
                else
                    0
            end,
            2)                                                                                                             as margen_sobre_costo_pct
    from
             drm_tinvent i
        join drm_tsede s on i.invent_tsede = s.sede_id
    group by
        s.sede_id,
        s.sede_sede;


-- sqlcl_snapshot {"hash":"835dfb9645ac5da2c5dd002bbe0bb9dd6942f3c2","type":"VIEW","name":"DRM_VPROYECCION_SEDE","schemaName":"WKSP_WSDOSRM","sxml":""}