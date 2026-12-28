create or replace force editionable view wksp_wsdosrm.drm_vorden_invent_detalle (
    ordeninvent_torden,
    ordeninvent_id,
    ordeninvent_tinvent,
    invent_tproducto,
    orden_fecha,
    sede_id,
    ordeninvent_quedaron,
    existencia_actual,
    gananciaespvp,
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
    equivalencia_usd,
    orden_cashea,
    orden_pctcashea,
    orden_inicashea,
    orden_saldocashea,
    orden_tmovbanco
) as
    select
        oi.ordeninvent_torden,
        oi.ordeninvent_id               -- ID del detalle de la orden (de DRM_TORDENINVENT)    
        ,
        oi.ordeninvent_tinvent          -- ID del inventario (de DRM_TORDENINVENT)    
        ,
        ti.invent_tproducto             -- ID del producto asociado al inventario (de DRM_TINVENT)    
        ,
        o.orden_fecha,
        o.orden_tsede                                                       sede_id,
        oi.ordeninvent_quedaron                                             ordeninvent_quedaron,
        ti.invent_existencia                                                existencia_actual,
        ordeninvent_gananciaespvp                                           gananciaespvp,
        tp.producto_producto
        || decode(tm.marca_marca, null, '', ' ')
        || tm.marca_marca
        || decode(oi.ordeninvent_gananciaespvp, 'S', ' (CONSIGNACIÓN)', '') producto_producto            -- Nombre/descripción del producto (de DRM_TPRODUCTO)    
        ,
        oi.ordeninvent_tipocliente      -- Tipo de cliente (de DRM_TORDENINVENT)    
        ,
        case oi.ordeninvent_tipocliente
            when 1 then
                'Normal'
            when 2 then
                'Mayorista'
            when 3 then
                'Especial/Promo'
        end                                                                 as tipo_cliente,
        oi.ordeninvent_cantidad                                             cantidad        -- Cantidad vendida en la orden (de DRM_TORDENINVENT)    
        ,
        oi.ordeninvent_divisaventa                                          divisa          -- Divisa de venta (de DRM_TORDENINVENT)    
        ,
        oi.ordeninvent_preciounitario                                       precio_unitario,
        oi.ordeninvent_preciocosto                                          precio_costo,
        oi.ordeninvent_cantidad * oi.ordeninvent_preciounitario             subtotal,
        oi.ordeninvent_subtotal_usd                                         subtotal_usd,
        oi.ordeninvent_subtotal_ves                                         subtotal_ves,
        case
            when instr(oi.ordeninvent_divisaventa, 'VES') > 0 then
                round(oi.ordeninvent_subtotal_ves / o.orden_tasaparalela, 2)
            else
                null
        end                                                                 as equivalencia_usd,
        o.orden_cashea,
        o.orden_pctcashea,
        o.orden_inicashea,
        o.orden_saldocashea,
        o.orden_tmovbanco  
    -- , DECODE(oi.ordeninvent_divisaventa, 'VES', oi.ordeninvent_cantidad * ROUND((oi.ordeninvent_preciounitario / oi.ordeninvent_tasaparalela), 2)     
    --                                           , oi.ordeninvent_cantidad * oi.ordeninvent_preciounitario) Equivalencia_USD                                                  
    from
             drm_tordeninvent oi                                             -- Detalle de la orden de inventario (Tabla Principal)    
        join drm_tinvent   ti on oi.ordeninvent_tinvent = ti.invent_id         -- Se une al Inventario para obtener TPRODUCTO    
        join drm_tproducto tp on ti.invent_tproducto = tp.producto_id       -- Se une al Inventario para obtener PRODUCTO_PRODUCTO   
        left join drm_tmarca    tm on tp.producto_tmarca = tm.marca_id
                                   and tm.marca_id != 1 -- Se une al Inventario para obtener PRODUCTO_PRODUCTO   
        join drm_torden    o on oi.ordeninvent_torden = o.orden_id;


-- sqlcl_snapshot {"hash":"b291ec9ac12301101353291fe8d1c1496e5b676c","type":"VIEW","name":"DRM_VORDEN_INVENT_DETALLE","schemaName":"WKSP_WSDOSRM","sxml":""}