create or replace force editionable view wksp_wsdosrm.drm_vnotacre_consolidada (
    notacre_id,
    orden_id,
    notacre_tclasemov,
    sede_id,
    sede_sede,
    notacre_fecha,
    notacre_fecha_corta,
    notacre_tusuario,
    usuario_usuario,
    tasa_paralela,
    tasa_bcv,
    monto_total_ves,
    ves_equivale_usd,
    monto_total_usd
) as
    select   
    -- A. DATOS DE CABECERA Y SEDE     
        tcre.notacre_id,
        tcre.notacre_torden                         as orden_id,
        tcre.notacre_tclasemov,
        tord.orden_tsede                            sede_id,
        drm_qsysapp.get_sede_sede(tord.orden_tsede) sede_sede,
        tcre.notacre_fecha                          notacre_fecha,
        to_char(tcre.notacre_fecha, 'DD/MM/YYYY')   notacre_fecha_corta,
        tcre.notacre_tusuario,
        tu.usuario_usuario,
        tcre.notacre_tasaparalela                   tasa_paralela,
        tcre.notacre_tasabcv                        tasa_bcv,
        coalesce(tcre.notacre_monto_ves, 0)         as monto_total_ves,
        case
            when coalesce(tcre.notacre_monto_ves, 0) > 0 then
                round(coalesce(tcre.notacre_monto_ves, 0) / tcre.notacre_tasaparalela,
                      2)
            else
                0
        end                                         as ves_equivale_usd,
        coalesce(tcre.notacre_monto_usd, 0)         as monto_total_usd
    from
             drm_tnotacre tcre
        join drm_torden   tord on tcre.notacre_torden = tord.orden_id
        join drm_tusuario tu on tcre.notacre_tusuario = tu.usuario_id     
/*  
-- 1. Unión con la lógica de Pivoteo POR DIVISA     
LEFT JOIN (     
    SELECT     
        tordfp.ORDENFORMAPAGO_TORDEN AS ORDEN_ID_DIVISA,     
        SUM(CASE WHEN tformp.FORMAPAGO_DIVISAASOC = 'VES' THEN tordfp.ORDENFORMAPAGO_MONTO ELSE 0 END) AS MONTO_TOTAL_VES,     
        SUM(CASE WHEN tformp.FORMAPAGO_DIVISAASOC = 'USD' THEN tordfp.ORDENFORMAPAGO_MONTO ELSE 0 END) AS MONTO_TOTAL_USD     
    FROM     
        DRM_TORDENFORMAPAGO tordfp     
    JOIN     
        DRM_TFORMAPAGO tformp ON tordfp.ORDENFORMAPAGO_TFORMAPAGO = tformp.FORMAPAGO_ID     
    GROUP BY     
        tordfp.ORDENFORMAPAGO_TORDEN     
) fpd ON tord.ORDEN_ID = fpd.ORDEN_ID_DIVISA     
     
-- 2. Unión con la lógica de Pivoteo POR FORMA DE PAGO     
LEFT JOIN (     
    SELECT     
        tordfp.ORDENFORMAPAGO_TORDEN AS ORDEN_ID_PAGO,     
        SUM(CASE WHEN tformp.FORMAPAGO_ID = 2 THEN tordfp.ORDENFORMAPAGO_MONTO ELSE 0 END) AS PUNTO_DE_VENTA,     
        SUM(CASE WHEN tformp.FORMAPAGO_ID = 6 THEN tordfp.ORDENFORMAPAGO_MONTO ELSE 0 END) AS ZELLE,     
        SUM(CASE WHEN tformp.FORMAPAGO_ID = 4 THEN tordfp.ORDENFORMAPAGO_MONTO ELSE 0 END) AS BIOPAGO,     
        SUM(CASE WHEN tformp.FORMAPAGO_ID = 5 THEN tordfp.ORDENFORMAPAGO_MONTO ELSE 0 END) AS EFECTIVO_USD,     
        SUM(CASE WHEN tformp.FORMAPAGO_ID = 7 THEN tordfp.ORDENFORMAPAGO_MONTO ELSE 0 END) AS CRYPTO_MONEDA,     
        SUM(CASE WHEN tformp.FORMAPAGO_ID = 1 THEN tordfp.ORDENFORMAPAGO_MONTO ELSE 0 END) AS EFECTIVO_VES,     
        SUM(CASE WHEN tformp.FORMAPAGO_ID = 3 THEN tordfp.ORDENFORMAPAGO_MONTO ELSE 0 END) AS PAGO_MOVIL     
    FROM     
        DRM_TORDENFORMAPAGO tordfp     
    JOIN     
        DRM_TFORMAPAGO tformp ON tordfp.ORDENFORMAPAGO_TFORMAPAGO = tformp.FORMAPAGO_ID     
    GROUP BY     
        tordfp.ORDENFORMAPAGO_TORDEN     
) fpv ON tord.ORDEN_ID = fpv.ORDEN_ID_PAGO     
*/
    where
        tcre.notacre_tclasemov = 9     
 -- AND tord.ORDEN_STATUS = 'ACTIVA'     
    order by
        tcre.notacre_torden;


-- sqlcl_snapshot {"hash":"dc028af652f6e48f6909054f03afd1aeabf7417b","type":"VIEW","name":"DRM_VNOTACRE_CONSOLIDADA","schemaName":"WKSP_WSDOSRM","sxml":""}