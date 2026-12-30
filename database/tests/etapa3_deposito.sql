whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
set serveroutput on

declare
    l_count number;
    l_next number;
    l_id number;
    l_productos number;
    l_default varchar2(4000);
begin
    if sys_context('USERENV', 'DB_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or sys_context('USERENV', 'CON_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or sys_context('USERENV', 'DB_NAME') is null
       or sys_context('USERENV', 'CON_NAME') is null then
        raise_application_error(-20300, 'Destino incorrecto.');
    end if;
    select count(*) into l_count from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    if l_count <> 1 then
        raise_application_error(-20301, 'Aplicacion de pruebas incorrecta.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsede
     where upper(trim(sede_sede)) = 'DEPOSITO' or upper(trim(sede_sigla)) = 'DEP';
    if l_count <> 0 then
        raise_application_error(-20302, 'Ya existe una sede con ese nombre o sigla.');
    end if;
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and status = 'ENABLED'
       and ((table_name = 'DRM_TINVENT' and trigger_name = 'DRM_GINVENT')
         or (table_name = 'DRM_TSEDE' and trigger_name = 'DRM_GSEDE'));
    if l_count <> 2 then
        raise_application_error(-20303, 'Faltan triggers esperados.');
    end if;
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and status = 'ENABLED'
       and table_name in ('DRM_TINVENT', 'DRM_TSEDE');
    if l_count <> 2 then
        raise_application_error(-20303, 'Hay triggers adicionales no revisados.');
    end if;
    for r in (
        select 'DRM_TSEDE' tabla, 'SEDE_ID' columna, 'DRM_SSEDE' secuencia from dual union all
        select 'DRM_TINVENT', 'INVENT_ID', 'DRM_SINVENT' from dual union all
        select 'DRM_TAUDIT', 'AUDIT_ID', 'DRM_SAUDIT' from dual
    ) loop
        select data_default into l_default from all_tab_columns
         where owner = 'WKSP_WSDOSRMTEST' and table_name = r.tabla and column_name = r.columna;
        if l_default is null or not regexp_like(trim(l_default),
             '^"?WKSP_WSDOSRMTEST"?[.]"?' || r.secuencia || '"?[.]"?NEXTVAL"?$', 'i') then
            raise_application_error(-20304, 'Secuencia de pruebas incorrecta: ' || r.tabla);
        end if;
    end loop;
    select last_number into l_next from all_sequences
     where sequence_owner = 'WKSP_WSDOSRMTEST' and sequence_name = 'DRM_SSEDE'
       and increment_by = 1 and cycle_flag = 'N';
    if l_next >= 999 then
        raise_application_error(-20305, 'La secuencia puede alcanzar la sede reservada 999.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tempresa where empresa_id = 1;
    if l_count <> 1 then
        raise_application_error(-20306, 'Empresa de pruebas no encontrada.');
    end if;
    select count(*) into l_count from all_dependencies
     where owner = 'WKSP_WSDOSRMTEST' and type = 'TRIGGER'
       and name in ('DRM_GINVENT', 'DRM_GSEDE')
       and referenced_owner not in ('WKSP_WSDOSRMTEST', 'SYS', 'PUBLIC')
       and not regexp_like(referenced_owner, '^APEX_[0-9]+$');
    if l_count <> 0 then
        raise_application_error(-20307, 'Existen dependencias externas no revisadas.');
    end if;

    insert into wksp_wsdosrmtest.drm_tsede (sede_tempresa, sede_sede, sede_sigla)
    values (1, 'DEPOSITO', 'DEP') returning sede_id into l_id;
    if l_id in (0, 999) then
        raise_application_error(-20305, 'La secuencia produjo una sede reservada.');
    end if;
    insert into wksp_wsdosrmtest.drm_tinvent (invent_tproducto, invent_tsede, invent_existencia)
    select producto_id, l_id, 0 from wksp_wsdosrmtest.drm_tproducto;
    l_productos := sql%rowcount;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = l_id and invent_existencia = 0;
    if l_count <> l_productos then
        raise_application_error(-20308, 'No se inicializo el inventario completo.');
    end if;
    commit;
    dbms_output.put_line('ETAPA3_DEPOSITO_CREADO:' || l_id || ':' || l_productos);
end;
/
