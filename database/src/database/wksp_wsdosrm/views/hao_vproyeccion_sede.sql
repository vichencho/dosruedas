create or replace force editionable view wksp_wsdosrm.hao_vproyeccion_sede (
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
    with producto_despivotado as (
        select
            p.producto_id,
            p.producto_pcosto,
            p.producto_pnormal as producto_pr1,
            1                  as sede_id,
            hao_qproducto.get_exis_sede_stat(
                p_tproducto  => p.producto_id,
                p_sede_id    => 1,
                p_estatus_id => 0
            )                  as existencia
        from
            hao_tproducto p
        union
        select
            p.producto_id,
            p.producto_pcosto,
            p.producto_pnormal as producto_pr1,
            2                  as sede_id,
            hao_qproducto.get_exis_sede_stat(
                p_tproducto  => p.producto_id,
                p_sede_id    => 2,
                p_estatus_id => 0
            )                  as existencia
        from
            hao_tproducto p
        union
        select
            p.producto_id,
            p.producto_pcosto,
            p.producto_pnormal as producto_pr1,
            3                  as sede_id,
            hao_qproducto.get_exis_sede_stat(
                p_tproducto  => p.producto_id,
                p_sede_id    => 3,
                p_estatus_id => 0
            )                  as existencia
        from
            hao_tproducto p
        union
        select
            p.producto_id,
            p.producto_pcosto,
            p.producto_pnormal as producto_pr1,
            4                  as sede_id,
            hao_qproducto.get_exis_sede_stat(
                p_tproducto  => p.producto_id,
                p_sede_id    => 4,
                p_estatus_id => 0
            )                  as existencia
        from
            hao_tproducto p
    ), metricas_base as (
        select
            s.sede_id,
            s.sede_sede,
            count(distinct
                case
                    when nvl(i.existencia, 0) > 0 then
                        i.producto_id
                end
            )                                                     as cant_productos_distintos,
            sum(nvl(i.existencia, 0))                             as total_unidades,
            sum(nvl(i.existencia, 0) * nvl(i.producto_pcosto, 0)) as total_costo,
            sum(nvl(i.existencia, 0) * nvl(i.producto_pr1, 0))    as total_venta
        from
                 producto_despivotado i
            join drm_tsede s on i.sede_id = s.sede_id
        group by
            s.sede_id,
            s.sede_sede
    )
    select
        sede_id,
        sede_sede                     as sede,
        cant_productos_distintos,
        total_unidades,
        total_costo                   as total_costo_existencia,
        total_venta                   as total_venta_existencia,
        ( total_venta - total_costo ) as ganancia_monto,
        round(
            case
                when total_venta > 0 then
                    ((total_venta - total_costo) / total_venta) * 100
                else
                    0
            end, 2)                          as margen_ganancia_pct,
        round(
            case
                when total_costo > 0 then
                    ((total_venta - total_costo) / total_costo) * 100
                else
                    0
            end, 2)                          as margen_sobre_costo_pct
    from
        metricas_base;


-- sqlcl_snapshot {"hash":"468bf24f8e607e4f521b75d170c0635d0fa26454","type":"VIEW","name":"HAO_VPROYECCION_SEDE","schemaName":"WKSP_WSDOSRM","sxml":""}