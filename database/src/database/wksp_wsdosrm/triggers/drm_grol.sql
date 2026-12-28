create or replace editionable trigger wksp_wsdosrm.drm_grol before
    insert or update on wksp_wsdosrm.drm_trol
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
end drm_grol;
/

alter trigger wksp_wsdosrm.drm_grol enable;


-- sqlcl_snapshot {"hash":"cd1e8a8a0c0bb039b63206c042050314816d69e8","type":"TRIGGER","name":"DRM_GROL","schemaName":"WKSP_WSDOSRM","sxml":""}