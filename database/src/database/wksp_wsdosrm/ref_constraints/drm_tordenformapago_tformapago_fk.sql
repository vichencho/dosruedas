alter table wksp_wsdosrm.drm_tordenformapago
    add constraint drm_tordenformapago_tformapago_fk
        foreign key ( ordenformapago_tformapago )
            references wksp_wsdosrm.drm_tformapago ( formapago_id )
        enable;


-- sqlcl_snapshot {"hash":"d39b66518ea8c8bbc0e556f9b1a1ceee6a1bcb78","type":"REF_CONSTRAINT","name":"DRM_TORDENFORMAPAGO_TFORMAPAGO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}