create or replace package wksp_wsdosrmtest.drm_qseg_solicitud authid definer as
    procedure verificar_usuario(p_usuario number);
    procedure autorizar(p_usuario number, p_sede number, p_accion varchar2);
end drm_qseg_solicitud;
/

create or replace package body wksp_wsdosrmtest.drm_qseg_solicitud as
    procedure actor(p_usuario number, p_rol out number, p_sede out number) is
        l_count number;
    begin
        if sys_context('USERENV', 'CURRENT_USER') <> 'WKSP_WSDOSRMTEST'
           or sys_context('USERENV', 'DB_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
           or sys_context('USERENV', 'CON_NAME') <> 'G7F19E205F7D93A_MYAPEXDEV'
           or nvl(apex_application.g_flow_id, -1) <> 107
           or apex_application.g_instance is null
           or sys_context('APEX$SESSION', 'APP_USER') is null
           or not apex_custom_auth.is_session_valid then
            raise_application_error(-20402, 'Se requiere una sesion APEX valida de la aplicacion de pruebas.');
        end if;
        select count(*), min(u.usuario_trol), min(r.rol_tsede)
          into l_count, p_rol, p_sede
          from wksp_wsdosrmtest.drm_tusuario u
          join wksp_wsdosrmtest.drm_trol r on r.rol_id = u.usuario_trol
         where u.usuario_id = p_usuario
           and upper(u.usuario_usuario) = upper(sys_context('APEX$SESSION', 'APP_USER'))
           and u.usuario_activo = 'S' and r.rol_activo = 'S';
        if l_count <> 1 then
            raise_application_error(-20403, 'El usuario no coincide con la sesion o no esta activo.');
        end if;
        select count(*) into l_count from wksp_wsdosrmtest.drm_tusuario
         where upper(usuario_usuario) = upper(sys_context('APEX$SESSION', 'APP_USER'));
        if l_count <> 1 then
            raise_application_error(-20403, 'La identidad de la sesion no es unica.');
        end if;
    end;

    procedure verificar_usuario(p_usuario number) is
        l_rol number;
        l_sede number;
    begin
        actor(p_usuario, l_rol, l_sede);
    end;

    procedure autorizar(p_usuario number, p_sede number, p_accion varchar2) is
        l_rol number;
        l_sede number;
        l_count number;
    begin
        actor(p_usuario, l_rol, l_sede);
        if p_accion not in ('SEDE', 'DEPOSITO') or p_accion is null or p_sede is null then
            raise_application_error(-20404, 'Accion o sede invalida.');
        end if;
        if l_rol in (1, 2, 9) and l_sede = 999 then
            return;
        end if;
        if p_accion = 'SEDE' and l_rol in (3, 4, 5, 10, 14, 15, 16, 17)
           and l_sede = p_sede and l_sede not in (0, 999) then
            return;
        end if;
        if p_accion = 'DEPOSITO' and l_rol = 19 then
            select count(*) into l_count from wksp_wsdosrmtest.drm_trol r
            join wksp_wsdosrmtest.drm_tsede s on s.sede_id = r.rol_tsede
            where r.rol_id = l_rol and r.rol_activo = 'S'
              and r.rol_rol = 'Administrador Sede Deposito'
              and s.sede_sede = 'DEPOSITO' and s.sede_sigla = 'DEP'
              and s.sede_tempresa = 1;
            if l_count = 1 then
                return;
            end if;
        end if;
        raise_application_error(-20405, 'El usuario no esta autorizado para esta accion y sede.');
    end;
end drm_qseg_solicitud;
/
