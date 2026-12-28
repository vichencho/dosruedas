alter table wksp_wsdosrm.hao_tcategoria
    add constraint hao_tcategoriarol_categoria_tcategoria_fk
        foreign key ( categoria_tcategoria )
            references wksp_wsdosrm.hao_tcategoria ( categoria_id )
        enable;


-- sqlcl_snapshot {"hash":"75d82bc54b54ba06020343935bef6009067fc338","type":"REF_CONSTRAINT","name":"HAO_TCATEGORIAROL_CATEGORIA_TCATEGORIA_FK","schemaName":"WKSP_WSDOSRM","sxml":""}