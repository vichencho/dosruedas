alter table wksp_wsdosrm.dmm_tunidadmoto
    add constraint dmm_tunidadmoto_tcolor_fk
        foreign key ( unidadmoto_tcolor )
            references wksp_wsdosrm.dmm_tcolor ( color_id )
        enable;


-- sqlcl_snapshot {"hash":"a086242e78834a990d57eddd4902f77f8e5d3da1","type":"REF_CONSTRAINT","name":"DMM_TUNIDADMOTO_TCOLOR_FK","schemaName":"WKSP_WSDOSRM","sxml":""}