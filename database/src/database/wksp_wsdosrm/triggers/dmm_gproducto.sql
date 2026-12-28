create or replace editionable trigger wksp_wsdosrm.dmm_gproducto before
    insert or update on wksp_wsdosrm.dmm_tproducto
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
end dmm_gproducto;
/

alter trigger wksp_wsdosrm.dmm_gproducto enable;


-- sqlcl_snapshot {"hash":"176f1160a639e810df2704ed2a99c12827b9dcec","type":"TRIGGER","name":"DMM_GPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":""}