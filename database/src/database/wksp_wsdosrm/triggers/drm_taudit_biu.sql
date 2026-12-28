create or replace editionable trigger wksp_wsdosrm.drm_taudit_biu before
    insert or update on wksp_wsdosrm.drm_taudit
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
end drm_taudit_biu;
/

alter trigger wksp_wsdosrm.drm_taudit_biu enable;


-- sqlcl_snapshot {"hash":"ea000770631acd6fb56ce4ecf106f6db966d744b","type":"TRIGGER","name":"DRM_TAUDIT_BIU","schemaName":"WKSP_WSDOSRM","sxml":""}