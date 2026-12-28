alter table wksp_wsdosrm.dmm_tordendetalle
    add constraint dmm_tordendetalle_torden_fk
        foreign key ( ordendetalle_torden )
            references wksp_wsdosrm.dmm_torden ( orden_id )
        enable;


-- sqlcl_snapshot {"hash":"5188f3f8a7d946c2f25a5587df3060a31a20ca0b","type":"REF_CONSTRAINT","name":"DMM_TORDENDETALLE_TORDEN_FK","schemaName":"WKSP_WSDOSRM","sxml":""}