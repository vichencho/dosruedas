alter table wksp_wsdosrm.hao_tordendetalle
    add constraint hao_tordendetalle_tcondicion_fk
        foreign key ( ordendetalle_tcondicion )
            references wksp_wsdosrm.dmm_tcondicion ( condicion_id )
        enable;


-- sqlcl_snapshot {"hash":"84951ea40a28480de7e553420686436e8ad18a8a","type":"REF_CONSTRAINT","name":"HAO_TORDENDETALLE_TCONDICION_FK","schemaName":"WKSP_WSDOSRM","sxml":""}