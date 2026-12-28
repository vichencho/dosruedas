alter table wksp_wsdosrm.drm_tnotificacion
    add constraint fk_notif_rol_destino
        foreign key ( notif_trol_destino )
            references wksp_wsdosrm.drm_trol ( rol_id )
        enable;


-- sqlcl_snapshot {"hash":"24a0f9c99bb7684d5fe3444e0bd81703f0f57f1f","type":"REF_CONSTRAINT","name":"FK_NOTIF_ROL_DESTINO","schemaName":"WKSP_WSDOSRM","sxml":""}