create or replace editionable trigger wksp_wsdosrm.drm_gparamempresa before
    insert or update on wksp_wsdosrm.drm_tparamempresa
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
end drm_gparamempresa;
/

alter trigger wksp_wsdosrm.drm_gparamempresa enable;


-- sqlcl_snapshot {"hash":"7f2be59a013596fcf151c803003cf4d354b3ba65","type":"TRIGGER","name":"DRM_GPARAMEMPRESA","schemaName":"WKSP_WSDOSRM","sxml":""}