alter table wksp_wsdosrm.drm_tnotificacion
    add constraint fk_notif_usuario_redirigida
        foreign key ( notif_tusuario_redirigida_a )
            references wksp_wsdosrm.drm_tusuario ( usuario_id )
        enable;


-- sqlcl_snapshot {"hash":"ca14259fea9c0ea203b5b509178f5ac797ed5eae","type":"REF_CONSTRAINT","name":"FK_NOTIF_USUARIO_REDIRIGIDA","schemaName":"WKSP_WSDOSRM","sxml":""}