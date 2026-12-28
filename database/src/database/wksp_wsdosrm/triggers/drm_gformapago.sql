create or replace editionable trigger wksp_wsdosrm.drm_gformapago before
    insert or update on wksp_wsdosrm.drm_tformapago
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
end drm_gformapago;
/

alter trigger wksp_wsdosrm.drm_gformapago enable;


-- sqlcl_snapshot {"hash":"d9346dec1ae59490b9a757b8e791602c5f04fc82","type":"TRIGGER","name":"DRM_GFORMAPAGO","schemaName":"WKSP_WSDOSRM","sxml":""}