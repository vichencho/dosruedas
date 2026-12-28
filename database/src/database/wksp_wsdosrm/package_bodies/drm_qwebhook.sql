create or replace package body wksp_wsdosrm.drm_qwebhook as

   -----------------------------------------------------------------------------
   -- VERIFICACIÓN INICIAL DE META (GET Request)
   -----------------------------------------------------------------------------
    procedure verify_meta_webhook (
        p_hub_mode         in varchar2,
        p_hub_verify_token in varchar2,
        p_hub_challenge    in varchar2,
        p_expected_token   in varchar2,
        p_challenge_out    out varchar2,
        p_status_code      out number
    ) is
    begin
     --
        if
            p_hub_mode = 'subscribe'
            and p_hub_verify_token = p_expected_token
        then
            p_challenge_out := p_hub_challenge;
            p_status_code := 200;
        else
            p_challenge_out := 'Verification token mismatch';
            p_status_code := 403;
     --
        end if;
    exception
        when others then
            p_challenge_out := 'Error verifying webhook token';
            p_status_code := 500;
    end verify_meta_webhook;

   -----------------------------------------------------------------------------
   -- RECEPCIÓN Y REGISTRO DEL PAYLOAD (POST Request)
   -----------------------------------------------------------------------------
    procedure process_meta_post (
        p_source      in varchar2,
        p_payload_out in clob,
        p_log_id      out number,
        p_status_code out number
    ) as
    begin

        -- 1. Insertar el registro de auditoria crudo
        insert into webhook_logs (
            source_system,
            payload_clob,
            processing_status,
            received_timestamp
        ) values
            ( p_source,
              p_payload_out,
              'RECEIVED',
              systimestamp )
        returning id into p_log_id;

        -- 2. Procesamiento inmediato en caliente
        prc_process_single_webhook_log(p_log_id => p_log_id);
        commit;
        p_status_code := 'SUCCESS';
    exception
        when others then
            rollback;
            p_status_code := 'ERROR: ' || sqlerrm;
    end process_meta_post;

    -----------------------------------------------------------------------------------------------------------------

   -----------------------------------------------------------------------------
   -- RECEPCIÓN Y REGISTRO DEL PAYLOAD (POST Request)
   -----------------------------------------------------------------------------
    procedure process_ddr2_post (
        p_source      in varchar2,
        p_payload_out in clob,
        p_log_id      out number,
        p_status_code out number
    ) as
    begin

        -- 1. Insertar el registro de auditoria crudo
        insert into webhook_logs (
            source_system,
            payload_clob,
            processing_status,
            received_timestamp
        ) values
            ( p_source,
              p_payload_out,
              'RECEIVED',
              systimestamp )
        returning id into p_log_id;

        -- 2. Procesamiento inmediato en caliente
        prc_process_single_webhook_log(p_log_id => p_log_id);
        commit;
        p_status_code := 'SUCCESS';
    exception
        when others then
            rollback;
            p_status_code := 'ERROR: ' || sqlerrm;
    end process_ddr2_post;

    -----------------------------------------------------------------------------------------------------------------

    procedure prc_process_single_webhook_log (
        p_log_id in number
    ) as
        v_payload       clob;
        v_source_system varchar2(50);
        l_error_msg     varchar2(4000);
    begin
        -- 1. Única consulta a la BD para obtener el payload y el sistema origen
        select
            payload_clob,
            source_system
        into
            v_payload,
            v_source_system
        from
            webhook_logs
        where
            id = p_log_id;

        -- 2. Evaluación y parseo según la plataforma
        if v_source_system = 'FACEBOOK' then
            insert into social_media_messages (
                webhook_log_id,
                platform,
                event_type,
                channel_account_id,
                external_post_id,
                external_msg_id,
                parent_msg_id,
                sender_id,
                sender_name,
                message_text,
                permalink_url,
                message_created_at
            )
                select
                    p_log_id,
                    'FACEBOOK',
                    case
                        when jt.item = 'comment' then
                            'COMMENT'
                        when jt.item = 'status'  then
                            'STATUS_UPDATE'
                        else
                            upper(jt.item)
                    end,
                    jt.channel_account_id,
                    jt.external_post_id,
                    jt.external_msg_id,
                    jt.parent_msg_id,
                    jt.sender_id,
                    jt.sender_name,
                    jt.message_text,
                    jt.permalink_url,
                    to_timestamp_tz('1970-01-01 00:00:00 +00:00', 'YYYY-MM-DD HH24:MI:SS TZH:TZM') + numtodsinterval(jt.created_time,
                    'SECOND')
                from
                        json_table ( v_payload, '$.entry[*]'
                            columns (
                                channel_account_id varchar2 ( 100 ) path '$.id',
                                nested path '$.changes[*].value'
                                    columns (
                                        item varchar2 ( 50 ) path '$.item',
                                        verb varchar2 ( 50 ) path '$.verb', -- Extraemos el campo verb
                                        external_post_id varchar2 ( 255 ) path '$.post_id',
                                        external_msg_id varchar2 ( 255 ) path '$.comment_id',
                                        parent_msg_id varchar2 ( 255 ) path '$.parent_id',
                                        sender_id varchar2 ( 100 ) path '$.from.id',
                                        sender_name varchar2 ( 255 ) path '$.from.name',
                                        message_text varchar2 ( 4000 ) path '$.message',
                                        permalink_url varchar2 ( 4000 ) path '$.post.permalink_url',
                                        created_time number path '$.created_time'
                                    )
                            )
                        )
                    jt
                where
                    jt.external_msg_id is not null
                    and jt.verb = 'add'; -- <-- Condición exigida de forma directa y limpia

            -- Actualizar estado en el log
            update webhook_logs
            set
                processing_status = 'PROCESSED'
                 -- ,  processed_at      = SYSTIMESTAMP -- Nota: Corregido a processed_at para mantener la coherencia temporal
            where
                id = p_log_id;

        elsif v_source_system = 'INSTAGRAM' then
            insert into social_media_messages (
                webhook_log_id,
                platform,
                event_type,
                channel_account_id,
                external_msg_id,
                sender_id,
                message_text,
                message_created_at
            )
                select
                    p_log_id,
                    'INSTAGRAM',
                    'DIRECT_MESSAGE',
                    jt.channel_account_id,
                    jt.external_msg_id,
                    jt.sender_id,
                    jt.message_text,
                    to_timestamp_tz('1970-01-01 00:00:00 +00:00', 'YYYY-MM-DD HH24:MI:SS TZH:TZM') + numtodsinterval(jt.timestamp_sec
                    , 'SECOND')
                from
                        json_table ( v_payload, '$.entry[*]'
                            columns (
                                channel_account_id varchar2 ( 100 ) path '$.id',
                                nested path '$.messaging[*]'
                                    columns (
                                        sender_id varchar2 ( 100 ) path '$.sender.id',
                                        timestamp_sec number path '$.timestamp',
                                        external_msg_id varchar2 ( 255 ) path '$.message.mid',
                                        message_text varchar2 ( 4000 ) path '$.message.text'
                                    )
                            )
                        )
                    jt
                where
                    jt.external_msg_id is not null
                    and jt.message_text is not null;

            -- Actualizar estado en el log
            update webhook_logs
            set
                processing_status = 'PROCESSED',
                received_timestamp = systimestamp
            where
                id = p_log_id;

        elsif v_source_system = 'WHATSAPP' then
            null;
        elsif v_source_system = 'DDR2' then
            insert into drm_twebhook_ddr2_orden (
                webhook_log_id,
                orden_id,        -- ID de la orden de venta (pedido) o de traslado de origen
                orden_type,        -- 'ORDEN_VENTA', 'ORDEN_TRASLADO'
                orden_status,        -- Estatus de la orden '', '', '', ''
                orden_proceso,
                sender_name,        -- Nombre del usuario remitente
                orden_cliente,
                orden_contacto,
                receiver_name,        -- Nombre del usuario receptor
                message_text,        -- Texto del mensaje
                message_respuesta,        -- Respuesta al mensaje
                permalink_url,        -- Link del mensaje
                orden_timestamp,
                orden_total,
                message_created_at,
                processed_at
            )
                select
                    p_log_id,
                    jt.orden_id,
                    jt.orden_type,
                    jt.orden_status,
                    jt.orden_proceso,
                    jt.sender_name,
                    jt.orden_cliente,
                    jt.orden_contacto,
                    jt.receiver_name,
                    jt.message_text,
                    jt.message_respuesta,
                    jt.permalink_url,
                    to_timestamp_tz('1970-01-01 00:00:00 +00:00', 'YYYY-MM-DD HH24:MI:SS TZH:TZM') + numtodsinterval(jt.timestamp, 'SECOND'
                    ),
                    jt.orden_total,
                    systimestamp,
                    systimestamp
                from
                        json_table ( v_payload, '$'
                            columns (
                                orden_id varchar2 ( 100 ) path '$.orden_id',
                                orden_type varchar2 ( 50 ) path '$.orden_type',
                                orden_status varchar2 ( 50 ) path '$.orden_status',
                                orden_proceso varchar2 ( 50 ) path '$.orden_proceso',
                                sender_name varchar2 ( 255 ) path '$.sender_name',
                                orden_cliente varchar2 ( 255 ) path '$.orden_cliente',
                                orden_contacto varchar2 ( 255 ) path '$.orden_contacto',
                                receiver_name varchar2 ( 255 ) path '$.receiver_name',
                                message_text varchar2 ( 4000 ) path '$.message_text',
                                message_respuesta varchar2 ( 4000 ) path '$.message_respuesta',
                                permalink_url varchar2 ( 4000 ) path '$.permalink_url',
                                timestamp number path '$.timestamp',
                                orden_total number ( 9, 2 ) path '$.orden_total'
                            )
                        )
                    jt
                where
                    jt.orden_id is not null
                    and jt.message_text is not null;

            -- Actualizar estado en el log
            update webhook_logs
            set
                processing_status = 'PROCESSED',
                received_timestamp = systimestamp
            where
                id = p_log_id;

        end if;
        --
    exception
        when others then
            l_error_msg := substr(sqlerrm, 1, 4000);
            update webhook_logs
            set
                processing_status = 'ERROR',
                error_message = l_error_msg
                 -- , processed_at      = SYSTIMESTAMP
            where
                id = p_log_id;
    --             
    end prc_process_single_webhook_log;

    --

    procedure prc_reply_to_comment (
        p_comment_id in varchar2,
        p_message    in varchar2,
        p_page_token in varchar2
    ) as
        v_url  varchar2(1000);
        v_body clob;
        v_resp clob;
    begin
        -- 1. Incluir el access_token directamente en la URL para evitar conflictos de sobrecarga en MAKE_REST_REQUEST
        v_url := 'https://graph.facebook.com/v26.0/'
                 || p_comment_id
                 || '/comments?access_token='
                 || p_page_token;

        -- 2. Preparar el payload JSON con la respuesta
        v_body := '{"message": "'
                  || replace(
            replace(p_message, '\', '\\'),
            '"',
            '\"'
        )
                  || '"}';

        -- 3. Llamada limpia sin parámetros adicionales de token
        v_resp := apex_web_service.make_rest_request(
            p_url         => v_url,
            p_http_method => 'POST',
            p_body        => v_body
        );

        -- 4. Evaluar el código de respuesta HTTP de Meta
        if apex_web_service.g_status_code = 200 then
            -- Respuesta enviada con éxito
            null;
        else
            -- Manejar el error o registrar la respuesta de Meta (v_resp contiene el JSON de error si falla)
            raise_application_error(-20001,
                                    'Error Meta API ('
                                    || apex_web_service.g_status_code
                                    || '): '
                                    || dbms_lob.substr(v_resp, 300, 1));
        end if;

    end prc_reply_to_comment;

    --
end drm_qwebhook;
/


-- sqlcl_snapshot {"hash":"bc2f0bc32e5d966e1a4b5eb82f7ae2d270b6c099","type":"PACKAGE_BODY","name":"DRM_QWEBHOOK","schemaName":"WKSP_WSDOSRM","sxml":""}