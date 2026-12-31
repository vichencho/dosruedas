whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
set serveroutput on
alter session disable parallel dml;

declare
    l_workspace number;
    l_count number;
    l_b1 number;
    l_b2 number;
    l_vendedor number;
    l_deposito number;
    l_global number;
    l_inactivo number;
    l_producto number;
    l_solicitud number;
    l_nueva number;
    l_nombre varchar2(80) := 'TEST_E4_' || rawtohex(sys_guid());
    l_sesion boolean := false;
    l_fixture_iniciado boolean := false;

    procedure cambiar_sesion(p_usuario number) is
        l_usuario varchar2(120);
    begin
        if l_sesion then
            apex_session.delete_session;
            l_sesion := false;
        end if;
        select usuario_usuario into l_usuario from wksp_wsdosrmtest.drm_tusuario where usuario_id = p_usuario;
        apex_util.set_security_group_id(l_workspace);
        apex_session.create_session(p_app_id => 107, p_page_id => 1, p_username => l_usuario);
        l_sesion := true;
    end;

    procedure limpiar is
    begin
        if not l_fixture_iniciado then
            return;
        end if;
        if l_sesion then
            apex_session.delete_session;
            l_sesion := false;
        end if;
        delete from wksp_wsdosrmtest.drm_tsolicituddet d
         where exists (
             select 1 from wksp_wsdosrmtest.drm_tsolicitud s
              where s.solicitud_id = d.solicituddet_solicitud
                and s.solicitud_usuario_crea = l_b1
                and exists (select 1 from wksp_wsdosrmtest.drm_tusuario u
                             where u.usuario_id = l_b1 and u.usuario_usuario = l_nombre || '_B1')
         );
        delete from wksp_wsdosrmtest.drm_tsolicitud s
         where s.solicitud_usuario_crea = l_b1
           and exists (select 1 from wksp_wsdosrmtest.drm_tusuario u
                        where u.usuario_id = l_b1 and u.usuario_usuario = l_nombre || '_B1');
        delete from wksp_wsdosrmtest.drm_tusuario
         where usuario_id in (l_b1, l_b2, l_vendedor, l_deposito, l_global, l_inactivo)
           and usuario_usuario in (l_nombre || '_B1', l_nombre || '_B2', l_nombre || '_VEN',
                                   l_nombre || '_DEP', l_nombre || '_GLB', l_nombre || '_INA');
        commit;
    end;
