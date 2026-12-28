alter table wksp_wsdosrm.drm_tinvent
    add constraint drm_tinvent_invent_tsede_fk
        foreign key ( invent_tsede )
            references wksp_wsdosrm.drm_tsede ( sede_id )
        enable;


-- sqlcl_snapshot {"hash":"da36abb95f770dc92ba8af86242320e7f4884196","type":"REF_CONSTRAINT","name":"DRM_TINVENT_INVENT_TSEDE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}