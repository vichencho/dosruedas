alter table wksp_wsdosrm.drm_torden
    add constraint drm_torden_orden_tclasemov_fk
        foreign key ( orden_tclasemov )
            references wksp_wsdosrm.drm_tclasemov ( clasemov_id )
        enable;


-- sqlcl_snapshot {"hash":"767018a71bac9b9bd1c79eae295e9c2f99e25a11","type":"REF_CONSTRAINT","name":"DRM_TORDEN_ORDEN_TCLASEMOV_FK","schemaName":"WKSP_WSDOSRM","sxml":""}