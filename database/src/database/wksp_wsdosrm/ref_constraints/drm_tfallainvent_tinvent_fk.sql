alter table wksp_wsdosrm.drm_tfallainvent
    add constraint drm_tfallainvent_tinvent_fk
        foreign key ( fallainvent_tinvent )
            references wksp_wsdosrm.drm_tinvent ( invent_id )
        enable;


-- sqlcl_snapshot {"hash":"c3dd30b740c6491aee30b694b73f9ac1744f069d","type":"REF_CONSTRAINT","name":"DRM_TFALLAINVENT_TINVENT_FK","schemaName":"WKSP_WSDOSRM","sxml":""}