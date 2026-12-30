whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
set serveroutput on
set verify off

declare
    l_count number;
begin
    if sys_context('USERENV', 'DB_NAME') is null
       or sys_context('USERENV', 'CON_NAME') is null
       or sys_context('USERENV', 'DB_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or sys_context('USERENV', 'CON_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or sys_context('USERENV', 'DB_NAME') <> upper('&1')
       or sys_context('USERENV', 'CON_NAME') <> upper('&2') then
        raise_application_error(-20200, 'Base o contenedor de pruebas incorrecto.');
    end if;

    select count(*) into l_count
      from apex_applications
     where application_id = 107
       and workspace = 'WS_DOSRM_TEST'
       and owner = 'WKSP_WSDOSRMTEST';
    if l_count <> 1 then
        raise_application_error(-20201, 'Aplicacion de pruebas no identificada.');
    end if;

    select count(*) into l_count
      from all_objects
     where owner = 'WKSP_WSDOSRMTEST'
       and object_name in ('DRM_TSOLICITUD', 'DRM_TSOLICITUDDET',
                           'DRM_SSOLICITUD', 'DRM_SSOLICITUDDET',
                           'DRM_QSOLICITUD', 'DRM_TSOLICITUD_ACTIVA_UK',
                           'DRM_TSOLICITUD_ID_PK', 'DRM_TSOLICITUDDET_ID_PK',
                           'DRM_TSOLICITUDDET_PRODUCTO_UK');
    if l_count <> 0 then
        raise_application_error(-20202, 'Ya existen objetos de la etapa 2; revisar antes de instalar.');
    end if;
    select count(*) into l_count from all_constraints
     where owner = 'WKSP_WSDOSRMTEST'
       and constraint_name in (
           'DRM_TSOLICITUD_ID_PK', 'DRM_TSOLICITUD_SEDE_FK', 'DRM_TSOLICITUD_CREA_FK',
           'DRM_TSOLICITUD_SOLICITA_FK', 'DRM_TSOLICITUD_ENVIA_FK', 'DRM_TSOLICITUD_RECIBE_FK',
           'DRM_TSOLICITUD_RECHAZA_FK', 'DRM_TSOLICITUD_ESTADO_CK', 'DRM_TSOLICITUDDET_ID_PK',
           'DRM_TSOLICITUDDET_SOLICITUD_FK', 'DRM_TSOLICITUDDET_PRODUCTO_FK',
           'DRM_TSOLICITUDDET_PRODUCTO_UK', 'DRM_TSOLICITUDDET_CANT_CK',
           'DRM_TSOLICITUDDET_ENV_CK', 'DRM_TSOLICITUDDET_REC_CK'
       );
    if l_count <> 0 then
        raise_application_error(-20202, 'Ya existen restricciones de la etapa 2; revisar antes de instalar.');
    end if;
end;
/

create sequence wksp_wsdosrmtest.drm_ssolicitud nocache;
create sequence wksp_wsdosrmtest.drm_ssolicituddet nocache;

create table wksp_wsdosrmtest.drm_tsolicitud (
    solicitud_id number default on null wksp_wsdosrmtest.drm_ssolicitud.nextval not null,
    solicitud_tsede number not null,
    solicitud_estado varchar2(12 char) default 'ABIERTA' not null,
    solicitud_observacion varchar2(300 char),
    solicitud_usuario_crea number not null,
    solicitud_usuario_solicita number,
    solicitud_usuario_envia number,
    solicitud_usuario_recibe number,
    solicitud_usuario_rechaza number,
    solicitud_fecha_solicita timestamp,
    solicitud_fecha_envia timestamp,
    solicitud_fecha_recibe timestamp,
    solicitud_fecha_rechaza timestamp,
    created timestamp default systimestamp not null,
    created_by varchar2(120 char) not null,
    updated timestamp default systimestamp not null,
    updated_by varchar2(120 char) not null,
    constraint drm_tsolicitud_id_pk primary key (solicitud_id),
    constraint drm_tsolicitud_sede_fk foreign key (solicitud_tsede)
        references wksp_wsdosrmtest.drm_tsede (sede_id),
    constraint drm_tsolicitud_crea_fk foreign key (solicitud_usuario_crea)
        references wksp_wsdosrmtest.drm_tusuario (usuario_id),
    constraint drm_tsolicitud_solicita_fk foreign key (solicitud_usuario_solicita)
        references wksp_wsdosrmtest.drm_tusuario (usuario_id),
    constraint drm_tsolicitud_envia_fk foreign key (solicitud_usuario_envia)
        references wksp_wsdosrmtest.drm_tusuario (usuario_id),
    constraint drm_tsolicitud_recibe_fk foreign key (solicitud_usuario_recibe)
        references wksp_wsdosrmtest.drm_tusuario (usuario_id),
    constraint drm_tsolicitud_rechaza_fk foreign key (solicitud_usuario_rechaza)
        references wksp_wsdosrmtest.drm_tusuario (usuario_id),
    constraint drm_tsolicitud_estado_ck
        check (solicitud_estado in ('ABIERTA', 'SOLICITADA', 'ENVIADA', 'RECIBIDA', 'RECHAZADA'))
);

create unique index wksp_wsdosrmtest.drm_tsolicitud_activa_uk
    on wksp_wsdosrmtest.drm_tsolicitud
    (case when solicitud_estado in ('ABIERTA', 'SOLICITADA', 'ENVIADA') then solicitud_tsede end);

create table wksp_wsdosrmtest.drm_tsolicituddet (
    solicituddet_id number default on null wksp_wsdosrmtest.drm_ssolicituddet.nextval not null,
    solicituddet_solicitud number not null,
    solicituddet_producto number not null,
    solicituddet_cantidad number(9, 0) not null,
    solicituddet_enviado number(9, 0),
    solicituddet_recibido number(9, 0),
    created timestamp default systimestamp not null,
    created_by varchar2(120 char) not null,
    updated timestamp default systimestamp not null,
    updated_by varchar2(120 char) not null,
    constraint drm_tsolicituddet_id_pk primary key (solicituddet_id),
    constraint drm_tsolicituddet_solicitud_fk foreign key (solicituddet_solicitud)
        references wksp_wsdosrmtest.drm_tsolicitud (solicitud_id),
    constraint drm_tsolicituddet_producto_fk foreign key (solicituddet_producto)
        references wksp_wsdosrmtest.drm_tproducto (producto_id),
    constraint drm_tsolicituddet_producto_uk unique (solicituddet_solicitud, solicituddet_producto),
    constraint drm_tsolicituddet_cant_ck check (solicituddet_cantidad > 0),
    constraint drm_tsolicituddet_env_ck check (solicituddet_enviado >= 0),
    constraint drm_tsolicituddet_rec_ck check (solicituddet_recibido >= 0)
);

create or replace package wksp_wsdosrmtest.drm_qsolicitud authid definer as
    procedure crear(p_sede number, p_usuario number, p_observacion varchar2, p_id out number);
    procedure guardar_linea(p_id number, p_producto number, p_cantidad number, p_usuario number);
    procedure eliminar_linea(p_id number, p_producto number, p_usuario number);
    procedure solicitar(p_id number, p_usuario number);
    procedure preparar_linea(p_id number, p_producto number, p_enviado number, p_usuario number);
    procedure enviar(p_id number, p_usuario number);
    procedure recibir(p_id number, p_usuario number);
    procedure rechazar(p_id number, p_usuario number, p_nueva_id out number);
end drm_qsolicitud;
/

create or replace package body wksp_wsdosrmtest.drm_qsolicitud as
    procedure solo_pruebas is
    begin
        if sys_context('USERENV', 'CURRENT_USER') <> 'WKSP_WSDOSRMTEST'
           or sys_context('USERENV', 'DB_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
           or sys_context('USERENV', 'CON_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV' then
            raise_application_error(-20203, 'El componente aislado solo puede ejecutarse en el esquema de pruebas.');
        end if;
    end;

    function usuario_activo(p_usuario number) return varchar2 is
        l_usuario wksp_wsdosrmtest.drm_tusuario.usuario_usuario%type;
    begin
        solo_pruebas;
        select usuario_usuario into l_usuario
          from wksp_wsdosrmtest.drm_tusuario
         where usuario_id = p_usuario and usuario_activo = 'S';
        return l_usuario;
    exception
        when no_data_found then
            raise_application_error(-20204, 'Usuario activo no encontrado.');
    end;

    procedure bloquear(p_id number, p_estado varchar2) is
        l_estado wksp_wsdosrmtest.drm_tsolicitud.solicitud_estado%type;
    begin
        select solicitud_estado into l_estado
          from wksp_wsdosrmtest.drm_tsolicitud
         where solicitud_id = p_id
           for update;
        if l_estado <> p_estado then
            raise_application_error(-20205, 'La solicitud no permite esta operacion en su estado actual.');
        end if;
    exception
        when no_data_found then
            raise_application_error(-20206, 'Solicitud no encontrada.');
    end;

    procedure validar_cantidad(p_cantidad number, p_cero boolean) is
    begin
        if p_cantidad is null or p_cantidad <> trunc(p_cantidad)
           or p_cantidad > 999999999
           or (p_cero and p_cantidad < 0)
           or (not p_cero and p_cantidad <= 0) then
            raise_application_error(-20207, 'La cantidad debe ser un entero dentro del rango permitido.');
        end if;
    end;

    procedure crear(p_sede number, p_usuario number, p_observacion varchar2, p_id out number) is
        l_usuario varchar2(120);
        l_count number;
    begin
        l_usuario := usuario_activo(p_usuario);
        select count(*) into l_count from wksp_wsdosrmtest.drm_tsede
         where sede_id = p_sede and sede_id not in (0, 999);
        if l_count <> 1 then
            raise_application_error(-20208, 'Sede solicitante invalida.');
        end if;
        insert into wksp_wsdosrmtest.drm_tsolicitud (
            solicitud_tsede, solicitud_observacion, solicitud_usuario_crea, created_by, updated_by
        ) values (p_sede, p_observacion, p_usuario, l_usuario, l_usuario)
        returning solicitud_id into p_id;
    exception
        when dup_val_on_index then
            raise_application_error(-20209, 'La sede ya tiene una solicitud activa.');
    end;

    procedure guardar_linea(p_id number, p_producto number, p_cantidad number, p_usuario number) is
        l_usuario varchar2(120);
        l_count number;
    begin
        l_usuario := usuario_activo(p_usuario);
        validar_cantidad(p_cantidad, false);
        bloquear(p_id, 'ABIERTA');
        select count(*) into l_count from wksp_wsdosrmtest.drm_tproducto
         where producto_id = p_producto and producto_activo = 'S';
        if l_count <> 1 then
            raise_application_error(-20210, 'Producto activo no encontrado.');
        end if;
        update wksp_wsdosrmtest.drm_tsolicituddet
           set solicituddet_cantidad = p_cantidad, updated = systimestamp, updated_by = l_usuario
         where solicituddet_solicitud = p_id and solicituddet_producto = p_producto;
        if sql%rowcount = 0 then
            insert into wksp_wsdosrmtest.drm_tsolicituddet (
                solicituddet_solicitud, solicituddet_producto, solicituddet_cantidad, created_by, updated_by
            ) values (p_id, p_producto, p_cantidad, l_usuario, l_usuario);
        end if;
        update wksp_wsdosrmtest.drm_tsolicitud
           set updated = systimestamp, updated_by = l_usuario where solicitud_id = p_id;
    end;

    procedure eliminar_linea(p_id number, p_producto number, p_usuario number) is
        l_usuario varchar2(120);
    begin
        l_usuario := usuario_activo(p_usuario);
        bloquear(p_id, 'ABIERTA');
        delete from wksp_wsdosrmtest.drm_tsolicituddet
         where solicituddet_solicitud = p_id and solicituddet_producto = p_producto;
        if sql%rowcount <> 1 then
            raise_application_error(-20211, 'Linea de solicitud no encontrada.');
        end if;
        update wksp_wsdosrmtest.drm_tsolicitud
           set updated = systimestamp, updated_by = l_usuario where solicitud_id = p_id;
    end;

    procedure solicitar(p_id number, p_usuario number) is
        l_usuario varchar2(120);
        l_count number;
    begin
        l_usuario := usuario_activo(p_usuario);
        bloquear(p_id, 'ABIERTA');
        select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicituddet
         where solicituddet_solicitud = p_id;
        if l_count = 0 then
            raise_application_error(-20212, 'La solicitud no contiene productos.');
        end if;
        update wksp_wsdosrmtest.drm_tsolicituddet
           set solicituddet_enviado = solicituddet_cantidad, updated = systimestamp, updated_by = l_usuario
         where solicituddet_solicitud = p_id;
        update wksp_wsdosrmtest.drm_tsolicitud
           set solicitud_estado = 'SOLICITADA', solicitud_usuario_solicita = p_usuario,
               solicitud_fecha_solicita = systimestamp, updated = systimestamp, updated_by = l_usuario
         where solicitud_id = p_id;
    end;

    procedure preparar_linea(p_id number, p_producto number, p_enviado number, p_usuario number) is
        l_usuario varchar2(120);
    begin
        l_usuario := usuario_activo(p_usuario);
        validar_cantidad(p_enviado, true);
        bloquear(p_id, 'SOLICITADA');
        update wksp_wsdosrmtest.drm_tsolicituddet
           set solicituddet_enviado = p_enviado, updated = systimestamp, updated_by = l_usuario
         where solicituddet_solicitud = p_id and solicituddet_producto = p_producto;
        if sql%rowcount <> 1 then
            raise_application_error(-20211, 'Linea de solicitud no encontrada.');
        end if;
    end;

    procedure enviar(p_id number, p_usuario number) is
        l_usuario varchar2(120);
        l_count number;
    begin
        l_usuario := usuario_activo(p_usuario);
        bloquear(p_id, 'SOLICITADA');
        select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicituddet
         where solicituddet_solicitud = p_id and solicituddet_enviado > 0;
        if l_count = 0 then
            raise_application_error(-20213, 'Debe enviarse al menos una unidad.');
        end if;
        update wksp_wsdosrmtest.drm_tsolicitud
           set solicitud_estado = 'ENVIADA', solicitud_usuario_envia = p_usuario,
               solicitud_fecha_envia = systimestamp, updated = systimestamp, updated_by = l_usuario
         where solicitud_id = p_id;
    end;

    procedure recibir(p_id number, p_usuario number) is
        l_usuario varchar2(120);
    begin
        l_usuario := usuario_activo(p_usuario);
        bloquear(p_id, 'ENVIADA');
        update wksp_wsdosrmtest.drm_tsolicituddet
           set solicituddet_recibido = solicituddet_enviado, updated = systimestamp, updated_by = l_usuario
         where solicituddet_solicitud = p_id;
        update wksp_wsdosrmtest.drm_tsolicitud
           set solicitud_estado = 'RECIBIDA', solicitud_usuario_recibe = p_usuario,
               solicitud_fecha_recibe = systimestamp, updated = systimestamp, updated_by = l_usuario
         where solicitud_id = p_id;
    end;

    procedure rechazar(p_id number, p_usuario number, p_nueva_id out number) is
        l_usuario varchar2(120);
        l_sede number;
        l_creador number;
    begin
        l_usuario := usuario_activo(p_usuario);
        bloquear(p_id, 'SOLICITADA');
        select solicitud_tsede, solicitud_usuario_crea
          into l_sede, l_creador
          from wksp_wsdosrmtest.drm_tsolicitud where solicitud_id = p_id;
        savepoint drm_solicitud_rechazo;
        update wksp_wsdosrmtest.drm_tsolicitud
           set solicitud_estado = 'RECHAZADA', solicitud_usuario_rechaza = p_usuario,
               solicitud_fecha_rechaza = systimestamp, updated = systimestamp, updated_by = l_usuario
         where solicitud_id = p_id;
        insert into wksp_wsdosrmtest.drm_tsolicitud (
            solicitud_tsede, solicitud_usuario_crea, created_by, updated_by
        ) values (l_sede, l_creador, l_usuario, l_usuario)
        returning solicitud_id into p_nueva_id;
    exception
        when others then
            if l_sede is not null then
                rollback to drm_solicitud_rechazo;
            end if;
            raise;
    end;
end drm_qsolicitud;
/

declare
    l_count number;
begin
    select count(*) into l_count from all_objects
     where owner = 'WKSP_WSDOSRMTEST' and object_name = 'DRM_QSOLICITUD'
       and object_type in ('PACKAGE', 'PACKAGE BODY') and status = 'VALID';
    if l_count <> 2 then
        raise_application_error(-20214, 'El paquete no compilo; revisar ALL_ERRORS en pruebas.');
    end if;
    dbms_output.put_line('ETAPA2_INSTALADA_EN_PRUEBAS');
end;
/
