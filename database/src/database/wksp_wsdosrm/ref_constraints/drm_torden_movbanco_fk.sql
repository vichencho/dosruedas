alter table wksp_wsdosrm.drm_torden
    add constraint drm_torden_movbanco_fk
        foreign key ( orden_tmovbanco )
            references wksp_wsdosrm.drm_tmovbanco ( movbanco_id )
        enable;


-- sqlcl_snapshot {"hash":"cfcc86c2dcf26d58faf5519163e58cc83ddd82e9","type":"REF_CONSTRAINT","name":"DRM_TORDEN_MOVBANCO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}