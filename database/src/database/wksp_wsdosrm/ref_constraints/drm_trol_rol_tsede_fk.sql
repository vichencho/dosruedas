alter table wksp_wsdosrm.drm_trol
    add constraint drm_trol_rol_tsede_fk
        foreign key ( rol_tsede )
            references wksp_wsdosrm.drm_tsede ( sede_id )
        enable;


-- sqlcl_snapshot {"hash":"3ff28df3ffd7552425ac1eade077f27dfe28e30e","type":"REF_CONSTRAINT","name":"DRM_TROL_ROL_TSEDE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}