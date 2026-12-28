create or replace package wksp_wsdosrm.dmm_qorders as 
 
  -------------------------------------------------------------- 
  -- create function for validate if a product exists in the shopping cart 
    function placa_exists (
        p_placas in number
    ) return number; 
  -------------------------------------------------------------- 
  -------------------------------------------------------------- 
  -- create function for validate if a product exists in the shopping cart 
    function product_exists (
        p_producto in number,
        p_divisa   in varchar2
    ) return number; 
  -------------------------------------------------------------- 
  -------------------------------------------------------------- 
  -- create procedure for add a product temporarily 
    procedure add_product (
        p_producto   in number,
        p_sede       in number,
        p_cantidad   in varchar2,
        p_placa      in varchar2,
        p_color      in number,
        p_condicion  in number,
        p_dcondicion in varchar2,
        p_divisa     in varchar2,
        p_pcosto     in number,
        p_punitario  in number,
        p_tipopventa in varchar2,
        p_pventa     in number,
        p_pdualusd   in number,
        p_pdualves   in number
    ); 
  -------------------------------------------------------------- 
  -------------------------------------------------------------- 
  -- create function to get the number of items in the shopping cart 
    function get_quantity return number; 
  -------------------------------------------------------------- 
  ------------------------------------------------------------------------------------------------------- 
  -- Procedimiento para obtener los valores de items de la cesta para efectos de recrear la página de edición 
  -- de un producto de la cesta 
    procedure get_items_entrada_producto (
        p_producto_id   in number,    -- n001 
        p_divisa_pago   out varchar2,  -- c001 
        p_tipos_precios out varchar2,  -- c003 
        p_cantidad      out number,    -- c002 
        p_fraccion_usd  out number,    -- n004 
        p_fraccion_ves  out number     -- n005 
    ); 
  ------------------------------------------------------------------------------------------------------- 
  -- Bloquear existencia de producto de inventario 
    procedure bloquear_existencia (
        p_producto_id in number,
        p_sede_id     in number,
        p_placa       in varchar2,
        p_bloquear    in number,
        p_tipo        in varchar2,
        p_quedan      out number
    ); 
  -------------------------------------------------------------------------------------------------------   
  ------------------------------------------------------------------------------------------------------- 
  -- Actualizar existencia de producto de inventario 
    procedure actualizar_inventario (
        p_producto_id        in number,
        p_sede_id            in number,
        p_placa              in varchar2,
        p_cantidad           in number,
        p_tipo               in varchar2,
        p_quedan_sede        out number,
        p_quedan_todas_sedes out number
    ); 
  -------------------------------------------------------------------------------------------------------    
  -------------------------------------------------------------------------------------------------------   
  -- create procedure for clear the cart 
    procedure clear_cart; 
  -------------------------------------------------------------------------------------------------------    
  -------------------------------------------------------------------------------------------------------    
  -- Procedimiento para afectar la existencia del producto con la cantidad a vender 
    procedure act_existencia (
        p_producto_id        in number, -- Necesitamos el ID del producto a actualizar 
        p_sede_id            in number,
        p_cantidad           in number,
        p_quedan_sede        out number,
        p_quedan_todas_sedes out number
    ); 
  -------------------------------------------------------------------------------------------------------    
  -------------------------------------------------------------------------------------------------------   
  -- create function to validate a customer 
    function customer_exists (
        p_cliente_email in varchar2
    ) return number; 
  -------------------------------------------------------------------------------------------------------    
  -------------------------------------------------------------------------------------------------------  
  -- Obtener la existencia que queda luego de la venta, distinguiendo si es venta normal o consignación 
    function get_quedaron (
        p_invent_id in number,
        p_tipo      in varchar2,
        p_cantidad  in number
    ) return number; 
  ------------------------------------------------------------------------------------------------------- 
  ------------------------------------------------------------------------------------------------------- 
  -- create procedure to insert orders 
    procedure create_order (
        p_cliente_nombre    in varchar2,
        p_cliente_email     in varchar2,
        p_app_user          in varchar2,
        p_orden_tclasemov   in number,
        p_order_observacion in varchar2,
        p_orden_tcliente    out number,
        p_orden_id          out number,
        p_tasaparalela      in number,
        p_tasabcv           in number,
        p_pdv_ves           in number,
        p_pagomovil_ves     in number,
        p_biopago_ves       in number,
        p_efectivo_ves      in number,
        p_efective_usd      in number,
        p_zelle_usd         in number,
        p_crypto_usd        in number,
        p_orden_fiscal      in varchar2
    ); 
  ------------------------------------------------------------------------------------------------------- 
  ------------------------------------------------------------------------------------------------------- 
  -- función para determinar la sede de la orden de venta MM 
    function get_sede_id return number; 
  -------------------------------------------------------------------------------------------------------   
  -------------------------------------------------------------------------------------------------------   
end dmm_qorders;
/


-- sqlcl_snapshot {"hash":"3419a7702b1d9c7278a4d5d394d1dd7eae583956","type":"PACKAGE_SPEC","name":"DMM_QORDERS","schemaName":"WKSP_WSDOSRM","sxml":""}