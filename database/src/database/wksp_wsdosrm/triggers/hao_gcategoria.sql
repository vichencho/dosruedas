create or replace editionable trigger wksp_wsdosrm.hao_gcategoria before
    insert or update on wksp_wsdosrm.hao_tcategoria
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
end hao_gcategoria;
/

alter trigger wksp_wsdosrm.hao_gcategoria enable;


-- sqlcl_snapshot {"hash":"16c329e4330992870db6a508693fa6a13eaa6c03","type":"TRIGGER","name":"HAO_GCATEGORIA","schemaName":"WKSP_WSDOSRM","sxml":""}