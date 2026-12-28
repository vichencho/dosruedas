alter table wksp_wsdosrm.dmm_tordenformapago
    add constraint dmm_tordenformapago_torden_fk
        foreign key ( ordenformapago_torden )
            references wksp_wsdosrm.dmm_torden ( orden_id )
        enable;


-- sqlcl_snapshot {"hash":"3a961ed849429590bf9327f353fb81ab30d20684","type":"REF_CONSTRAINT","name":"DMM_TORDENFORMAPAGO_TORDEN_FK","schemaName":"WKSP_WSDOSRM","sxml":""}