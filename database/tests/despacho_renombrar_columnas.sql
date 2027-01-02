whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
set serveroutput on

declare
    l_count number;
    l_firma varchar2(64);
begin
    if nvl(sys_context('USERENV', 'DB_NAME'), 'X') <> 'G7F19E205F7D93A_MYAPEXDEV'
       or nvl(sys_context('USERENV', 'CON_NAME'), 'X') <> 'G7F19E205F7D93A_MYAPEXDEV' then
        raise_application_error(-20530, 'Destino incorrecto.');
    end if;
    select count(*) into l_count from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    if l_count <> 1 then
        raise_application_error(-20531, 'Aplicacion de pruebas incorrecta.');
    end if;
    select count(*) into l_count from all_tab_columns
     where owner = 'WKSP_WSDOSRMTEST'
       and ((table_name = 'DRM_TDESPACHO' and column_name in
             ('DESPACHO_ORIGEN', 'DESPACHO_DESTINO', 'DESPACHO_USUARIO_CREA',
              'DESPACHO_USUARIO_DESPACHA', 'DESPACHO_USUARIO_RECIBE'))
         or (table_name = 'DRM_TDESPACHODET' and column_name in
             ('DESPACHODET_DESPACHO', 'DESPACHODET_PRODUCTO')));
    if l_count <> 7 then
        raise_application_error(-20532, 'No estan todas las columnas originales; inspeccionar antes de continuar.');
    end if;
    select count(*) into l_count from all_tab_columns
     where owner = 'WKSP_WSDOSRMTEST'
       and ((table_name = 'DRM_TDESPACHO' and column_name in
             ('DESPACHO_TSEDE_ORIGEN', 'DESPACHO_TSEDE_DESTINO', 'DESPACHO_TUSUARIO_CREA',
              'DESPACHO_TUSUARIO_DESPACHA', 'DESPACHO_TUSUARIO_RECIBE'))
         or (table_name = 'DRM_TDESPACHODET' and column_name in
             ('DESPACHODET_TDESPACHO', 'DESPACHODET_TPRODUCTO')));
    if l_count <> 0 then
        raise_application_error(-20533, 'Ya existen nombres nuevos; inspeccionar antes de continuar.');
    end if;
    for r in (
        select 'PACKAGE' tipo, '848F63BFB9F91BCAF2A388D826D0B1508C71C1B1E3CD89BD0079E5FE486C2455' firma from dual
        union all
        select 'PACKAGE BODY', '0B2CA1FDA6294218076CCE52FB3DF57F04450B27A7D06A4D0035AD6706893864' from dual
    ) loop
        select standard_hash(listagg(text, '') within group (order by line), 'SHA256')
          into l_firma from all_source
         where owner = 'WKSP_WSDOSRMTEST' and name = 'DRM_QDESPACHO'
           and type = r.tipo and line > 1;
        if l_firma is null or l_firma <> r.firma then
            raise_application_error(-20534, 'El paquete instalado difiere de la version revisada: ' || r.tipo);
        end if;
    end loop;
    select count(*) into l_count from all_dependencies
     where referenced_owner = 'WKSP_WSDOSRMTEST'
       and referenced_name in ('DRM_TDESPACHO', 'DRM_TDESPACHODET')
       and not (owner = 'WKSP_WSDOSRMTEST' and type = 'PACKAGE BODY' and name = 'DRM_QDESPACHO');
    if l_count <> 0 then
        raise_application_error(-20535, 'Hay dependencias adicionales; revisar antes de continuar.');
    end if;
    select count(*) into l_count from all_indexes
     where owner = 'WKSP_WSDOSRMTEST' and table_name = 'DRM_TDESPACHO'
       and index_name = 'DRM_TDESPACHO_ACTIVA_UK' and uniqueness = 'UNIQUE'
       and status = 'VALID' and funcidx_status = 'ENABLED';
    if l_count <> 1 then
        raise_application_error(-20536, 'El indice de despacho activo difiere del revisado.');
    end if;
