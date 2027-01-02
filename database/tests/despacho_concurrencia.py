#!/usr/bin/env python3
"""Dos despachos intentan reservar simultaneamente el mismo inventario."""

import time
import uuid

import etapa2_concurrencia as sqlcl


token = uuid.uuid4().hex.upper()
marker = "TEST_DC_" + token
module_a = "DCA_" + token
module_b = "DCB_" + token


def limpiar():
    sqlcl.run(
        f"""
alter session disable parallel dml;
declare
    l_usuario number;
    l_producto number;
    l_count number;
begin
    select count(*), min(usuario_id) into l_count, l_usuario
      from wksp_wsdosrmtest.drm_tusuario where usuario_usuario = '{marker}';
    if l_count > 1 then
        raise_application_error(-20630, 'Usuario de prueba duplicado; no se limpio.');
    end if;
    select count(*), min(producto_id) into l_count, l_producto
      from wksp_wsdosrmtest.drm_tproducto where producto_producto = '{marker}';
    if l_count > 1 then
        raise_application_error(-20631, 'Producto de prueba duplicado; no se limpio.');
    end if;
    if l_producto is not null then
        select count(*) into l_count from wksp_wsdosrmtest.drm_tdespachodet d
        join wksp_wsdosrmtest.drm_tdespacho h on h.despacho_id = d.despachodet_tdespacho
        where d.despachodet_tproducto = l_producto
          and (h.despacho_tusuario_crea <> nvl(l_usuario, -1)
               or nvl(h.despacho_observacion, '-') <> '{marker}');
        if l_count <> 0 then
            raise_application_error(-20632, 'Producto de prueba usado por despacho ajeno.');
        end if;
    end if;
    if l_usuario is not null then
        select count(*) into l_count from wksp_wsdosrmtest.drm_tdespachodet d
        join wksp_wsdosrmtest.drm_tdespacho h on h.despacho_id = d.despachodet_tdespacho
        where h.despacho_tusuario_crea = l_usuario and h.despacho_observacion = '{marker}'
          and d.despachodet_tproducto <> nvl(l_producto, -1);
        if l_count <> 0 then
            raise_application_error(-20633, 'Despacho de prueba contiene producto ajeno.');
        end if;
        delete from wksp_wsdosrmtest.drm_tdespachodet d
         where exists (select 1 from wksp_wsdosrmtest.drm_tdespacho h
                        where h.despacho_id = d.despachodet_tdespacho
                          and h.despacho_tusuario_crea = l_usuario
                          and h.despacho_observacion = '{marker}');
        delete from wksp_wsdosrmtest.drm_tdespacho
         where despacho_tusuario_crea = l_usuario and despacho_observacion = '{marker}';
    end if;
    if l_producto is not null then
        delete from wksp_wsdosrmtest.drm_taudit a
         where a.audit_tabla = 'DRM_TINVENT'
           and exists (select 1 from wksp_wsdosrmtest.drm_tinvent i
                        where i.invent_id = a.audit_idtabla and i.invent_tproducto = l_producto);
        delete from wksp_wsdosrmtest.drm_tinvent where invent_tproducto = l_producto;
        delete from wksp_wsdosrmtest.drm_tproducto
         where producto_id = l_producto and producto_producto = '{marker}';
    end if;
    if l_usuario is not null then
        delete from wksp_wsdosrmtest.drm_tusuario
         where usuario_id = l_usuario and usuario_usuario = '{marker}';
    end if;
    commit;
    dbms_output.put_line('DESPACHO_CONC_FIXTURE_LIMPIO');
end;
/
""",
        r"DESPACHO_CONC_FIXTURE_LIMPIO",
    )


