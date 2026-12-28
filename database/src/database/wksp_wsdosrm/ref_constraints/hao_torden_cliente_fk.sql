alter table wksp_wsdosrm.hao_torden
    add constraint hao_torden_cliente_fk
        foreign key ( orden_tcliente )
            references wksp_wsdosrm.drm_tcliente ( cliente_id )
        enable;


-- sqlcl_snapshot {"hash":"b1f3518a2bf65ed1cfb4076e5b3ccadbff015870","type":"REF_CONSTRAINT","name":"HAO_TORDEN_CLIENTE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}