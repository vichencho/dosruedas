create or replace editionable trigger wksp_wsdosrm.drm_gsede before
    insert or update on wksp_wsdosrm.drm_tsede
    for each row
begin
    if inserting then
        :new.created := sysdate;
        :new.created_by := coalesce(
            sys_context('APEX$SESSION', 'APP_USER'),
            user
        );
    end if;

    :new.updated := sysdate;
    :new.updated_by := coalesce(
        sys_context('APEX$SESSION', 'APP_USER'),
        user
    );
end drm_gsede;
/

alter trigger wksp_wsdosrm.drm_gsede enable;


-- sqlcl_snapshot {"hash":"53ffd70d52d5c316c937b0a48c3acee3305dedcf","type":"TRIGGER","name":"DRM_GSEDE","schemaName":"WKSP_WSDOSRM","sxml":""}