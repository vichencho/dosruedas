alter table wksp_wsdosrm.drm_ttraslado
    add constraint drm_ttraslado_tusuario_env_fk
        foreign key ( traslado_tusuario_env )
            references wksp_wsdosrm.drm_tusuario ( usuario_id )
        enable;


-- sqlcl_snapshot {"hash":"50e0d8b1ba00b516c71d59c6113bd873f1188fdf","type":"REF_CONSTRAINT","name":"DRM_TTRASLADO_TUSUARIO_ENV_FK","schemaName":"WKSP_WSDOSRM","sxml":""}