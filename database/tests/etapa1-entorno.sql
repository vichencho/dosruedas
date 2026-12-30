whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
set serveroutput on
set verify off

declare
    l_database varchar2(128) := upper('&1');
    l_container varchar2(128) := upper('&2');
    l_matches  number;
    l_expected number;
    l_default  varchar2(4000);
begin
    if sys_context('USERENV', 'DB_NAME') is null
       or sys_context('USERENV', 'DB_NAME') <> l_database
       or sys_context('USERENV', 'CON_NAME') is null
       or sys_context('USERENV', 'CON_NAME') <> l_container then
        raise_application_error(-20001, 'La base o el contenedor no coinciden con el entorno de pruebas indicado.');
    end if;

    select count(*)
      into l_matches
      from apex_applications
     where application_id = 107
       and workspace = 'WS_DOSRM_TEST'
       and owner = 'WKSP_WSDOSRMTEST';

    if l_matches <> 1 then
        raise_application_error(-20002, 'La aplicacion 107 no corresponde al workspace y esquema de pruebas.');
    end if;

    select data_default
      into l_default
      from all_tab_columns
     where owner = 'WKSP_WSDOSRMTEST'
       and table_name = 'DRM_TINVENT'
       and column_name = 'INVENT_ID';

    if l_default is null or not regexp_like(
        trim(l_default),
        '^"?WKSP_WSDOSRMTEST"?[.]"?DRM_SINVENT"?[.]"?NEXTVAL"?$',
        'i'
    ) then
        raise_application_error(-20003, 'El default de INVENT_ID no usa la secuencia del esquema de pruebas.');
    end if;

    select count(*),
           count(case
               when table_name = 'DRM_TPRODUCTO'
                    and trigger_name in ('DRM_GPRODUCTO', 'DRM_TINVENT_PRODUCTO_INS') then 1
               when table_name = 'DRM_TINVENT' and trigger_name = 'DRM_GINVENT' then 1
           end)
      into l_matches, l_expected
      from all_triggers
     where owner = 'WKSP_WSDOSRMTEST'
       and table_name in ('DRM_TPRODUCTO', 'DRM_TINVENT')
       and status = 'ENABLED';

    if l_matches <> 3 or l_expected <> 3 then
        raise_application_error(-20007, 'Los triggers activos no coinciden con los revisados para esta prueba.');
    end if;

    select count(*)
      into l_matches
      from all_dependencies
     where owner = 'WKSP_WSDOSRMTEST'
       and type = 'TRIGGER'
       and name in ('DRM_GPRODUCTO', 'DRM_TINVENT_PRODUCTO_INS', 'DRM_GINVENT')
       and referenced_owner not in ('WKSP_WSDOSRMTEST', 'SYS', 'PUBLIC')
       and not regexp_like(referenced_owner, '^APEX_[0-9]+$');

    if l_matches <> 0 then
        raise_application_error(-20008, 'Los triggers tienen dependencias externas no revisadas.');
    end if;

    dbms_output.put_line('Destino y secuencia de inventario verificados.');
end;
/

declare
    l_producto_id wksp_wsdosrmtest.drm_tproducto.producto_id%type;
    l_categoria   wksp_wsdosrmtest.drm_tproducto.producto_tcategoria%type;
    l_marca       wksp_wsdosrmtest.drm_tproducto.producto_tmarca%type;
    l_nombre      wksp_wsdosrmtest.drm_tproducto.producto_producto%type;
    l_sedes       number;
    l_inventarios number;
    l_incorrectos number;
    l_faltantes   number;
    l_restantes   number;
begin
    savepoint fixture_etapa1;

    select producto_tcategoria, producto_tmarca
      into l_categoria, l_marca
      from wksp_wsdosrmtest.drm_tproducto
     where rownum = 1;

    select count(*)
      into l_sedes
      from wksp_wsdosrmtest.drm_tsede
     where sede_id not in (0, 999);

    if l_sedes = 0 then
        raise_application_error(-20004, 'No hay sedes para comprobar la creacion de inventario.');
    end if;

    l_producto_id := wksp_wsdosrmtest.drm_sproducto.nextval;
    l_nombre := 'TEST_DEPOSITO_' || rawtohex(sys_guid());

    insert into wksp_wsdosrmtest.drm_tproducto (
        producto_id, producto_tcategoria, producto_tmarca, producto_producto, producto_activo
    ) values (
        l_producto_id, l_categoria, l_marca, l_nombre, 'S'
    );

    select count(*),
           count(case when invent_existencia is null or invent_existencia <> 0
                           or invent_tsede in (0, 999) then 1 end)
      into l_inventarios, l_incorrectos
      from wksp_wsdosrmtest.drm_tinvent
     where invent_tproducto = l_producto_id;

    select count(*)
      into l_faltantes
      from wksp_wsdosrmtest.drm_tsede s
     where s.sede_id not in (0, 999)
       and not exists (
           select 1
             from wksp_wsdosrmtest.drm_tinvent i
            where i.invent_tproducto = l_producto_id
              and i.invent_tsede = s.sede_id
       );

    if l_inventarios <> l_sedes or l_incorrectos <> 0 or l_faltantes <> 0 then
        raise_application_error(-20005, 'El inventario generado no coincide con las sedes de prueba.');
    end if;

    rollback to fixture_etapa1;

    select (select count(*) from wksp_wsdosrmtest.drm_tproducto where producto_id = l_producto_id)
         + (select count(*) from wksp_wsdosrmtest.drm_tinvent where invent_tproducto = l_producto_id)
      into l_restantes
      from dual;

    if l_restantes <> 0 then
        raise_application_error(-20006, 'La prueba no pudo verificar la reversión de los datos.');
    end if;

    dbms_output.put_line('Fixture verificado y revertido; sedes comprobadas: ' || l_sedes);
exception
    when others then
        rollback to fixture_etapa1;
        raise;
end;
/
