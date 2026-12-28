alter table wksp_wsdosrm.drm_tproducto
    add constraint drm_tproducto_tmarca_fk
        foreign key ( producto_tmarca )
            references wksp_wsdosrm.drm_tmarca ( marca_id )
        enable;


-- sqlcl_snapshot {"hash":"6e2d5f2992b27e748f342c1909e18a2078e6b050","type":"REF_CONSTRAINT","name":"DRM_TPRODUCTO_TMARCA_FK","schemaName":"WKSP_WSDOSRM","sxml":""}