alter table wksp_wsdosrm.drm_tnotacre
    add constraint drm_tnotacre_torden_fk
        foreign key ( notacre_torden )
            references wksp_wsdosrm.drm_torden ( orden_id )
        enable;


-- sqlcl_snapshot {"hash":"2fa3beeee02adabf677094086c2d1ce9ba3395d1","type":"REF_CONSTRAINT","name":"DRM_TNOTACRE_TORDEN_FK","schemaName":"WKSP_WSDOSRM","sxml":""}