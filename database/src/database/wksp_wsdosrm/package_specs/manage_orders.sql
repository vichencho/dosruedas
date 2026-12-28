create or replace package wksp_wsdosrm.manage_orders as 
  -------------------------------------------------------------- 
  -- create procedure for add a product temporarily 
    procedure add_product (
        p_invent      in number,
        p_cantidad    in varchar2,
        p_tipocliente in number,
        p_divisa      in varchar2,
        p_pcosto      in number,
        p_punitario   in number,
        p_pdualusd    in number,
        p_pdualves    in number,
        p_ganespvp    in varchar2,
        p_cashea      in varchar2 default 'N'
    ); 
  -------------------------------------------------------------- 
  -- create procedure for remove a product temporarily 
    procedure remove_product (
        p_invent in number,
        p_divisa in varchar2
    ); 
  -------------------------------------------------------------- 
  -- create function to get the number of items in the shopping cart 
    function get_quantity return number; 
  -------------------------------------------------------------- 
  -- create function to get the number of items in the shopping cart Casheados 
    function get_quantity_casheados return number; 
  -------------------------------------------------------------- 
  -- create function to get the number of distinct products in the shopping cart 
    function get_count_products return number; 
  -------------------------------------------------------------- 
  -- create function to get the sede del inventario de the shopping cart 
    function get_sede_id return number; 
  -------------------------------------------------------------- 
  -- create function to get the sede del inventario de the shopping cart 
    function get_sede_sede return varchar2; 
  -------------------------------------------------------------- 
  -- create function for validate if a product exists in the shopping cart 
    function product_exists (
        p_invent in number,
        p_divisa in varchar2
    ) return number; 
  -------------------------------------------------------------- 
  -- create procedure for clear the cart 
    procedure clear_cart; 
  -------------------------------------------------------------- 
  -- Muestra un resumen de los producto en la cesta por divisa 
    function product_state (
        p_invent in number
    ) return varchar2; 
  -------------------------------------------------------------- 
  -- Muestra existencia de producto en otras sedes 
    function product_sedes (
        p_invent  in number,
        p_sede_id in number
    ) return varchar2; 
  -------------------------------------------------------------- 
  -- create function to validate a customer 
    function customer_exists (
        p_cliente_email in varchar2
    ) return number; 
  -------------------------------------------------------------- 
  -- valida un monto vs collection 'PRODUCTS' 
    function valida_monto (
        p_monto in number
    ) return integer; 
  -------------------------------------------------------------- 
  -- Obtiene la fraccion en bolivares de una compra con divisa mixta' 
    function get_fraccion_ves (
        p_monto_usd    in number,
        p_fraccion_usd in number
    ) return number; 
  -------------------------------------------------------------- 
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
        p_orden_fiscal      in varchar2,
        p_pctcashea         in number,
        p_saldocashea       in number
    ); 
  -------------------------------------------------------------- 
  -- Obtiene el descuento máximo de venta en funcion del rol del usuario 
    function get_descuento_max (
        p_app_user in varchar2
    ) return number; 
  -------------------------------------------------------------- 
  -- Obtiene el descuento máximo de venta en funcion del porcentaje de ganancia del producto 
    function get_descuento_max_pro (
        p_pcosto in number,
        p_pventa in number
    ) return number; 
  -------------------------------------------------------------- 
    function get_descuento_ganancia (
        p_subtotal       in number -- P41_SUBTOTAL 
        ,
        p_pcosto         in number -- Precio de costo en USD 
        ,
        p_cantidad       in number -- Cantidad de articulos 
        ,
        p_pct_dscto_user in number  -- P41_PCTDSCT_USER 
        ,
        p_divisa         in varchar2  -- P41_DIVISA_PAGO 
    ) return number; 
  -------------------------------------------------------------- 
    function get_monto_descuento (
        p_monto     in number -- P41_SUBTOTAL 
        ,
        p_pct_dscto in number  -- P41_PCTDSCT_USER 
    ) return number; 
  -------------------------------------------------------------- 
  -------------------------------------------------------------- 
    function get_monto_incremento (
        p_monto     in number -- P41_SUBTOTAL 
        ,
        p_pct_incrm in number  -- P41_PCTDSCT_USER 
    ) return number; 
  -------------------------------------------------------------- 
  -- Bloquear existencia de producto de inventario 
    procedure bloquear_existencia (
        p_invent_id in number,
        p_bloquear  in number,
        p_tipo      in varchar2  -- V (Venta), A (Apartado), T (Traslado) 
        ,
        p_quedan    out number
    ); 
  -------------------------------------------------------------- 
  -- Afectar existencia de producto de inventario 
    procedure afectar_existencia (
        p_invent_id in number,
        p_afectar   in number,
        p_tipo      in varchar2  -- V (Venta), A (Apartado), T (Traslado) 
        ,
        p_quedan    out number
    ); 
  ------------------------------------------------------------------------------------------------------- 
  -- Obtener la existencia que queda luego de la venta, distinguiendo si es venta normal o consignación 
    function get_quedaron (
        p_invent_id in number,
        p_tipo      in varchar2,
        p_cantidad  in number
    ) return number; 
  ------------------------------------------------------------------------------------------------------- 
  -- Procedimiento para obtener los valores de items de la cesta para efectos de recrear la página de edición 
  -- de un producto de la cesta 
    procedure get_items_entrada_producto (
        p_invent_id      in number    -- Basado en n001 
        ,
        p_divisa_pago    out varchar2  -- Basado en c001 
        ,
        p_tipos_clientes out varchar2  -- Basado en c003 
        ,
        p_cantidad       out number    -- Basado en c002 
        ,
        p_fraccion_usd   out number    -- Basado en n004 
        ,
        p_fraccion_ves   out number    -- Basado en n005 
        ,
        p_cashea         out varchar2  -- Basado en c005 
    ); 
  ------------------------------------------------------------------------------------------------------- 
  -- Determina si la sede_id del argumento, aplica CASHEA  
    function sede_aplica_cashea (
        p_sede_id in number
    ) return boolean; 
  ------------------------------------------------------------------------------------------------------- 
  -- Determina si el artículo de inventario (producto y sede) aplica CASHEA  
    function invent_aplica_cashea (
        p_invent_id in number
    ) return boolean; 
  ------------------------------------------------------------------------------------------------------- 
    function verificar_cesta_casheada return number; 
  ------------------------------------------------------------------------------------------------------- 
end manage_orders;
/


-- sqlcl_snapshot {"hash":"933869256cc39487097c876dd667b0e9da5e1037","type":"PACKAGE_SPEC","name":"MANAGE_ORDERS","schemaName":"WKSP_WSDOSRM","sxml":""}