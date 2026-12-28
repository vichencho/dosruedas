create or replace package wksp_wsdosrm.manage_carga as 
  -------------------------------------------------------------- 
  -- create procedure for add a notacre item temporarily 
    procedure add_carga (
        p_invent_id        in number,
        p_invent_pr1       in number,
        p_invent_pr2       in number,
        p_invent_pr3       in number,
        p_cargar           in number,
        p_invent_promocion in varchar2
    ); 
  -------------------------------------------------------------- 
  -- create procedure for clear the carga 
    procedure clear_carga; 
  -------------------------------------------------------------- 
  -- create procedure to insert notacres 
    procedure create_carga (
        p_invent_tproducto in number,
        p_distribuir       in number,
        p_act_pcosto       in number,
        p_pcosto_nuevo     in number
    ); 
  -------------------------------------------------------------- 
end manage_carga;
/


-- sqlcl_snapshot {"hash":"91c3593aff3e8c6e47cbf2e75439cf09b63a708a","type":"PACKAGE_SPEC","name":"MANAGE_CARGA","schemaName":"WKSP_WSDOSRM","sxml":""}