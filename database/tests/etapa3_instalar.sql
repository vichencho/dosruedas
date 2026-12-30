whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
set serveroutput on

declare
    l_count number;
    l_firma varchar2(64);
begin
    if sys_context('USERENV', 'DB_NAME') is null
       or sys_context('USERENV', 'CON_NAME') is null
       or sys_context('USERENV', 'DB_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or sys_context('USERENV', 'CON_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV' then
        raise_application_error(-20300, 'Destino incorrecto.');
    end if;
    select count(*) into l_count from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    if l_count <> 1 then
        raise_application_error(-20301, 'Aplicacion de pruebas incorrecta.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsede
     where upper(trim(sede_sede)) = 'DEPOSITO' and upper(trim(sede_sigla)) = 'DEP'
       and sede_tempresa = 1 and sede_id not in (0, 999);
    if l_count <> 1 then
        raise_application_error(-20310, 'No existe un deposito de pruebas unico.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicitud;
    if l_count <> 0 then
        raise_application_error(-20314, 'Hay solicitudes existentes; no migrar sin revisar.');
    end if;
    select count(*) into l_count from all_tab_columns
     where owner = 'WKSP_WSDOSRMTEST' and table_name = 'DRM_TSOLICITUD'
       and column_name = 'SOLICITUD_ORIGEN';
    if l_count <> 0 then
        raise_application_error(-20315, 'La columna de origen ya existe; revisar la migracion.');
    end if;
    select count(*) into l_count from all_constraints
     where owner = 'WKSP_WSDOSRMTEST' and constraint_name = 'DRM_TSOLICITUD_ORIGEN_FK';
    if l_count <> 0 then
        raise_application_error(-20315, 'La restriccion de origen ya existe; revisar la migracion.');
    end if;
    select standard_hash(listagg(text, '') within group (order by line), 'SHA256')
      into l_firma from all_source
     where owner = 'WKSP_WSDOSRMTEST' and name = 'DRM_QSOLICITUD'
       and type = 'PACKAGE BODY' and line > 1;
    if l_firma is null or l_firma <> 'C50B271463D79D6E2BAB9C4F3A167730237FC96F96F777B6AF77FBFBD7F1439B' then
        raise_application_error(-20316, 'El paquete instalado difiere de la etapa 2 revisada.');
    end if;
end;
/

alter table wksp_wsdosrmtest.drm_tsolicitud add (
    solicitud_origen number not null,
    constraint drm_tsolicitud_origen_fk foreign key (solicitud_origen)
        references wksp_wsdosrmtest.drm_tsede (sede_id)
);

@@etapa3_qsolicitud.sql

declare
    l_count number;
begin
    select count(*) into l_count from all_objects
     where owner = 'WKSP_WSDOSRMTEST' and object_name = 'DRM_QSOLICITUD'
       and object_type in ('PACKAGE', 'PACKAGE BODY') and status = 'VALID';
    if l_count <> 2 then
        raise_application_error(-20317, 'El paquete no compilo; revisar ALL_ERRORS.');
    end if;
    dbms_output.put_line('ETAPA3_INSTALADA_EN_PRUEBAS');
end;
/
