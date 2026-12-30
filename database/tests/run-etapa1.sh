#!/usr/bin/env bash
set -euo pipefail

: "${SQLCL_BIN:?Indique la ruta del ejecutable SQLcl en SQLCL_BIN}"
: "${DOSRUEDAS_TEST_DB_NAME:?Indique el DB_NAME confirmado del entorno de pruebas}"
: "${DOSRUEDAS_TEST_CONTAINER:?Indique el CON_NAME confirmado del entorno de pruebas}"
connection=${DOSRUEDAS_TEST_CONNECTION:-my_apex}

if [[ ! -x "$SQLCL_BIN" ]]; then
    echo "SQLCL_BIN no es un ejecutable: $SQLCL_BIN" >&2
    exit 2
fi

if [[ ! "$DOSRUEDAS_TEST_DB_NAME" =~ ^[[:alnum:]_]+$ ]] ||
   [[ ! "$DOSRUEDAS_TEST_CONTAINER" =~ ^[[:alnum:]_]+$ ]] ||
   [[ ! "$connection" =~ ^[[:alnum:]_.-]+$ ]]; then
    echo "El nombre de base o conexion contiene caracteres no admitidos." >&2
    exit 2
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
script="$script_dir/etapa1-entorno.sql"
if [[ ! -r "$script" ]]; then
    echo "No se puede leer el script: $script" >&2
    exit 2
fi
if [[ "$script" == *'"'* || "$script" == *'\'* ||
      "$script" == *$'\n'* || "$script" == *$'\r'* ]]; then
    echo "La ruta del script contiene caracteres no admitidos." >&2
    exit 2
fi

if output=$(printf 'whenever sqlerror exit failure rollback\nwhenever oserror exit failure rollback\nconnect -name %s\n@"%s" %s %s\nexit success rollback\n' \
    "$connection" "$script" "$DOSRUEDAS_TEST_DB_NAME" "$DOSRUEDAS_TEST_CONTAINER" | "$SQLCL_BIN" -S /nolog 2>&1); then
    status=0
else
    status=$?
fi

printf '%s\n' "$output"
if [[ $status -ne 0 ]] ||
   ! grep -Fxq 'Destino y secuencia de inventario verificados.' <<<"$output" ||
   ! grep -Eq '^Fixture verificado y revertido; sedes comprobadas: [0-9]+$' <<<"$output"; then
    echo "La prueba de entorno no se completo correctamente." >&2
    exit 1
fi
