#!/usr/bin/env python3
"""Dos solicitudes compiten por las mismas unidades del deposito de pruebas."""

import time
import uuid

import etapa2_concurrencia as sqlcl


token = uuid.uuid4().hex.upper()
marker = "TEST_E3_CONC_" + token
module_a = "E3A_" + token
module_b = "E3B_" + token


def limpiar():
    sqlcl.run(
        f"""
alter session disable parallel dml;
declare
    l_producto number;
    l_count number;
begin
    select count(*), min(producto_id) into l_count, l_producto
      from wksp_wsdosrmtest.drm_tproducto where producto_producto = '{marker}';
    if l_count > 1 then
        raise_application_error(-20820, 'Hay varios productos de prueba; no se limpiaron.');
    end if;
    if l_count = 1 then
        select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicituddet d
          join wksp_wsdosrmtest.drm_tsolicitud s on s.solicitud_id = d.solicituddet_solicitud
         where d.solicituddet_producto = l_producto and s.solicitud_observacion <> '{marker}';
        if l_count <> 0 then
            raise_application_error(-20821, 'El producto de prueba tiene solicitudes ajenas.');
        end if;
        delete from wksp_wsdosrmtest.drm_tsolicituddet d
         where d.solicituddet_producto = l_producto
           and exists (select 1 from wksp_wsdosrmtest.drm_tsolicitud s
                        where s.solicitud_id = d.solicituddet_solicitud
                          and s.solicitud_observacion = '{marker}');
        delete from wksp_wsdosrmtest.drm_tsolicitud where solicitud_observacion = '{marker}';
        delete from wksp_wsdosrmtest.drm_taudit a
         where a.audit_tabla = 'DRM_TINVENT'
           and exists (select 1 from wksp_wsdosrmtest.drm_tinvent i
                        where i.invent_id = a.audit_idtabla and i.invent_tproducto = l_producto);
        delete from wksp_wsdosrmtest.drm_tinvent where invent_tproducto = l_producto;
        delete from wksp_wsdosrmtest.drm_tproducto
         where producto_id = l_producto and producto_producto = '{marker}';
        if sql%rowcount <> 1 then
            raise_application_error(-20822, 'No se pudo eliminar el producto de prueba.');
        end if;
    end if;
    commit;
    dbms_output.put_line('ETAPA3_FIXTURE_LIMPIO');
end;
/
""",
        r"ETAPA3_FIXTURE_LIMPIO",
    )


