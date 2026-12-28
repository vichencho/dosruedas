create or replace editionable trigger wksp_wsdosrm.drm_gcategoria before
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
end drm_gcategoria;
/

alter trigger wksp_wsdosrm.drm_gcategoria enable;


-- sqlcl_snapshot {"hash":"df1b95fbfcc3ab79224ec85a1a0cd6eb9bc38c08","type":"TRIGGER","name":"DRM_GCATEGORIA","schemaName":"WKSP_WSDOSRM","sxml":""}