alter table wksp_wsdosrm.drm_ttraslado
    add constraint drm_ttraslado_tusuario_sol_fk
        foreign key ( traslado_tusuario_sol )
            references wksp_wsdosrm.drm_tusuario ( usuario_id )
        enable;


-- sqlcl_snapshot {"hash":"58ae8e670ad28f7a4b386206337ba05b246363e2","type":"REF_CONSTRAINT","name":"DRM_TTRASLADO_TUSUARIO_SOL_FK","schemaName":"WKSP_WSDOSRM","sxml":""}