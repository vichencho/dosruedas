alter table wksp_wsdosrm.drm_twebhook_ddr2_orden
    add constraint fk_twebhook_ddr2_orden_webhook_log
        foreign key ( webhook_log_id )
            references wksp_wsdosrm.webhook_logs ( id )
        enable;


-- sqlcl_snapshot {"hash":"310caaf112eea221ffb0558ec9e9b65ef3b079e2","type":"REF_CONSTRAINT","name":"FK_TWEBHOOK_DDR2_ORDEN_WEBHOOK_LOG","schemaName":"WKSP_WSDOSRM","sxml":""}