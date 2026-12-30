whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
set serveroutput on
set verify off

declare
    l_sede number;
    l_usuario number;
    l_producto1 number;
    l_producto2 number;
    l_id number;
    l_otra number;
    l_nueva number;
    l_count number;
    l_scn number;

    procedure comprobar(p_ok boolean, p_mensaje varchar2) is
    begin
        if p_ok is null or not p_ok then
            raise_application_error(-20990, p_mensaje);
        end if;
    end;
begin
    if sys_context('USERENV', 'DB_NAME') is null
       or sys_context('USERENV', 'CON_NAME') is null
       or sys_context('USERENV', 'DB_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or sys_context('USERENV', 'CON_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or sys_context('USERENV', 'DB_NAME') <> upper('&1')
       or sys_context('USERENV', 'CON_NAME') <> upper('&2') then
        raise_application_error(-20991, 'Destino de pruebas incorrecto.');
    end if;
    select count(*) into l_count from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    comprobar(l_count = 1, 'Aplicacion de pruebas no identificada.');

    select min(sede_id) into l_sede from wksp_wsdosrmtest.drm_tsede s
     where sede_id not in (0, 999)
       and not exists (
           select 1 from wksp_wsdosrmtest.drm_tsolicitud q
            where q.solicitud_tsede = s.sede_id
              and q.solicitud_estado in ('ABIERTA', 'SOLICITADA', 'ENVIADA')
       );
    select min(usuario_id) into l_usuario from wksp_wsdosrmtest.drm_tusuario where usuario_activo = 'S';
    select min(p.producto_id), max(p.producto_id) into l_producto1, l_producto2
      from wksp_wsdosrmtest.drm_tproducto p
      join wksp_wsdosrmtest.drm_tinvent i on i.invent_tproducto = p.producto_id
     where p.producto_activo = 'S' and i.invent_tsede = l_sede;
    comprobar(l_sede is not null and l_usuario is not null and l_producto1 <> l_producto2,
              'No hay sede libre, usuario o productos suficientes.');
    l_scn := dbms_flashback.get_system_change_number;
    savepoint prueba_etapa2;

    wksp_wsdosrmtest.drm_qsolicitud.crear(l_sede, l_usuario, 'ETAPA2_TEST', l_id);
    begin
        wksp_wsdosrmtest.drm_qsolicitud.crear(l_sede, null, null, l_otra);
        raise_application_error(-20987, 'Se acepto un usuario inexistente.');
    exception when others then if sqlcode <> -20204 then raise; end if;
    end;
    begin
        wksp_wsdosrmtest.drm_qsolicitud.rechazar(l_id, l_usuario, l_nueva);
        raise_application_error(-20989, 'Se rechazo una solicitud no emitida.');
    exception when others then if sqlcode <> -20205 then raise; end if;
    end;
    begin
        wksp_wsdosrmtest.drm_qsolicitud.crear(l_sede, l_usuario, null, l_otra);
        raise_application_error(-20992, 'Se acepto una segunda solicitud ABIERTA.');
    exception when others then if sqlcode <> -20209 then raise; end if;
    end;
    begin
        wksp_wsdosrmtest.drm_qsolicitud.solicitar(l_id, l_usuario);
        raise_application_error(-20993, 'Se acepto una solicitud vacia.');
    exception when others then if sqlcode <> -20212 then raise; end if;
    end;
    begin
        wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_id, l_producto1, 0, l_usuario);
        raise_application_error(-20994, 'Se acepto una cantidad solicitada cero.');
    exception when others then if sqlcode <> -20207 then raise; end if;
    end;
    begin
        wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_id, l_producto1, 1.5, l_usuario);
        raise_application_error(-20995, 'Se acepto una cantidad fraccionaria.');
    exception when others then if sqlcode <> -20207 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_id, l_producto1, 2, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_id, l_producto1, 3, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_id, l_producto2, 4, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.eliminar_linea(l_id, l_producto2, l_usuario);
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicituddet
     where solicituddet_solicitud = l_id and solicituddet_cantidad = 3;
    comprobar(l_count = 1, 'No se actualizaron o eliminaron las lineas correctamente.');
    wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_id, l_producto2, 4, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.solicitar(l_id, l_usuario);
    begin
        wksp_wsdosrmtest.drm_qsolicitud.crear(l_sede, l_usuario, null, l_otra);
        raise_application_error(-20986, 'Se acepto otra solicitud mientras esta SOLICITADA.');
    exception when others then if sqlcode <> -20209 then raise; end if;
    end;
    begin
        wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_id, l_producto1, 1, l_usuario);
        raise_application_error(-20996, 'Se modifico una solicitud emitida.');
    exception when others then if sqlcode <> -20205 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qsolicitud.preparar_linea(l_id, l_producto1, 0, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.preparar_linea(l_id, l_producto2, 0, l_usuario);
    begin
        wksp_wsdosrmtest.drm_qsolicitud.preparar_linea(l_id, l_producto2, -1, l_usuario);
        raise_application_error(-20988, 'Se acepto una cantidad preparada negativa.');
    exception when others then if sqlcode <> -20207 then raise; end if;
    end;
    begin
        wksp_wsdosrmtest.drm_qsolicitud.enviar(l_id, l_usuario);
        raise_application_error(-20997, 'Se acepto un envio sin unidades.');
    exception when others then if sqlcode <> -20213 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qsolicitud.preparar_linea(l_id, l_producto2, 6, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.enviar(l_id, l_usuario);
    begin
        wksp_wsdosrmtest.drm_qsolicitud.crear(l_sede, l_usuario, null, l_otra);
        raise_application_error(-20985, 'Se acepto otra solicitud mientras esta ENVIADA.');
    exception when others then if sqlcode <> -20209 then raise; end if;
    end;
    wksp_wsdosrmtest.drm_qsolicitud.recibir(l_id, l_usuario);
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicitud s
     where s.solicitud_id = l_id and s.solicitud_estado = 'RECIBIDA'
       and s.solicitud_usuario_solicita = l_usuario and s.solicitud_usuario_envia = l_usuario
       and s.solicitud_usuario_recibe = l_usuario and s.solicitud_fecha_solicita is not null
       and s.solicitud_fecha_envia is not null and s.solicitud_fecha_recibe is not null;
    comprobar(l_count = 1, 'No se conservo el historial de recepcion.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicituddet
     where solicituddet_solicitud = l_id
       and ((solicituddet_producto = l_producto1 and solicituddet_cantidad = 3
             and solicituddet_enviado = 0 and solicituddet_recibido = 0)
         or (solicituddet_producto = l_producto2 and solicituddet_cantidad = 4
             and solicituddet_enviado = 6 and solicituddet_recibido = 6));
    comprobar(l_count = 2, 'No se conservaron cantidades solicitadas, enviadas y recibidas.');
    begin
        wksp_wsdosrmtest.drm_qsolicitud.recibir(l_id, l_usuario);
        raise_application_error(-20998, 'Se recibio dos veces la solicitud.');
    exception when others then if sqlcode <> -20205 then raise; end if;
    end;

    wksp_wsdosrmtest.drm_qsolicitud.crear(l_sede, l_usuario, 'RECHAZO_TEST', l_otra);
    wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_otra, l_producto1, 7, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.guardar_linea(l_otra, l_producto2, 3, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.solicitar(l_otra, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.preparar_linea(l_otra, l_producto1, 0, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.preparar_linea(l_otra, l_producto2, 5, l_usuario);
    wksp_wsdosrmtest.drm_qsolicitud.rechazar(l_otra, l_usuario, l_nueva);
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicitud s
     join wksp_wsdosrmtest.drm_tsolicituddet d on d.solicituddet_solicitud = s.solicitud_id
     where s.solicitud_id = l_otra and s.solicitud_estado = 'RECHAZADA'
       and s.solicitud_usuario_rechaza = l_usuario and s.solicitud_fecha_rechaza is not null
       and ((d.solicituddet_producto = l_producto1 and d.solicituddet_cantidad = 7
             and d.solicituddet_enviado = 0)
         or (d.solicituddet_producto = l_producto2 and d.solicituddet_cantidad = 3
             and d.solicituddet_enviado = 5))
       and d.solicituddet_recibido is null;
    comprobar(l_count = 2, 'El rechazo no conservo las lineas y cantidades existentes.');
    select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicitud s
     where s.solicitud_id = l_nueva and s.solicitud_estado = 'ABIERTA'
       and s.solicitud_tsede = l_sede
       and not exists (select 1 from wksp_wsdosrmtest.drm_tsolicituddet d
                        where d.solicituddet_solicitud = s.solicitud_id);
    comprobar(l_count = 1, 'El rechazo no creo una nueva solicitud vacia.');
    begin
        wksp_wsdosrmtest.drm_qsolicitud.crear(l_sede, l_usuario, null, l_id);
        raise_application_error(-20999, 'Se acepto otra solicitud tras el rechazo.');
    exception when others then if sqlcode <> -20209 then raise; end if;
    end;

    select count(*) into l_count from (
        (select * from wksp_wsdosrmtest.drm_tinvent
          where invent_tsede = l_sede and invent_tproducto in (l_producto1, l_producto2)
         minus
         select * from wksp_wsdosrmtest.drm_tinvent as of scn l_scn
          where invent_tsede = l_sede and invent_tproducto in (l_producto1, l_producto2))
        union all
        (select * from wksp_wsdosrmtest.drm_tinvent as of scn l_scn
          where invent_tsede = l_sede and invent_tproducto in (l_producto1, l_producto2)
         minus
         select * from wksp_wsdosrmtest.drm_tinvent
          where invent_tsede = l_sede and invent_tproducto in (l_producto1, l_producto2))
    );
    comprobar(l_count = 0, 'El ciclo altero inventario.');
    rollback to prueba_etapa2;
    dbms_output.put_line('ETAPA2_FUNCIONAL_OK_REVERTIDA');
exception
    when others then
        rollback;
        raise;
end;
/
