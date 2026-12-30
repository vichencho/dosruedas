# Proyecto de base de datos

Proyecto SQLcl Database Projects de Dos Ruedas Margarita, dentro del mismo
repositorio Git que la aplicación APEX.

## Origen y estado

- Workspace APEX de desarrollo: `WS_DOSRM`.
- Esquema asociado y de análisis de las aplicaciones 105 y 106: `WKSP_WSDOSRM`.
- Conexión SQLcl de desarrollo configurada: `my_apex`; la conexión automática
  está desactivada. Cada desarrollador debe configurar su propia conexión.
- Proyecto inicializado con SQLcl 26.3.2.0. Se exportaron definiciones de
  desarrollo; no se han preparado migraciones ni generado versiones o artefactos
  de despliegue.

## Estructura inicial

- `.dbtools/`: configuración, filtros de exportación y formato generados por SQLcl.
- `src/database/wksp_wsdosrm/`: definiciones exportadas del esquema, organizadas
  por tipo de objeto.
- `src/database/sys/` y `src/database/c##cloud$service/`: concesiones sobre
  objetos de otros esquemas otorgadas a `WKSP_WSDOSRM`, exportadas por SQLcl.
- `dist/`: directorio inicial generado para entregas.

Git no registra directorios vacíos: `dist/` no aparecerá en otro clon hasta que
contenga archivos versionados.

## Alcance de la exportación

Se exportaron 373 archivos: tablas, vistas, paquetes y cuerpos, procedimientos,
secuencias, índices, triggers, restricciones, comentarios y concesiones. Incluyen
definiciones de objetos auxiliares y de respaldo presentes en desarrollo.
Las aplicaciones APEX, los datos de tablas y ORDS se excluyeron mediante los
filtros y configuración del proyecto. ORDS requiere revisión específica: al
conectar como `ADMIN`, SQLcl generó su configuración en vez de la del esquema
objetivo, por lo que se retiró. Los filtros predeterminados de SQLcl también
excluyen algunos objetos y privilegios; la exportación no certifica que incluya
todo lo necesario para reconstruir el esquema.

## Próximos pasos

Revisar el contenido exportado, las concesiones y los objetos auxiliares para
detectar secretos, referencias sensibles y elementos que no deban incorporarse
a Git. Para futuras exportaciones, revisar previamente los filtros de SQLcl.

Una exportación de desarrollo no demuestra paridad con producción ni constituye
por sí sola una línea base de despliegue. Comparar ambos ambientes y definir cómo
registrar la línea base antes de preparar o ejecutar migraciones. No incluir
credenciales, wallets ni datos reales en el repositorio.

## Prueba inicial del entorno de depósito

El script `tests/run-etapa1.sh` comprueba la base y el contenedor indicados, la
aplicación 107 del workspace `WS_DOSRM_TEST` y su esquema `WKSP_WSDOSRMTEST`.
Luego crea un producto sintético, verifica el inventario generado para las sedes
y revierte los datos. El fixture escribe en el esquema de pruebas; las
secuencias utilizadas avanzan aunque se revierta la transacción.

Ejecutar desde la raíz del repositorio con una conexión SQLcl guardada. Indicar
en `DOSRUEDAS_TEST_DB_NAME` y `DOSRUEDAS_TEST_CONTAINER` los valores `DB_NAME` y
`CON_NAME` previamente confirmados del entorno descartable, no simplemente los
de cualquier conexión activa:

```bash
SQLCL_BIN=/ruta/absoluta/a/sql \
DOSRUEDAS_TEST_DB_NAME=nombre_confirmado_de_la_base_de_pruebas \
DOSRUEDAS_TEST_CONTAINER=contenedor_confirmado_de_pruebas \
DOSRUEDAS_TEST_CONNECTION=my_apex \
bash database/tests/run-etapa1.sh
```

La conexión debe permitir consultar `APEX_APPLICATIONS` y los objetos del
esquema de pruebas. El script falla si el destino, el default de inventario o
los triggers activos no coinciden con lo revisado, o si estos últimos tienen
dependencias directas externas no previstas. No ejecuta DDL ni prepara usuarios
de APEX.

El esquema de pruebas comparte base con desarrollo. Los defaults de
`DRM_TSEDE.SEDE_ID` y `DRM_TCLASEMOV.CLASEMOV_ID` se corrigieron para usar las
secuencias del esquema de pruebas, conservando `DEFAULT ON NULL`. Tras el
ajuste se verificaron los próximos valores 6 y 10, respectivamente, sin
consumirlos. La sede 999 está reservada: debe revisarse su tratamiento antes de
que la secuencia de sedes alcance ese valor. Los próximos valores pueden cambiar
con el uso.

