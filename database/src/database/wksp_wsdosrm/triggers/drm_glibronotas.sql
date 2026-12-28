create or replace editionable trigger wksp_wsdosrm.drm_glibronotas before
    insert or update on wksp_wsdosrm.drm_tlibronotas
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
end drm_ginvent;
/

alter trigger wksp_wsdosrm.drm_glibronotas enable;


-- sqlcl_snapshot {"hash":"82821d3084e732351466815ed00596412f9dcd08","type":"TRIGGER","name":"DRM_GLIBRONOTAS","schemaName":"WKSP_WSDOSRM","sxml":""}