create or replace editionable trigger wksp_wsdosrm.drm_gordenformapago before
    insert or update on wksp_wsdosrm.drm_tordenformapago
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
end drm_gordenformapago;
/

alter trigger wksp_wsdosrm.drm_gordenformapago enable;


-- sqlcl_snapshot {"hash":"e07a8f7368dbcd3643c7bb3a6081f3470bc3ea87","type":"TRIGGER","name":"DRM_GORDENFORMAPAGO","schemaName":"WKSP_WSDOSRM","sxml":""}