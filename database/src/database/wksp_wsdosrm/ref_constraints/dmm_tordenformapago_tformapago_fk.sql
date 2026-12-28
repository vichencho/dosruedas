alter table wksp_wsdosrm.dmm_tordenformapago
    add constraint dmm_tordenformapago_tformapago_fk
        foreign key ( ordenformapago_tformapago )
            references wksp_wsdosrm.drm_tformapago ( formapago_id )
        enable;


-- sqlcl_snapshot {"hash":"2e89b0c75fc040de73447e7f87b8efdc996a9193","type":"REF_CONSTRAINT","name":"DMM_TORDENFORMAPAGO_TFORMAPAGO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}