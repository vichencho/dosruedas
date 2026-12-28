alter table wksp_wsdosrm.drm_ttraslado
    add constraint drm_ttraslado_tinvent_env_fk
        foreign key ( traslado_tinvent_env )
            references wksp_wsdosrm.drm_tinvent ( invent_id )
        enable;


-- sqlcl_snapshot {"hash":"ebdb07325c1ddaad7c73f9b3df9210c383a17fe3","type":"REF_CONSTRAINT","name":"DRM_TTRASLADO_TINVENT_ENV_FK","schemaName":"WKSP_WSDOSRM","sxml":""}