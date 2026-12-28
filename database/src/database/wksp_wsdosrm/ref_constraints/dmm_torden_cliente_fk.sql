alter table wksp_wsdosrm.dmm_torden
    add constraint dmm_torden_cliente_fk
        foreign key ( orden_tcliente )
            references wksp_wsdosrm.drm_tcliente ( cliente_id )
        enable;


-- sqlcl_snapshot {"hash":"2c14c4952ce61492669b899b611a9ad8b7ebb74d","type":"REF_CONSTRAINT","name":"DMM_TORDEN_CLIENTE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}