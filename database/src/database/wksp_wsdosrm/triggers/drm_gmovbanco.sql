create or replace editionable trigger wksp_wsdosrm.drm_gmovbanco before
    insert or update on wksp_wsdosrm.drm_tmovbanco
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
end drm_gmovbanco;
/

alter trigger wksp_wsdosrm.drm_gmovbanco enable;


-- sqlcl_snapshot {"hash":"070a5b378866e2dc1e352219198f05164113f37e","type":"TRIGGER","name":"DRM_GMOVBANCO","schemaName":"WKSP_WSDOSRM","sxml":""}