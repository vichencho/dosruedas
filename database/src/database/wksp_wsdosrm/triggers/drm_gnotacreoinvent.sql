create or replace editionable trigger wksp_wsdosrm.drm_gnotacreoinvent before
    insert or update on wksp_wsdosrm.drm_tnotacreoinvent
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
end drm_gnotacreoinvent;
/

alter trigger wksp_wsdosrm.drm_gnotacreoinvent enable;


-- sqlcl_snapshot {"hash":"3c4c44e5f7d22639390e30c943dd9968e4cc5eeb","type":"TRIGGER","name":"DRM_GNOTACREOINVENT","schemaName":"WKSP_WSDOSRM","sxml":""}