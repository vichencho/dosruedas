create or replace force editionable view wksp_wsdosrm.hao_vproyeccion_general (
    cant_productos_distintos,
    total_unidades,
    total_costo_existencia,
    total_venta_existencia,
    ganancia_monto
) as
    with base_data as (
        select
            producto_id,
            producto_pcosto,
            producto_pnormal,
            hao_qproducto.get_exis_sede_stat(producto_id, 999, 0) as existencias_base
        from
            hao_tproducto
        where
            hao_qproducto.get_exis_sede_stat(producto_id, 999, 0) > 0
    )
    select
        count(distinct producto_id)                                                        as cant_productos_distintos,
        sum(hao_qproducto.get_exis_sede_stat(
            p_tproducto  => producto_id,
            p_sede_id    => 999,
            p_estatus_id => 0
        ))                                                                                 as total_unidades,
        sum(producto_pcosto * existencias_base)                                            as total_costo_existencia,
        sum(producto_pnormal * existencias_base)                                           as total_venta_existencia,
        sum(producto_pnormal * existencias_base) - sum(producto_pcosto * existencias_base) as ganancia_monto
    from
        base_data;


-- sqlcl_snapshot {"hash":"a36088fb890d1ca17d398eabafb7381156affc58","type":"VIEW","name":"HAO_VPROYECCION_GENERAL","schemaName":"WKSP_WSDOSRM","sxml":""}