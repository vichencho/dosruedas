create or replace package body wksp_wsdosrm.drm_qcashea as
    --
    --
    procedure calcula_inicial_ves (
        p_tasabcv              in number,
        p_montoini_cashea      in number,
        p_fraccion_inicial_usd in number,
        p_fraccion_inicial_ves out number
    ) is
      --
    begin
      --
      -- 
        p_fraccion_inicial_ves := ( p_montoini_cashea - p_fraccion_inicial_usd ) * p_tasabcv;
      --
      --
    /*
    (TO_NUMBER(:P42_MONTOINI_CASHEA, '999G999G999G990D00') - TO_NUMBER(:P42_FRACCION_INICIAL_USD, '999G999G999G990D00')) * :P42_TASABCV
    --TO_NUMBER(:P42_TOTAL_VES_CASHEA, '999G999G999G990D00') - TO_NUMBER(:P42_SALDO_CASHEA, '999G999G999G990D00') - (TO_NUMBER(:P42_FRACCION_INICIAL_USD, '999G999G999G990D00') * :P42_TASABCV)
    -- P42_MONTOINI_CASHEA,P42_FRACCION_INICIAL_USD,P42_TASABCV
    */
    end calcula_inicial_ves;
    --
    --
    procedure calcula_inicial_usd (
        p_tasabcv              in number,
        p_montoini_cashea      in number,
        p_fraccion_inicial_ves in number,
        p_fraccion_inicial_usd out number
    ) is
      --
    begin
      --
      -- 
        p_fraccion_inicial_usd := p_montoini_cashea - ( p_fraccion_inicial_ves / p_tasabcv );
      --
      --
    /*
    TO_NUMBER(:P42_MONTOINI_CASHEA, '999G999G999G990D00') - (TO_NUMBER(:P42_SALDO_CASHEA, '999G999G999G990D00')/:P42_TASABCV)
    -- P42_MONTOINI_CASHEA,P42_SALDO_CASHEA,P42_TASABCV

    --TO_NUMBER(:P42_TOTAL_USD_CASHEA, '999G999G999G990D00') - (TO_NUMBER(:P42_SALDO_CASHEA, '999G999G999G990D00') / :P42_TASABCV) - (TO_NUMBER(:P42_FRACCION_INICIAL_VES, '999G999G999G990D00') / :P42_TASABCV)

    -- P42_TOTAL_USD_CASHEA,P42_SALDO_CASHEA,P42_FRACCION_INICIAL_VES,P42_TASABCV
    */
    end calcula_inicial_usd;
    --
    --
    procedure calcula_precios (
        p_tasabcv              in number,
        p_total_usd_cashea     in number,
        p_total_ves_cashea     in number,
        p_porcentajeini_cashea in out number,
        p_montoini_cashea      in out number,
        p_fraccion_inicial_usd in out number,
        p_fraccion_inicial_ves in out number,
        p_saldo_cashea         out number
    ) is
      --
    begin
      --
        if p_porcentajeini_cashea = 0 then      -- Valores iniciales  
         -- 
            p_porcentajeini_cashea := 10;
            p_montoini_cashea := round(p_total_usd_cashea * p_porcentajeini_cashea / 100, 2);
       --  p_montoini_cashea      := ROUND(p_total_usd_cashea * p_porcentajeini_cashea / 100 , 2);
            p_fraccion_inicial_usd := p_montoini_cashea;
            p_fraccion_inicial_ves := 0;
            p_saldo_cashea := p_total_ves_cashea - ( p_montoini_cashea * p_tasabcv ); 
         --
        else
         --
            p_saldo_cashea := p_total_ves_cashea - ( p_montoini_cashea * p_tasabcv ); 
         --
        end if;
      --
      --
    end calcula_precios;
    --
    -----------------------------------------------------------------------------------------------
    procedure setea_cambio_inicial (
        p_tasabcv              in number,
        p_total_usd_cashea     in number,
        p_total_ves_cashea     in number,
        p_montoini_cashea      in number,
        p_porcentajeini_cashea out number,
        p_fraccion_inicial_usd out number,
        p_fraccion_inicial_ves out number,
        p_saldo_cashea         out number,
        p_enable_formapago     out varchar2
    ) is
    begin
        p_porcentajeini_cashea := p_montoini_cashea * 100 / p_total_usd_cashea;
        p_fraccion_inicial_usd := 0;
        p_fraccion_inicial_ves := round(p_montoini_cashea * p_tasabcv, 2);
        p_saldo_cashea := p_total_ves_cashea - p_fraccion_inicial_ves;
        --
        p_enable_formapago := 'S';
    /*
        ROUND((:P42_MONTOINI_CASHEA * 100) / :P42_TOTAL_USD_CASHEA, 2)
    */
    end setea_cambio_inicial;
    --
    -----------------------------------------------------------------------------------------------
    procedure setea_cambio_fraccion_usd (
        p_tasabcv              in number,
        p_total_ves_cashea     in number,
        p_montoini_cashea      in number,
        p_fraccion_inicial_usd in number,
        p_fraccion_inicial_ves out number,
        p_saldo_cashea         out number,
        p_enable_formapago     out varchar2
    ) is
    begin
        --
        p_fraccion_inicial_ves := round((p_montoini_cashea -(round(p_fraccion_inicial_usd, 2))) * p_tasabcv,
                                        2);

        p_saldo_cashea := p_total_ves_cashea - p_fraccion_inicial_ves - round(p_fraccion_inicial_usd * p_tasabcv, 2);
        --
        p_enable_formapago := 'S';
        --
    end setea_cambio_fraccion_usd;
    --
    -----------------------------------------------------------------------------------------------
    procedure setea_cambio_fraccion_ves (
        p_tasabcv              in number,
        p_total_ves_cashea     in number,
        p_montoini_cashea      in number,
        p_fraccion_inicial_ves in number,
        p_fraccion_inicial_usd out number,
        p_saldo_cashea         out number,
        p_enable_formapago     out varchar2
    ) is
    begin
        --
        p_fraccion_inicial_usd := p_montoini_cashea - ( round(p_fraccion_inicial_ves / p_tasabcv, 2) );
        p_saldo_cashea := p_total_ves_cashea - p_fraccion_inicial_ves - round(p_fraccion_inicial_usd * p_tasabcv, 2);
        --
        p_enable_formapago := 'S';
        --
    end setea_cambio_fraccion_ves;
    --
end drm_qcashea;
/


-- sqlcl_snapshot {"hash":"ca37e0ea875b24b8240b2f84c6fbcc3c7a9fc29a","type":"PACKAGE_BODY","name":"DRM_QCASHEA","schemaName":"WKSP_WSDOSRM","sxml":""}