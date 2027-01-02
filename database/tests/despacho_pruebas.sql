whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
set serveroutput on
alter session disable parallel dml;

declare
    l_workspace number;
    l_count number;
    l_deposito number;
    l_sede number;
    l_otra number;
    l_gerente number;
    l_developer number;
    l_p1 number;
    l_p2 number;
    l_categoria number;
    l_marca number;
    l_id number;
    l_nueva number;
    l_version number;
    l_antigua number;
    l_nombre varchar2(80) := 'TEST_DESP_' || rawtohex(sys_guid());
    l_default varchar2(4000);
    l_sesion boolean := false;
    l_fixture boolean := false;

    procedure comprobar(p_ok boolean, p_mensaje varchar2) is
    begin
        if p_ok is null or not p_ok then
            raise_application_error(-20600, p_mensaje);
        end if;
    end;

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
        l_ajenos number;
    begin
        if not l_fixture then
            return;
        end if;
        if l_sesion then
            apex_session.delete_session;
            l_sesion := false;
        end if;
        select count(*) into l_ajenos from wksp_wsdosrmtest.drm_tdespachodet d
          join wksp_wsdosrmtest.drm_tdespacho h on h.despacho_id = d.despachodet_tdespacho
         where d.despachodet_tproducto in (l_p1, l_p2)
           and h.despacho_tusuario_crea not in
               (nvl(l_deposito, -1), nvl(l_sede, -1), nvl(l_gerente, -1));
        comprobar(l_ajenos = 0, 'Hay despachos ajenos usando productos de prueba; no se limpiaron.');
        delete from wksp_wsdosrmtest.drm_tdespachodet d
         where exists (
             select 1 from wksp_wsdosrmtest.drm_tdespacho h
              where h.despacho_id = d.despachodet_tdespacho
                and h.despacho_tusuario_crea in (l_deposito, l_sede, l_gerente)
                and exists (select 1 from wksp_wsdosrmtest.drm_tusuario u
                             where u.usuario_id = h.despacho_tusuario_crea
                               and u.usuario_usuario in (l_nombre || '_DEP', l_nombre || '_SED',
                                                        l_nombre || '_GER'))
         );
        delete from wksp_wsdosrmtest.drm_tdespacho h
         where h.despacho_tusuario_crea in (l_deposito, l_sede, l_gerente)
           and exists (select 1 from wksp_wsdosrmtest.drm_tusuario u
                        where u.usuario_id = h.despacho_tusuario_crea
                          and u.usuario_usuario in (l_nombre || '_DEP', l_nombre || '_SED',
                                                   l_nombre || '_GER'));
        delete from wksp_wsdosrmtest.drm_taudit a
         where a.audit_tabla = 'DRM_TINVENT'
           and exists (select 1 from wksp_wsdosrmtest.drm_tinvent i
                       join wksp_wsdosrmtest.drm_tproducto p on p.producto_id = i.invent_tproducto
                        where i.invent_id = a.audit_idtabla and p.producto_id in (l_p1, l_p2)
                          and p.producto_producto in (l_nombre || '_P1', l_nombre || '_P2'));
        delete from wksp_wsdosrmtest.drm_tinvent i
         where exists (select 1 from wksp_wsdosrmtest.drm_tproducto p
                        where p.producto_id = i.invent_tproducto and p.producto_id in (l_p1, l_p2)
                          and p.producto_producto in (l_nombre || '_P1', l_nombre || '_P2'));
        delete from wksp_wsdosrmtest.drm_tproducto
         where producto_id in (l_p1, l_p2) and producto_producto in (l_nombre || '_P1', l_nombre || '_P2');
        delete from wksp_wsdosrmtest.drm_tusuario
         where usuario_id in (l_deposito, l_sede, l_otra, l_gerente, l_developer)
           and usuario_usuario in (l_nombre || '_DEP', l_nombre || '_SED', l_nombre || '_OTR',
                                   l_nombre || '_GER', l_nombre || '_DEV');
        commit;
    end;
