create or replace editionable trigger wksp_wsdosrm.drm_gmarca before
    insert or update on wksp_wsdosrm.drm_tmarca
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
end drm_grol;
/

alter trigger wksp_wsdosrm.drm_gmarca enable;


-- sqlcl_snapshot {"hash":"38b029546746ba4eb19749e7edfc165660e2e75f","type":"TRIGGER","name":"DRM_GMARCA","schemaName":"WKSP_WSDOSRM","sxml":""}