create or replace editionable trigger wksp_wsdosrm.drm_gclasemov before
    insert or update on wksp_wsdosrm.drm_tclasemov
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
end drm_gclasemov;
/

alter trigger wksp_wsdosrm.drm_gclasemov enable;


-- sqlcl_snapshot {"hash":"4f17d1cd0d59adbecdf4f4d1aa4d18a2b4055853","type":"TRIGGER","name":"DRM_GCLASEMOV","schemaName":"WKSP_WSDOSRM","sxml":""}