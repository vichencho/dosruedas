#!/usr/bin/env bash
set -euo pipefail

: "${SQLCL_BIN:?Indique la ruta del ejecutable SQLcl en SQLCL_BIN}"
: "${DOSRUEDAS_TEST_DB_NAME:?Indique el DB_NAME confirmado del entorno de pruebas}"
: "${DOSRUEDAS_TEST_CONTAINER:?Indique el CON_NAME confirmado del entorno de pruebas}"
connection=${DOSRUEDAS_TEST_CONNECTION:-my_apex}

if [[ ! -x "$SQLCL_BIN" ]] ||
   [[ ! "$DOSRUEDAS_TEST_DB_NAME" =~ ^[[:alnum:]_]+$ ]] ||
   [[ ! "$DOSRUEDAS_TEST_CONTAINER" =~ ^[[:alnum:]_]+$ ]] ||
   [[ ! "$connection" =~ ^[[:alnum:]_.-]+$ ]]; then
    echo "Ejecutable, base, contenedor o conexion no validos." >&2
    exit 2
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
script="$script_dir/etapa2_pruebas.sql"
if [[ ! -r "$script" || "$script" == *'"'* || "$script" == *'\'* ||
      "$script" == *$'\n'* || "$script" == *$'\r'* ]]; then
    echo "No se puede utilizar el script: $script" >&2
    exit 2
fi

if output=$(printf 'whenever sqlerror exit failure rollback\nwhenever oserror exit failure rollback\nconnect -name %s\n@"%s" %s %s\nexit success rollback\n' \
    "$connection" "$script" "$DOSRUEDAS_TEST_DB_NAME" "$DOSRUEDAS_TEST_CONTAINER" | "$SQLCL_BIN" -S /nolog 2>&1); then
    status=0
else
    status=$?
fi
printf '%s\n' "$output"
if [[ $status -ne 0 ]] || ! grep -Fxq 'ETAPA2_FUNCIONAL_OK_REVERTIDA' <<<"$output"; then
    echo "La prueba funcional no se completo correctamente." >&2
    exit 1
fi

python3 "$script_dir/etapa2_concurrencia.py"
