alter table wksp_wsdosrm.hao_torden
    add constraint hao_torden_con
        foreign key ( orden_tclasemov )
            references wksp_wsdosrm.drm_tclasemov ( clasemov_id )
        enable;


-- sqlcl_snapshot {"hash":"6d1ed35d8675fbd21b2b1d080313c060830d2d3c","type":"REF_CONSTRAINT","name":"HAO_TORDEN_CON","schemaName":"WKSP_WSDOSRM","sxml":""}