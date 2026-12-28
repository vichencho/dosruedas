create or replace editionable trigger wksp_wsdosrm.hao_gordenformapago before
    insert or update on wksp_wsdosrm.hao_tordenformapago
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
end hao_gordenformapago;
/

alter trigger wksp_wsdosrm.hao_gordenformapago enable;


-- sqlcl_snapshot {"hash":"bbc1c537feb10dda50e212aed730dc458459fa78","type":"TRIGGER","name":"HAO_GORDENFORMAPAGO","schemaName":"WKSP_WSDOSRM","sxml":""}