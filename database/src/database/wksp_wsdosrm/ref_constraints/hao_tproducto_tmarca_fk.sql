alter table wksp_wsdosrm.hao_tproducto
    add constraint hao_tproducto_tmarca_fk
        foreign key ( producto_tmarca )
            references wksp_wsdosrm.drm_tmarca ( marca_id )
        enable;


-- sqlcl_snapshot {"hash":"d571dcd3745c3fe6fe383649bd22cf5b56d25cf5","type":"REF_CONSTRAINT","name":"HAO_TPRODUCTO_TMARCA_FK","schemaName":"WKSP_WSDOSRM","sxml":""}