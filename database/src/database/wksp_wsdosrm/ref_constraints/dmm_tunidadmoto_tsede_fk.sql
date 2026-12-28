alter table wksp_wsdosrm.dmm_tunidadmoto
    add constraint dmm_tunidadmoto_tsede_fk
        foreign key ( unidadmoto_tsede )
            references wksp_wsdosrm.drm_tsede ( sede_id )
        enable;


-- sqlcl_snapshot {"hash":"2b4004553bd04c9112349e0673867b0642800385","type":"REF_CONSTRAINT","name":"DMM_TUNIDADMOTO_TSEDE_FK","schemaName":"WKSP_WSDOSRM","sxml":""}