create or replace package wksp_wsdosrm.drm_qwebhook as
    -- Verificación inicial exigida por Meta (GET Request)
    procedure verify_meta_webhook (
        p_hub_mode         in varchar2,
        p_hub_verify_token in varchar2,
        p_hub_challenge    in varchar2,
        p_expected_token   in varchar2,
        p_challenge_out    out varchar2,
        p_status_code      out number
    );

    -- Recepción y almacenamiento de notificaciones (POST Request)
    procedure process_meta_post (
        p_source      in varchar2,
        p_payload_out in clob,
        p_log_id      out number,
        p_status_code out number
    );

    -- Recepción de webhooks DDR2 (POST Request)
    procedure process_ddr2_post (
        p_source      in varchar2,
        p_payload_out in clob,
        p_log_id      out number,
        p_status_code out number
    );

    procedure prc_process_single_webhook_log (
        p_log_id in number
    );

    procedure prc_reply_to_comment (
        p_comment_id in varchar2,
        p_message    in varchar2,
        p_page_token in varchar2
    );

end drm_qwebhook;
/


-- sqlcl_snapshot {"hash":"b1d59339371fd6209a56f42d30f8180cc643f851","type":"PACKAGE_SPEC","name":"DRM_QWEBHOOK","schemaName":"WKSP_WSDOSRM","sxml":""}