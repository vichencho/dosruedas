#!/usr/bin/env python3
"""Comprueba la unicidad con dos sesiones SQLcl y observa el bloqueo en Oracle."""

import os
import re
import subprocess
import sys
import threading
import time
import uuid


SQLCL = os.environ.get("SQLCL_BIN", "")
CONNECTION = os.environ.get("DOSRUEDAS_TEST_CONNECTION", "my_apex")
EXPECTED = "G7F19E205F7D93A_MYAPEXDEV"
if not os.path.isfile(SQLCL) or not os.access(SQLCL, os.X_OK):
    sys.exit("SQLCL_BIN debe indicar un ejecutable SQLcl.")
if (os.environ.get("DOSRUEDAS_TEST_DB_NAME", "").upper() != EXPECTED
        or os.environ.get("DOSRUEDAS_TEST_CONTAINER", "").upper() != EXPECTED):
    sys.exit("Indique la base y el contenedor de pruebas confirmados.")
if not re.fullmatch(r"[A-Za-z0-9_.-]+", CONNECTION):
    sys.exit("Nombre de conexion no valido.")

TOKEN = uuid.uuid4().hex.upper()
MODULE_A = "E2A_" + TOKEN
MODULE_B = "E2B_" + TOKEN
MARKER = "ETAPA2_CONC_" + TOKEN

PREFIX = f"""whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
connect -name {CONNECTION}
set serveroutput on
declare
    l_count number;
begin
    if sys_context('USERENV', 'DB_NAME') is null
       or sys_context('USERENV', 'CON_NAME') is null
       or sys_context('USERENV', 'DB_NAME') <> '{EXPECTED}'
       or sys_context('USERENV', 'CON_NAME') <> '{EXPECTED}' then
        raise_application_error(-20800, 'Destino incorrecto.');
    end if;
    select count(*) into l_count from apex_applications
     where application_id = 107 and workspace = 'WS_DOSRM_TEST' and owner = 'WKSP_WSDOSRMTEST';
    if l_count <> 1 then
        raise_application_error(-20801, 'Aplicacion de pruebas no identificada.');
    end if;
end;
/
"""


def command(sql):
    return PREFIX + sql + "\nexit success rollback\n"


def run(sql, marker):
    result = subprocess.run(
        [SQLCL, "-S", "/nolog"],
        input=command(sql),
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        timeout=40,
        check=False,
    )
    match = re.search(marker, result.stdout)
    if result.returncode != 0 or not match:
        raise RuntimeError(f"No se encontro {marker}. Salida:\n{result.stdout}")
    return match


