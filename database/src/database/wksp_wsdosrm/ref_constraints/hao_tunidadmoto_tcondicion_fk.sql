alter table wksp_wsdosrm.hao_tunidadmoto
    add constraint hao_tunidadmoto_tcondicion_fk
        foreign key ( unidadmoto_tcondicion )
            references wksp_wsdosrm.dmm_tcondicion ( condicion_id )
        enable;


-- sqlcl_snapshot {"hash":"08b67634347d08038061690dafc6ff2a5913a338","type":"REF_CONSTRAINT","name":"HAO_TUNIDADMOTO_TCONDICION_FK","schemaName":"WKSP_WSDOSRM","sxml":""}