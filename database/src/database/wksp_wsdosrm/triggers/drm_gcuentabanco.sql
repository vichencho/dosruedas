create or replace editionable trigger wksp_wsdosrm.drm_gcuentabanco before
    insert or update on wksp_wsdosrm.drm_tcuentabanco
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
end drm_gcuentabanco;
/

alter trigger wksp_wsdosrm.drm_gcuentabanco enable;


-- sqlcl_snapshot {"hash":"b0e0284c394d20068d53c3c002aeab68d9faf919","type":"TRIGGER","name":"DRM_GCUENTABANCO","schemaName":"WKSP_WSDOSRM","sxml":""}