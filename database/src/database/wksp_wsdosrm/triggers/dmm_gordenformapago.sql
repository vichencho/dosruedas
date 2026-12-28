create or replace editionable trigger wksp_wsdosrm.dmm_gordenformapago before
    insert or update on wksp_wsdosrm.dmm_tordenformapago
    for each row
begin
    if inserting then
        :new.created := localtimestamp;
        :new.created_by := coalesce(
            sys_context('APEX$SESSION', 'APP_USER'),
            user
        );
    end if;

    :new.updated := localtimestamp;
    :new.updated_by := coalesce(
        sys_context('APEX$SESSION', 'APP_USER'),
        user
    );
end dmm_gordenformapago;
/

alter trigger wksp_wsdosrm.dmm_gordenformapago enable;


-- sqlcl_snapshot {"hash":"c7608321dae26a38bf053199d1bc087660406ebb","type":"TRIGGER","name":"DMM_GORDENFORMAPAGO","schemaName":"WKSP_WSDOSRM","sxml":""}