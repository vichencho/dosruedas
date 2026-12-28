create or replace editionable trigger wksp_wsdosrm.drm_gordeninvent before
    insert or update on wksp_wsdosrm.drm_tordeninvent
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
end drm_gordeninvent;
/

alter trigger wksp_wsdosrm.drm_gordeninvent enable;


-- sqlcl_snapshot {"hash":"c3096d5352472a856782288bda51fb88452775de","type":"TRIGGER","name":"DRM_GORDENINVENT","schemaName":"WKSP_WSDOSRM","sxml":""}