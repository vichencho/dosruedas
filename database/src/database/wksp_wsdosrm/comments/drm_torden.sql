comment on column wksp_wsdosrm.drm_torden.orden_cashea is
    'Aplica Si (S) o No (N) si la orden de venta fue con cashea';

comment on column wksp_wsdosrm.drm_torden.orden_inicashea is
    'Monto Inicial Venta CASHEA (Dato cruzado con ORDEN_PCTCASHEA)';

comment on column wksp_wsdosrm.drm_torden.orden_pctcashea is
    'Porcentaje Inicial Venta CASHEA (Dato cruzado con ORDEN_INICASHEA)';

comment on column wksp_wsdosrm.drm_torden.orden_saldocashea is
    'Monto Saldo Venta CASHEA (Dato cruzado con ORDEN_PCTCASHEA)';

comment on column wksp_wsdosrm.drm_torden.orden_tasabcv is
    'Tasa de cambio oficial USD según el BCV, para el momento del registro de la venta';

comment on column wksp_wsdosrm.drm_torden.orden_tasaparalela is
    'Tasa de cambio USD paralelo según mercado, para el momento del registro de la venta';

comment on column wksp_wsdosrm.drm_torden.orden_tmovbanco is
    'referencia (llave foranea) del movimiento de banco que paga el saldo cuando la orden dejo saldo pendiente (cashea)';


-- sqlcl_snapshot {"hash":"95eab52802422f700377f64a198e1a8bcae37067","type":"COMMENT","name":"DRM_TORDEN","schemaName":"wksp_wsdosrm","sxml":""}