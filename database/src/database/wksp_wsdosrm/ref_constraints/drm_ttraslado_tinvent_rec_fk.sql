alter table wksp_wsdosrm.drm_ttraslado
    add constraint drm_ttraslado_tinvent_rec_fk
        foreign key ( traslado_tinvent_rec )
            references wksp_wsdosrm.drm_tinvent ( invent_id )
        enable;


-- sqlcl_snapshot {"hash":"363ef9ffded894d3822e5d98fe8b8c9124f84afa","type":"REF_CONSTRAINT","name":"DRM_TTRASLADO_TINVENT_REC_FK","schemaName":"WKSP_WSDOSRM","sxml":""}