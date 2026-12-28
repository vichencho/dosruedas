create or replace editionable trigger wksp_wsdosrm.dmm_gunidadmoto before
    insert or update on wksp_wsdosrm.dmm_tunidadmoto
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

alter trigger wksp_wsdosrm.dmm_gunidadmoto enable;


-- sqlcl_snapshot {"hash":"33e34f2492a41c3b96ce58234b658892e024012c","type":"TRIGGER","name":"DMM_GUNIDADMOTO","schemaName":"WKSP_WSDOSRM","sxml":""}