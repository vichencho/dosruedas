whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
set serveroutput on

declare
    l_deposito number;
    l_sede number;
    l_usuario number;
    l_categoria number;
    l_marca number;
    l_p1 number;
    l_p2 number;
    l_id number;
    l_nueva number;
    l_count number;
    l_valor number;
    l_default varchar2(4000);
    l_workspace number;
    l_usuario_nombre varchar2(120);
    l_sesion boolean := false;

    procedure comprobar(p_ok boolean, p_mensaje varchar2) is
    begin
        if p_ok is null or not p_ok then
            raise_application_error(-20970, p_mensaje);
        end if;
    end;
begin
    if sys_context('USERENV', 'DB_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or sys_context('USERENV', 'CON_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or sys_context('USERENV', 'DB_NAME') is null
       or sys_context('USERENV', 'CON_NAME') is null then
        raise_application_error(-20971, 'Destino incorrecto.');
    end if;
    select count(*) into l_count from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    comprobar(l_count = 1, 'Aplicacion de pruebas incorrecta.');
    select workspace_id into l_workspace from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and status = 'ENABLED'
       and ((table_name = 'DRM_TINVENT' and trigger_name = 'DRM_GINVENT')
         or (table_name = 'DRM_TPRODUCTO' and trigger_name in ('DRM_GPRODUCTO', 'DRM_TINVENT_PRODUCTO_INS')));
    comprobar(l_count = 3, 'Faltan triggers de pruebas esperados.');
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and status = 'ENABLED'
       and table_name in ('DRM_TINVENT', 'DRM_TPRODUCTO');
    comprobar(l_count = 3, 'Hay triggers adicionales no revisados.');
    select count(*) into l_count from all_dependencies
     where owner = 'WKSP_WSDOSRMTEST' and type = 'TRIGGER'
       and name in ('DRM_GINVENT', 'DRM_GPRODUCTO', 'DRM_TINVENT_PRODUCTO_INS')
       and referenced_owner not in ('WKSP_WSDOSRMTEST', 'SYS', 'PUBLIC')
       and not regexp_like(referenced_owner, '^APEX_[0-9]+$');
    comprobar(l_count = 0, 'Hay dependencias externas no revisadas.');
    for r in (
        select 'DRM_TINVENT' tabla, 'INVENT_ID' columna, 'DRM_SINVENT' secuencia from dual union all
        select 'DRM_TAUDIT', 'AUDIT_ID', 'DRM_SAUDIT' from dual
    ) loop
        select data_default into l_default from all_tab_columns
         where owner = 'WKSP_WSDOSRMTEST' and table_name = r.tabla and column_name = r.columna;
        comprobar(l_default is not null and regexp_like(trim(l_default),
             '^"?WKSP_WSDOSRMTEST"?[.]"?' || r.secuencia || '"?[.]"?NEXTVAL"?$', 'i'),
             'Secuencia de pruebas incorrecta: ' || r.tabla);
    end loop;
    select count(*), min(sede_id) into l_count, l_deposito from wksp_wsdosrmtest.drm_tsede
     where upper(trim(sede_sede)) = 'DEPOSITO' and upper(trim(sede_sigla)) = 'DEP'
       and sede_tempresa = 1;
    comprobar(l_count = 1, 'Deposito no encontrado.');
    select min(sede_id) into l_sede from wksp_wsdosrmtest.drm_tsede s
     where sede_id not in (0, 999, l_deposito) and sede_tempresa = 1
       and not exists (select 1 from wksp_wsdosrmtest.drm_tsolicitud q
                        where q.solicitud_tsede = s.sede_id
                          and q.solicitud_estado in ('ABIERTA', 'SOLICITADA', 'ENVIADA'));
    select min(u.usuario_id) into l_usuario from wksp_wsdosrmtest.drm_tusuario u
     join wksp_wsdosrmtest.drm_trol r on r.rol_id = u.usuario_trol
     where u.usuario_activo = 'S' and r.rol_activo = 'S'
       and r.rol_id in (1, 2, 9) and r.rol_tsede = 999;
    select producto_tcategoria, producto_tmarca into l_categoria, l_marca
      from wksp_wsdosrmtest.drm_tproducto where rownum = 1;
    comprobar(l_sede is not null and l_usuario is not null, 'No hay sede libre o usuario activo.');
    select usuario_usuario into l_usuario_nombre from wksp_wsdosrmtest.drm_tusuario
     where usuario_id = l_usuario;
    apex_util.set_security_group_id(l_workspace);
    apex_session.create_session(p_app_id => 107, p_page_id => 1, p_username => l_usuario_nombre);
    l_sesion := true;
    savepoint fixture_etapa3;

    l_p1 := wksp_wsdosrmtest.drm_sproducto.nextval;
    insert into wksp_wsdosrmtest.drm_tproducto (
        producto_id, producto_tcategoria, producto_tmarca, producto_producto, producto_activo
    ) values (l_p1, l_categoria, l_marca, 'TEST_E3_A_' || rawtohex(sys_guid()), 'S');
    l_p2 := wksp_wsdosrmtest.drm_sproducto.nextval;
    insert into wksp_wsdosrmtest.drm_tproducto (
        producto_id, producto_tcategoria, producto_tmarca, producto_producto, producto_activo
    ) values (l_p2, l_categoria, l_marca, 'TEST_E3_B_' || rawtohex(sys_guid()), 'S');
    update wksp_wsdosrmtest.drm_tinvent set invent_existencia = 10
     where invent_tsede = l_deposito and invent_tproducto = l_p1;
    comprobar(sql%rowcount = 1, 'No se creo inventario del primer producto.');
    update wksp_wsdosrmtest.drm_tinvent set invent_existencia = 1
     where invent_tsede = l_deposito and invent_tproducto = l_p2;
    comprobar(sql%rowcount = 1, 'No se creo inventario del segundo producto.');
    begin
        wksp_wsdosrmtest.drm_qsolicitud.crear(l_deposito, l_usuario, null, l_id);
        raise_application_error(-20972, 'Se acepto al deposito como sede solicitante.');
    exception when others then if sqlcode <> -20208 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qsolicitud.crear(l_sede, l_usuario, 'ETAPA3_TEST', l_id);
    wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_id, l_p1, 5, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_id, l_p2, 5, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.solicitar(l_id, l_usuario);
    begin
        wksp_wsdosrmtest.drm_qsolicitud.enviar(l_id, l_usuario);
        raise_application_error(-20973, 'Se acepto un envio con stock insuficiente.');
    exception when others then if sqlcode <> -20311 then raise; end if;
    end;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = l_deposito and invent_tproducto in (l_p1, l_p2)
       and nvl(invent_entraslado, 0) <> 0;
    comprobar(l_count = 0, 'El envio fallido dejo reservas parciales.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicitud
     where solicitud_id = l_id and solicitud_estado = 'SOLICITADA';
    comprobar(l_count = 1, 'El envio fallido cambio el estado.');

    update wksp_wsdosrmtest.drm_tinvent set invent_existencia = 10
     where invent_tsede = l_deposito and invent_tproducto = l_p2;
    update wksp_wsdosrmtest.drm_tinvent set invent_enventa = 3, invent_apartado = 3
     where invent_tsede = l_deposito and invent_tproducto = l_p1;
    begin
        wksp_wsdosrmtest.drm_qsolicitud.enviar(l_id, l_usuario);
        raise_application_error(-20977, 'Se ignoraron unidades ya comprometidas.');
    exception when others then if sqlcode <> -20311 then raise; end if;
    end;
    update wksp_wsdosrmtest.drm_tinvent set invent_enventa = 0, invent_apartado = 0
     where invent_tsede = l_deposito and invent_tproducto = l_p1;
    wksp_wsdosrmtest.drm_qsolicitud.enviar(l_id, l_usuario);
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = l_deposito and invent_tproducto in (l_p1, l_p2)
       and invent_existencia = 10 and invent_entraslado = 5;
    comprobar(l_count = 2, 'El envio no reservo el stock sin mover existencia.');
    begin
        wksp_wsdosrmtest.drm_qsolicitud.enviar(l_id, l_usuario);
        raise_application_error(-20974, 'Se envio dos veces.');
    exception when others then if sqlcode <> -20205 then raise; end if;
    end;

    savepoint destino_intacto;
    delete from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = l_sede and invent_tproducto = l_p2;
    comprobar(sql%rowcount = 1, 'No existe el inventario del segundo producto en destino.');
    begin
        wksp_wsdosrmtest.drm_qsolicitud.recibir(l_id, l_usuario);
        raise_application_error(-20975, 'Se recibio sin inventario destino.');
    exception when others then if sqlcode <> -20313 then raise; end if;
    end;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = l_deposito and invent_tproducto in (l_p1, l_p2)
       and invent_existencia = 10 and invent_entraslado = 5;
    comprobar(l_count = 2, 'La recepcion fallida altero el origen.');
    select invent_existencia into l_valor from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = l_sede and invent_tproducto = l_p1;
    comprobar(l_valor = 0, 'La recepcion fallida altero el destino.');
    rollback to destino_intacto;

    wksp_wsdosrmtest.drm_qsolicitud.recibir(l_id, l_usuario);
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = l_deposito and invent_tproducto in (l_p1, l_p2)
       and invent_existencia = 5 and nvl(invent_entraslado, 0) = 0;
    comprobar(l_count = 2, 'La recepcion no desconto el origen y libero la reserva.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = l_sede and invent_tproducto in (l_p1, l_p2) and invent_existencia = 5;
    comprobar(l_count = 2, 'La recepcion no acredito el destino.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicituddet
     where solicituddet_solicitud = l_id and solicituddet_enviado = 5 and solicituddet_recibido = 5;
    comprobar(l_count = 2, 'No se registraron las cantidades recibidas.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicitud
     where solicitud_id = l_id and solicitud_estado = 'RECIBIDA'
       and solicitud_usuario_recibe = l_usuario and solicitud_fecha_recibe is not null;
    comprobar(l_count = 1, 'No se registro la recepcion.');
    select count(*), min(solicitud_id) into l_count, l_nueva from wksp_wsdosrmtest.drm_tsolicitud
     where solicitud_tsede = l_sede and solicitud_estado = 'ABIERTA';
    comprobar(l_count = 1, 'No se abrio la siguiente solicitud.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicituddet
     where solicituddet_solicitud = l_nueva;
    comprobar(l_count = 0, 'La nueva solicitud no esta vacia.');
    begin
        wksp_wsdosrmtest.drm_qsolicitud.recibir(l_id, l_usuario);
        raise_application_error(-20976, 'Se recibio dos veces.');
    exception when others then if sqlcode <> -20205 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_nueva, l_p1, 2, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.solicitar(l_nueva, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.rechazar(l_nueva, l_usuario, l_id);
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicitud s
      join wksp_wsdosrmtest.drm_tsolicituddet d on d.solicituddet_solicitud = s.solicitud_id
     where s.solicitud_id = l_nueva and s.solicitud_estado = 'RECHAZADA'
       and d.solicituddet_producto = l_p1 and d.solicituddet_cantidad = 2;
    comprobar(l_count = 1, 'El rechazo no conservo las lineas.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicitud
     where solicitud_id = l_id and solicitud_estado = 'ABIERTA' and solicitud_origen = l_deposito;
    comprobar(l_count = 1, 'El rechazo no abrio una solicitud con el origen correcto.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = l_deposito and invent_tproducto in (l_p1, l_p2)
       and invent_existencia = 5 and nvl(invent_entraslado, 0) = 0;
    comprobar(l_count = 2, 'El rechazo modifico el inventario.');

    rollback to fixture_etapa3;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tproducto where producto_id in (l_p1, l_p2);
    comprobar(l_count = 0, 'No se revirtieron los productos de prueba.');
    apex_session.delete_session;
    l_sesion := false;
    dbms_output.put_line('ETAPA3_FUNCIONAL_OK_REVERTIDA');
exception
    when others then
        rollback;
        if l_sesion then
            apex_session.delete_session;
        end if;
        raise;
end;
/
