alter table wksp_wsdosrm.drm_ttraslado
    add constraint drm_ttraslado_tclasemov_fk
        foreign key ( traslado_tclasemov )
            references wksp_wsdosrm.drm_tclasemov ( clasemov_id )
        enable;


-- sqlcl_snapshot {"hash":"ba0dd631ea75eeb6869f468c3a871759d3300a87","type":"REF_CONSTRAINT","name":"DRM_TTRASLADO_TCLASEMOV_FK","schemaName":"WKSP_WSDOSRM","sxml":""}