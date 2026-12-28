create or replace editionable trigger wksp_wsdosrm.hao_torden_biu before
    insert or update on wksp_wsdosrm.hao_torden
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
end hao_torden_biu;
/

alter trigger wksp_wsdosrm.hao_torden_biu enable;


-- sqlcl_snapshot {"hash":"534a5143cc2cd8cf528cef27eeb9101a300dcd8d","type":"TRIGGER","name":"HAO_TORDEN_BIU","schemaName":"WKSP_WSDOSRM","sxml":""}