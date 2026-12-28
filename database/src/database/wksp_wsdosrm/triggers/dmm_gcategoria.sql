create or replace editionable trigger wksp_wsdosrm.dmm_gcategoria before
    insert or update on wksp_wsdosrm.dmm_tcategoria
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
end dmm_gcategoria;
/

alter trigger wksp_wsdosrm.dmm_gcategoria enable;


-- sqlcl_snapshot {"hash":"2352d99012107b26e0df9c49808619d03c426047","type":"TRIGGER","name":"DMM_GCATEGORIA","schemaName":"WKSP_WSDOSRM","sxml":""}