alter table wksp_wsdosrm.drm_torden
    add constraint drm_torden_orden_tsede_fk
        foreign key ( orden_tsede )
            references wksp_wsdosrm.drm_tsede ( sede_id )
        enable;


-- sqlcl_snapshot {"hash":"e143f42079f8e885cfcdae9b6b22e28fe96849f7","type":"REF_CONSTRAINT","name":"DRM_TORDEN_ORDEN_TSEDE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}