alter table wksp_wsdosrm.drm_tordeninvent
    add constraint drm_tordeninvent_ordeninvent_torden_fk
        foreign key ( ordeninvent_torden )
            references wksp_wsdosrm.drm_torden ( orden_id )
        enable;


-- sqlcl_snapshot {"hash":"860a42dcd90554942255c854025ee78edfb76c01","type":"REF_CONSTRAINT","name":"DRM_TORDENINVENT_ORDENINVENT_TORDEN_FK","schemaName":"WKSP_WSDOSRM","sxml":""}