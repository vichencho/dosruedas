alter table wksp_wsdosrm.hao_tordendetalle
    add constraint hao_tordendetalle_tsede_fk
        foreign key ( ordendetalle_tsede )
            references wksp_wsdosrm.drm_tsede ( sede_id )
        enable;


-- sqlcl_snapshot {"hash":"c240de2819233dade64289e4ae66c68254d48aad","type":"REF_CONSTRAINT","name":"HAO_TORDENDETALLE_TSEDE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}