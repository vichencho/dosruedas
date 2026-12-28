alter table wksp_wsdosrm.hao_tproducto
    add constraint hao_tproducto_tcategoria_fk
        foreign key ( producto_tcategoria )
            references wksp_wsdosrm.hao_tcategoria ( categoria_id )
        enable;


-- sqlcl_snapshot {"hash":"c887ad0c9906c795de2a882b63e31196a6c71084","type":"REF_CONSTRAINT","name":"HAO_TPRODUCTO_TCATEGORIA_FK","schemaName":"WKSP_WSDOSRM","sxml":""}