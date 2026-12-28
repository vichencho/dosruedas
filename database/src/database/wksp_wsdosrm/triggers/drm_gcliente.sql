create or replace editionable trigger wksp_wsdosrm.drm_gcliente before
    insert or update on wksp_wsdosrm.drm_tcliente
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

alter trigger wksp_wsdosrm.drm_gcliente enable;


-- sqlcl_snapshot {"hash":"14baf006f27fbb376df940b7ae7caa429379146c","type":"TRIGGER","name":"DRM_GCLIENTE","schemaName":"WKSP_WSDOSRM","sxml":""}