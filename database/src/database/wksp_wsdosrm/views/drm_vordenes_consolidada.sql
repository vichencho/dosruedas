create or replace force editionable view wksp_wsdosrm.drm_vordenes_consolidada (
    orden_id,
    sede_id,
    sede_sede,
    sede_sigla,
    orden_tclasemov,
    orden_fecha,
    orden_fecha_corta,
    orden_tusuario,
    usuario_usuario,
    punto_de_venta,
    pago_movil,
    biopago,
    efectivo_ves,
    transferencia_ves,
    monto_total_ves,
    tasa_paralela,
    tasa_bcv,
    ves_equivale_usd,
    efectivo_usd,
    zelle,
    crypto_moneda,
    monto_total_usd,
    orden_fiscal,
    orden_cashea,
    orden_pctcashea,
    saldo_cashea,
    ves_saldocashea_equivale_usd,
    orden_referencia,
    orden_tmovbanco
) as
    select     
    -- A. DATOS DE CABECERA Y SEDE     
        tord.orden_id,
        ts.sede_id,
        ts.sede_sede,
        ts.sede_sigla,
        tord.orden_tclasemov     
  --  , TO_CHAR(tord.ORDEN_FECHA, 'DD/MM/YYYY') ORDEN_FECHA     
  --  , TO_DATE(TO_CHAR(tord.ORDEN_FECHA, 'DD/MM/YYYY'), 'DD/MM/YYYY') ORDEN_FECHA     
        ,
        tord.orden_fecha                        orden_fecha,
        to_char(tord.orden_fecha, 'DD/MM/YYYY') orden_fecha_corta,
        tord.orden_tusuario,
        tu.usuario_usuario     
     
    -- C. MONTOS CONSOLIDADOS POR FORMA DE PAGO VES     
        ,
        coalesce(fpv.punto_de_venta, 0)         as punto_de_venta,
        coalesce(fpv.pago_movil, 0)             as pago_movil,
        coalesce(fpv.biopago, 0)                as biopago,
        coalesce(fpv.efectivo_ves, 0)           as efectivo_ves,
        coalesce(tord.orden_saldocashea, 0)     as transferencia_ves    -- CASHEA 
    -- B. MONTOS CONSOLIDADOS POR DIVISA BOLIVARES     
        ,
        coalesce(fpd.monto_total_ves, 0)        as monto_total_ves     
    --     
        ,
        tord.orden_tasaparalela                 tasa_paralela,
        tord.orden_tasabcv                      tasa_bcv     
    --     
        ,
        round(coalesce(fpd.monto_total_ves, 0) / tord.orden_tasaparalela,
              2)                                ves_equivale_usd     
    --     
    -- C. MONTOS CONSOLIDADOS POR FORMA DE PAGO USD     
              ,
        coalesce(fpv.efectivo_usd, 0)           as efectivo_usd,
        coalesce(fpv.zelle, 0)                  as zelle,
        coalesce(fpv.crypto_moneda, 0)          as crypto_moneda     
    -- B. MONTOS CONSOLIDADOS POR DIVISA DOLARES     
        ,
        coalesce(fpd.monto_total_usd, 0)        as monto_total_usd,
        tord.orden_fiscal,
        tord.orden_cashea,
        tord.orden_pctcashea,
        tord.orden_saldocashea,
        round(coalesce(tord.orden_saldocashea, 0) / tord.orden_tasaparalela,
              2)                                ves_saldocashea_equivale_usd,
        mb.movbanco_referencia,
        tord.orden_tmovbanco 
    --     
    from
             drm_torden tord
        join drm_tsede     ts on tord.orden_tsede = ts.sede_id
        join drm_tusuario  tu on tord.orden_tusuario = tu.usuario_id
        left join drm_tmovbanco mb on tord.orden_tmovbanco = mb.movbanco_id  
-- 1. Unión con la lógica de Pivoteo POR DIVISA     
        left join (
            select
                tordfp.ordenformapago_torden as orden_id_divisa,
                sum(
                    case
                        when tformp.formapago_divisaasoc = 'VES' then
                            tordfp.ordenformapago_monto
                        else
                            0
                    end
                )                            as monto_total_ves,
                sum(
                    case
                        when tformp.formapago_divisaasoc = 'USD' then
                            tordfp.ordenformapago_monto
                        else
                            0
                    end
                )                            as monto_total_usd
            from
                     drm_tordenformapago tordfp
                join drm_tformapago tformp on tordfp.ordenformapago_tformapago = tformp.formapago_id
            group by
                tordfp.ordenformapago_torden
        )             fpd on tord.orden_id = fpd.orden_id_divisa     
     
-- 2. Unión con la lógica de Pivoteo POR FORMA DE PAGO     
        left join (
            select
                tordfp.ordenformapago_torden as orden_id_pago,
                sum(
                    case
                        when tformp.formapago_id = 2 then
                            tordfp.ordenformapago_monto
                        else
                            0
                    end
                )                            as punto_de_venta,
                sum(
                    case
                        when tformp.formapago_id = 6 then
                            tordfp.ordenformapago_monto
                        else
                            0
                    end
                )                            as zelle,
                sum(
                    case
                        when tformp.formapago_id = 4 then
                            tordfp.ordenformapago_monto
                        else
                            0
                    end
                )                            as biopago,
                sum(
                    case
                        when tformp.formapago_id = 5 then
                            tordfp.ordenformapago_monto
                        else
                            0
                    end
                )                            as efectivo_usd,
                sum(
                    case
                        when tformp.formapago_id = 7 then
                            tordfp.ordenformapago_monto
                        else
                            0
                    end
                )                            as crypto_moneda,
                sum(
                    case
                        when tformp.formapago_id = 1 then
                            tordfp.ordenformapago_monto
                        else
                            0
                    end
                )                            as efectivo_ves,
                sum(
                    case
                        when tformp.formapago_id = 3 then
                            tordfp.ordenformapago_monto
                        else
                            0
                    end
                )                            as pago_movil
            from
                     drm_tordenformapago tordfp
                join drm_tformapago tformp on tordfp.ordenformapago_tformapago = tformp.formapago_id
            group by
                tordfp.ordenformapago_torden
        )             fpv on tord.orden_id = fpv.orden_id_pago
    where
            tord.orden_tclasemov = 2
        and tord.orden_status = 'ACTIVA'
    order by
        tord.orden_id;


-- sqlcl_snapshot {"hash":"4dd278c0d07a106d66459ee206d27d589c6f6586","type":"VIEW","name":"DRM_VORDENES_CONSOLIDADA","schemaName":"WKSP_WSDOSRM","sxml":""}