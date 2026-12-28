alter table wksp_wsdosrm.drm_tlibronotas
    add constraint drm_tlibronotas_libronotas_tmarca_fk
        foreign key ( libronotas_tmarca )
            references wksp_wsdosrm.drm_tmarca ( marca_id )
        enable;


-- sqlcl_snapshot {"hash":"70652a80e3228379ef6d4ae63fd73101880e969e","type":"REF_CONSTRAINT","name":"DRM_TLIBRONOTAS_LIBRONOTAS_TMARCA_FK","schemaName":"WKSP_WSDOSRM","sxml":""}