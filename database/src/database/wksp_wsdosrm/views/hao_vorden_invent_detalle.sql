create or replace force editionable view wksp_wsdosrm.hao_vorden_invent_detalle (
    ordeninvent_torden,
    ordeninvent_id,
    invent_tproducto,
    orden_fecha,
    sede_id,
    ordeninvent_quedaron,
    existencia_actual,
    producto_producto,
    ordeninvent_tipocliente,
    tipo_cliente,
    cantidad,
    divisa,
    precio_unitario,
    precio_costo,
    subtotal,
    subtotal_usd,
    subtotal_ves,
    equivalencia_usd
) as
    select
        oi.ordendetalle_torden,
        oi.ordendetalle_id               -- ID del detalle de la orden (de DRM_TORDENINVENT)    
        ,
        tp.producto_id             -- ID del producto asociado al inventario (de DRM_TINVENT)    
        ,
        o.orden_fecha,
        o.orden_tsede                                        sede_id,
        oi.ordendetalle_quedaron                             ordeninvent_quedaron,
        case o.orden_tsede
            when 1 then
                tp.producto_existencia_vr
            when 2 then
                tp.producto_existencia_la
            when 3 then
                tp.producto_existencia_lv
            when 4 then
                tp.producto_existencia_ee
        end                                                  as existencia_actual,
        tp.producto_producto
        || decode(tm.marca_marca, null, '', ' ')
        || tm.marca_marca                                    as producto_producto            -- Nombre/descripción del producto (de DRM_TPRODUCTO)    
        ,
        oi.ordendetalle_tipopventa      -- Tipo de cliente (de DRM_TORDENINVENT)    
        ,
        oi.ordendetalle_tipopventa                           as tipo_cliente,
        oi.ordendetalle_cantidad                             cantidad        -- Cantidad vendida en la orden (de DRM_TORDENINVENT)    
        ,
        oi.ordendetalle_divisaventa                          divisa          -- Divisa de venta (de DRM_TORDENINVENT)    
        ,
        oi.ordendetalle_punitario                            precio_unitario,
        oi.ordendetalle_pcosto                               precio_costo,
        oi.ordendetalle_cantidad * oi.ordendetalle_punitario subtotal,
        oi.ordendetalle_subtotal_usd                         subtotal_usd,
        oi.ordendetalle_subtotal_ves                         subtotal_ves,
        case
            when instr(oi.ordendetalle_divisaventa, 'VES') > 0 then
                round(oi.ordendetalle_subtotal_ves / o.orden_tasaparalela, 2)
            else
                null
        end                                                  as equivalencia_usd
    from
             hao_tordendetalle oi                                             -- Detalle de la orden de inventario (Tabla Principal)    
        join hao_tproducto tp on oi.ordendetalle_tproducto = tp.producto_id       -- Se une al Inventario para obtener PRODUCTO_PRODUCTO   
        left join drm_tmarca    tm on tp.producto_tmarca = tm.marca_id
                                   and tm.marca_id != 1 -- Se une al Inventario para obtener PRODUCTO_PRODUCTO   
        join hao_torden    o on oi.ordendetalle_torden = o.orden_id;


-- sqlcl_snapshot {"hash":"8e316035c6175d8c9cc249f7895ecb9c4a72600d","type":"VIEW","name":"HAO_VORDEN_INVENT_DETALLE","schemaName":"WKSP_WSDOSRM","sxml":""}