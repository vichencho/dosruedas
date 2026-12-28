create or replace editionable trigger wksp_wsdosrm.hao_gproducto before
    insert or update on wksp_wsdosrm.hao_tproducto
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
end hao_gproducto;
/

alter trigger wksp_wsdosrm.hao_gproducto enable;


-- sqlcl_snapshot {"hash":"203943a28e9c316d6a22d117984d11f0b346c617","type":"TRIGGER","name":"HAO_GPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":""}