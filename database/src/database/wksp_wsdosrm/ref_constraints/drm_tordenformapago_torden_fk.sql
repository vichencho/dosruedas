alter table wksp_wsdosrm.drm_tordenformapago
    add constraint drm_tordenformapago_torden_fk
        foreign key ( ordenformapago_torden )
            references wksp_wsdosrm.drm_torden ( orden_id )
        enable;


-- sqlcl_snapshot {"hash":"9e967f43819dc1e19bac82ec097c0c7931f1ba7e","type":"REF_CONSTRAINT","name":"DRM_TORDENFORMAPAGO_TORDEN_FK","schemaName":"WKSP_WSDOSRM","sxml":""}