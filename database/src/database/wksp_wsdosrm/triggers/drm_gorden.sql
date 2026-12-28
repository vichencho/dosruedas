create or replace editionable trigger wksp_wsdosrm.drm_gorden before
    insert or update on wksp_wsdosrm.drm_torden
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
end drm_gorden;
/

alter trigger wksp_wsdosrm.drm_gorden enable;


-- sqlcl_snapshot {"hash":"17140be8726c824e0567bcb9944213ac7a650a71","type":"TRIGGER","name":"DRM_GORDEN","schemaName":"WKSP_WSDOSRM","sxml":""}