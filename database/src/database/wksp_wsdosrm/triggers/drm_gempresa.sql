create or replace editionable trigger wksp_wsdosrm.drm_gempresa before
    insert or update on wksp_wsdosrm.drm_tempresa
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
end drm_gempresa;
/

alter trigger wksp_wsdosrm.drm_gempresa enable;


-- sqlcl_snapshot {"hash":"bd5440a5aaad732d6512fe919b07979733328183","type":"TRIGGER","name":"DRM_GEMPRESA","schemaName":"WKSP_WSDOSRM","sxml":""}