Estas comprobaciones no detectan todas las dependencias dinámicas o indirectas
y no sustituyen revisar efectos externos antes de agregar nuevas pruebas.

Para validar APEXLang con la utilidad de la skill, usar el idioma inglés en
SQLcl: `JAVA_TOOL_OPTIONS='-Duser.language=en -Duser.country=US'`. La utilidad
busca el texto `Validation successful`; con salida localizada puede devolver
error aunque la validación informe que fue correcta.

## Etapa 2 experimental: solicitudes

El prototipo está instalado **únicamente** en `WKSP_WSDOSRMTEST`, aplicación
107 de `WS_DOSRM_TEST`. Sus fuentes y pruebas están en `tests/`, fuera de
`src/database/` y de cualquier flujo de despliegue. Los scripts comprueban
explícitamente la base y el contenedor `G7F19E205F7D93A_MYAPEXDEV`, además del
workspace y esquema. No adaptarlos ni ejecutarlos en desarrollo o producción.

**No es una funcionalidad operativa:** `ENVIADA` y `RECIBIDA` no mueven ni
reservan inventario; no hay autorización por rol o sede ni integración con
APEX. El identificador de usuario recibido por la API se comprueba como activo,
pero no autentica ni autoriza al llamador. No se concedieron permisos de uso
del paquete a otros esquemas. La integración transaccional de inventario y la
seguridad quedan pendientes para etapas posteriores.

El paquete experimental `DRM_QSOLICITUD` administra cabeceras y líneas:

- Una solicitud activa por sede incluye los estados `ABIERTA`, `SOLICITADA`
  y `ENVIADA`, protegida además por un índice único condicional.
- Una solicitud con líneas pasa de `ABIERTA` a `SOLICITADA`. Inicialmente se
  propone enviar la cantidad solicitada; en preparación se aceptan cantidades
  enteras cero o mayores a la solicitada. Para enviar debe haber al menos una
  unidad entre todas las líneas.
- La recepción simulada registra las cantidades enviadas como recibidas,
  conserva la solicitud `RECIBIDA` y permite crear otra `ABIERTA`. En esta
  etapa la recepción no crea automáticamente la siguiente solicitud.
- El rechazo se aplica a una solicitud `SOLICITADA`: conserva sus líneas y
  cantidades como estaban, registra `RECHAZADA` y crea otra `ABIERTA` vacía
  para la misma sede. Ambas operaciones forman parte de la misma transacción.
- Se conservan las fechas y usuarios de emisión, envío, recepción o rechazo.
  La API no ejecuta `COMMIT`; el llamador confirma o revierte la transacción.

La instalación inicial se realizó con `tests/etapa2_instalar.sql`; su
preverificación rechaza una instalación si existen los nombres de objetos o
restricciones previstos. Oracle confirma implícitamente cada DDL: ante un
fallo parcial, inspeccionar los objetos antes de tomar cualquier acción. No
reinstalar encima del prototipo existente.

Si se necesita instalar en ese mismo esquema después de una revisión explícita
y con todos los nombres libres, desde la raíz del repositorio:

```bash
/ruta/absoluta/a/sql -S /nolog <<'SQL'
whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
connect -name my_apex
@database/tests/etapa2_instalar.sql G7F19E205F7D93A_MYAPEXDEV G7F19E205F7D93A_MYAPEXDEV
exit success rollback
SQL
```

La instalación debe mostrar `ETAPA2_INSTALADA_EN_PRUEBAS`; no confiar solo en
el código de salida de SQLcl, que puede no reflejar un fallo de conexión.

Para repetir las pruebas, desde la raíz del repositorio:

```bash
SQLCL_BIN=/ruta/absoluta/a/sql \
DOSRUEDAS_TEST_DB_NAME=G7F19E205F7D93A_MYAPEXDEV \
DOSRUEDAS_TEST_CONTAINER=G7F19E205F7D93A_MYAPEXDEV \
DOSRUEDAS_TEST_CONNECTION=my_apex \
bash database/tests/run-etapa2.sh
```

La conexión necesita acceso a los objetos del esquema de pruebas,
`APEX_APPLICATIONS`, `V$SESSION`, `V$TRANSACTION` y flashback de
`DRM_TINVENT`; se requiere Python 3. La prueba funcional revierte sus cambios y
compara las filas de inventario de los productos utilizados. La prueba
concurrente usa dos sesiones reales, mantiene bloqueada una sede libre unos
55 segundos, confirma temporalmente una cabecera identificada por una marca
única y luego la elimina. Conviene ejecutarla cuando no haya otras pruebas
usando esa sede. Si se interrumpe abruptamente, inspeccionar la marca mostrada
antes de limpiar exclusivamente el registro correspondiente. Las secuencias
avanzan incluso tras revertir o limpiar los datos.
