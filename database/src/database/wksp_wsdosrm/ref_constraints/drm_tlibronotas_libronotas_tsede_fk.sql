alter table wksp_wsdosrm.drm_tlibronotas
    add constraint drm_tlibronotas_libronotas_tsede_fk
        foreign key ( libronotas_tsede )
            references wksp_wsdosrm.drm_tsede ( sede_id )
        enable;


-- sqlcl_snapshot {"hash":"1c7b4462daa94384e689a7038cd8a072572a0c46","type":"REF_CONSTRAINT","name":"DRM_TLIBRONOTAS_LIBRONOTAS_TSEDE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}