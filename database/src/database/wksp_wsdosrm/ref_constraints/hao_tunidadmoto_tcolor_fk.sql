alter table wksp_wsdosrm.hao_tunidadmoto
    add constraint hao_tunidadmoto_tcolor_fk
        foreign key ( unidadmoto_tcolor )
            references wksp_wsdosrm.dmm_tcolor ( color_id )
        enable;


-- sqlcl_snapshot {"hash":"ec304cbdabf3ff03aa353ebc4cefca44b659cb14","type":"REF_CONSTRAINT","name":"HAO_TUNIDADMOTO_TCOLOR_FK","schemaName":"WKSP_WSDOSRM","sxml":""}