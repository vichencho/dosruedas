create or replace procedure wksp_wsdosrm.sync_precios_la_vecindad as 
    -- Variables para los valores calculados 
    v_nuevo_pcosto number;
    v_nuevo_pr1    number;
    v_actualizados number := 0;
begin 
    -- Recorremos la vista pivotada 
    for r in (
        select
            *
        from
            drm_vinvent_monitor_pivot
    ) loop 
         
        -- 1. Lógica para Precio de Costo (INVENT_PCOSTO) 
        -- Solo si el valor actual en LV es 0 o NULL 
        if nvl(r.invent_pcosto_lv, 0) = 0 then
            v_nuevo_pcosto := greatest(
                nvl(r.invent_pcosto_vr, 0),
                nvl(r.invent_pcosto_la, 0)
            );
        else
            v_nuevo_pcosto := r.invent_pcosto_lv; -- Mantiene el valor si es > 0 
        end if; 
 
        -- 2. Lógica para Precio de Venta 1 (INVENT_PR1) 
        -- Solo si el valor actual en LV es 0 o NULL 
        if nvl(r.invent_pr1_lv, 0) = 0 then
            v_nuevo_pr1 := greatest(
                nvl(r.invent_pr1_vr, 0),
                nvl(r.invent_pr1_la, 0)
            );

        else
            v_nuevo_pr1 := r.invent_pr1_lv; -- Mantiene el valor si es > 0 
        end if; 
 
        -- 3. Ejecutar actualización solo si hubo cambios reales 
        if v_nuevo_pcosto != nvl(r.invent_pcosto_lv, 0)
        or v_nuevo_pr1 != nvl(r.invent_pr1_lv, 0) then
            update drm_tinvent
            set
                invent_pcosto = v_nuevo_pcosto,
                invent_pr1 = v_nuevo_pr1
            where
                invent_id = r.invent_id_lv; -- Usamos el ID específico de LV 
            v_actualizados := v_actualizados + 1;
        end if;

    end loop;

    dbms_output.put_line('Sincronización completada. Registros actualizados en La Vecindad: ' || v_actualizados);
    commit;
exception
    when others then
        rollback;
        raise_application_error(-20530, 'Error en sincronización de precios: ' || sqlerrm);
end sync_precios_la_vecindad;
/


-- sqlcl_snapshot {"hash":"16cac35f4535d481067f127d02df9160d08a949c","type":"PROCEDURE","name":"SYNC_PRECIOS_LA_VECINDAD","schemaName":"WKSP_WSDOSRM","sxml":""}