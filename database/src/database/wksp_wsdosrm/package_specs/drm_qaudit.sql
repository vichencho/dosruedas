create or replace package wksp_wsdosrm.drm_qaudit as 
      
    -- Tipos de operaciones  
    subtype t_operation is varchar2(100);
    o_insert constant t_operation := 'INSERT';
    o_update constant t_operation := 'UPDATE';
    o_delete constant t_operation := 'DELETE';
    o_select constant t_operation := 'SELECT';
    o_dml constant t_operation := 'DML';
    o_ddl constant t_operation := 'DDL';  
 
    -- Tipos de alertas  
    subtype t_alert is varchar2(10);
    a_info constant t_alert := 'INFO';
    a_success constant t_alert := 'SUCCESS';
    a_warning constant t_alert := 'WARNING';
    a_error constant t_alert := 'ERROR';
    a_danger constant t_alert := 'DANGER';  
      
    -- Procedimiento principal para registrar eventos  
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
    );  
      
    -- Función para obtener el ID del usuario actual  
    function get_current_user_id return number;  
      
    -- Procedimiento simplificado para auditoría de DML  
    procedure log_dml (
        p_tabla      in varchar2,
        p_id_tabla   in number,
        p_tipoalerta in varchar2,
        p_operacion  in varchar2,
        p_modulo     in varchar2,
        p_usuario    in number default null
    );  
      
    -- Procedimiento para auditoría de cambios de columnas específicas  
    procedure log_column_change (
        p_tabla          in varchar2,
        p_id_tabla       in number,
        p_columna        in varchar2,
        p_valor_anterior in varchar2,
        p_valor_nuevo    in varchar2,
        p_usuario        in number default null
    );  
      
    -- Procedimiento para registrar errores  
    procedure log_error (
        p_modulo    in varchar2,
        p_operacion in varchar2 default null,
        p_proceso   in varchar2,
        p_error_msg in varchar2,
        p_usuario   in number default null
    );  
  
    -- Registrar INFO  
    procedure log_info (
        p_modulo    in varchar2,
        p_operacion in varchar2 default o_dml,
        p_proceso   in varchar2,
        p_mensaje   in varchar2,
        p_id_tabla  in number default null,
        p_usuario   in number default null
    );  
  
    -- Registrar COLLECTIONS  
    procedure log_collection (
        p_modulo        in varchar2,
        p_proceso       in varchar2,
        p_operacion     in varchar2,
        p_mensaje       in varchar2,
        p_inventario_id in number default null,
        p_usuario       in number default null
    );  
  
    -- Registrar WARNING  
    procedure log_warning (
        p_modulo   in varchar2,
        p_proceso  in varchar2,
        p_mensaje  in varchar2,
        p_id_tabla in number default null,
        p_usuario  in number default null
    );  
 
    -- Registrar Orden de Venta 
    procedure log_orden_venta (
        p_orden_id in number,
        p_usuario  in number default null,
        p_log      in varchar2 default null
    );

end drm_qaudit;
/


-- sqlcl_snapshot {"hash":"f27179468dbb4a82dc2d6857c90eaf418fea3250","type":"PACKAGE_SPEC","name":"DRM_QAUDIT","schemaName":"WKSP_WSDOSRM","sxml":""}