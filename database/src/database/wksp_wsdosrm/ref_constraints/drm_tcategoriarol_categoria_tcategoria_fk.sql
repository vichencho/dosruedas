alter table wksp_wsdosrm.drm_tcategoria
    add constraint drm_tcategoriarol_categoria_tcategoria_fk
        foreign key ( categoria_tcategoria )
            references wksp_wsdosrm.drm_tcategoria ( categoria_id )
        enable;


-- sqlcl_snapshot {"hash":"3e807e527cac985190e70a10cac6b344d91637a1","type":"REF_CONSTRAINT","name":"DRM_TCATEGORIAROL_CATEGORIA_TCATEGORIA_FK","schemaName":"WKSP_WSDOSRM","sxml":""}