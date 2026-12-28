create or replace package body wksp_wsdosrm.manage_carga as

    procedure add_carga (
        p_invent_id        in number,
        p_invent_pr1       in number,
        p_invent_pr2       in number,
        p_invent_pr3       in number,
        p_cargar           in number,
        p_invent_promocion in varchar2
    ) is
    begin
        --
        if not apex_collection.collection_exists(p_collection_name => 'CARGA') then
            apex_collection.create_collection(p_collection_name => 'CARGA');
        end if;
        -- 
        apex_collection.add_member(
            p_collection_name => 'CARGA',
            p_n001            => p_invent_id,
            p_n002            => p_invent_pr1,
            p_n003            => p_invent_pr2,
            p_n004            => p_invent_pr3,
            p_n005            => p_cargar,
            p_c001            => p_invent_promocion
        );

    end add_carga;
    ------------------------------------------------------------------------------------------
    procedure clear_carga is
    begin
        if apex_collection.collection_exists(p_collection_name => 'CARGA') then
            apex_collection.truncate_collection(p_collection_name => 'CARGA');
        end if;
    end clear_carga;
    ------------------------------------------------------------------------------------------
    procedure create_carga (
        p_invent_tproducto in number,
        p_distribuir       in number,
        p_act_pcosto       in number,
        p_pcosto_nuevo     in number
    ) is

        cursor c_collection is
        (
            select
                n001 as invent_id,
                n002 as invent_pr1,
                n003 as invent_pr2,
                n004 as invent_pr3,
                n005 as cargar,
                c001 as invent_promocion
            from
                apex_collections
            where
                collection_name = 'CARGA'
        );

    begin
        -- 
        --
        if apex_collection.collection_exists(p_collection_name => 'CARGA') then
            --
            if p_act_pcosto = 3 -- Sólo actualiza Precio de Costo
             then
                for col_rec in c_collection loop
                    update drm_tinvent
                    set
                        invent_pcosto = p_pcosto_nuevo
                    where
                            invent_id = col_rec.invent_id
                        and invent_tproducto = p_invent_tproducto;

                end loop;
            else 
                --
                for col_rec in c_collection loop
                    update drm_tinvent
                    set
                        invent_existencia = invent_existencia + col_rec.cargar,
                        invent_pcosto = decode(p_act_pcosto, 1, p_pcosto_nuevo, invent_pcosto)   -- Actualiza (1) o No (2)
                        ,
                        invent_pr1 = col_rec.invent_pr1,
                        invent_pr2 = col_rec.invent_pr2,
                        invent_pr3 = col_rec.invent_pr3,
                        invent_promocion = col_rec.invent_promocion
                    where
                            invent_id = col_rec.invent_id
                        and invent_tproducto = p_invent_tproducto;

                end loop;
                --
            end if;
            --Eliminar la colección 'NOTACRE'
            apex_collection.delete_collection(p_collection_name => 'CARGA');
            --
            commit;
            --
        end if;
        --
    exception
        when others then
            rollback;
            raise;
    end create_carga;
    --
end manage_carga;
/


-- sqlcl_snapshot {"hash":"96331b613dd4d56d030e955459937b741e0994c8","type":"PACKAGE_BODY","name":"MANAGE_CARGA","schemaName":"WKSP_WSDOSRM","sxml":""}