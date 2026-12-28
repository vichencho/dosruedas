alter table wksp_wsdosrm.drm_tordeninvent
    add constraint drm_tordeninvent_ordeninvent_tinvent_fk
        foreign key ( ordeninvent_tinvent )
            references wksp_wsdosrm.drm_tinvent ( invent_id )
        enable;


-- sqlcl_snapshot {"hash":"3acdd0eff3c3d8fcea1429f96dc77484c3e48c72","type":"REF_CONSTRAINT","name":"DRM_TORDENINVENT_ORDENINVENT_TINVENT_FK","schemaName":"WKSP_WSDOSRM","sxml":""}