create or replace editionable trigger wksp_wsdosrm.drm_gproducto before
    insert or update on wksp_wsdosrm.drm_tproducto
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
end drm_gproducto;
/

alter trigger wksp_wsdosrm.drm_gproducto enable;


-- sqlcl_snapshot {"hash":"bd7c8d0ca5a8f112da5ed694b5dc0f63a172e474","type":"TRIGGER","name":"DRM_GPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":""}