def main():
    a = None
    b = None
    print(f"Marca del fixture temporal: {marker}", flush=True)
    try:
        fixture = sqlcl.run(
            f"""
declare
    l_count number;
    l_deposito number;
    l_sede1 number;
    l_sede2 number;
    l_usuario number;
    l_categoria number;
    l_marca number;
    l_producto number;
    l_id1 number;
    l_id2 number;
    l_default varchar2(4000);
    l_workspace number;
    l_nombre_usuario varchar2(120);
begin
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and status = 'ENABLED'
       and ((table_name = 'DRM_TINVENT' and trigger_name = 'DRM_GINVENT')
         or (table_name = 'DRM_TPRODUCTO' and trigger_name in ('DRM_GPRODUCTO', 'DRM_TINVENT_PRODUCTO_INS')));
    if l_count <> 3 then
        raise_application_error(-20829, 'Faltan triggers de pruebas esperados.');
    end if;
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and status = 'ENABLED'
       and table_name in ('DRM_TINVENT', 'DRM_TPRODUCTO');
    if l_count <> 3 then
        raise_application_error(-20829, 'Hay triggers adicionales no revisados.');
    end if;
    select count(*) into l_count from all_dependencies
     where owner = 'WKSP_WSDOSRMTEST' and type = 'TRIGGER'
       and name in ('DRM_GINVENT', 'DRM_GPRODUCTO', 'DRM_TINVENT_PRODUCTO_INS')
       and referenced_owner not in ('WKSP_WSDOSRMTEST', 'SYS', 'PUBLIC')
       and not regexp_like(referenced_owner, '^APEX_[0-9]+$');
    if l_count <> 0 then
        raise_application_error(-20829, 'Hay dependencias externas no revisadas.');
    end if;
    for r in (
        select 'DRM_TINVENT' tabla, 'INVENT_ID' columna, 'DRM_SINVENT' secuencia from dual union all
        select 'DRM_TAUDIT', 'AUDIT_ID', 'DRM_SAUDIT' from dual
    ) loop
        select data_default into l_default from all_tab_columns
         where owner = 'WKSP_WSDOSRMTEST' and table_name = r.tabla and column_name = r.columna;
        if l_default is null or not regexp_like(trim(l_default),
             '^"?WKSP_WSDOSRMTEST"?[.]"?' || r.secuencia || '"?[.]"?NEXTVAL"?$', 'i') then
            raise_application_error(-20829, 'Secuencia de pruebas incorrecta: ' || r.tabla);
        end if;
    end loop;
    select count(*), min(sede_id) into l_count, l_deposito from wksp_wsdosrmtest.drm_tsede
     where upper(trim(sede_sede)) = 'DEPOSITO' and upper(trim(sede_sigla)) = 'DEP'
       and sede_tempresa = 1;
    if l_count <> 1 then
        raise_application_error(-20823, 'No hay deposito de pruebas unico.');
    end if;
    select min(sede_id), max(sede_id) into l_sede1, l_sede2
      from wksp_wsdosrmtest.drm_tsede s
     where sede_id not in (0, 999, l_deposito) and sede_tempresa = 1
       and not exists (select 1 from wksp_wsdosrmtest.drm_tsolicitud q
                        where q.solicitud_tsede = s.sede_id
                          and q.solicitud_estado in ('ABIERTA', 'SOLICITADA', 'ENVIADA'));
    select min(u.usuario_id) into l_usuario from wksp_wsdosrmtest.drm_tusuario u
    join wksp_wsdosrmtest.drm_trol r on r.rol_id = u.usuario_trol
    where u.usuario_activo = 'S' and r.rol_activo = 'S'
      and r.rol_id in (1, 2, 9) and r.rol_tsede = 999;
    if l_sede1 is null or l_sede1 = l_sede2 or l_usuario is null then
        raise_application_error(-20824, 'Se necesitan dos sedes libres y un usuario activo.');
    end if;
    select workspace_id into l_workspace from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    select usuario_usuario into l_nombre_usuario from wksp_wsdosrmtest.drm_tusuario where usuario_id = l_usuario;
    apex_util.set_security_group_id(l_workspace);
    apex_session.create_session(p_app_id => 107, p_page_id => 1, p_username => l_nombre_usuario);
    select producto_tcategoria, producto_tmarca into l_categoria, l_marca
      from wksp_wsdosrmtest.drm_tproducto where rownum = 1;
    l_producto := wksp_wsdosrmtest.drm_sproducto.nextval;
    insert into wksp_wsdosrmtest.drm_tproducto (
        producto_id, producto_tcategoria, producto_tmarca, producto_producto, producto_activo
    ) values (l_producto, l_categoria, l_marca, '{marker}', 'S');
    update wksp_wsdosrmtest.drm_tinvent set invent_existencia = 5
     where invent_tsede = l_deposito and invent_tproducto = l_producto;
    if sql%rowcount <> 1 then
        raise_application_error(-20825, 'Falta inventario del producto de prueba.');
    end if;
    wksp_wsdosrmtest.drm_qsolicitud.crear(l_sede1, l_usuario, '{marker}', l_id1);
    wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_id1, l_producto, 4, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.solicitar(l_id1, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.crear(l_sede2, l_usuario, '{marker}', l_id2);
    wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_id2, l_producto, 4, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.solicitar(l_id2, l_usuario);
    commit;
    apex_session.delete_session;
    dbms_output.put_line('ETAPA3_FIXTURE:' || l_producto || ':' || l_deposito || ':' ||
                         l_usuario || ':' || l_id1 || ':' || l_id2);
end;
/
""",
            r"ETAPA3_FIXTURE:(\d+):(\d+):(\d+):(\d+):(\d+)",
        )
        producto, deposito, usuario, id1, id2 = map(int, fixture.groups())
        sesion_apex = f"""
declare
    l_workspace number;
    l_nombre varchar2(120);
begin
    select workspace_id into l_workspace from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    select usuario_usuario into l_nombre from wksp_wsdosrmtest.drm_tusuario where usuario_id = {usuario};
    apex_util.set_security_group_id(l_workspace);
    apex_session.create_session(p_app_id => 107, p_page_id => 1, p_username => l_nombre);
end;
/
"""
        a = sqlcl.Session(
            f"""
{sesion_apex}
begin dbms_application_info.set_module('{module_a}', null); end;
/
begin wksp_wsdosrmtest.drm_qsolicitud.enviar({id1}, {usuario}); end;
/
begin dbms_session.sleep(55); end;
/
commit;
begin apex_session.delete_session; end;
/
prompt ETAPA3_A_CONFIRMADA
"""
        )
        for _ in range(5):
            match = sqlcl.run(
                f"""
declare l_count number;
begin
    select count(*) into l_count from v$session s join v$transaction t on t.ses_addr = s.saddr
     where s.module = '{module_a}';
    dbms_output.put_line('ETAPA3_TX:' || l_count);
end;
/
""",
                r"ETAPA3_TX:(\d+)",
            )
            if int(match.group(1)) == 1:
                break
            if a.proc.poll() is not None:
                a.result("ETAPA3_A_CONFIRMADA")
                raise RuntimeError("La primera sesion termino antes de observar su transaccion.")
            time.sleep(1)
        else:
            raise RuntimeError("No se observo la reserva sin confirmar.")
        b = sqlcl.Session(
            f"""
{sesion_apex}
begin dbms_application_info.set_module('{module_b}', null); end;
/
begin
    begin
        wksp_wsdosrmtest.drm_qsolicitud.enviar({id2}, {usuario});
        raise_application_error(-20826, 'Se acepto reservar mas unidades de las disponibles.');
    exception when others then if sqlcode <> -20311 then raise; end if;
    end;
    rollback;
    dbms_output.put_line('ETAPA3_B_SIN_STOCK');
end;
/
begin apex_session.delete_session; end;
/
"""
        )
        for _ in range(5):
            match = sqlcl.run(
                f"""
declare l_count number;
begin
    select count(*) into l_count from v$session b join v$session a on b.blocking_session = a.sid
     where a.module = '{module_a}' and b.module = '{module_b}'
       and b.blocking_session_status = 'VALID' and b.event like 'enq: TX%';
    dbms_output.put_line('ETAPA3_BLOQUEO:' || l_count);
end;
/
""",
                r"ETAPA3_BLOQUEO:(\d+)",
            )
            if int(match.group(1)) == 1:
                break
            if a.proc.poll() is not None:
                raise RuntimeError("La primera sesion termino antes de observar el bloqueo.")
            time.sleep(1)
        else:
            raise RuntimeError("No se observo el bloqueo de la segunda sesion.")
        a.result("ETAPA3_A_CONFIRMADA")
        b.result("ETAPA3_B_SIN_STOCK")
        sqlcl.run(
            f"""
declare l_count number;
begin
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tproducto = {producto} and invent_tsede = {deposito}
       and invent_existencia = 5 and invent_entraslado = 4;
    if l_count <> 1 then
        raise_application_error(-20827, 'La reserva final es incorrecta.');
    end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicitud
     where (solicitud_id = {id1} and solicitud_estado = 'ENVIADA')
        or (solicitud_id = {id2} and solicitud_estado = 'SOLICITADA');
    if l_count <> 2 then
        raise_application_error(-20828, 'Los estados finales son incorrectos.');
    end if;
    dbms_output.put_line('ETAPA3_ESTADOS_OK');
end;
/
""",
            r"ETAPA3_ESTADOS_OK",
        )
    finally:
        if a is not None:
            a.close()
        if b is not None:
            b.close()
        limpiar()
    print("ETAPA3_CONCURRENCIA_OK_LIMPIA")


if __name__ == "__main__":
    main()
