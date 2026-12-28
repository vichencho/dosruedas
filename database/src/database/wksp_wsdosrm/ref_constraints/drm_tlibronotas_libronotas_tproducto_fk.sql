alter table wksp_wsdosrm.drm_tlibronotas
    add constraint drm_tlibronotas_libronotas_tproducto_fk
        foreign key ( libronotas_tproducto )
            references wksp_wsdosrm.drm_tproducto ( producto_id )
        enable;


-- sqlcl_snapshot {"hash":"6bf3334cac67a9378842331bb475ea3fb3684776","type":"REF_CONSTRAINT","name":"DRM_TLIBRONOTAS_LIBRONOTAS_TPRODUCTO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}