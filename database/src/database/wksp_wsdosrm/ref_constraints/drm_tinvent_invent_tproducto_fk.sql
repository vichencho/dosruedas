alter table wksp_wsdosrm.drm_tinvent
    add constraint drm_tinvent_invent_tproducto_fk
        foreign key ( invent_tproducto )
            references wksp_wsdosrm.drm_tproducto ( producto_id )
        enable;


-- sqlcl_snapshot {"hash":"663aa6ce0237c60d20e8df422e368c7a51efaeae","type":"REF_CONSTRAINT","name":"DRM_TINVENT_INVENT_TPRODUCTO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}