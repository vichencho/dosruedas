alter table wksp_wsdosrm.drm_tsede
    add constraint drm_tsede_sede_tempresa_fk
        foreign key ( sede_tempresa )
            references wksp_wsdosrm.drm_tempresa ( empresa_id )
        enable;


-- sqlcl_snapshot {"hash":"85b7663dbfe9ad31c61015c8ac871bd6bac4f0e7","type":"REF_CONSTRAINT","name":"DRM_TSEDE_SEDE_TEMPRESA_FK","schemaName":"WKSP_WSDOSRM","sxml":""}