alter table wksp_wsdosrm.dmm_tunidadmoto
    add constraint dmm_tunidadmoto_tcondicion_fk
        foreign key ( unidadmoto_tcondicion )
            references wksp_wsdosrm.dmm_tcondicion ( condicion_id )
        enable;


-- sqlcl_snapshot {"hash":"c28cc74290e6e35a46ffb22c14735c338e6c72f3","type":"REF_CONSTRAINT","name":"DMM_TUNIDADMOTO_TCONDICION_FK","schemaName":"WKSP_WSDOSRM","sxml":""}