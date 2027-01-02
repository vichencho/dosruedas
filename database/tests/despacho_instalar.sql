whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
set serveroutput on

declare
    l_count number;
begin
    if nvl(sys_context('USERENV', 'DB_NAME'), 'X') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or nvl(sys_context('USERENV', 'CON_NAME'), 'X') <> 'G7F19E205F7D93A_MYAPEXDEV' then
        raise_application_error(-20500, 'Destino incorrecto.');
    end if;
    select count(*) into l_count from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    if l_count <> 1 then
        raise_application_error(-20501, 'Aplicacion de pruebas incorrecta.');
    end if;
    select count(*) into l_count from all_objects
     where owner = 'WKSP_WSDOSRMTEST'
       and object_name in ('DRM_TDESPACHO', 'DRM_TDESPACHODET', 'DRM_SDESPACHO',
                           'DRM_SDESPACHODET', 'DRM_QDESPACHO', 'DRM_TDESPACHO_ACTIVA_UK',
                           'DRM_TDESPACHO_PK', 'DRM_TDESPACHODET_PK', 'DRM_TDESPACHODET_PROD_UK');
    if l_count <> 0 then
        raise_application_error(-20502, 'Ya existen objetos de despacho; inspeccionar antes de instalar.');
    end if;
    select count(*) into l_count from all_constraints
     where owner = 'WKSP_WSDOSRMTEST'
       and constraint_name in ('DRM_TDESPACHO_PK', 'DRM_TDESPACHO_SEDE_FK',
           'DRM_TDESPACHO_ORIGEN_FK', 'DRM_TDESPACHO_CREA_FK', 'DRM_TDESPACHO_ENVIA_FK',
           'DRM_TDESPACHO_RECIBE_FK', 'DRM_TDESPACHO_ESTADO_CK', 'DRM_TDESPACHODET_PK',
           'DRM_TDESPACHODET_CAB_FK', 'DRM_TDESPACHODET_PROD_FK',
           'DRM_TDESPACHODET_PROD_UK', 'DRM_TDESPACHODET_CANT_CK');
    if l_count <> 0 then
        raise_application_error(-20502, 'Ya existen restricciones de despacho; inspeccionar antes de instalar.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsede
     where sede_id = 6 and sede_sede = 'DEPOSITO' and sede_sigla = 'DEP' and sede_tempresa = 1;
    if l_count <> 1 then
        raise_application_error(-20503, 'Deposito de pruebas no identificado.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_trol
     where rol_id = 19 and rol_tsede = 6 and rol_rol = 'Administrador Sede Deposito' and rol_activo = 'S';
    if l_count <> 1 then
        raise_application_error(-20504, 'Rol de deposito de pruebas no identificado.');
    end if;
end;
/

create sequence wksp_wsdosrmtest.drm_sdespacho nocache;
create sequence wksp_wsdosrmtest.drm_sdespachodet nocache;

create table wksp_wsdosrmtest.drm_tdespacho (
    despacho_id number default on null wksp_wsdosrmtest.drm_sdespacho.nextval not null,
    despacho_tsede_origen number not null,
    despacho_tsede_destino number not null,
    despacho_estado varchar2(12 char) default 'ABIERTA' not null,
    despacho_observacion varchar2(300 char),
    despacho_version number default 1 not null,
    despacho_tusuario_crea number not null,
    despacho_tusuario_despacha number,
    despacho_tusuario_recibe number,
    despacho_fecha_despacha timestamp,
    despacho_fecha_recibe timestamp,
    created timestamp default systimestamp not null,
    created_by varchar2(120 char) not null,
    updated timestamp default systimestamp not null,
    updated_by varchar2(120 char) not null,
    constraint drm_tdespacho_pk primary key (despacho_id),
    constraint drm_tdespacho_origen_fk foreign key (despacho_tsede_origen)
        references wksp_wsdosrmtest.drm_tsede (sede_id),
    constraint drm_tdespacho_sede_fk foreign key (despacho_tsede_destino)
        references wksp_wsdosrmtest.drm_tsede (sede_id),
    constraint drm_tdespacho_crea_fk foreign key (despacho_tusuario_crea)
        references wksp_wsdosrmtest.drm_tusuario (usuario_id),
    constraint drm_tdespacho_envia_fk foreign key (despacho_tusuario_despacha)
        references wksp_wsdosrmtest.drm_tusuario (usuario_id),
    constraint drm_tdespacho_recibe_fk foreign key (despacho_tusuario_recibe)
        references wksp_wsdosrmtest.drm_tusuario (usuario_id),
    constraint drm_tdespacho_estado_ck check (despacho_estado in ('ABIERTA', 'DESPACHADA', 'RECIBIDA'))
);

create unique index wksp_wsdosrmtest.drm_tdespacho_activa_uk
    on wksp_wsdosrmtest.drm_tdespacho
    (case when despacho_estado in ('ABIERTA', 'DESPACHADA') then despacho_tsede_destino end);

create table wksp_wsdosrmtest.drm_tdespachodet (
    despachodet_id number default on null wksp_wsdosrmtest.drm_sdespachodet.nextval not null,
    despachodet_tdespacho number not null,
    despachodet_tproducto number not null,
    despachodet_cantidad number(9, 0) not null,
    created timestamp default systimestamp not null,
    created_by varchar2(120 char) not null,
    updated timestamp default systimestamp not null,
    updated_by varchar2(120 char) not null,
    constraint drm_tdespachodet_pk primary key (despachodet_id),
    constraint drm_tdespachodet_cab_fk foreign key (despachodet_tdespacho)
        references wksp_wsdosrmtest.drm_tdespacho (despacho_id),
    constraint drm_tdespachodet_prod_fk foreign key (despachodet_tproducto)
        references wksp_wsdosrmtest.drm_tproducto (producto_id),
    constraint drm_tdespachodet_prod_uk unique (despachodet_tdespacho, despachodet_tproducto),
    constraint drm_tdespachodet_cant_ck check (despachodet_cantidad > 0)
);

@@despacho_api.sql

declare
    l_count number;
begin
    select count(*) into l_count from all_objects
     where owner = 'WKSP_WSDOSRMTEST' and object_name = 'DRM_QDESPACHO'
       and object_type in ('PACKAGE', 'PACKAGE BODY') and status = 'VALID';
    if l_count <> 2 then
        raise_application_error(-20505, 'El paquete de despacho no compilo; revisar ALL_ERRORS.');
    end if;
    dbms_output.put_line('DESPACHO_INSTALADO_EN_PRUEBAS');
end;
/
