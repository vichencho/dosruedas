alter table wksp_wsdosrm.drm_ttraslado
    add constraint drm_ttraslado_tusuario_rec_fk
        foreign key ( traslado_tusuario_rec )
            references wksp_wsdosrm.drm_tusuario ( usuario_id )
        enable;


-- sqlcl_snapshot {"hash":"eb8feda9c4116bafb55638362cfc786d335da98a","type":"REF_CONSTRAINT","name":"DRM_TTRASLADO_TUSUARIO_REC_FK","schemaName":"WKSP_WSDOSRM","sxml":""}