def main():
    a = None
    b = None
    print(f"Marca del fixture temporal: {marker}", flush=True)
    try:
        fixture = sqlcl.run(
            f"""
alter session disable parallel dml;
declare
    l_count number;
    l_usuario number;
    l_producto number;
    l_sede1 number;
    l_sede2 number;
    l_id1 number;
    l_id2 number;
    l_categoria number;
    l_marca number;
    l_workspace number;
    l_default varchar2(4000);
begin
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and status = 'ENABLED'
       and ((table_name = 'DRM_TINVENT' and trigger_name = 'DRM_GINVENT')
         or (table_name = 'DRM_TPRODUCTO' and trigger_name in ('DRM_GPRODUCTO', 'DRM_TINVENT_PRODUCTO_INS'))
         or (table_name = 'DRM_TUSUARIO' and trigger_name = 'DRM_GUSUARIO'));
    if l_count <> 4 then raise_application_error(-20634, 'Faltan triggers esperados.'); end if;
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and status = 'ENABLED'
       and table_name in ('DRM_TINVENT', 'DRM_TPRODUCTO', 'DRM_TUSUARIO');
    if l_count <> 4 then raise_application_error(-20634, 'Hay triggers adicionales no revisados.'); end if;
    select count(*) into l_count from all_dependencies
     where owner = 'WKSP_WSDOSRMTEST' and type = 'TRIGGER'
       and name in ('DRM_GINVENT', 'DRM_GPRODUCTO', 'DRM_TINVENT_PRODUCTO_INS', 'DRM_GUSUARIO')
       and referenced_owner not in ('WKSP_WSDOSRMTEST', 'SYS', 'PUBLIC')
       and not regexp_like(referenced_owner, '^APEX_[0-9]+$');
    if l_count <> 0 then raise_application_error(-20634, 'Hay dependencias externas no revisadas.'); end if;
    for r in (
        select 'DRM_TINVENT' tabla, 'INVENT_ID' columna, 'DRM_SINVENT' secuencia from dual union all
        select 'DRM_TAUDIT', 'AUDIT_ID', 'DRM_SAUDIT' from dual
    ) loop
        select data_default into l_default from all_tab_columns
         where owner = 'WKSP_WSDOSRMTEST' and table_name = r.tabla and column_name = r.columna;
        if l_default is null or not regexp_like(trim(l_default),
             '^"?WKSP_WSDOSRMTEST"?[.]"?' || r.secuencia || '"?[.]"?NEXTVAL"?$', 'i') then
            raise_application_error(-20634, 'Secuencia de pruebas incorrecta.');
        end if;
    end loop;
    select min(sede_id), max(sede_id) into l_sede1, l_sede2
      from wksp_wsdosrmtest.drm_tsede s
     where sede_id not in (0, 6, 999) and sede_tempresa = 1
       and not exists (select 1 from wksp_wsdosrmtest.drm_tdespacho h
                        where h.despacho_tsede_destino = s.sede_id
                          and h.despacho_estado in ('ABIERTA', 'DESPACHADA'));
    if l_sede1 is null or l_sede1 = l_sede2 then
        raise_application_error(-20635, 'Se necesitan dos sedes libres.');
    end if;
    select workspace_id into l_workspace from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    select producto_tcategoria, producto_tmarca into l_categoria, l_marca
      from wksp_wsdosrmtest.drm_tproducto where rownum = 1;
    l_usuario := wksp_wsdosrmtest.drm_susuario.nextval;
    insert into wksp_wsdosrmtest.drm_tusuario
        (usuario_id, usuario_trol, usuario_usuario, usuario_nombre, usuario_activo)
    values (l_usuario, 19, '{marker}', 'Prueba concurrencia despacho', 'S');
    l_producto := wksp_wsdosrmtest.drm_sproducto.nextval;
    insert into wksp_wsdosrmtest.drm_tproducto
        (producto_id, producto_tcategoria, producto_tmarca, producto_producto, producto_activo)
    values (l_producto, l_categoria, l_marca, '{marker}', 'S');
    update wksp_wsdosrmtest.drm_tinvent set invent_existencia = 5
     where invent_tsede = 6 and invent_tproducto = l_producto;
    if sql%rowcount <> 1 then raise_application_error(-20636, 'Falta inventario del producto.'); end if;
    commit;
    apex_util.set_security_group_id(l_workspace);
    apex_session.create_session(p_app_id => 107, p_page_id => 1, p_username => '{marker}');
    wksp_wsdosrmtest.drm_qdespacho.crear(l_sede1, l_usuario, '{marker}', l_id1);
    wksp_wsdosrmtest.drm_qdespacho.crear(l_sede2, l_usuario, '{marker}', l_id2);
    commit;
    apex_session.delete_session;
    dbms_output.put_line('DESPACHO_CONC_DATOS:' || l_producto || ':' || l_usuario || ':' || l_id1 || ':' || l_id2);
end;
/
""",
            r"DESPACHO_CONC_DATOS:(\d+):(\d+):(\d+):(\d+)",
        )
        producto, usuario, id1, id2 = map(int, fixture.groups())
        sesion = f"""
alter session disable parallel dml;
declare l_workspace number;
begin
    select workspace_id into l_workspace from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    apex_util.set_security_group_id(l_workspace);
    apex_session.create_session(p_app_id => 107, p_page_id => 1, p_username => '{marker}');
end;
/
"""
        a = sqlcl.Session(
            f"""
{sesion}
begin dbms_application_info.set_module('{module_a}', null); end;
/
begin wksp_wsdosrmtest.drm_qdespacho.guardar_linea({id1}, {producto}, 4, {usuario}); end;
/
begin dbms_session.sleep(110); end;
/
commit;
begin apex_session.delete_session; end;
/
prompt DESPACHO_A_CONFIRMADO
"""
        )
        for _ in range(8):
            transaccion = sqlcl.run(
                f"""
declare l_count number;
begin
    select count(*) into l_count from v$session s join v$transaction t on t.ses_addr = s.saddr
     where s.module = '{module_a}';
    dbms_output.put_line('DESPACHO_TX:' || l_count);
end;
/
""",
                r"DESPACHO_TX:(\d+)",
            )
            if int(transaccion.group(1)) == 1:
                break
            if a.proc.poll() is not None:
                a.result("DESPACHO_A_CONFIRMADO")
                raise RuntimeError("La primera sesion termino antes de observar su reserva.")
            time.sleep(1)
        else:
            raise RuntimeError("No se observo la reserva sin confirmar.")
        b = sqlcl.Session(
            f"""
{sesion}
begin dbms_application_info.set_module('{module_b}', null); end;
/
begin
    begin
        wksp_wsdosrmtest.drm_qdespacho.guardar_linea({id2}, {producto}, 4, {usuario});
        raise_application_error(-20637, 'Se reservo mas stock del disponible.');
    exception when others then if sqlcode <> -20521 then raise; end if;
    end;
end;
/
begin apex_session.delete_session; end;
/
prompt DESPACHO_B_RECHAZADO
"""
        )
        for _ in range(8):
            bloqueada = sqlcl.run(
                f"""
declare l_count number; l_a number; l_b number; l_estado varchar2(300);
begin
    select count(*) into l_count
      from v$session b
      join v$lock lb on lb.sid = b.sid and lb.request > 0
      join v$lock la on la.type = lb.type and la.id1 = lb.id1 and la.id2 = lb.id2 and la.lmode > 0
      join v$session a on a.sid = la.sid
     where b.module = '{module_b}' and a.module = '{module_a}';
    select count(*) into l_a from v$session where module = '{module_a}';
    select count(*) into l_b from v$session where module = '{module_b}';
    if l_b = 1 then
        select status || ',' || state || ',' || event || ',' || nvl(to_char(blocking_session), '-')
          into l_estado from v$session where module = '{module_b}';
    else
        l_estado := '-';
    end if;
    dbms_output.put_line('DESPACHO_BLOQUEADA:' || l_count || ':' || l_a || ':' || l_b || ':' || l_estado);
end;
/
""",
                r"DESPACHO_BLOQUEADA:(\d+):(\d+):(\d+):([^\r\n]+)",
            )
            if int(bloqueada.group(1)) == 1:
                break
            if b.proc.poll() is not None:
                b.result("DESPACHO_B_RECHAZADO")
                raise RuntimeError("La segunda sesion termino sin observar el bloqueo.")
            time.sleep(1)
        else:
            raise RuntimeError(
                "No se observo a la segunda sesion bloqueada: "
                f"bloqueos={bloqueada.group(1)}, sesiones A={bloqueada.group(2)}, "
                f"B={bloqueada.group(3)}, estado B={bloqueada.group(4)}."
            )
        a.result("DESPACHO_A_CONFIRMADO", timeout=160)
        b.result("DESPACHO_B_RECHAZADO", timeout=160)
        sqlcl.run(
            f"""
declare l_count number;
begin
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = 6 and invent_tproducto = {producto}
       and invent_existencia = 5 and invent_entraslado = 4;
    if l_count <> 1 then raise_application_error(-20638, 'Reserva final incorrecta.'); end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tdespachodet
     where despachodet_tproducto = {producto} and despachodet_tdespacho = {id1}
       and despachodet_cantidad = 4;
    if l_count <> 1 then raise_application_error(-20638, 'Primera linea incorrecta.'); end if;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tdespachodet
     where despachodet_tproducto = {producto} and despachodet_tdespacho = {id2};
    if l_count <> 0 then raise_application_error(-20638, 'Segunda linea no fue rechazada.'); end if;
    dbms_output.put_line('DESPACHO_CONC_VERIFICADA');
end;
/
""",
            r"DESPACHO_CONC_VERIFICADA",
        )
    finally:
        if b is not None:
            b.close()
        if a is not None:
            a.close()
        limpiar()
    print("DESPACHO_CONCURRENCIA_OK_LIMPIA")


if __name__ == "__main__":
    main()
