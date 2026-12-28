create or replace editionable trigger wksp_wsdosrm.drm_ginvent before
    insert or update on wksp_wsdosrm.drm_tinvent
    for each row
declare
    v_usuario_app varchar2(255);
    v_usuario_id  number;
    v_operacion   varchar2(100);
    
    -- Procedimiento interno para encapsular y limpiar las inserciones de auditoría
    procedure registrar_cambio (
        p_columna   in varchar2,
        p_old_val   in varchar2,
        p_new_val   in varchar2,
        p_log_extra in varchar2 default null
    ) is
    begin
        insert into drm_taudit (
            audit_tusuario,
            audit_usuariorol,
            audit_tabla,
            audit_idtabla,
            audit_tipoper,
            audit_modulo,
            audit_proceso,
            audit_timestamp,
            audit_columna,
            audit_oldvalue,
            audit_newvalue,
            audit_log,
            created,
            created_by,
            updated,
            updated_by
        ) values
            (
            -- Asumiendo que usas una secuencia nativa o identidad para el ID de auditoría
             v_usuario_id,
              drm_qusuario.get_usuario_rol(nvl(v_usuario_id,
                                               drm_qaudit.get_current_user_id())),
              'DRM_TINVENT',
              :new.invent_id,
              v_operacion,
              'SISTEMA',
              'DISPARADOR ('
              || coalesce(
                  v('APP_PAGE_ID'),
                  'DML EXTERNO'
              )
              || ')',
              localtimestamp,
          --  v_operacion,    'SISTEMA',     'DISPARADOR (' ||  COALESCE(SYS_CONTEXT('APEX$SESSION', 'PAGE_ID'), 'DML EXTERNO') || ')', LOCALTIMESTAMP,
              p_columna,
              p_old_val,
              p_new_val,
              p_log_extra,
              sysdate,
              v_usuario_app,
              sysdate,
              v_usuario_app );

    end registrar_cambio;

