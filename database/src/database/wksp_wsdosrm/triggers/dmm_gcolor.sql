create or replace editionable trigger wksp_wsdosrm.dmm_gcolor before
    insert or update on wksp_wsdosrm.dmm_tcolor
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
end dmm_gunidadmoto;
/

alter trigger wksp_wsdosrm.dmm_gcolor enable;


-- sqlcl_snapshot {"hash":"65d32ee6db836783f23893e2d50730622b67e898","type":"TRIGGER","name":"DMM_GCOLOR","schemaName":"WKSP_WSDOSRM","sxml":""}