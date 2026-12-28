alter table wksp_wsdosrm.social_media_messages
    add constraint fk_smm_webhook_log
        foreign key ( webhook_log_id )
            references wksp_wsdosrm.webhook_logs ( id )
        enable;


-- sqlcl_snapshot {"hash":"0f3ca05fe5268975b9576a3146550d2130278492","type":"REF_CONSTRAINT","name":"FK_SMM_WEBHOOK_LOG","schemaName":"WKSP_WSDOSRM","sxml":""}