class Session:
    def __init__(self, sql):
        self.proc = subprocess.Popen(
            [SQLCL, "-S", "/nolog"],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        self.output = None
        self.thread = threading.Thread(target=self._communicate, args=(command(sql),), daemon=True)
        self.thread.start()

    def _communicate(self, input_text):
        self.output, _ = self.proc.communicate(input_text)

    def result(self, marker, timeout=100):
        self.thread.join(timeout)
        if self.thread.is_alive():
            raise RuntimeError("La sesion SQLcl excedio el tiempo de espera.")
        if self.proc.returncode != 0 or marker not in self.output:
            raise RuntimeError(f"La sesion no completo {marker}:\n{self.output}")

    def close(self):
        if self.proc.poll() is None:
            self.proc.terminate()
            try:
                self.proc.wait(timeout=10)
            except subprocess.TimeoutExpired:
                self.proc.kill()
                self.proc.wait()
        self.thread.join(timeout=10)


def cleanup(sede, expected):
    run(
        f"""
declare
    l_count number;
    l_id number;
begin
    select count(*), min(solicitud_id) into l_count, l_id
      from wksp_wsdosrmtest.drm_tsolicitud where solicitud_observacion = '{MARKER}';
    if l_count > 1 or (l_count = 0 and {1 if expected else 0} = 1) then
        raise_application_error(-20802, 'Cantidad inesperada de filas de prueba; revisar antes de limpiar.');
    elsif l_count = 1 then
        delete from wksp_wsdosrmtest.drm_tsolicitud s
         where s.solicitud_id = l_id and s.solicitud_tsede = {sede}
           and s.solicitud_observacion = '{MARKER}' and s.solicitud_estado = 'ABIERTA'
           and not exists (select 1 from wksp_wsdosrmtest.drm_tsolicituddet d
                            where d.solicituddet_solicitud = s.solicitud_id);
        if sql%rowcount <> 1 then
            raise_application_error(-20803, 'Registro de prueba modificado; no se elimino.');
        end if;
    end if;
    commit;
    dbms_output.put_line('ETAPA2_CONC_LIMPIA');
end;
/
""",
        r"ETAPA2_CONC_LIMPIA",
    )


def main():
    match = run(
        """
declare
    l_sede number;
    l_usuario number;
begin
    select min(sede_id) into l_sede from wksp_wsdosrmtest.drm_tsede s
     where sede_id not in (0, 999)
       and not exists (select 1 from wksp_wsdosrmtest.drm_tsolicitud q
                        where q.solicitud_tsede = s.sede_id
                          and q.solicitud_estado in ('ABIERTA', 'SOLICITADA', 'ENVIADA'));
    select min(usuario_id) into l_usuario from wksp_wsdosrmtest.drm_tusuario where usuario_activo = 'S';
    if l_sede is null or l_usuario is null then
        raise_application_error(-20804, 'No hay sede libre o usuario activo.');
    end if;
    dbms_output.put_line('ETAPA2_DATOS:' || l_sede || ':' || l_usuario);
end;
/
""",
        r"ETAPA2_DATOS:(\d+):(\d+)",
    )
    sede, usuario = map(int, match.groups())
    a = None
    b = None
    completed = False
    try:
        print(f"Marca del registro temporal: {MARKER}", flush=True)
        a = Session(
            f"""
begin dbms_application_info.set_module('{MODULE_A}', null); end;
/
declare l_id number;
begin
    wksp_wsdosrmtest.drm_qsolicitud.crear({sede}, {usuario}, '{MARKER}', l_id);
end;
/
begin dbms_session.sleep(55); end;
/
commit;
prompt ETAPA2_A_CONFIRMADA
"""
        )
        for _ in range(5):
            match = run(
                f"""
declare l_count number;
begin
    select count(*) into l_count from v$session s join v$transaction t on t.ses_addr = s.saddr
     where s.module = '{MODULE_A}';
    dbms_output.put_line('ETAPA2_TRANSACCION:' || l_count);
end;
/
""",
                r"ETAPA2_TRANSACCION:(\d+)",
            )
            if int(match.group(1)) == 1:
                break
            if a.proc.poll() is not None:
                a.result("ETAPA2_A_CONFIRMADA")
                raise RuntimeError("La primera sesion termino antes de observar su transaccion.")
            time.sleep(1)
        else:
            raise RuntimeError("No se observo la transaccion sin confirmar.")

        b = Session(
            f"""
begin dbms_application_info.set_module('{MODULE_B}', null); end;
/
declare l_id number;
begin
    begin
        wksp_wsdosrmtest.drm_qsolicitud.crear({sede}, {usuario}, '{MARKER}', l_id);
        raise_application_error(-20805, 'Se acepto otra solicitud activa.');
    exception
        when others then
            if sqlcode <> -20209 then raise; end if;
    end;
    rollback;
    dbms_output.put_line('ETAPA2_B_DUPLICADO_RECHAZADO');
end;
/
"""
        )
        observed = False
        for _ in range(5):
            match = run(
                f"""
declare l_count number;
begin
    select count(*) into l_count
      from v$session b join v$session a on b.blocking_session = a.sid
     where a.module = '{MODULE_A}' and b.module = '{MODULE_B}'
       and b.blocking_session_status = 'VALID' and b.event like 'enq: TX%';
    dbms_output.put_line('ETAPA2_BLOQUEO:' || l_count);
end;
/
""",
                r"ETAPA2_BLOQUEO:(\d+)",
            )
            if int(match.group(1)) == 1:
                observed = True
                break
            if a.proc.poll() is not None:
                break
            time.sleep(1)
        if not observed:
            raise RuntimeError("No se observo el bloqueo de la segunda sesion por la primera.")
        a.result("ETAPA2_A_CONFIRMADA")
        b.result("ETAPA2_B_DUPLICADO_RECHAZADO")
        completed = True
    finally:
        if a is not None:
            a.close()
        if b is not None:
            b.close()
        cleanup(sede, completed)
    print("ETAPA2_CONCURRENCIA_OK_LIMPIA")


if __name__ == "__main__":
    main()
