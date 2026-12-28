create or replace procedure wksp_wsdosrm.drm_merge_producto_dup (
    p_id_1 in number,
    p_id_2 in number
) is

    v_name1  varchar2(120);
    v_name2  varchar2(120);
    v_marca1 number;
    v_marca2 number;
    v_cnt    number;
    v_id1    number;
begin 
  -- 1. Validar existencia de ambos productos 
    select
        count(*)
    into v_cnt
    from
        drm_tproducto
    where
        producto_id in ( p_id_1, p_id_2 );

    if v_cnt <> 2 then
        raise_application_error(-20001, 'Uno o ambos PRODUCTO_ID no existen en DRM_TPRODUCTO.');
    end if;
    if p_id_1 = p_id_2 then
        raise_application_error(-20002, 'Los PRODUCTO_ID deben ser distintos.');
    end if; 
 
  -- 2. Validar mismo nombre de producto y misma marca 
    select
        producto_producto,
        producto_tmarca
    into
        v_name1,
        v_marca1
    from
        drm_tproducto
    where
        producto_id = p_id_1;

    select
        producto_producto,
        producto_tmarca
    into
        v_name2,
        v_marca2
    from
        drm_tproducto
    where
        producto_id = p_id_2;

    if v_name1 <> v_name2
    or v_marca1 <> v_marca2 then
        raise_application_error(-20003, 'Los productos no corresponden al mismo PRODUCTO_PRODUCTO y PRODUCTO_TMARCA.');
    end if; 
 
  -- 3. Fusionar inventario sede por sede 
    for r2 in (
        select
            *
        from
            drm_tinvent
        where
            invent_tproducto = p_id_2
    ) loop
        begin 
      -- Caso A: el canonico ya tiene inventario en la sede -> consolidar 
            select
                invent_id
            into v_id1
            from
                drm_tinvent
            where
                    invent_tproducto = p_id_1
                and invent_tsede = r2.invent_tsede; 
 
      -- Reasignar historico de ventas al invent_id canonico 
            update drm_tordeninvent
            set
                ordeninvent_tinvent = v_id1
            where
                ordeninvent_tinvent = r2.invent_id; 
 
      -- Consolidar existencias (evitar perdida de stock) 
            update drm_tinvent
            set
                invent_existencia = invent_existencia + nvl(r2.invent_existencia, 0),
                invent_consignados = nvl(invent_consignados, 0) + nvl(r2.invent_consignados, 0),
                updated = sysdate,
                updated_by = 'MERGE_DUP'
            where
                invent_id = v_id1;

        exception
            when no_data_found then 
        -- Caso B: no existe -> crear nuevo registro para el canonico copiando datos 
                insert into drm_tinvent (
                    invent_id,
                    invent_tproducto,
                    invent_tsede,
                    invent_pcosto,
                    invent_enventa,
                    invent_apartado,
                    invent_entraslado,
                    invent_pr1,
                    invent_pr2,
                    invent_pr3,
                    invent_existencia,
                    invent_promocion,
                    created,
                    created_by,
                    updated,
                    updated_by,
                    invent_aplica_dctoven_ves,
                    invent_aplica_dctoven_usd,
                    invent_aplica_gananciaespvp,
                    invent_consignados
                ) values
                    ( (
                        select
                            nvl(
                                max(invent_id),
                                0
                            ) + 1
                        from
                            drm_tinvent
                    ),
                      p_id_1,
                      r2.invent_tsede,
                      r2.invent_pcosto,
                      r2.invent_enventa,
                      r2.invent_apartado,
                      r2.invent_entraslado,
                      r2.invent_pr1,
                      r2.invent_pr2,
                      r2.invent_pr3,
                      r2.invent_existencia,
                      r2.invent_promocion,
                      sysdate,
                      'MERGE_DUP',
                      sysdate,
                      'MERGE_DUP',
                      r2.invent_aplica_dctoven_ves,
                      r2.invent_aplica_dctoven_usd,
                      r2.invent_aplica_gananciaespvp,
                      r2.invent_consignados );

                select
                    invent_id
                into v_id1
                from
                    drm_tinvent
                where
                        invent_tproducto = p_id_1
                    and invent_tsede = r2.invent_tsede;

                update drm_tordeninvent
                set
                    ordeninvent_tinvent = v_id1
                where
                    ordeninvent_tinvent = r2.invent_id;

        end;
    end loop; 
 
  -- 4. Eliminar inventario del duplicado 
    delete from drm_tinvent
    where
        invent_tproducto = p_id_2; 
 
  -- 5. Eliminar el producto duplicado (opcional; descomentar si se desea) 
    delete from drm_tproducto
    where
        producto_id = p_id_2;

    commit;
end drm_merge_producto_dup;
/


-- sqlcl_snapshot {"hash":"801e345ef4f2b08ffd6a2a2ae2840a9906bb8a22","type":"PROCEDURE","name":"DRM_MERGE_PRODUCTO_DUP","schemaName":"WKSP_WSDOSRM","sxml":""}