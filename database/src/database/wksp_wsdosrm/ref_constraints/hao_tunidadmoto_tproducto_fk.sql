alter table wksp_wsdosrm.hao_tunidadmoto
    add constraint hao_tunidadmoto_tproducto_fk
        foreign key ( unidadmoto_tproducto )
            references wksp_wsdosrm.hao_tproducto ( producto_id )
        enable;


-- sqlcl_snapshot {"hash":"8d194cab3a0b026228cdecff958325f624f033f8","type":"REF_CONSTRAINT","name":"HAO_TUNIDADMOTO_TPRODUCTO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}