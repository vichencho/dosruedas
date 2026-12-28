alter table wksp_wsdosrm.dmm_tordendetalle
    add constraint dmm_tordendetalle_tcondicion_fk
        foreign key ( ordendetalle_tcondicion )
            references wksp_wsdosrm.dmm_tcondicion ( condicion_id )
        enable;


-- sqlcl_snapshot {"hash":"aff25c749b5245b73e12abfcf0fedb92f0434c04","type":"REF_CONSTRAINT","name":"DMM_TORDENDETALLE_TCONDICION_FK","schemaName":"WKSP_WSDOSRM","sxml":""}