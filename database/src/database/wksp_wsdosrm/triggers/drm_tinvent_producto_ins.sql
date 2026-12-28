create or replace editionable trigger wksp_wsdosrm.drm_tinvent_producto_ins after
    insert on wksp_wsdosrm.drm_tproducto
    for each row
declare
    v_count number;
begin
    for s in (
        select
            sede_id
        from
            drm_tsede
        where
            sede_id not in ( 0, 999 )
    ) loop 
    -- Validar si ya existe un registro para el producto en la sede actual 
        select
            count(*)
        into v_count
        from
            drm_tinvent
        where
                invent_tproducto = :new.producto_id
            and invent_tsede = s.sede_id; 
 
    -- Si no existe, insertar el nuevo registro de inventario 
        if v_count = 0 then
            insert into drm_tinvent (
                invent_tproducto,
                invent_tsede,
                invent_existencia
            ) values
                ( :new.producto_id,
                  s.sede_id,
                  0 );

        end if;

    end loop;
end;
/

alter trigger wksp_wsdosrm.drm_tinvent_producto_ins enable;


-- sqlcl_snapshot {"hash":"aed3c4d0f833940bee4f68915e25d69d55ca4b95","type":"TRIGGER","name":"DRM_TINVENT_PRODUCTO_INS","schemaName":"WKSP_WSDOSRM","sxml":""}