create or replace editionable trigger wksp_wsdosrm.drm_fgnotacre before
    insert or update on wksp_wsdosrm.drm_tnotacre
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
end drm_fgnotacre;
/

alter trigger wksp_wsdosrm.drm_fgnotacre enable;


-- sqlcl_snapshot {"hash":"271fe7c9216ae7b04468f7ccec9bb647a312cef2","type":"TRIGGER","name":"DRM_FGNOTACRE","schemaName":"WKSP_WSDOSRM","sxml":""}