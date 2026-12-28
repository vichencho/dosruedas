alter table wksp_wsdosrm.hao_tordendetalle
    add constraint hao_tordendetalle_tcolor_fk
        foreign key ( ordendetalle_tcolor )
            references wksp_wsdosrm.dmm_tcolor ( color_id )
        enable;


-- sqlcl_snapshot {"hash":"697389761a611f6037d0e3069a9be68372720bae","type":"REF_CONSTRAINT","name":"HAO_TORDENDETALLE_TCOLOR_FK","schemaName":"WKSP_WSDOSRM","sxml":""}