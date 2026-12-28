alter table wksp_wsdosrm.dmm_tordendetalle
    add constraint dmm_tordendetalle_tproducto_fk
        foreign key ( ordendetalle_tproducto )
            references wksp_wsdosrm.dmm_tproducto ( producto_id )
        enable;


-- sqlcl_snapshot {"hash":"4fc750578579a09c7e924383e9a1d7ab18363c12","type":"REF_CONSTRAINT","name":"DMM_TORDENDETALLE_TPRODUCTO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}