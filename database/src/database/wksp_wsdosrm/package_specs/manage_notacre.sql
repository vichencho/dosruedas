create or replace package wksp_wsdosrm.manage_notacre as 
  -------------------------------------------------------------- 
  -- create procedure for add a notacre item temporarily 
    procedure add_notacre (
        p_ordeninvent_id in number,
        p_invent_id      in number,
        p_cantidad       in number
    ); 
  -------------------------------------------------------------- 
  -- create procedure to insert notacres 
    procedure create_notacre (
        p_app_user             in varchar2,
        p_notacre_tclasemov    in number,
        p_notacre_torden       in number,
        p_al_inventario        in varchar2,
        p_notacre_observacion  in varchar2,
        p_notacre_id           out number,
        p_notacre_fecha        in timestamp default localtimestamp,
        p_notacre_monto_usd    in number,
        p_notacre_monto_ves    in number,
        p_notacre_tasaparalela in number,
        p_notacre_tasabcv      in number
    ); 
  ------------------------------------------------------------------ 
    procedure anular_orden_venta (
        p_orden_id     in number,
        p_observacion  in varchar2,
        p_alinventario in varchar2
    ); 
                              ------------------------------------------------------------------ 
end manage_notacre;
/


-- sqlcl_snapshot {"hash":"d4db4deee3bdd6626944e2bc91f6129d40375a1a","type":"PACKAGE_SPEC","name":"MANAGE_NOTACRE","schemaName":"WKSP_WSDOSRM","sxml":""}