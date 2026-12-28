create or replace editionable trigger wksp_wsdosrm.drm_gtraslado before
    insert or update on wksp_wsdosrm.drm_tcategoria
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
end drm_gtraslado;
/

alter trigger wksp_wsdosrm.drm_gtraslado enable;


-- sqlcl_snapshot {"hash":"95dee9b465c4c739780dc43249d2a6dbf57a1bd0","type":"TRIGGER","name":"DRM_GTRASLADO","schemaName":"WKSP_WSDOSRM","sxml":""}