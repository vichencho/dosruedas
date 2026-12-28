alter table wksp_wsdosrm.drm_taudit
    add constraint drm_taudit_audit_tusuario_fk
        foreign key ( audit_tusuario )
            references wksp_wsdosrm.drm_tusuario ( usuario_id )
        disable;


-- sqlcl_snapshot {"hash":"a6670153420792d9f427dbcaed677957f12a8964","type":"REF_CONSTRAINT","name":"DRM_TAUDIT_AUDIT_TUSUARIO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}