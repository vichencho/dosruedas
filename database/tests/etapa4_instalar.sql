whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
set serveroutput on

declare
    l_count number;
    l_firma varchar2(64);
    l_default varchar2(4000);
    l_id number;
begin
    if sys_context('USERENV', 'DB_NAME') is null
       or sys_context('USERENV', 'CON_NAME') is null
       or sys_context('USERENV', 'DB_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or sys_context('USERENV', 'CON_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV' then
        raise_application_error(-20400, 'Destino incorrecto.');
    end if;
    select count(*) into l_count from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    if l_count <> 1 then
        raise_application_error(-20401, 'Aplicacion de pruebas incorrecta.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsede
     where sede_id = 6 and sede_sede = 'DEPOSITO' and sede_sigla = 'DEP' and sede_tempresa = 1;
    if l_count <> 1 then
        raise_application_error(-20406, 'Deposito de pruebas no identificado.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicitud;
    if l_count <> 0 then
        raise_application_error(-20407, 'Existen solicitudes; revisar antes de instalar.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_trol
     where rol_id = 19 or upper(trim(rol_rol)) = 'ADMINISTRADOR SEDE DEPOSITO';
    if l_count <> 0 then
        raise_application_error(-20408, 'El rol previsto ya existe.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tusuario where usuario_trol = 19;
    if l_count <> 0 then
        raise_application_error(-20409, 'Hay usuarios asociados al identificador de rol previsto.');
    end if;
    select count(*) into l_count from all_objects
     where owner = 'WKSP_WSDOSRMTEST' and object_name = 'DRM_QSEG_SOLICITUD';
    if l_count <> 0 then
        raise_application_error(-20410, 'El paquete de seguridad ya existe.');
    end if;
    select standard_hash(listagg(text, '') within group (order by line), 'SHA256')
      into l_firma from all_source
     where owner = 'WKSP_WSDOSRMTEST' and name = 'DRM_QSOLICITUD'
       and type = 'PACKAGE BODY' and line > 1;
    if l_firma is null or l_firma <> '179EA4D39721F30D23F0F4A2B22152E36741B926FA7587B3386FB53C7881F991' then
        raise_application_error(-20411, 'El paquete instalado difiere de la etapa 3 revisada.');
    end if;
    select data_default into l_default from all_tab_columns
     where owner = 'WKSP_WSDOSRMTEST' and table_name = 'DRM_TROL' and column_name = 'ROL_ID';
    if l_default is null or not regexp_like(trim(l_default),
       '^"?WKSP_WSDOSRMTEST"?[.]"?DRM_SROL"?[.]"?NEXTVAL"?$', 'i') then
        raise_application_error(-20412, 'La secuencia del rol no corresponde a pruebas.');
    end if;
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and table_name = 'DRM_TROL' and status = 'ENABLED'
       and trigger_name = 'DRM_GROL';
    if l_count <> 1 then
        raise_application_error(-20413, 'No esta activo el trigger esperado de roles.');
    end if;
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and table_name = 'DRM_TROL' and status = 'ENABLED';
    if l_count <> 1 then
        raise_application_error(-20413, 'Hay triggers de rol adicionales no revisados.');
    end if;
    select count(*) into l_count from all_dependencies
     where owner = 'WKSP_WSDOSRMTEST' and type = 'TRIGGER' and name = 'DRM_GROL'
       and referenced_owner not in ('WKSP_WSDOSRMTEST', 'SYS', 'PUBLIC')
       and not regexp_like(referenced_owner, '^APEX_[0-9]+$');
    if l_count <> 0 then
        raise_application_error(-20413, 'El trigger de rol tiene dependencias externas no revisadas.');
    end if;
    l_id := wksp_wsdosrmtest.drm_srol.nextval;
    if l_id <> 19 then
        raise_application_error(-20414, 'La secuencia no produjo el identificador de rol previsto.');
    end if;
    insert into wksp_wsdosrmtest.drm_trol (rol_id, rol_tsede, rol_rol, rol_activo)
    values (l_id, 6, 'Administrador Sede Deposito', 'S');
end;
/

@@etapa4_seguridad.sql

declare
    l_count number;
begin
    select count(*) into l_count from all_objects
     where owner = 'WKSP_WSDOSRMTEST' and object_name = 'DRM_QSEG_SOLICITUD'
       and object_type in ('PACKAGE', 'PACKAGE BODY') and status = 'VALID';
    if l_count <> 2 then
        raise_application_error(-20415, 'El paquete de seguridad no compilo; revisar ALL_ERRORS.');
    end if;
end;
/

@@etapa4_qsolicitud.sql

declare
    l_count number;
begin
    select count(*) into l_count from all_objects
     where owner = 'WKSP_WSDOSRMTEST' and object_name = 'DRM_QSOLICITUD'
       and object_type in ('PACKAGE', 'PACKAGE BODY') and status = 'VALID';
    if l_count <> 2 then
        raise_application_error(-20416, 'El paquete de solicitudes no compilo; revisar ALL_ERRORS.');
    end if;
    dbms_output.put_line('ETAPA4_SEGURIDAD_INSTALADA_EN_PRUEBAS');
end;
/
