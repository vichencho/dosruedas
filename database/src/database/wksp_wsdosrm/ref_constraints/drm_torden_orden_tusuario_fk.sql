alter table wksp_wsdosrm.drm_torden
    add constraint drm_torden_orden_tusuario_fk
        foreign key ( orden_tusuario )
            references wksp_wsdosrm.drm_tusuario ( usuario_id )
        enable;


-- sqlcl_snapshot {"hash":"f8501faae4faf9d0987f20bc1b943eae5e4241b5","type":"REF_CONSTRAINT","name":"DRM_TORDEN_ORDEN_TUSUARIO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}