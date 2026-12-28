alter table wksp_wsdosrm.drm_tnotificacion
    add constraint fk_notif_notif_original
        foreign key ( notif_notif_original )
            references wksp_wsdosrm.drm_tnotificacion ( notif_id )
        enable;


-- sqlcl_snapshot {"hash":"87bdbeaafb674d1304b066a4c3664f02acb4c20f","type":"REF_CONSTRAINT","name":"FK_NOTIF_NOTIF_ORIGINAL","schemaName":"WKSP_WSDOSRM","sxml":""}