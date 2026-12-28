alter table wksp_wsdosrm.drm_tmovbanco
    add constraint drm_tmovbanco_tcuentabanco_fk
        foreign key ( movbanco_tcuentabanco )
            references wksp_wsdosrm.drm_tcuentabanco ( cuentabanco_id )
        enable;


-- sqlcl_snapshot {"hash":"6562da048db3d5c20ff53038d58b475a65ae3fe6","type":"REF_CONSTRAINT","name":"DRM_TMOVBANCO_TCUENTABANCO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}