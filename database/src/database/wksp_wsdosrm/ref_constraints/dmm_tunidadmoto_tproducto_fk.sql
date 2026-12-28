alter table wksp_wsdosrm.dmm_tunidadmoto
    add constraint dmm_tunidadmoto_tproducto_fk
        foreign key ( unidadmoto_tproducto )
            references wksp_wsdosrm.dmm_tproducto ( producto_id )
        enable;


-- sqlcl_snapshot {"hash":"5215db00dfca4e4dca2fced2f922b4cff167b200","type":"REF_CONSTRAINT","name":"DMM_TUNIDADMOTO_TPRODUCTO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}