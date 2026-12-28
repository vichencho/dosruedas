alter table wksp_wsdosrm.hao_torden
    add constraint hao_torden_orden_tusuario_fk
        foreign key ( orden_tusuario )
            references wksp_wsdosrm.drm_tusuario ( usuario_id )
        enable;


-- sqlcl_snapshot {"hash":"b4e188031e087f2cc608ed0594f5a5e622823396","type":"REF_CONSTRAINT","name":"HAO_TORDEN_ORDEN_TUSUARIO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}