create or replace editionable trigger wksp_wsdosrm.drm_gbanco before
    insert or update on wksp_wsdosrm.drm_tbanco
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
end drm_gbanco;
/

alter trigger wksp_wsdosrm.drm_gbanco enable;


-- sqlcl_snapshot {"hash":"f9e08bebf5ff3d25ca13bc9b2ef826aed9721e23","type":"TRIGGER","name":"DRM_GBANCO","schemaName":"WKSP_WSDOSRM","sxml":""}