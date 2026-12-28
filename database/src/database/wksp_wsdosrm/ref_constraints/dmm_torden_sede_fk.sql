alter table wksp_wsdosrm.dmm_torden
    add constraint dmm_torden_sede_fk
        foreign key ( orden_tsede )
            references wksp_wsdosrm.drm_tsede ( sede_id )
        enable;


-- sqlcl_snapshot {"hash":"18b8e41edb25cfa73c550097bad2c6797b20096c","type":"REF_CONSTRAINT","name":"DMM_TORDEN_SEDE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}