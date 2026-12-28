alter table wksp_wsdosrm.drm_tnotacre
    add constraint drm_tnotacre_tclasemov_fk
        foreign key ( notacre_tclasemov )
            references wksp_wsdosrm.drm_tclasemov ( clasemov_id )
        enable;


-- sqlcl_snapshot {"hash":"73ec1d12e45e611e4b1ce4047648c00ba85d67ec","type":"REF_CONSTRAINT","name":"DRM_TNOTACRE_TCLASEMOV_FK","schemaName":"WKSP_WSDOSRM","sxml":""}