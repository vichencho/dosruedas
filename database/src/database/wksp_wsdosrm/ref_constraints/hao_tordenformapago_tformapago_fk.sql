alter table wksp_wsdosrm.hao_tordenformapago
    add constraint hao_tordenformapago_tformapago_fk
        foreign key ( ordenformapago_tformapago )
            references wksp_wsdosrm.drm_tformapago ( formapago_id )
        enable;


-- sqlcl_snapshot {"hash":"f5de948114570fae3c7a331790554177c9205b8b","type":"REF_CONSTRAINT","name":"HAO_TORDENFORMAPAGO_TFORMAPAGO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}