begin    
    -- 1. Identificar el usuario de la sesión de APEX de forma segura
    v_usuario_app := coalesce(
        sys_context('APEX$SESSION', 'APP_USER'),
        user
    ); 
    
    -- Intentamos obtener el ID numérico del usuario para AUDIT_TUSUARIO (Ajusta según tu tabla real de usuarios)
    begin
        select
            usuario_id
        into v_usuario_id
        from
            drm_tusuario
        where
            lower(usuario_usuario) = lower(v_usuario_app);

    exception
        when no_data_found then
            v_usuario_id := 0; -- ID genérico por si es el esquema directamente
    end;

    -- 2. Gestión de Tiempos y Auditoría Básica de la Fila (Tu código original)
    if inserting then
        :new.created := localtimestamp;
        :new.created_by := v_usuario_app;
        v_operacion := 'INSERT';
    else
        v_operacion := 'UPDATE';
    end if;

    :new.updated := localtimestamp;
    :new.updated_by := v_usuario_app;

    -- 3. Lógica de Auditoría Fina por Columnas Críticas (Solo en actualizaciones)
    if updating then
        
        -- Auditoría de Existencia
        if :old.invent_existencia <> :new.invent_existencia
        or (
            :old.invent_existencia is null
            and :new.invent_existencia is not null
        ) then
            registrar_cambio('INVENT_EXISTENCIA',
                             to_char(:old.invent_existencia),
                             to_char(:new.invent_existencia)
                        --    , NVL2(V('APP_PAGE_ID'), 'Cambio Stock Físico. | Producto: ', 'Edición Existencia. | Producto: ') || 
                             ,
                             case
                                 when v('APP_PAGE_ID') in('18') then
                                     'Edición Existencia.'
                                 else
                                     'Cambio Stock Físico.'
                             end
                             || '| Producto: '
                             || drm_qproducto.get_producto_producto(:old.invent_tproducto)
                             || ' ('
                             || :old.invent_tproducto
                             || ')'
                             || ' | Sede: '
                             || drm_qsysapp.get_sede_sigla(:old.invent_tsede));
        end if;

        -- Auditoría de Precio de Costo
        if :old.invent_pcosto <> :new.invent_pcosto
        or (
            :old.invent_pcosto is null
            and :new.invent_pcosto is not null
        ) then
            registrar_cambio('INVENT_PCOSTO',
                             to_char(:old.invent_pcosto),
                             to_char(:new.invent_pcosto),
                             'Cambio de Precio de Costo. | Producto: '
                             || drm_qproducto.get_producto_producto(:old.invent_tproducto)
                             || ' ('
                             || :old.invent_tproducto
                             || ')'
                             || ' | Sede: '
                             || drm_qsysapp.get_sede_sigla(:old.invent_tsede));

        end if;

        -- Auditoría de Precios de Venta (PR1, PR2, PR3)
        if :old.invent_pr1 <> :new.invent_pr1
        or (
            :old.invent_pr1 is null
            and :new.invent_pr1 is not null
        ) then
            registrar_cambio('INVENT_PR1',
                             to_char(:old.invent_pr1),
                             to_char(:new.invent_pr1),
                             'Cambio en Precio de venta principal. | Producto: '
                             || drm_qproducto.get_producto_producto(:old.invent_tproducto)
                             || ' ('
                             || :old.invent_tproducto
                             || ')'
                             || ' | Sede: '
                             || drm_qsysapp.get_sede_sigla(:old.invent_tsede));
        end if;

        if :old.invent_pr2 <> :new.invent_pr2
        or (
            :old.invent_pr2 is null
            and :new.invent_pr2 is not null
        ) then
            registrar_cambio('INVENT_PR2',
                             to_char(:old.invent_pr2),
                             to_char(:new.invent_pr2),
                             'Cambio en Precio de venta mayorista. | Producto: '
                             || drm_qproducto.get_producto_producto(:old.invent_tproducto)
                             || ' ('
                             || :old.invent_tproducto
                             || ')'
                             || ' | Sede: '
                             || drm_qsysapp.get_sede_sigla(:old.invent_tsede));
        end if;

        if :old.invent_pr3 <> :new.invent_pr3
        or (
            :old.invent_pr3 is null
            and :new.invent_pr3 is not null
        ) then
            registrar_cambio('INVENT_PR3',
                             to_char(:old.invent_pr3),
                             to_char(:new.invent_pr3),
                             'Cambio en Precio de venta promoción/Cliente Especial. | Producto: '
                             || drm_qproducto.get_producto_producto(:old.invent_tproducto)
                             || ' ('
                             || :old.invent_tproducto
                             || ')'
                             || ' | Sede: '
                             || drm_qsysapp.get_sede_sigla(:old.invent_tsede));
        end if;

        -- Auditoría de Cantidades en Venta, Apartadas, en Traslado o Consignados
        if :old.invent_enventa <> :new.invent_enventa
        or (
            :old.invent_enventa is null
            and :new.invent_enventa is not null
        ) then
            registrar_cambio('INVENT_ENVENTA',
                             to_char(:old.invent_enventa),
                             to_char(:new.invent_enventa),
                             'Cambio en Stock En-Venta. | Producto: '
                             || drm_qproducto.get_producto_producto(:old.invent_tproducto)
                             || ' ('
                             || :old.invent_tproducto
                             || ')'
                             || ' | Sede: '
                             || drm_qsysapp.get_sede_sigla(:old.invent_tsede));
        end if;

        if :old.invent_apartado <> :new.invent_apartado
        or (
            :old.invent_apartado is null
            and :new.invent_apartado is not null
        ) then
            registrar_cambio('INVENT_APARTADO',
                             to_char(:old.invent_apartado),
                             to_char(:new.invent_apartado),
                             'Cambio en Stock Apartado. | Producto: '
                             || drm_qproducto.get_producto_producto(:old.invent_tproducto)
                             || ' ('
                             || :old.invent_tproducto
                             || ')'
                             || ' | Sede: '
                             || drm_qsysapp.get_sede_sigla(:old.invent_tsede));
        end if;

        if :old.invent_entraslado <> :new.invent_entraslado
        or (
            :old.invent_entraslado is null
            and :new.invent_entraslado is not null
        ) then
            registrar_cambio('INVENT_ENTRASLADO',
                             to_char(:old.invent_entraslado),
                             to_char(:new.invent_entraslado),
                             'Cambio en Stock en Traslado. | Producto: '
                             || drm_qproducto.get_producto_producto(:old.invent_tproducto)
                             || ' ('
                             || :old.invent_tproducto
                             || ')'
                             || ' | Sede: '
                             || drm_qsysapp.get_sede_sigla(:old.invent_tsede));
        end if;

        if :old.invent_consignados <> :new.invent_consignados
        or (
            :old.invent_consignados is null
            and :new.invent_consignados is not null
        ) then
            registrar_cambio('INVENT_CONSIGNADOS',
                             to_char(:old.invent_consignados),
                             to_char(:new.invent_consignados),
                             'Cambio en Stock en Consignado. | Producto: '
                             || drm_qproducto.get_producto_producto(:old.invent_tproducto)
                             || ' ('
                             || :old.invent_tproducto
                             || ')'
                             || ' | Sede: '
                             || drm_qsysapp.get_sede_sigla(:old.invent_tsede));
        end if;

    elsif inserting then
        -- Opcional: Registrar una entrada inicial de auditoría indicando la creación del registro de inventario
        registrar_cambio('REGISTRO_NUEVO',
                         null,
                         to_char(:new.invent_tproducto),
                         'Inicialización de Producto en Inventario. | Producto: '
                         || drm_qproducto.get_producto_producto(:old.invent_tproducto)
                         || ' ('
                         || :old.invent_tproducto
                         || ')'
                         || ' | Sede: '
                         || drm_qsysapp.get_sede_sigla(:new.invent_tsede));
    end if;

end drm_ginvent;
/

alter trigger wksp_wsdosrm.drm_ginvent enable;


-- sqlcl_snapshot {"hash":"21e242f126a39d1f87aa2fd976a68d5f712c8789","type":"TRIGGER","name":"DRM_GINVENT","schemaName":"WKSP_WSDOSRM","sxml":""}