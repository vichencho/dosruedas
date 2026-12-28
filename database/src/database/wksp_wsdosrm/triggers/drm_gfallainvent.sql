create or replace editionable trigger wksp_wsdosrm.drm_gfallainvent before
    insert or update on wksp_wsdosrm.drm_tfallainvent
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
end drm_gfallainvent;
/

alter trigger wksp_wsdosrm.drm_gfallainvent enable;


-- sqlcl_snapshot {"hash":"62d27c441e5c849d16510a95ae3d30e73edef935","type":"TRIGGER","name":"DRM_GFALLAINVENT","schemaName":"WKSP_WSDOSRM","sxml":""}