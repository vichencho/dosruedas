create or replace package body wksp_wsdosrm.manage_notacre as

    procedure add_notacre (
        p_ordeninvent_id in number,
        p_invent_id      in number,
        p_cantidad       in number
    ) is
    begin
        if not apex_collection.collection_exists(p_collection_name => 'NOTACRE') then
            apex_collection.create_collection(p_collection_name => 'NOTACRE');
        end if;

        apex_collection.add_member(
            p_collection_name => 'NOTACRE',
            p_n001            => p_ordeninvent_id,
            p_n002            => p_invent_id,
            p_n003            => p_cantidad
        );

    end add_notacre;
  ------------------------------------------------------------------------------------------
  ------------------------------------------------------------------------------------------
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
    ) is

        cursor c_collection is
        (
            select
                n002                 as invent_id,
                sum(to_number(n003)) as unidades
            from
                apex_collections
            where
                collection_name = 'NOTACRE'
            group by
                n002
        );

    begin
      -- 
      --
        if apex_collection.collection_exists(p_collection_name => 'NOTACRE') then
          --
          -- Insercion en DRM_TNOTACRE  
            insert into drm_tnotacre (
                notacre_tclasemov,
                notacre_torden,
                notacre_tusuario,
                notacre_fecha,
                notacre_observacion,
                notacre_tasaparalela,
                notacre_tasabcv,
                notacre_monto_ves,
                notacre_monto_usd
            ) values
                ( p_notacre_tclasemov,
                  p_notacre_torden,
                  drm_qsysapp.get_usuario_id(p_app_user),
                  nvl(p_notacre_fecha, localtimestamp),
                  p_notacre_observacion,
                  p_notacre_tasaparalela,
                  p_notacre_tasabcv,
                  p_notacre_monto_ves,
                  p_notacre_monto_usd )
            returning notacre_id into p_notacre_id;
          --
          -- Insercion en DRM_TNOTACREOINVENT  
            insert into drm_tnotacreoinvent (
                notacreoinvent_tnotacre,
                notacreoinvent_tordeninvent,
                notacreoinvent_cantidad
            )
                select
                    p_notacre_id,
                    n001,
                    n003
                from
                    apex_collections
                where
                    collection_name = 'NOTACRE';
          --
          --
          -- Agregar Existencia en Inventario
            if p_al_inventario = 'S' then
            --
                for col_rec in c_collection loop
                    update drm_tinvent
                    set
                        invent_existencia = invent_existencia + col_rec.unidades
                    where
                        invent_id = col_rec.invent_id;

                end loop;
            --
            end if;
          --Eliminar la colección 'NOTACRE'
            apex_collection.delete_collection(p_collection_name => 'NOTACRE');
          --
            commit;
          --
        end if;
      --
    exception
        when others then
            rollback;
            raise;
    end create_notacre;
  -------------------------------------------------------------------------------------------------
  -------------------------------------------------------------------------------------------------
    procedure anular_orden_venta (
        p_orden_id     in number,
        p_observacion  in varchar2,
        p_alinventario in varchar2
    ) is

        cursor c_ordeninvent is
        (
            select
                ordeninvent_tinvent,
                ordeninvent_cantidad
            from
                drm_tordeninvent
            where
                ordeninvent_torden = p_orden_id
        );

        v_obs2 varchar2 := '| ';
    begin
        --
        -- delete associated payment forms for the order
        delete from drm_tordenformapago
        where
            ordenformapago_torden = p_orden_id;

        -- delete associated inventory movements for the order
        
        -- Agregar Existencia en Inventario
        if p_alinventario = 'S' then
            --
            for col_rec in c_ordeninvent loop
                update drm_tinvent
                set
                    invent_existencia = invent_existencia + col_rec.ordeninvent_cantidad
                where
                    invent_id = col_rec.ordeninvent_tinvent;

                v_obs2 := v_obs2
                          || to_char(col_rec.ordeninvent_tinvent)
                          || ': '
                          || to_char(col_rec.ordeninvent_cantidad)
                          || ' |';

            end loop;
            --
        end if;
        --
        delete from drm_tordeninvent
        where
            ordeninvent_torden = p_orden_id;

        -- delete the main sales order
        delete from drm_torden
        where
            orden_id = p_orden_id;
        --
        drm_qaudit.log_info(
            p_modulo  => 'DEVOLUCIONES',
            p_proceso => 'ANULAR_ORDEN_VENTA',
            p_mensaje => 'Orden de venta '
                         || to_char(p_orden_id)
                         || ' anulada correctamente por '
                         || drm_qsysapp.user_rol_des(v('APP_USER'))
                         || ' '
                         || v('APP_USER')
                         || ' ('
                         || drm_qsysapp.get_usuario_id(v('APP_USER'))
                         || ')'
                         || v_obs2
                         || ' ; OBSERVACION: '
                         || p_observacion
                         || '.',
            p_usuario => drm_qsysapp.get_usuario_id(v('APP_USER'))
        );
        --
        commit; -- commit all changes as the operation was successful
    exception
        when others then
            rollback; -- rollback all changes if any error occurred

            -- log the error encountered during the cancellation process
            drm_qaudit.log_info(
                p_modulo  => 'DEVOLUCIONES',
                p_proceso => 'ANULAR_ORDEN_VENTA',
                p_mensaje => 'Error al anular orden de venta '
                             || p_orden_id
                             || ': '
                             || sqlerrm,
                p_usuario => drm_qsysapp.get_usuario_id(v('APP_USER'))
            );

            raise; -- re-raise the original exception to propagate the error
    end anular_orden_venta;

end manage_notacre;
/


-- sqlcl_snapshot {"hash":"ac36f10ab3eb085fa60cb64a6b8ad444841c8fb2","type":"PACKAGE_BODY","name":"MANAGE_NOTACRE","schemaName":"WKSP_WSDOSRM","sxml":""}