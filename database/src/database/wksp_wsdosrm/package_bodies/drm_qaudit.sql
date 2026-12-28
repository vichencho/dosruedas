create or replace package body wksp_wsdosrm.drm_qaudit as 
     
    -- ************************************************************************** 
    -- ** FUNCTION: get_current_user_id 
    -- ** DESCRIPCION: Obtiene el ID del usuario actual desde APEX o sesión 
    -- ************************************************************************** 
    function get_current_user_id return number is
        v_user_id number;
    begin 
        -- Intentar obtener de APEX 
        begin
            select
                usuario_id
            into v_user_id
            from
                drm_tusuario
            where
                upper(usuario_usuario) = upper(v('APP_USER'));

        exception
            when no_data_found then
                v_user_id := null;
        end; 
        -- 
        return v_user_id;
    end get_current_user_id; 
     
    -- ************************************************************************** 
    -- ** PROCEDURE: log_event 
    -- ** DESCRIPCION: Procedimiento principal para registrar eventos de auditoría 
    -- ************************************************************************** 
    procedure log_event (
        p_usuario        in number,
        p_usuariorol     in varchar2 default null,
        p_tabla          in varchar2,
        p_id_tabla       in number,
        p_tipoalerta     in varchar2 default 'INFO',
        p_operacion      in varchar2 default 'DML',
        p_modulo         in varchar2 default null,
        p_proceso        in varchar2 default null,
        p_columna        in varchar2 default null,
        p_valor_anterior in varchar2 default null,
        p_valor_nuevo    in varchar2 default null,
        p_log            in varchar2 default null
    ) is

        pragma autonomous_transaction;
        v_usuario_id       number;
        v_usuariorol       varchar2(400);
        v_log_final        varchar2(4000);
        v_fecha_hora_local timestamp with time zone := systimestamp at time zone 'America/Caracas';
    begin 
        -- Obtener usuario si no se proporciona 
        v_usuario_id := nvl(p_usuario,
                            get_current_user_id());
        v_usuariorol := drm_qusuario.get_usuario_rol(v_usuario_id); 
         
        -- Construir log completo 
        v_log_final := p_log;
        if p_columna is not null then
            v_log_final := v_log_final
                           || ' | Columna: '
                           || p_columna
                           || ' | Anterior: '
                           || nvl(p_valor_anterior, 'NULL')
                           || ' | Nuevo: '
                           || nvl(p_valor_nuevo, 'NULL');
        end if; 
         
        -- Insertar registro de auditoría 
        insert into drm_taudit (
            audit_tusuario,
            audit_usuariorol,
            audit_tabla,
            audit_idtabla,
            audit_tipoalerta,
            audit_tipoper,
            audit_modulo,
            audit_proceso,
            audit_timestamp,
            audit_columna,
            audit_oldvalue,
            audit_newvalue,
            audit_log
        ) values
            ( v_usuario_id,
              v_usuariorol,
              upper(p_tabla),
              p_id_tabla,
              upper(p_tipoalerta),
              upper(p_operacion),
              p_modulo,
              p_proceso,
              localtimestamp, 
            -- v_fecha_hora_local
              p_columna,
              substr(p_valor_anterior, 1, 4000),
              substr(p_valor_nuevo, 1, 4000),
              substr(v_log_final, 1, 4000) );

        commit;
    exception
        when others then 
            -- No fallar la transacción principal si falla la auditoría 
            rollback;
            dbms_output.put_line('Error en auditoría: ' || sqlerrm);
    end log_event; 
     
    -- ************************************************************************** 
    -- ** PROCEDURE: log_dml 
    -- ** DESCRIPCION: Procedimiento simplificado para operaciones DML 
    -- ************************************************************************** 
    procedure log_dml (
        p_tabla      in varchar2,
        p_id_tabla   in number,
        p_tipoalerta in varchar2,
        p_operacion  in varchar2,
        p_modulo     in varchar2,
        p_usuario    in number default null
    ) is
    begin
        log_event(
            p_usuario    => p_usuario,
            p_tabla      => p_tabla,
            p_id_tabla   => p_id_tabla,
            p_tipoalerta => p_tipoalerta,
            p_operacion  => o_dml,
            p_modulo     => p_modulo,
            p_proceso    => p_operacion
                         || ' '
                         || p_tabla
        );
    end log_dml; 
     
    -- ************************************************************************** 
    -- ** PROCEDURE: log_column_change 
    -- ** DESCRIPCION: Registrar cambio en una columna específica 
    -- ************************************************************************** 
    procedure log_column_change (
        p_tabla          in varchar2,
        p_id_tabla       in number,
        p_columna        in varchar2,
        p_valor_anterior in varchar2,
        p_valor_nuevo    in varchar2,
        p_usuario        in number default null
    ) is
    begin
        log_event(
            p_usuario        => p_usuario,
            p_tabla          => p_tabla,
            p_id_tabla       => p_id_tabla,
            p_operacion      => o_update,
            p_tipoalerta     => a_info,
            p_modulo         => 'COLUMN_CHANGE',
            p_proceso        => 'UPDATE ' || p_columna,
            p_columna        => p_columna,
            p_valor_anterior => p_valor_anterior,
            p_valor_nuevo    => p_valor_nuevo
        );
    end log_column_change; 
     
    -- ************************************************************************** 
    -- ** PROCEDURE: log_error 
    -- ** DESCRIPCION: Registrar errores del sistema 
    -- ************************************************************************** 
    procedure log_error (
        p_modulo    in varchar2,
        p_operacion in varchar2 default null,
        p_proceso   in varchar2,
        p_error_msg in varchar2,
        p_usuario   in number default null
    ) is
        pragma autonomous_transaction; -- <--- CLAVE PARA EVITAR EL ROLLBACK DE APEX
        --
        v_usuario_id number := p_usuario;
    begin 
        --
        if p_usuario is null then
            v_usuario_id := get_current_user_id;
        end if;
        --
        log_event(
            p_usuario    => v_usuario_id,
            p_tabla      => 'SYSTEM',
            p_id_tabla   => null,
            p_tipoalerta => a_error,
            p_operacion  => p_operacion,
            p_modulo     => p_modulo,
            p_proceso    => p_proceso,
            p_log        => 'ERROR: '
                     || p_error_msg
                     || ' | SQLCODE: '
                     || sqlcode
                     || ' | BACKTRACE: '
                     || dbms_utility.format_error_backtrace
        ); 
        --
        commit; -- Se guarda inmediatamente en la base de datos
        --
    end log_error; 
    ------------------------------------------------------------------------------ 
    ------------------------------------------------------------------------------ 
    -- INFO 
    procedure log_info (
        p_modulo    in varchar2,
        p_operacion in varchar2 default o_dml,
        p_proceso   in varchar2,
        p_mensaje   in varchar2,
        p_id_tabla  in number default null,
        p_usuario   in number default null
    ) is
        pragma autonomous_transaction; -- <--- CLAVE PARA EVITAR EL ROLLBACK DE APEX
    begin
        log_event(
            p_usuario    => p_usuario,
            p_tabla      => 'SYSTEM',
            p_id_tabla   => p_id_tabla,
            p_tipoalerta => a_info,
            p_operacion  => p_operacion,
            p_modulo     => p_modulo,
            p_proceso    => p_proceso,
            p_log        => p_mensaje
        );

        commit; -- Se guarda inmediatamente en la base de datos 
    end log_info; 
    ------------------------------------------------------------------------------ 
    ------------------------------------------------------------------------------ 
    -- COLLECTION 
    procedure log_collection (
        p_modulo        in varchar2,
        p_proceso       in varchar2,
        p_operacion     in varchar2,
        p_mensaje       in varchar2,
        p_inventario_id in number default null,
        p_usuario       in number default null
    ) is
        pragma autonomous_transaction; -- <--- CLAVE PARA EVITAR EL ROLLBACK DE APEX
    begin
        log_event(
            p_usuario    => p_usuario,
            p_tabla      => 'COLLECTION',
            p_id_tabla   => p_inventario_id,
            p_tipoalerta => a_info,
            p_operacion  => p_operacion,
            p_modulo     => p_modulo,
            p_proceso    => p_proceso,
            p_log        => p_mensaje
        );

        commit; -- Se guarda inmediatamente en la base de datos 
    end log_collection; 
    ------------------------------------------------------------------------------ 
    ------------------------------------------------------------------------------ 
    -- WARNING 
    procedure log_warning (
        p_modulo   in varchar2,
        p_proceso  in varchar2,
        p_mensaje  in varchar2,
        p_id_tabla in number default null,
        p_usuario  in number default null
    ) is
        pragma autonomous_transaction; -- <--- CLAVE PARA EVITAR EL ROLLBACK DE APEX
    begin
        log_event(
            p_usuario    => p_usuario,
            p_tabla      => 'SYSTEM',
            p_id_tabla   => p_id_tabla,
            p_tipoalerta => a_warning,
            p_operacion  => o_dml,
            p_modulo     => p_modulo,
            p_proceso    => p_proceso,
            p_log        => p_mensaje
        );

        commit; -- Se guarda inmediatamente en la base de datos 
    end log_warning;   
    -- ************************************************************************** 
    -- ** PROCEDURE: log_orden_venta 
    -- ** DESCRIPCION: Registrar Rastro auditable de Orden de Venta procesado 
    -- ************************************************************************** 
    procedure log_orden_venta (
        p_orden_id in number,
        p_usuario  in number default null,
        p_log      in varchar2 default null
    ) is
    begin
        log_event(
            p_usuario   => p_usuario,
            p_tabla     => 'DRM_TORDEN',
            p_id_tabla  => p_orden_id,
            p_operacion => o_insert,
            p_modulo    => 'VENTAS',
            p_proceso   => 'ORDEN DE VENTA',
            p_log       => p_log
        );
    end log_orden_venta; 
    --
end drm_qaudit;
/


-- sqlcl_snapshot {"hash":"d4fee1b91cad5ba06d653d8c45abd236372a06f4","type":"PACKAGE_BODY","name":"DRM_QAUDIT","schemaName":"WKSP_WSDOSRM","sxml":""}