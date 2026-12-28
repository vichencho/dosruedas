alter table wksp_wsdosrm.drm_tnotificacion
    add constraint fk_notif_usuario_destino
        foreign key ( notif_tusuario_destino )
            references wksp_wsdosrm.drm_tusuario ( usuario_id )
        enable;


-- sqlcl_snapshot {"hash":"2235417ddb38a51309b72f3b4d39ca9753e77d78","type":"REF_CONSTRAINT","name":"FK_NOTIF_USUARIO_DESTINO","schemaName":"WKSP_WSDOSRM","sxml":""}