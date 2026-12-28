alter table wksp_wsdosrm.hao_tordendetalle
    add constraint hao_tordendetalle_torden_fk
        foreign key ( ordendetalle_torden )
            references wksp_wsdosrm.hao_torden ( orden_id )
        enable;


-- sqlcl_snapshot {"hash":"d44ff6491ef6184d30d47111f96dc1006b5b4008","type":"REF_CONSTRAINT","name":"HAO_TORDENDETALLE_TORDEN_FK","schemaName":"WKSP_WSDOSRM","sxml":""}