begin
    if nvl(sys_context('USERENV', 'DB_NAME'), 'X') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or nvl(sys_context('USERENV', 'CON_NAME'), 'X') <> 'G7F19E205F7D93A_MYAPEXDEV' then
        raise_application_error(-20601, 'Destino incorrecto.');
    end if;
    select workspace_id into l_workspace from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and status = 'ENABLED'
       and ((table_name = 'DRM_TINVENT' and trigger_name = 'DRM_GINVENT')
         or (table_name = 'DRM_TPRODUCTO' and trigger_name in ('DRM_GPRODUCTO', 'DRM_TINVENT_PRODUCTO_INS'))
         or (table_name = 'DRM_TUSUARIO' and trigger_name = 'DRM_GUSUARIO'));
    comprobar(l_count = 4, 'Faltan triggers de pruebas esperados.');
    select count(*) into l_count from all_triggers
     where owner = 'WKSP_WSDOSRMTEST' and status = 'ENABLED'
       and table_name in ('DRM_TINVENT', 'DRM_TPRODUCTO', 'DRM_TUSUARIO');
    comprobar(l_count = 4, 'Hay triggers adicionales no revisados.');
    select count(*) into l_count from all_dependencies
     where owner = 'WKSP_WSDOSRMTEST' and type = 'TRIGGER'
       and name in ('DRM_GINVENT', 'DRM_GPRODUCTO', 'DRM_TINVENT_PRODUCTO_INS', 'DRM_GUSUARIO')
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
    select count(*) into l_count from wksp_wsdosrmtest.drm_trol
     where (rol_id in (3, 14) and rol_tsede = 1 or rol_id = 4 and rol_tsede = 2
         or rol_id in (1, 2, 9) and rol_tsede = 999 or rol_id = 19 and rol_tsede = 6)
       and rol_activo = 'S';
    comprobar(l_count = 7, 'La matriz de roles de prueba difiere de lo esperado.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tdespacho
     where despacho_tsede_destino = 1 and despacho_estado in ('ABIERTA', 'DESPACHADA');
    comprobar(l_count = 0, 'Ya hay un despacho activo en la sede de pruebas.');
    select producto_tcategoria, producto_tmarca into l_categoria, l_marca
      from wksp_wsdosrmtest.drm_tproducto where rownum = 1;
    dbms_output.put_line('DESPACHO_FIXTURE:' || l_nombre);
    l_fixture := true;
    l_deposito := wksp_wsdosrmtest.drm_susuario.nextval;
    l_sede := wksp_wsdosrmtest.drm_susuario.nextval;
    l_otra := wksp_wsdosrmtest.drm_susuario.nextval;
    l_gerente := wksp_wsdosrmtest.drm_susuario.nextval;
    l_developer := wksp_wsdosrmtest.drm_susuario.nextval;
    insert into wksp_wsdosrmtest.drm_tusuario (usuario_id, usuario_trol, usuario_usuario, usuario_nombre, usuario_activo)
    values (l_deposito, 19, l_nombre || '_DEP', 'Prueba deposito', 'S');
    insert into wksp_wsdosrmtest.drm_tusuario (usuario_id, usuario_trol, usuario_usuario, usuario_nombre, usuario_activo)
    values (l_sede, 3, l_nombre || '_SED', 'Prueba sede', 'S');
    insert into wksp_wsdosrmtest.drm_tusuario (usuario_id, usuario_trol, usuario_usuario, usuario_nombre, usuario_activo)
    values (l_otra, 4, l_nombre || '_OTR', 'Prueba otra sede', 'S');
    insert into wksp_wsdosrmtest.drm_tusuario (usuario_id, usuario_trol, usuario_usuario, usuario_nombre, usuario_activo)
    values (l_gerente, 2, l_nombre || '_GER', 'Prueba gerente', 'S');
    insert into wksp_wsdosrmtest.drm_tusuario (usuario_id, usuario_trol, usuario_usuario, usuario_nombre, usuario_activo)
    values (l_developer, 1, l_nombre || '_DEV', 'Prueba developer', 'S');
    l_p1 := wksp_wsdosrmtest.drm_sproducto.nextval;
    l_p2 := wksp_wsdosrmtest.drm_sproducto.nextval;
    insert into wksp_wsdosrmtest.drm_tproducto (producto_id, producto_tcategoria, producto_tmarca, producto_producto, producto_activo)
    values (l_p1, l_categoria, l_marca, l_nombre || '_P1', 'S');
    insert into wksp_wsdosrmtest.drm_tproducto (producto_id, producto_tcategoria, producto_tmarca, producto_producto, producto_activo)
    values (l_p2, l_categoria, l_marca, l_nombre || '_P2', 'S');
    update wksp_wsdosrmtest.drm_tinvent set invent_existencia = 10
     where invent_tsede = 6 and invent_tproducto in (l_p1, l_p2);
    comprobar(sql%rowcount = 2, 'Falta inventario de deposito para el fixture.');
    commit;

    begin
        wksp_wsdosrmtest.drm_qdespacho.crear(1, l_deposito, null, l_id);
        raise_application_error(-20602, 'Se acepto acceso sin sesion.');
    exception when others then if sqlcode <> -20510 then raise; end if;
    end;
    cambiar_sesion(l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.crear(1, l_deposito, l_nombre, l_id);
    select count(*) into l_count from wksp_wsdosrmtest.drm_tdespacho
     where despacho_id = l_id and despacho_tsede_origen = 6 and despacho_tsede_destino = 1
       and despacho_tusuario_crea = l_deposito
       and despacho_tusuario_despacha is null and despacho_tusuario_recibe is null;
    comprobar(l_count = 1, 'Las referencias de la cabecera creada son incorrectas.');
    begin
        wksp_wsdosrmtest.drm_qdespacho.crear(1, l_deposito, l_nombre, l_nueva);
        raise_application_error(-20603, 'Se aceptaron dos despachos activos para una sede.');
    exception when others then if sqlcode <> -20515 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p1, 5, l_deposito);
    select count(*) into l_count from wksp_wsdosrmtest.drm_tdespachodet
     where despachodet_tdespacho = l_id and despachodet_tproducto = l_p1
       and despachodet_cantidad = 5;
    comprobar(l_count = 1, 'Las referencias de la linea son incorrectas.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = 6 and invent_tproducto = l_p1 and invent_existencia = 10 and invent_entraslado = 5;
    comprobar(l_count = 1, 'No se reservo al agregar la linea.');
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p1, 8, l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p1, 3, l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p2, 2, l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p1, 0, l_deposito);
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = 6 and invent_tproducto = l_p1 and nvl(invent_entraslado, 0) = 0;
    comprobar(l_count = 1, 'No se libero la reserva al eliminar una linea.');
    wksp_wsdosrmtest.drm_qdespacho.despachar(l_id, l_deposito);
    begin
        wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p2, 0, l_deposito);
        raise_application_error(-20604, 'Se vacio la orden sin confirmacion.');
    exception when others then if sqlcode <> -20519 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p2, 0, l_deposito, 'S');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tdespacho
     where despacho_id = l_id and despacho_estado = 'ABIERTA' and despacho_observacion = l_nombre;
    comprobar(l_count = 1, 'Al vaciar no se conservo la cabecera abierta.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tdespachodet where despachodet_tdespacho = l_id;
    comprobar(l_count = 0, 'El despacho no quedo vacio.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = 6 and invent_tproducto = l_p2 and nvl(invent_entraslado, 0) = 0;
    comprobar(l_count = 1, 'No se libero la ultima reserva.');
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p1, 6, l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p2, 3, l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.despachar(l_id, l_deposito);
    select despacho_version into l_antigua from wksp_wsdosrmtest.drm_tdespacho where despacho_id = l_id;
    begin
        wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p1, 11, l_deposito);
        raise_application_error(-20605, 'Se reservo stock insuficiente.');
    exception when others then if sqlcode <> -20521 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p1, 4, l_deposito);
    select despacho_version into l_version from wksp_wsdosrmtest.drm_tdespacho where despacho_id = l_id;
    begin
        wksp_wsdosrmtest.drm_qdespacho.recibir(l_id, l_version, l_deposito);
        raise_application_error(-20612, 'Deposito recibio su propio despacho.');
    exception when others then if sqlcode <> -20512 then raise; end if;
    end;
    commit;

    cambiar_sesion(l_otra);
    begin
        wksp_wsdosrmtest.drm_qdespacho.recibir(l_id, l_version, l_otra);
        raise_application_error(-20606, 'Se autorizo la recepcion de otra sede.');
    exception when others then if sqlcode <> -20512 then raise; end if;
    end;
    cambiar_sesion(l_developer);
    begin
        wksp_wsdosrmtest.drm_qdespacho.recibir(l_id, l_version, l_developer);
        raise_application_error(-20607, 'Se autorizo la recepcion de developer.');
    exception when others then if sqlcode <> -20512 then raise; end if;
    end;
    cambiar_sesion(l_sede);
    begin
        wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p1, 3, l_sede);
        raise_application_error(-20613, 'La sede modifico un despacho.');
    exception when others then if sqlcode <> -20512 then raise; end if;
    end;
    begin
        wksp_wsdosrmtest.drm_qdespacho.recibir(l_id, l_antigua, l_sede);
        raise_application_error(-20608, 'Se recibio una version sin revisar.');
    exception when others then if sqlcode <> -20526 then raise; end if;
    end;
    savepoint destino_intacto;
    delete from wksp_wsdosrmtest.drm_tinvent where invent_tsede = 1 and invent_tproducto = l_p2;
    comprobar(sql%rowcount = 1, 'No se pudo preparar la falla de destino.');
    begin
        wksp_wsdosrmtest.drm_qdespacho.recibir(l_id, l_version, l_sede);
        raise_application_error(-20614, 'Se recibio sin inventario destino.');
    exception when others then if sqlcode <> -20527 then raise; end if;
    end;
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = 6 and invent_existencia = 10
       and ((invent_tproducto = l_p1 and invent_entraslado = 4)
         or (invent_tproducto = l_p2 and invent_entraslado = 3));
    comprobar(l_count = 2, 'La recepcion fallida altero el origen.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = 1 and invent_tproducto = l_p1 and invent_existencia = 0;
    comprobar(l_count = 1, 'La recepcion fallida altero el destino.');
    rollback to destino_intacto;
    wksp_wsdosrmtest.drm_qdespacho.recibir(l_id, l_version, l_sede);
    select count(*) into l_count from wksp_wsdosrmtest.drm_tdespacho
     where despacho_id = l_id and despacho_estado = 'RECIBIDA'
       and despacho_tusuario_despacha = l_deposito and despacho_tusuario_recibe = l_sede;
    comprobar(l_count = 1, 'Los usuarios de despacho y recepcion son incorrectos.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = 6 and ((invent_tproducto = l_p1 and invent_existencia = 6)
                             or (invent_tproducto = l_p2 and invent_existencia = 7))
       and nvl(invent_entraslado, 0) = 0;
    comprobar(l_count = 2, 'La recepcion no desconto y libero el origen.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = 1 and ((invent_tproducto = l_p1 and invent_existencia = 4)
                             or (invent_tproducto = l_p2 and invent_existencia = 3));
    comprobar(l_count = 2, 'La recepcion no acredito el destino.');
    select count(*), min(despacho_id) into l_count, l_nueva from wksp_wsdosrmtest.drm_tdespacho
     where despacho_tsede_destino = 1 and despacho_estado = 'ABIERTA';
    comprobar(l_count = 1 and l_nueva <> l_id, 'No se creo la siguiente orden abierta.');
    begin
        wksp_wsdosrmtest.drm_qdespacho.recibir(l_id, l_version, l_sede);
        raise_application_error(-20609, 'Se recibio dos veces.');
    exception when others then if sqlcode <> -20525 then raise; end if;
    end;
    commit;
    cambiar_sesion(l_deposito);
    begin
        wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_id, l_p1, 1, l_deposito);
        raise_application_error(-20610, 'Se modifico un despacho recibido.');
    exception when others then if sqlcode <> -20517 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_nueva, l_p1, 2, l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_nueva, l_p2, 2, l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.despachar(l_nueva, l_deposito);
    begin
        wksp_wsdosrmtest.drm_qdespacho.vaciar(l_nueva, l_deposito, 'N');
        raise_application_error(-20611, 'Se vacio por boton sin confirmacion.');
    exception when others then if sqlcode <> -20519 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qdespacho.vaciar(l_nueva, l_deposito, 'S');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tdespacho
     where despacho_id = l_nueva and despacho_estado = 'ABIERTA';
    comprobar(l_count = 1, 'El vaciado completo no reabrio la orden.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tinvent
     where invent_tsede = 6 and invent_tproducto in (l_p1, l_p2) and nvl(invent_entraslado, 0) = 0;
    comprobar(l_count = 2, 'El vaciado completo no libero las reservas.');
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_nueva, l_p1, 1, l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.despachar(l_nueva, l_deposito);
    select despacho_version into l_version from wksp_wsdosrmtest.drm_tdespacho where despacho_id = l_nueva;
    commit;
    cambiar_sesion(l_gerente);
    begin
        wksp_wsdosrmtest.drm_qdespacho.crear(2, l_gerente, null, l_id);
        raise_application_error(-20615, 'El gerente pudo crear un despacho.');
    exception when others then if sqlcode <> -20512 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qdespacho.recibir(l_nueva, l_version, l_gerente);
    select min(despacho_id) into l_nueva from wksp_wsdosrmtest.drm_tdespacho
     where despacho_tsede_destino = 1 and despacho_estado = 'ABIERTA';
    update wksp_wsdosrmtest.drm_tusuario set usuario_trol = 14 where usuario_id = l_sede;
    commit;
    cambiar_sesion(l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_nueva, l_p1, 1, l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.despachar(l_nueva, l_deposito);
    select despacho_version into l_version from wksp_wsdosrmtest.drm_tdespacho where despacho_id = l_nueva;
    commit;
    cambiar_sesion(l_sede);
    wksp_wsdosrmtest.drm_qdespacho.recibir(l_nueva, l_version, l_sede);
    select min(despacho_id) into l_nueva from wksp_wsdosrmtest.drm_tdespacho
     where despacho_tsede_destino = 1 and despacho_estado = 'ABIERTA';
    update wksp_wsdosrmtest.drm_tusuario set usuario_trol = 9 where usuario_id = l_gerente;
    commit;
    cambiar_sesion(l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.guardar_linea(l_nueva, l_p1, 1, l_deposito);
    wksp_wsdosrmtest.drm_qdespacho.despachar(l_nueva, l_deposito);
    select despacho_version into l_version from wksp_wsdosrmtest.drm_tdespacho where despacho_id = l_nueva;
    commit;
    cambiar_sesion(l_gerente);
    wksp_wsdosrmtest.drm_qdespacho.recibir(l_nueva, l_version, l_gerente);
    limpiar;
    dbms_output.put_line('DESPACHO_FUNCIONAL_OK_LIMPIO');
exception
    when others then
        rollback;
        limpiar;
        raise;
end;
/
