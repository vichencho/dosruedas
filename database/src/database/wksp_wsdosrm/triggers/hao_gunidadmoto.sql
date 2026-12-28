create or replace editionable trigger wksp_wsdosrm.hao_gunidadmoto before
    insert or update on wksp_wsdosrm.hao_tunidadmoto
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
end hao_gunidadmoto;
/

alter trigger wksp_wsdosrm.hao_gunidadmoto enable;


-- sqlcl_snapshot {"hash":"505a1747d15e7cb37114a491e3ec6c22791eab15","type":"TRIGGER","name":"HAO_GUNIDADMOTO","schemaName":"WKSP_WSDOSRM","sxml":""}