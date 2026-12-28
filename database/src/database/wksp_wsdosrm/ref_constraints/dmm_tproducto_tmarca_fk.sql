alter table wksp_wsdosrm.dmm_tproducto
    add constraint dmm_tproducto_tmarca_fk
        foreign key ( producto_tmarca )
            references wksp_wsdosrm.drm_tmarca ( marca_id )
        enable;


-- sqlcl_snapshot {"hash":"4884f45ac0da27981e5710b229841492648c07a6","type":"REF_CONSTRAINT","name":"DMM_TPRODUCTO_TMARCA_FK","schemaName":"WKSP_WSDOSRM","sxml":""}