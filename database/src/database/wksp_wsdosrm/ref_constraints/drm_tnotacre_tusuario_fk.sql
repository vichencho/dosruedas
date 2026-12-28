alter table wksp_wsdosrm.drm_tnotacre
    add constraint drm_tnotacre_tusuario_fk
        foreign key ( notacre_tusuario )
            references wksp_wsdosrm.drm_tusuario ( usuario_id )
        enable;


-- sqlcl_snapshot {"hash":"243ac420938cca82b2c26f9b228839914f57be22","type":"REF_CONSTRAINT","name":"DRM_TNOTACRE_TUSUARIO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}