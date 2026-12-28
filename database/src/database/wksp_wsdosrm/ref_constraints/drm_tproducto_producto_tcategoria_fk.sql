alter table wksp_wsdosrm.drm_tproducto
    add constraint drm_tproducto_producto_tcategoria_fk
        foreign key ( producto_tcategoria )
            references wksp_wsdosrm.drm_tcategoria ( categoria_id )
        enable;


-- sqlcl_snapshot {"hash":"4362308f5d77891001819ba7d7ae87b65f55abda","type":"REF_CONSTRAINT","name":"DRM_TPRODUCTO_PRODUCTO_TCATEGORIA_FK","schemaName":"WKSP_WSDOSRM","sxml":""}