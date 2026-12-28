alter table wksp_wsdosrm.dmm_torden
    add constraint dmm_torden_con
        foreign key ( orden_tclasemov )
            references wksp_wsdosrm.drm_tclasemov ( clasemov_id )
        enable;


-- sqlcl_snapshot {"hash":"256b6dc3179dd85cbc9965060bcd1747f749fc6c","type":"REF_CONSTRAINT","name":"DMM_TORDEN_CON","schemaName":"WKSP_WSDOSRM","sxml":""}