create or replace editionable trigger wksp_wsdosrm.dmm_gordendetalle before
    insert or update on wksp_wsdosrm.dmm_tordendetalle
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
end dmm_gordendetalle;
/

alter trigger wksp_wsdosrm.dmm_gordendetalle enable;


-- sqlcl_snapshot {"hash":"ac7f436bb9a1764ebb1d78be50b84b6d1de4fcfb","type":"TRIGGER","name":"DMM_GORDENDETALLE","schemaName":"WKSP_WSDOSRM","sxml":""}