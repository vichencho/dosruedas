create or replace editionable trigger wksp_wsdosrm.drm_gusuario before
    insert or update on wksp_wsdosrm.drm_tusuario
    for each row
begin
    if inserting then
        :new.created := localtimestamp;
        :new.created_by := coalesce(
            sys_context('APEX$SESSION', 'APP_USER'),
            user
        );
        :new.updated := localtimestamp;
        :new.updated_by := coalesce(
            sys_context('APEX$SESSION', 'APP_USER'),
            user
        );
    else
        :new.updated := localtimestamp;
        :new.updated_by := coalesce(
            sys_context('APEX$SESSION', 'APP_USER'),
            user
        );
    end if;
end drm_gusuario;
/

alter trigger wksp_wsdosrm.drm_gusuario enable;


-- sqlcl_snapshot {"hash":"4320a891377315a4ae9ef626e42f79f379d87639","type":"TRIGGER","name":"DRM_GUSUARIO","schemaName":"WKSP_WSDOSRM","sxml":""}