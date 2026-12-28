alter table wksp_wsdosrm.hao_tordendetalle
    add constraint hao_tordendetalle_tproducto_fk
        foreign key ( ordendetalle_tproducto )
            references wksp_wsdosrm.hao_tproducto ( producto_id )
        enable;


-- sqlcl_snapshot {"hash":"95c78d93f1a06c676a55d025112287fe54cd996e","type":"REF_CONSTRAINT","name":"HAO_TORDENDETALLE_TPRODUCTO_FK","schemaName":"WKSP_WSDOSRM","sxml":""}