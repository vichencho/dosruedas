create or replace editionable trigger wksp_wsdosrm.hao_gordendetalle before
    insert or update on wksp_wsdosrm.hao_tordendetalle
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
end hao_gordendetalle;
/

alter trigger wksp_wsdosrm.hao_gordendetalle enable;


-- sqlcl_snapshot {"hash":"36a02e7a93d737f2c1d321ee2747b68152759262","type":"TRIGGER","name":"HAO_GORDENDETALLE","schemaName":"WKSP_WSDOSRM","sxml":""}