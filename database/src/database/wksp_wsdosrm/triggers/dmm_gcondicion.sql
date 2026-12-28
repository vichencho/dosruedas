create or replace editionable trigger wksp_wsdosrm.dmm_gcondicion before
    insert or update on wksp_wsdosrm.dmm_tcondicion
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
end dmm_gcondicion;
/

alter trigger wksp_wsdosrm.dmm_gcondicion enable;


-- sqlcl_snapshot {"hash":"8687418aa71049341e7b3d948f0e312efa4f457b","type":"TRIGGER","name":"DMM_GCONDICION","schemaName":"WKSP_WSDOSRM","sxml":""}