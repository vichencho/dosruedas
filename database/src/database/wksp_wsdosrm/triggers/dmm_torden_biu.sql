create or replace editionable trigger wksp_wsdosrm.dmm_torden_biu before
    insert or update on wksp_wsdosrm.dmm_torden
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
end dmm_torden_biu;
/

alter trigger wksp_wsdosrm.dmm_torden_biu enable;


-- sqlcl_snapshot {"hash":"3d2bd01e07ed48f31daf4d297ee2f372ead5fbac","type":"TRIGGER","name":"DMM_TORDEN_BIU","schemaName":"WKSP_WSDOSRM","sxml":""}