end;
/

alter session set ddl_lock_timeout = 5;

alter table wksp_wsdosrmtest.drm_tdespacho rename column despacho_origen to despacho_tsede_origen;
alter table wksp_wsdosrmtest.drm_tdespacho rename column despacho_destino to despacho_tsede_destino;
alter table wksp_wsdosrmtest.drm_tdespacho rename column despacho_usuario_crea to despacho_tusuario_crea;
alter table wksp_wsdosrmtest.drm_tdespacho rename column despacho_usuario_despacha to despacho_tusuario_despacha;
alter table wksp_wsdosrmtest.drm_tdespacho rename column despacho_usuario_recibe to despacho_tusuario_recibe;
alter table wksp_wsdosrmtest.drm_tdespachodet rename column despachodet_despacho to despachodet_tdespacho;
alter table wksp_wsdosrmtest.drm_tdespachodet rename column despachodet_producto to despachodet_tproducto;

@@despacho_api.sql

declare
    l_count number;
    l_expresion varchar2(4000);
begin
    select count(*) into l_count from all_objects
     where owner = 'WKSP_WSDOSRMTEST' and object_name = 'DRM_QDESPACHO'
       and object_type in ('PACKAGE', 'PACKAGE BODY') and status = 'VALID';
    if l_count <> 2 then
        raise_application_error(-20537, 'El paquete de despacho no compilo; revisar ALL_ERRORS.');
    end if;
    select count(*) into l_count from all_constraints c
      join all_cons_columns cc on cc.owner = c.owner and cc.constraint_name = c.constraint_name
     where c.owner = 'WKSP_WSDOSRMTEST' and c.constraint_type = 'R'
       and c.status = 'ENABLED' and c.validated = 'VALIDATED'
       and ((c.constraint_name = 'DRM_TDESPACHO_ORIGEN_FK' and cc.column_name = 'DESPACHO_TSEDE_ORIGEN')
         or (c.constraint_name = 'DRM_TDESPACHO_SEDE_FK' and cc.column_name = 'DESPACHO_TSEDE_DESTINO')
         or (c.constraint_name = 'DRM_TDESPACHO_CREA_FK' and cc.column_name = 'DESPACHO_TUSUARIO_CREA')
         or (c.constraint_name = 'DRM_TDESPACHO_ENVIA_FK' and cc.column_name = 'DESPACHO_TUSUARIO_DESPACHA')
         or (c.constraint_name = 'DRM_TDESPACHO_RECIBE_FK' and cc.column_name = 'DESPACHO_TUSUARIO_RECIBE')
         or (c.constraint_name = 'DRM_TDESPACHODET_CAB_FK' and cc.column_name = 'DESPACHODET_TDESPACHO')
         or (c.constraint_name = 'DRM_TDESPACHODET_PROD_FK' and cc.column_name = 'DESPACHODET_TPRODUCTO'));
    if l_count <> 7 then
        raise_application_error(-20538, 'Revisar las restricciones de claves foraneas.');
    end if;
    select count(*) into l_count from all_indexes
     where owner = 'WKSP_WSDOSRMTEST' and table_name = 'DRM_TDESPACHO'
       and index_name = 'DRM_TDESPACHO_ACTIVA_UK' and uniqueness = 'UNIQUE'
       and status = 'VALID' and funcidx_status = 'ENABLED';
    if l_count <> 1 then
        raise_application_error(-20539, 'El indice de despacho activo no esta valido.');
    end if;
    select column_expression into l_expresion from all_ind_expressions
     where index_owner = 'WKSP_WSDOSRMTEST' and index_name = 'DRM_TDESPACHO_ACTIVA_UK';
    if instr(upper(l_expresion), '"DESPACHO_TSEDE_DESTINO"') = 0 then
        raise_application_error(-20539, 'El indice no usa la columna de destino nueva.');
    end if;
    dbms_output.put_line('DESPACHO_COLUMNAS_RENOMBRADAS_EN_PRUEBAS');
end;
/
