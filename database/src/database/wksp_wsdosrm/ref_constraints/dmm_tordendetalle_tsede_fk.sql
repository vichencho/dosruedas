alter table wksp_wsdosrm.dmm_tordendetalle
    add constraint dmm_tordendetalle_tsede_fk
        foreign key ( ordendetalle_tsede )
            references wksp_wsdosrm.drm_tsede ( sede_id )
        enable;


-- sqlcl_snapshot {"hash":"ece12ddc3b4f2e290386a8d88210539816a20d79","type":"REF_CONSTRAINT","name":"DMM_TORDENDETALLE_TSEDE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}