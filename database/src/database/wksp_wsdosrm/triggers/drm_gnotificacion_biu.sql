create or replace editionable trigger wksp_wsdosrm.drm_gnotificacion_biu before
    insert or update on wksp_wsdosrm.drm_tnotificacion
    for each row
begin
    if inserting then  
        -- Generar mensaje corto automáticamente (primeros 160 caracteres + ...)  
        if :new.notif_mensaje_corto is null then
            if length(:new.notif_mensaje) <= 160 then
                :new.notif_mensaje_corto := :new.notif_mensaje;
            else
                :new.notif_mensaje_corto := substr(:new.notif_mensaje,
                                                   1,
                                                   160)
                                            || '...';
            end if;
        end if;  
          
        -- Setear quien cargó el adjunto  
        if
            :new.notif_adjunto is not null
            and :new.notif_adjunto_cargado_por is null
        then
            :new.notif_adjunto_cargado_por := coalesce(:new.created_by,
                                                       user);
        end if;  
          
        -- Calcular tamaño del adjunto si no viene  
        if
            :new.notif_adjunto is not null
            and :new.notif_adjunto_tamanio is null
        then
            :new.notif_adjunto_tamanio := dbms_lob.getlength(:new.notif_adjunto);
        end if;  
        --  
    end if;

    :new.updated := localtimestamp;
    :new.updated_by := coalesce(:new.updated_by,
                                sys_context('APEX$SESSION', 'APP_USER'),
                                user);

end drm_gnotificacion_biu;
/

alter trigger wksp_wsdosrm.drm_gnotificacion_biu enable;


-- sqlcl_snapshot {"hash":"18377a99d984eb74f496cfa4d3ee35bf639e78a8","type":"TRIGGER","name":"DRM_GNOTIFICACION_BIU","schemaName":"WKSP_WSDOSRM","sxml":""}