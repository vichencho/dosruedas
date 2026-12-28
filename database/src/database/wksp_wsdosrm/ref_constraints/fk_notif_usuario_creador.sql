alter table wksp_wsdosrm.drm_tnotificacion
    add constraint fk_notif_usuario_creador
        foreign key ( notif_tusuario_creador )
            references wksp_wsdosrm.drm_tusuario ( usuario_id )
        enable;


-- sqlcl_snapshot {"hash":"4f43273b94179f18cd6e702cd44e4b0fc15aa224","type":"REF_CONSTRAINT","name":"FK_NOTIF_USUARIO_CREADOR","schemaName":"WKSP_WSDOSRM","sxml":""}