alter table wksp_wsdosrm.dmm_torden
    add constraint dmm_torden_orden_tusuario_fk
        foreign key ( orden_tusuario )
            references wksp_wsdosrm.drm_tusuario ( usuario_id )
        enable;


-- sqlcl_snapshot {"hash":"92c1e9786c4b071ec5f65d0ada184a2631daa20d","type":"REF_CONSTRAINT","name":"DMM_TORDEN_ORDEN_TUSUARIO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}