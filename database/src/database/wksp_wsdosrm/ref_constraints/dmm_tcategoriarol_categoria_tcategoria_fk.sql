alter table wksp_wsdosrm.dmm_tcategoria
    add constraint dmm_tcategoriarol_categoria_tcategoria_fk
        foreign key ( categoria_tcategoria )
            references wksp_wsdosrm.dmm_tcategoria ( categoria_id )
        enable;


-- sqlcl_snapshot {"hash":"8b5a42704488dfda3a8ce1d0673116448e06eb02","type":"REF_CONSTRAINT","name":"DMM_TCATEGORIAROL_CATEGORIA_TCATEGORIA_FK","schemaName":"WKSP_WSDOSRM","sxml":""}