alter table wksp_wsdosrm.drm_tcuentabanco
    add constraint drm_tcuentabanco_tbanco_fk
        foreign key ( cuentabanco_tbanco )
            references wksp_wsdosrm.drm_tbanco ( banco_id )
        enable;


-- sqlcl_snapshot {"hash":"875758aa208662540271906724a2519d88e2c3b3","type":"REF_CONSTRAINT","name":"DRM_TCUENTABANCO_TBANCO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}