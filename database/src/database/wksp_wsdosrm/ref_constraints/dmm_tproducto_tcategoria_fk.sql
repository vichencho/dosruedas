alter table wksp_wsdosrm.dmm_tproducto
    add constraint dmm_tproducto_tcategoria_fk
        foreign key ( producto_tcategoria )
            references wksp_wsdosrm.dmm_tcategoria ( categoria_id )
        enable;


-- sqlcl_snapshot {"hash":"c5a025d2ab47dbb2d85b2eb9b96b372e6b540d8e","type":"REF_CONSTRAINT","name":"DMM_TPRODUCTO_TCATEGORIA_FK","schemaName":"WKSP_WSDOSRM","sxml":""}