begin
    if sys_context('USERENV', 'DB_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or sys_context('USERENV', 'CON_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or sys_context('USERENV', 'DB_NAME') is null
       or sys_context('USERENV', 'CON_NAME') is null then
        raise_application_error(-20420, 'Destino incorrecto.');
    end if;
    select workspace_id into l_workspace from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and table_name = 'DRM_TUSUARIO'
       and status = 'ENABLED' and trigger_name = 'DRM_GUSUARIO';
    if l_count <> 1 then
        raise_application_error(-20421, 'Trigger de usuario esperado no disponible.');
    end if;
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and table_name = 'DRM_TUSUARIO' and status = 'ENABLED';
    if l_count <> 1 then
        raise_application_error(-20421, 'Hay triggers de usuario adicionales no revisados.');
    end if;
    select count(*) into l_count from all_dependencies
     where owner = 'WKSP_WSDOSRMTEST' and type = 'TRIGGER' and name = 'DRM_GUSUARIO'
       and referenced_owner not in ('WKSP_WSDOSRMTEST', 'SYS', 'PUBLIC')
       and not regexp_like(referenced_owner, '^APEX_[0-9]+$');
    if l_count <> 0 then
        raise_application_error(-20421, 'El trigger de usuario tiene dependencias externas no revisadas.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_trol
     where rol_id = 19 and rol_tsede = 6 and rol_rol = 'Administrador Sede Deposito' and rol_activo = 'S';
    if l_count <> 1 then
        raise_application_error(-20422, 'Rol de deposito de pruebas no identificado.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicitud
     where solicitud_tsede = 1 and solicitud_estado in ('ABIERTA', 'SOLICITADA', 'ENVIADA');
    if l_count <> 0 then
        raise_application_error(-20423, 'La sede de pruebas ya tiene una solicitud activa.');
    end if;
    select min(producto_id) into l_producto from wksp_wsdosrmtest.drm_tproducto where producto_activo = 'S';
    if l_producto is null then
        raise_application_error(-20424, 'No hay producto activo de pruebas.');
    end if;
    dbms_output.put_line('ETAPA4_FIXTURE:' || l_nombre);
    l_fixture_iniciado := true;
    l_b1 := wksp_wsdosrmtest.drm_susuario.nextval;
    l_b2 := wksp_wsdosrmtest.drm_susuario.nextval;
    l_vendedor := wksp_wsdosrmtest.drm_susuario.nextval;
    l_deposito := wksp_wsdosrmtest.drm_susuario.nextval;
    l_global := wksp_wsdosrmtest.drm_susuario.nextval;
    l_inactivo := wksp_wsdosrmtest.drm_susuario.nextval;
    insert into wksp_wsdosrmtest.drm_tusuario (usuario_id, usuario_trol, usuario_usuario, usuario_nombre, usuario_activo)
    values (l_b1, 3, l_nombre || '_B1', 'Prueba B1', 'S');
    insert into wksp_wsdosrmtest.drm_tusuario (usuario_id, usuario_trol, usuario_usuario, usuario_nombre, usuario_activo)
    values (l_b2, 4, l_nombre || '_B2', 'Prueba B2', 'S');
    insert into wksp_wsdosrmtest.drm_tusuario (usuario_id, usuario_trol, usuario_usuario, usuario_nombre, usuario_activo)
    values (l_vendedor, 6, l_nombre || '_VEN', 'Prueba vendedor', 'S');
    insert into wksp_wsdosrmtest.drm_tusuario (usuario_id, usuario_trol, usuario_usuario, usuario_nombre, usuario_activo)
    values (l_deposito, 19, l_nombre || '_DEP', 'Prueba deposito', 'S');
    insert into wksp_wsdosrmtest.drm_tusuario (usuario_id, usuario_trol, usuario_usuario, usuario_nombre, usuario_activo)
    values (l_global, 2, l_nombre || '_GLB', 'Prueba global', 'S');
    insert into wksp_wsdosrmtest.drm_tusuario (usuario_id, usuario_trol, usuario_usuario, usuario_nombre, usuario_activo)
    values (l_inactivo, 3, l_nombre || '_INA', 'Prueba inactivo', 'N');
    commit;

    begin
        wksp_wsdosrmtest.drm_qseg_solicitud.verificar_usuario(l_b1);
        raise_application_error(-20425, 'Se acepto acceso sin sesion APEX.');
    exception when others then if sqlcode <> -20402 then raise; end if;
    end;
    cambiar_sesion(l_b1);
    begin
        wksp_wsdosrmtest.drm_qsolicitud.crear(1, l_b2, null, l_solicitud);
        raise_application_error(-20426, 'Se acepto suplantar otro usuario.');
    exception when others then if sqlcode <> -20403 then raise; end if;
    end;
    begin
        wksp_wsdosrmtest.drm_qsolicitud.crear(2, l_b1, null, l_solicitud);
        raise_application_error(-20427, 'Se acepto crear para otra sede.');
    exception when others then if sqlcode <> -20405 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qsolicitud.crear(1, l_b1, l_nombre, l_solicitud);
    wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_solicitud, l_producto, 3, l_b1);
    wksp_wsdosrmtest.drm_qsolicitud.solicitar(l_solicitud, l_b1);
    begin
        wksp_wsdosrmtest.drm_qsolicitud.preparar_linea(l_solicitud, l_producto, 2, l_b1);
        raise_application_error(-20428, 'La sede preparo el pedido de deposito.');
    exception when others then if sqlcode <> -20405 then raise; end if;
    end;
    commit;

    cambiar_sesion(l_b2);
    begin
        wksp_wsdosrmtest.drm_qsolicitud.recibir(l_solicitud, l_b2);
        raise_application_error(-20429, 'Otra sede accedio a la solicitud.');
    exception when others then if sqlcode <> -20405 then raise; end if;
    end;
    cambiar_sesion(l_vendedor);
    begin
        wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(l_vendedor, 1, 'SEDE');
        raise_application_error(-20430, 'Se autorizo a un vendedor.');
    exception when others then if sqlcode <> -20405 then raise; end if;
    end;
    cambiar_sesion(l_inactivo);
    begin
        wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(l_inactivo, 1, 'SEDE');
        raise_application_error(-20431, 'Se autorizo a un usuario inactivo.');
    exception when others then if sqlcode <> -20403 then raise; end if;
    end;
    cambiar_sesion(l_global);
    wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(l_global, 1, 'SEDE');
    wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(l_global, 2, 'DEPOSITO');
    cambiar_sesion(l_deposito);
    begin
        wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(l_deposito, 1, 'SEDE');
        raise_application_error(-20432, 'El deposito pudo actuar como sede.');
    exception when others then if sqlcode <> -20405 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qsolicitud.preparar_linea(l_solicitud, l_producto, 2, l_deposito);
    wksp_wsdosrmtest.drm_qsolicitud.rechazar(l_solicitud, l_deposito, l_nueva);

    for r in (
        select rol_id, rol_tsede
          from wksp_wsdosrmtest.drm_trol
         where rol_id in (3, 4, 5, 10, 14, 15, 16, 17)
           and rol_activo = 'S' and rol_tsede in (1, 2, 3, 4)
    ) loop
        update wksp_wsdosrmtest.drm_tusuario set usuario_trol = r.rol_id where usuario_id = l_b1;
        cambiar_sesion(l_b1);
        wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(l_b1, r.rol_tsede, 'SEDE');
        begin
            wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(
                l_b1, case when r.rol_tsede = 1 then 2 else 1 end, 'SEDE');
            raise_application_error(-20433, 'Un rol de sede accedio a otra sede: ' || r.rol_id);
        exception when others then if sqlcode <> -20405 then raise; end if;
        end;
        begin
            wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(l_b1, r.rol_tsede, 'DEPOSITO');
            raise_application_error(-20434, 'Un rol de sede accedio a deposito: ' || r.rol_id);
        exception when others then if sqlcode <> -20405 then raise; end if;
        end;
    end loop;
    select count(*) into l_count from wksp_wsdosrmtest.drm_trol
     where rol_id in (3, 4, 5, 10, 14, 15, 16, 17)
       and rol_activo = 'S' and rol_tsede in (1, 2, 3, 4);
    if l_count <> 8 then
        raise_application_error(-20435, 'No se probaron todos los roles de sede previstos.');
    end if;

    for r in (
        select rol_id from wksp_wsdosrmtest.drm_trol
         where rol_id in (1, 2, 9) and rol_activo = 'S' and rol_tsede = 999
    ) loop
        update wksp_wsdosrmtest.drm_tusuario set usuario_trol = r.rol_id where usuario_id = l_b1;
        cambiar_sesion(l_b1);
        wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(l_b1, 1, 'SEDE');
        wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(l_b1, 2, 'DEPOSITO');
    end loop;
    select count(*) into l_count from wksp_wsdosrmtest.drm_trol
     where rol_id in (1, 2, 9) and rol_activo = 'S' and rol_tsede = 999;
    if l_count <> 3 then
        raise_application_error(-20436, 'No se probaron todos los roles globales previstos.');
    end if;

    for r in (
        select rol_id, rol_tsede from wksp_wsdosrmtest.drm_trol
         where rol_id in (6, 7, 8, 11, 12, 13, 18) and rol_activo = 'S'
    ) loop
        update wksp_wsdosrmtest.drm_tusuario set usuario_trol = r.rol_id where usuario_id = l_b1;
        cambiar_sesion(l_b1);
        begin
            wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(l_b1, r.rol_tsede, 'SEDE');
            raise_application_error(-20437, 'Se autorizo un rol no previsto para sede: ' || r.rol_id);
        exception when others then if sqlcode <> -20405 then raise; end if;
        end;
        begin
            wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(l_b1, 1, 'DEPOSITO');
            raise_application_error(-20438, 'Se autorizo un rol no previsto para deposito: ' || r.rol_id);
        exception when others then if sqlcode <> -20405 then raise; end if;
        end;
    end loop;
    select count(*) into l_count from wksp_wsdosrmtest.drm_trol
     where rol_id in (6, 7, 8, 11, 12, 13, 18) and rol_activo = 'S';
    if l_count <> 7 then
        raise_application_error(-20439, 'No se probaron todos los roles excluidos previstos.');
    end if;
    limpiar;
    dbms_output.put_line('ETAPA4_AUTORIZACIONES_OK_LIMPIAS');
exception
    when others then
        rollback;
        limpiar;
        raise;
end;
/
