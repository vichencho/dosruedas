alter table wksp_wsdosrm.drm_torden
    add constraint drm_torden_orden_tcliente_fk
        foreign key ( orden_tcliente )
            references wksp_wsdosrm.drm_tcliente ( cliente_id )
        enable;


-- sqlcl_snapshot {"hash":"d8fa0e7070c480b837073b19c40894600772bafa","type":"REF_CONSTRAINT","name":"DRM_TORDEN_ORDEN_TCLIENTE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}