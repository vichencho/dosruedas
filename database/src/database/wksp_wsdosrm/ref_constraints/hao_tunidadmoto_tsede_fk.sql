alter table wksp_wsdosrm.hao_tunidadmoto
    add constraint hao_tunidadmoto_tsede_fk
        foreign key ( unidadmoto_tsede )
            references wksp_wsdosrm.drm_tsede ( sede_id )
        enable;


-- sqlcl_snapshot {"hash":"73f40a0dc11b503ea9ba882d2254acc356d114d5","type":"REF_CONSTRAINT","name":"HAO_TUNIDADMOTO_TSEDE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}