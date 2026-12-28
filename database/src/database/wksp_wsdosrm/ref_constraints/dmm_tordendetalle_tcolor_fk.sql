alter table wksp_wsdosrm.dmm_tordendetalle
    add constraint dmm_tordendetalle_tcolor_fk
        foreign key ( ordendetalle_tcolor )
            references wksp_wsdosrm.dmm_tcolor ( color_id )
        enable;


-- sqlcl_snapshot {"hash":"d0a9622bc3845506cafc3804de7e3a58bfe316cd","type":"REF_CONSTRAINT","name":"DMM_TORDENDETALLE_TCOLOR_FK","schemaName":"WKSP_WSDOSRM","sxml":""}