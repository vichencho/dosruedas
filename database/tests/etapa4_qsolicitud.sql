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
        wksp_wsdosrmtest.drm_qseg_solicitud.verificar_usuario(p_usuario);
        select usuario_usuario into l_usuario
          from wksp_wsdosrmtest.drm_tusuario
         where usuario_id = p_usuario and usuario_activo = 'S';
        return l_usuario;
    exception
        when no_data_found then
            raise_application_error(-20204, 'Usuario activo no encontrado.');
    end;

    procedure bloquear(p_id number, p_estado varchar2, p_usuario number, p_accion varchar2) is
        l_estado wksp_wsdosrmtest.drm_tsolicitud.solicitud_estado%type;
        l_sede wksp_wsdosrmtest.drm_tsolicitud.solicitud_tsede%type;
    begin
        select solicitud_estado, solicitud_tsede into l_estado, l_sede
          from wksp_wsdosrmtest.drm_tsolicitud
         where solicitud_id = p_id
           for update;
        wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(p_usuario, l_sede, p_accion);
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
        l_deposito number;
    begin
        l_usuario := usuario_activo(p_usuario);
        wksp_wsdosrmtest.drm_qseg_solicitud.autorizar(p_usuario, p_sede, 'SEDE');
        select count(*), min(sede_id) into l_count, l_deposito
          from wksp_wsdosrmtest.drm_tsede
         where upper(trim(sede_sede)) = 'DEPOSITO' and upper(trim(sede_sigla)) = 'DEP'
           and sede_tempresa = 1 and sede_id not in (0, 999);
        if l_count <> 1 then
            raise_application_error(-20310, 'No existe un deposito de pruebas unico.');
        end if;
        select count(*) into l_count from wksp_wsdosrmtest.drm_tsede
         where sede_id = p_sede and sede_id not in (0, 999, l_deposito) and sede_tempresa = 1;
        if l_count <> 1 then
            raise_application_error(-20208, 'Sede solicitante invalida.');
        end if;
        insert into wksp_wsdosrmtest.drm_tsolicitud (
            solicitud_tsede, solicitud_origen, solicitud_observacion, solicitud_usuario_crea, created_by, updated_by
        ) values (p_sede, l_deposito, p_observacion, p_usuario, l_usuario, l_usuario)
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
        bloquear(p_id, 'ABIERTA', p_usuario, 'SEDE');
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
        bloquear(p_id, 'ABIERTA', p_usuario, 'SEDE');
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
        bloquear(p_id, 'ABIERTA', p_usuario, 'SEDE');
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
        bloquear(p_id, 'SOLICITADA', p_usuario, 'DEPOSITO');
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
        l_origen number;
    begin
        savepoint drm_solicitud_enviar;
        l_usuario := usuario_activo(p_usuario);
        bloquear(p_id, 'SOLICITADA', p_usuario, 'DEPOSITO');
        select solicitud_origen into l_origen from wksp_wsdosrmtest.drm_tsolicitud
         where solicitud_id = p_id;
        select count(*) into l_count from wksp_wsdosrmtest.drm_tsolicituddet
         where solicituddet_solicitud = p_id and solicituddet_enviado > 0;
        if l_count = 0 then
            raise_application_error(-20213, 'Debe enviarse al menos una unidad.');
        end if;
        for r in (
            select solicituddet_producto producto, solicituddet_enviado cantidad
              from wksp_wsdosrmtest.drm_tsolicituddet
             where solicituddet_solicitud = p_id and solicituddet_enviado > 0
             order by solicituddet_producto
        ) loop
            update wksp_wsdosrmtest.drm_tinvent
               set invent_entraslado = nvl(invent_entraslado, 0) + r.cantidad
             where invent_tsede = l_origen and invent_tproducto = r.producto
               and invent_existencia - (nvl(invent_enventa, 0) + nvl(invent_apartado, 0)
                                        + nvl(invent_entraslado, 0)) >= r.cantidad;
            if sql%rowcount <> 1 then
                raise_application_error(-20311, 'Inventario inexistente o insuficiente para producto ' || r.producto);
            end if;
        end loop;
        update wksp_wsdosrmtest.drm_tsolicitud
           set solicitud_estado = 'ENVIADA', solicitud_usuario_envia = p_usuario,
               solicitud_fecha_envia = systimestamp, updated = systimestamp, updated_by = l_usuario
         where solicitud_id = p_id;
    exception
        when others then
            rollback to drm_solicitud_enviar;
            raise;
    end;

    procedure recibir(p_id number, p_usuario number) is
        l_usuario varchar2(120);
        l_origen number;
        l_destino number;
    begin
        savepoint drm_solicitud_recibir;
        l_usuario := usuario_activo(p_usuario);
        bloquear(p_id, 'ENVIADA', p_usuario, 'SEDE');
        select solicitud_origen, solicitud_tsede into l_origen, l_destino
          from wksp_wsdosrmtest.drm_tsolicitud where solicitud_id = p_id;
        for r in (
            select solicituddet_producto producto, solicituddet_enviado cantidad
              from wksp_wsdosrmtest.drm_tsolicituddet
             where solicituddet_solicitud = p_id and solicituddet_enviado > 0
             order by solicituddet_producto
        ) loop
            update wksp_wsdosrmtest.drm_tinvent
               set invent_entraslado = nvl(invent_entraslado, 0) - r.cantidad,
                   invent_existencia = invent_existencia - r.cantidad
             where invent_tsede = l_origen and invent_tproducto = r.producto
               and nvl(invent_entraslado, 0) >= r.cantidad and invent_existencia >= r.cantidad;
            if sql%rowcount <> 1 then
                raise_application_error(-20312, 'Reserva o existencia insuficiente para producto ' || r.producto);
            end if;
            update wksp_wsdosrmtest.drm_tinvent
               set invent_existencia = invent_existencia + r.cantidad
             where invent_tsede = l_destino and invent_tproducto = r.producto;
            if sql%rowcount <> 1 then
                raise_application_error(-20313, 'Inventario de destino inexistente para producto ' || r.producto);
            end if;
        end loop;
        update wksp_wsdosrmtest.drm_tsolicituddet
           set solicituddet_recibido = solicituddet_enviado, updated = systimestamp, updated_by = l_usuario
         where solicituddet_solicitud = p_id;
        update wksp_wsdosrmtest.drm_tsolicitud
           set solicitud_estado = 'RECIBIDA', solicitud_usuario_recibe = p_usuario,
               solicitud_fecha_recibe = systimestamp, updated = systimestamp, updated_by = l_usuario
         where solicitud_id = p_id;
        insert into wksp_wsdosrmtest.drm_tsolicitud (
            solicitud_tsede, solicitud_origen, solicitud_usuario_crea, created_by, updated_by
        ) values (l_destino, l_origen, p_usuario, l_usuario, l_usuario);
    exception
        when others then
            rollback to drm_solicitud_recibir;
            raise;
    end;

    procedure rechazar(p_id number, p_usuario number, p_nueva_id out number) is
        l_usuario varchar2(120);
        l_sede number;
        l_origen number;
        l_creador number;
    begin
        l_usuario := usuario_activo(p_usuario);
        bloquear(p_id, 'SOLICITADA', p_usuario, 'DEPOSITO');
        select solicitud_tsede, solicitud_origen, solicitud_usuario_crea
          into l_sede, l_origen, l_creador
          from wksp_wsdosrmtest.drm_tsolicitud where solicitud_id = p_id;
        savepoint drm_solicitud_rechazo;
        update wksp_wsdosrmtest.drm_tsolicitud
           set solicitud_estado = 'RECHAZADA', solicitud_usuario_rechaza = p_usuario,
               solicitud_fecha_rechaza = systimestamp, updated = systimestamp, updated_by = l_usuario
         where solicitud_id = p_id;
        insert into wksp_wsdosrmtest.drm_tsolicitud (
            solicitud_tsede, solicitud_origen, solicitud_usuario_crea, created_by, updated_by
        ) values (l_sede, l_origen, l_creador, l_usuario, l_usuario)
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
