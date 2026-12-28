alter table wksp_wsdosrm.hao_tordenformapago
    add constraint hao_tordenformapago_torden_fk
        foreign key ( ordenformapago_torden )
            references wksp_wsdosrm.hao_torden ( orden_id )
        enable;


-- sqlcl_snapshot {"hash":"6c38d84a9e68632bd8b44fe91560aceb555071d1","type":"REF_CONSTRAINT","name":"HAO_TORDENFORMAPAGO_TORDEN_FK","schemaName":"WKSP_WSDOSRM","sxml":""}