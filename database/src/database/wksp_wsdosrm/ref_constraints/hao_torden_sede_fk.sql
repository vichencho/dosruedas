alter table wksp_wsdosrm.hao_torden
    add constraint hao_torden_sede_fk
        foreign key ( orden_tsede )
            references wksp_wsdosrm.drm_tsede ( sede_id )
        enable;


-- sqlcl_snapshot {"hash":"1dffdd23c753c76764c23fd763e41c3d2a817a82","type":"REF_CONSTRAINT","name":"HAO_TORDEN_SEDE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}