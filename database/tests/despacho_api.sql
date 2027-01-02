whenever oserror exit failure rollback
whenever sqlerror exit failure rollback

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
end;
/

create or replace package wksp_wsdosrmtest.drm_qdespacho authid definer as
    procedure crear(p_destino number, p_usuario number, p_observacion varchar2, p_id out number);
    procedure guardar_linea(p_id number, p_producto number, p_cantidad number, p_usuario number,
                           p_confirmar_vaciado varchar2 default 'N');
    procedure vaciar(p_id number, p_usuario number, p_confirmar varchar2);
    procedure despachar(p_id number, p_usuario number);
    procedure recibir(p_id number, p_version number, p_usuario number);
end drm_qdespacho;
/

create or replace package body wksp_wsdosrmtest.drm_qdespacho as
    function actor(p_usuario number, p_accion varchar2, p_sede number) return varchar2 is
        l_count number;
        l_rol number;
        l_sede number;
        l_nombre wksp_wsdosrmtest.drm_tusuario.usuario_usuario%type;
    begin
        if nvl(sys_context('USERENV', 'CURRENT_USER'), 'X') <> 'WKSP_WSDOSRMTEST'
           or nvl(sys_context('USERENV', 'DB_NAME'), 'X') <> 'G7F19E205F7D93A_MYAPEXDEV'
           or nvl(sys_context('USERENV', 'CON_NAME'), 'X') <> 'G7F19E205F7D93A_MYAPEXDEV'
           or nvl(apex_application.g_flow_id, -1) <> 107
           or apex_application.g_instance is null
           or sys_context('APEX$SESSION', 'APP_USER') is null
           or not apex_custom_auth.is_session_valid then
            raise_application_error(-20510, 'Se requiere una sesion APEX valida de pruebas.');
        end if;
        select count(*) into l_count from wksp_wsdosrmtest.drm_tusuario
         where upper(usuario_usuario) = upper(sys_context('APEX$SESSION', 'APP_USER'));
        if l_count <> 1 then
            raise_application_error(-20511, 'La identidad de la sesion no es unica.');
        end if;
        select count(*), min(u.usuario_usuario), min(u.usuario_trol), min(r.rol_tsede)
          into l_count, l_nombre, l_rol, l_sede
          from wksp_wsdosrmtest.drm_tusuario u
          join wksp_wsdosrmtest.drm_trol r on r.rol_id = u.usuario_trol
         where u.usuario_id = p_usuario and u.usuario_activo = 'S' and r.rol_activo = 'S'
           and upper(u.usuario_usuario) = upper(sys_context('APEX$SESSION', 'APP_USER'));
        if l_count <> 1 then
            raise_application_error(-20511, 'El usuario no coincide con la sesion o no esta activo.');
        end if;
        if p_accion = 'DEPOSITO' and l_rol = 19 and l_sede = 6 then
            select count(*) into l_count from wksp_wsdosrmtest.drm_trol r
              join wksp_wsdosrmtest.drm_tsede s on s.sede_id = r.rol_tsede
             where r.rol_id = 19 and r.rol_rol = 'Administrador Sede Deposito'
               and s.sede_sede = 'DEPOSITO' and s.sede_sigla = 'DEP' and s.sede_tempresa = 1;
            if l_count = 1 then
                return l_nombre;
            end if;
        elsif p_accion = 'RECEPCION' and p_sede is not null then
            if l_rol in (2, 9) and l_sede = 999 then
                return l_nombre;
            end if;
            if l_rol in (3, 4, 5, 10, 14, 15, 16, 17) and l_sede = p_sede then
                return l_nombre;
            end if;
        end if;
        raise_application_error(-20512, 'El usuario no esta autorizado para esta accion y sede.');
    end;

    procedure bloquear(p_id number, p_estado out varchar2, p_origen out number,
                       p_destino out number, p_version out number) is
    begin
        select despacho_estado, despacho_tsede_origen, despacho_tsede_destino, despacho_version
          into p_estado, p_origen, p_destino, p_version
          from wksp_wsdosrmtest.drm_tdespacho where despacho_id = p_id for update;
    exception
        when no_data_found then
            raise_application_error(-20513, 'Despacho no encontrado.');
    end;

    procedure crear(p_destino number, p_usuario number, p_observacion varchar2, p_id out number) is
        l_nombre varchar2(120);
        l_count number;
    begin
        l_nombre := actor(p_usuario, 'DEPOSITO', null);
        select count(*) into l_count from wksp_wsdosrmtest.drm_tsede
         where sede_id = p_destino and sede_id not in (0, 6, 999) and sede_tempresa = 1;
        if l_count <> 1 then
            raise_application_error(-20514, 'Sede de destino invalida.');
        end if;
        insert into wksp_wsdosrmtest.drm_tdespacho (
            despacho_tsede_origen, despacho_tsede_destino, despacho_observacion,
            despacho_tusuario_crea, created_by, updated_by
        ) values (6, p_destino, p_observacion, p_usuario, l_nombre, l_nombre)
        returning despacho_id into p_id;
    exception
        when dup_val_on_index then
            raise_application_error(-20515, 'La sede ya tiene un despacho activo.');
    end;

    procedure guardar_linea(p_id number, p_producto number, p_cantidad number, p_usuario number,
                           p_confirmar_vaciado varchar2 default 'N') is
        l_estado varchar2(12);
        l_origen number;
        l_destino number;
        l_version number;
        l_nombre varchar2(120);
        l_anterior number;
        l_count number;
        l_delta number;
    begin
        savepoint drm_despacho_linea;
        if p_cantidad is null or p_cantidad <> trunc(p_cantidad)
           or p_cantidad < 0 or p_cantidad > 999999999
           or p_confirmar_vaciado is null or p_confirmar_vaciado not in ('S', 'N') then
            raise_application_error(-20516, 'Cantidad o confirmacion invalida.');
        end if;
        bloquear(p_id, l_estado, l_origen, l_destino, l_version);
        l_nombre := actor(p_usuario, 'DEPOSITO', l_destino);
        if l_estado not in ('ABIERTA', 'DESPACHADA') then
            raise_application_error(-20517, 'El despacho recibido no se puede modificar.');
        end if;
        select count(*), nvl(min(despachodet_cantidad), 0) into l_count, l_anterior
          from wksp_wsdosrmtest.drm_tdespachodet
         where despachodet_tdespacho = p_id and despachodet_tproducto = p_producto;
        if p_cantidad = 0 and l_count = 0 then
            raise_application_error(-20518, 'Linea de despacho no encontrada.');
        end if;
        if p_cantidad = 0 then
            select count(*) into l_count from wksp_wsdosrmtest.drm_tdespachodet
             where despachodet_tdespacho = p_id;
            if l_count = 1 and p_confirmar_vaciado <> 'S' then
                raise_application_error(-20519, 'Confirme el vaciado del despacho.');
            end if;
        end if;
        l_delta := p_cantidad - l_anterior;
        if l_delta > 0 then
            select count(*) into l_count from wksp_wsdosrmtest.drm_tproducto
             where producto_id = p_producto and producto_activo = 'S';
            if l_count <> 1 then
                raise_application_error(-20520, 'Producto activo no encontrado.');
            end if;
            update wksp_wsdosrmtest.drm_tinvent
               set invent_entraslado = nvl(invent_entraslado, 0) + l_delta
             where invent_tsede = l_origen and invent_tproducto = p_producto
               and invent_existencia - (nvl(invent_enventa, 0) + nvl(invent_apartado, 0)
                                        + nvl(invent_entraslado, 0)) >= l_delta;
            if sql%rowcount <> 1 then
                raise_application_error(-20521, 'Inventario inexistente, duplicado o insuficiente.');
            end if;
        elsif l_delta < 0 then
            update wksp_wsdosrmtest.drm_tinvent
               set invent_entraslado = nvl(invent_entraslado, 0) + l_delta
             where invent_tsede = l_origen and invent_tproducto = p_producto
               and nvl(invent_entraslado, 0) >= -l_delta;
            if sql%rowcount <> 1 then
                raise_application_error(-20522, 'Inventario o reserva insuficiente.');
            end if;
        end if;
        if p_cantidad = 0 then
            delete from wksp_wsdosrmtest.drm_tdespachodet
             where despachodet_tdespacho = p_id and despachodet_tproducto = p_producto;
        elsif l_anterior = 0 then
            insert into wksp_wsdosrmtest.drm_tdespachodet (
                despachodet_tdespacho, despachodet_tproducto, despachodet_cantidad, created_by, updated_by
            ) values (p_id, p_producto, p_cantidad, l_nombre, l_nombre);
        else
            update wksp_wsdosrmtest.drm_tdespachodet
               set despachodet_cantidad = p_cantidad, updated = systimestamp, updated_by = l_nombre
             where despachodet_tdespacho = p_id and despachodet_tproducto = p_producto;
        end if;
        update wksp_wsdosrmtest.drm_tdespacho
           set despacho_estado = case when p_cantidad = 0 and l_count = 1
                                      then 'ABIERTA' else despacho_estado end,
               despacho_version = despacho_version + 1, updated = systimestamp, updated_by = l_nombre
         where despacho_id = p_id;
    exception
        when others then
            rollback to drm_despacho_linea;
            raise;
    end;

    procedure vaciar(p_id number, p_usuario number, p_confirmar varchar2) is
        l_estado varchar2(12);
        l_origen number;
        l_destino number;
        l_version number;
        l_nombre varchar2(120);
        l_count number;
    begin
        savepoint drm_despacho_vaciar;
        bloquear(p_id, l_estado, l_origen, l_destino, l_version);
        l_nombre := actor(p_usuario, 'DEPOSITO', l_destino);
        if l_estado not in ('ABIERTA', 'DESPACHADA') then
            raise_application_error(-20517, 'El despacho recibido no se puede modificar.');
        end if;
        if p_confirmar is null or p_confirmar <> 'S' then
            raise_application_error(-20519, 'Confirme el vaciado del despacho.');
        end if;
        select count(*) into l_count from wksp_wsdosrmtest.drm_tdespachodet
         where despachodet_tdespacho = p_id;
        if l_count = 0 then
            raise_application_error(-20523, 'El despacho ya esta vacio.');
        end if;
        for r in (
            select despachodet_tproducto producto, despachodet_cantidad cantidad
              from wksp_wsdosrmtest.drm_tdespachodet
             where despachodet_tdespacho = p_id order by despachodet_tproducto
        ) loop
            update wksp_wsdosrmtest.drm_tinvent
               set invent_entraslado = nvl(invent_entraslado, 0) - r.cantidad
             where invent_tsede = l_origen and invent_tproducto = r.producto
               and nvl(invent_entraslado, 0) >= r.cantidad;
            if sql%rowcount <> 1 then
                raise_application_error(-20522, 'Inventario o reserva insuficiente.');
            end if;
        end loop;
        delete from wksp_wsdosrmtest.drm_tdespachodet where despachodet_tdespacho = p_id;
        update wksp_wsdosrmtest.drm_tdespacho
           set despacho_estado = 'ABIERTA', despacho_version = despacho_version + 1,
               updated = systimestamp, updated_by = l_nombre
         where despacho_id = p_id;
    exception
        when others then
            rollback to drm_despacho_vaciar;
            raise;
    end;

    procedure despachar(p_id number, p_usuario number) is
        l_estado varchar2(12);
        l_origen number;
        l_destino number;
        l_version number;
        l_nombre varchar2(120);
        l_count number;
    begin
        savepoint drm_despacho_despachar;
        bloquear(p_id, l_estado, l_origen, l_destino, l_version);
        l_nombre := actor(p_usuario, 'DEPOSITO', l_destino);
        if l_estado <> 'ABIERTA' then
            raise_application_error(-20524, 'Solo se puede despachar una orden abierta.');
        end if;
        select count(*) into l_count from wksp_wsdosrmtest.drm_tdespachodet
         where despachodet_tdespacho = p_id;
        if l_count = 0 then
            raise_application_error(-20523, 'El despacho esta vacio.');
        end if;
        update wksp_wsdosrmtest.drm_tdespacho
           set despacho_estado = 'DESPACHADA', despacho_tusuario_despacha = p_usuario,
               despacho_fecha_despacha = systimestamp, despacho_version = despacho_version + 1,
               updated = systimestamp, updated_by = l_nombre
         where despacho_id = p_id;
    exception
        when others then
            rollback to drm_despacho_despachar;
            raise;
    end;

    procedure recibir(p_id number, p_version number, p_usuario number) is
        l_estado varchar2(12);
        l_origen number;
        l_destino number;
        l_version number;
        l_nombre varchar2(120);
        l_count number;
    begin
        savepoint drm_despacho_recibir;
        bloquear(p_id, l_estado, l_origen, l_destino, l_version);
        l_nombre := actor(p_usuario, 'RECEPCION', l_destino);
        if l_estado <> 'DESPACHADA' then
            raise_application_error(-20525, 'Solo se puede recibir una orden despachada.');
        end if;
        if p_version is null or p_version <> l_version then
            raise_application_error(-20526, 'El despacho cambio; revise sus lineas antes de confirmar.');
        end if;
        select count(*) into l_count from wksp_wsdosrmtest.drm_tdespachodet
         where despachodet_tdespacho = p_id;
        if l_count = 0 then
            raise_application_error(-20523, 'El despacho esta vacio.');
        end if;
        for r in (
            select despachodet_tproducto producto, despachodet_cantidad cantidad
              from wksp_wsdosrmtest.drm_tdespachodet
             where despachodet_tdespacho = p_id order by despachodet_tproducto
        ) loop
            update wksp_wsdosrmtest.drm_tinvent
               set invent_entraslado = nvl(invent_entraslado, 0) - r.cantidad,
                   invent_existencia = invent_existencia - r.cantidad
             where invent_tsede = l_origen and invent_tproducto = r.producto
               and nvl(invent_entraslado, 0) >= r.cantidad and invent_existencia >= r.cantidad;
            if sql%rowcount <> 1 then
                raise_application_error(-20522, 'Inventario o reserva insuficiente.');
            end if;
            update wksp_wsdosrmtest.drm_tinvent
               set invent_existencia = invent_existencia + r.cantidad
             where invent_tsede = l_destino and invent_tproducto = r.producto;
            if sql%rowcount <> 1 then
                raise_application_error(-20527, 'Inventario de destino inexistente o duplicado.');
            end if;
        end loop;
        update wksp_wsdosrmtest.drm_tdespacho
           set despacho_estado = 'RECIBIDA', despacho_tusuario_recibe = p_usuario,
               despacho_fecha_recibe = systimestamp, despacho_version = despacho_version + 1,
               updated = systimestamp, updated_by = l_nombre
         where despacho_id = p_id;
        insert into wksp_wsdosrmtest.drm_tdespacho (
            despacho_tsede_origen, despacho_tsede_destino, despacho_tusuario_crea, created_by, updated_by
        ) values (l_origen, l_destino, p_usuario, l_nombre, l_nombre);
    exception
        when others then
            rollback to drm_despacho_recibir;
            raise;
    end;
end drm_qdespacho;
/
