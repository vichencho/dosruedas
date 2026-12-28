create or replace force editionable view wksp_wsdosrm.drm_vbancocuentamov (
    banco_id,
    banco_codigo,
    banco_banco,
    cuentabanco_id,
    cuentabanco_cuentabanco,
    movbanco_id,
    movbanco_fecha,
    movbanco_referencia,
    movbanco_movbanco,
    movbanco_ie,
    movbanco_monto,
    movbanco_conciliado_cashea,
    movbanco_montodif,
    movbanco_montodif_obs
) as
    select
        banco_id,
        banco_codigo,
        banco_banco,
        cuentabanco_id,
        cuentabanco_cuentabanco,
        movbanco_id,
        movbanco_fecha,
        movbanco_referencia,
        movbanco_movbanco,
        movbanco_ie,
        movbanco_monto,
        movbanco_conciliado_cashea,
        movbanco_montodif,
        movbanco_montodif_obs
    from
        drm_tbanco,
        drm_tcuentabanco,
        drm_tmovbanco
    where
            drm_tcuentabanco.cuentabanco_tbanco = drm_tbanco.banco_id
        and drm_tmovbanco.movbanco_tcuentabanco = drm_tcuentabanco.cuentabanco_id;


-- sqlcl_snapshot {"hash":"39cc7983fb983208f14d59e3cc5faf49c4352305","type":"VIEW","name":"DRM_VBANCOCUENTAMOV","schemaName":"WKSP_WSDOSRM","sxml":""}