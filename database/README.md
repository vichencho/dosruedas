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

## Etapa 2 experimental: solicitudes (antecedente)

El prototipo se instaló **únicamente** en `WKSP_WSDOSRMTEST`, aplicación
107 de `WS_DOSRM_TEST`. Sus fuentes y pruebas están en `tests/`, fuera de
`src/database/` y de cualquier flujo de despliegue. Los scripts comprueban
explícitamente la base y el contenedor `G7F19E205F7D93A_MYAPEXDEV`, además del
workspace y esquema. No adaptarlos ni ejecutarlos en desarrollo o producción.

En la etapa 2, `ENVIADA` y `RECIBIDA` se simulaban sin afectar inventario.
La etapa 3 reemplaza ese comportamiento en el esquema de pruebas; sus límites
y su ejecutor se indican más abajo. Ninguna de las dos etapas está integrada
con APEX ni implementa autorización.

En la etapa 2, el paquete experimental `DRM_QSOLICITUD` administraba cabeceras
y líneas así:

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

La siguiente prueba corresponde exclusivamente a una instalación que todavía
esté en etapa 2. **No ejecutarla sobre etapa 3**: comprueba deliberadamente el
comportamiento simulado anterior.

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

## Etapa 3 experimental: reserva y transferencia (antecedente)

Se creó `DEPOSITO` (sede 6, empresa 1 y sigla `DEP`) en
`WKSP_WSDOSRMTEST`, junto con 2969 registros de inventario inicializados en
cero para los productos entonces existentes. Las inserciones activaron la
auditoría habitual del esquema. La sede queda persistente en pruebas. Para
productos nuevos, el trigger existente crea también su inventario en depósito.

La migración experimental agrega el origen a la solicitud y reemplaza el cuerpo
de `DRM_QSOLICITUD` únicamente en ese esquema:

- Al enviar, reserva en `INVENT_ENTRASLADO` la cantidad de cada línea,
  descontando de la disponibilidad lo ya comprometido en venta, apartado y
  traslado. No cambia la existencia física. Si falta inventario o stock en
  cualquier línea, rechaza todo el envío y revierte sus reservas parciales.
- Al recibir, descuenta la existencia y la reserva del depósito y acredita la
  existencia de la sede, en la misma transacción; registra la recepción y abre
  automáticamente una nueva solicitud vacía. Un fallo revierte la operación
  completa. El rechazo conserva las líneas sin mover inventario.
- Los productos se procesan en orden y el índice único conserva una sola
  solicitud activa por sede. El paquete no confirma transacciones.

**No utilizar operacionalmente ni desplegar.** La etapa 4 incorpora controles
experimentales de usuario, rol y sede a la API, pero aún no hay interfaz APEX
para solicitudes ni aislamiento completo del rol de depósito en la
aplicación. El usuario suministrado a la API no es una credencial. No se han
corregido los procesos existentes de ventas y traslados: algunos comprueban
disponibilidad sin bloquear la fila y pueden competir incorrectamente con este
módulo. Es obligatoria su revisión y corrección, seguida de pruebas integradas,
antes de considerar seguro el uso compartido del inventario.

Los archivos `tests/etapa3_deposito.sql` y `tests/etapa3_instalar.sql` ya se
ejecutaron en pruebas. No repetirlos sobre los objetos existentes: comprueban
la identidad del destino y condiciones previas. La migración verifica que no
haya solicitudes anteriores y que el cuerpo de etapa 2 coincida con la versión
revisada. El DDL confirma implícitamente: si falla parcialmente, inspeccionar
el esquema y reparar de forma explícita antes de reintentar.

Para repetir las pruebas de etapa 3:

```bash
SQLCL_BIN=/ruta/absoluta/a/sql \
DOSRUEDAS_TEST_DB_NAME=G7F19E205F7D93A_MYAPEXDEV \
DOSRUEDAS_TEST_CONTAINER=G7F19E205F7D93A_MYAPEXDEV \
DOSRUEDAS_TEST_CONNECTION=my_apex \
bash database/tests/run-etapa3.sh
```

La prueba funcional crea productos sintéticos y revierte sus operaciones.
La concurrente confirma temporalmente un producto, dos solicitudes y su
inventario, observa el bloqueo entre dos sesiones y elimina exclusivamente
el fixture identificado. Imprime su marca para facilitar la inspección si se
interrumpe. Requiere dos sedes libres, conexión con privilegios de prueba,
acceso a `V$SESSION` y `V$TRANSACTION`, y Python 3; no ejecutarla a la vez que
otras pruebas sobre esas sedes. Las secuencias avanzan aun después de la
limpieza. Estos tests no prueban concurrencia con los procesos preexistentes.

## Etapa 4: seguridad experimental de solicitudes (antecedente)

En `WKSP_WSDOSRMTEST` se creó el rol activo `Administrador Sede Deposito`
(identificador 19, sede 6). El usuario de pruebas `pruebas` tiene asignado ese
rol; el rol `Depositario` anterior no se modificó. La configuración de páginas
y autorizaciones existentes se realiza manualmente en App Builder y sus
validaciones pendientes se han postergado. No se ha certificado el aislamiento
completo del rol en la aplicación.

`DRM_QSEG_SOLICITUD` comprueba una sesión de la aplicación 107, su usuario
APEX y que coincida con el usuario activo indicado a la API y con un rol
activo. `DRM_QSOLICITUD` aplica además la matriz acordada:

- Gestores/cajeros y supercajeros pueden crear, modificar, emitir y recibir
  únicamente para su sede.
- El administrador de depósito puede preparar, enviar y rechazar solicitudes.
- Developer, Gerente y Sub Gerente pueden realizar ambas clases de operaciones
  para cualquier sede.

Estas comprobaciones son experimentales y no impiden que el propietario del
esquema, u otra cuenta con privilegios directos sobre sus tablas, modifique
datos. Las pruebas crean sesiones sintéticas mediante una API privilegiada:
esto ejercita la autorización de la API, pero **no verifica el inicio de sesión
real** ni la seguridad de todas las páginas o procesos de APEX. El usuario
informó que probó manualmente el inicio de sesión, la gestión de inventario de
depósito y el módulo de traslados existente con `pruebas`; esas pruebas no
certifican por sí solas las rutas denegadas ni la concurrencia.

La etapa 4 se cierra con el alcance acotado acordado para continuar la interfaz
en pruebas. Quedan pendientes, como requerimiento posterior, la revisión de
las páginas existentes y las pruebas negativas de acceso, incluida la
prohibición de ventas directas desde depósito. Este cierre no autoriza el uso
operativo ni sustituye las pruebas integradas de concurrencia.

El script `tests/etapa4_instalar.sql` ya se ejecutó en pruebas. Verifica la
huella del cuerpo de etapa 3 y rechaza colisiones antes de crear el rol y los
paquetes; los DDL implican confirmaciones. No repetirlo sobre la instalación
existente sin revisar su estado.

Para repetir las pruebas de autorización:

```bash
SQLCL_BIN=/ruta/absoluta/a/sql \
DOSRUEDAS_TEST_DB_NAME=G7F19E205F7D93A_MYAPEXDEV \
DOSRUEDAS_TEST_CONTAINER=G7F19E205F7D93A_MYAPEXDEV \
DOSRUEDAS_TEST_CONNECTION=my_apex \
bash database/tests/run-etapa4.sh
```

La prueba confirma temporalmente usuarios sintéticos sin credenciales y una
solicitud, crea sesiones APEX de prueba y elimina los registros identificados.
Comprueba los ocho roles de sede, los tres roles globales y los siete roles
excluidos, incluido el `Depositario` anterior, además del nuevo administrador
de depósito.
Muestra la marca del fixture para una limpieza dirigida si se interrumpe.
Las pruebas de etapa 3 ahora crean igualmente sesiones sintéticas y necesitan
un usuario global activo de pruebas; no certifican la autenticación real.

## Prototipo de orden de despacho

El nuevo requerimiento sustituye funcionalmente la solicitud por una orden de
despacho. En `WKSP_WSDOSRMTEST` se instalaron las tablas `DRM_TDESPACHO` y
`DRM_TDESPACHODET`, sus secuencias, el índice de una orden activa por sede y
la API `DRM_QDESPACHO`. Los objetos anteriores de solicitudes permanecen en
pruebas y no se han borrado ni migrado. No deben utilizarse para el nuevo flujo.
El script `tests/despacho_instalar.sql` ya se ejecutó; no repetirlo sobre los
objetos existentes. Oracle confirma cada DDL implícitamente.

Las columnas de referencias a sede, usuario, despacho y producto siguen los
nombres `DESPACHO_TSEDE_*`, `DESPACHO_TUSUARIO_*`,
`DESPACHODET_TDESPACHO` y `DESPACHODET_TPRODUCTO`. En la instalación anterior
de pruebas se ejecutó `tests/despacho_renombrar_columnas.sql`, que conserva los
datos, actualiza la API y verifica restricciones e índice. Comprueba el destino
y la versión original del paquete y solo se aplica una vez. Si un DDL falla
parcialmente, inspeccionar el esquema antes de cualquier reintento; Oracle no
revierte automáticamente los DDL anteriores.

- La orden pasa de `ABIERTA` a `DESPACHADA` y luego a `RECIBIDA`; existe como
  máximo una orden activa por sede. Al recibir se crea otra `ABIERTA`.
- Solo el administrador de depósito, rol 19, crea y modifica líneas, vacía y
  despacha. Una línea se reserva al agregarla o aumentarla; al reducirla o
  quitarla se libera la diferencia. Una línea en cero se elimina.
- Quitar la última línea o vaciar la orden exige confirmación explícita. Si se
  confirma, queda sin líneas, se liberan las reservas y conserva la cabecera
  con estado `ABIERTA`, incluso si estaba `DESPACHADA`. La futura interfaz
  debe mostrar la advertencia y no enviar la confirmación si se cancela.
- Puede recibir el gestor/cajero o supercajero de la sede de destino, o un
  gerente/subgerente para cualquier sede. El rol Developer no tiene permisos
  operativos en este prototipo. Se corrige el despacho antes de recibirlo;
  `RECIBIDA` no es editable.
- La recepción comprueba la versión revisada de la orden, descuenta existencia
  y reserva del depósito y acredita la sede en una transacción. Si la orden
  cambió, exige revisarla nuevamente. La interfaz debe conservar la versión
  mostrada al receptor hasta su confirmación; no debe sustituirla silenciosamente.
  La API no ejecuta `COMMIT`.

Para repetir las pruebas funcionales y de concurrencia:

```bash
SQLCL_BIN=/ruta/absoluta/a/sql \
DOSRUEDAS_TEST_DB_NAME=G7F19E205F7D93A_MYAPEXDEV \
DOSRUEDAS_TEST_CONTAINER=G7F19E205F7D93A_MYAPEXDEV \
DOSRUEDAS_TEST_CONNECTION=my_apex \
bash database/tests/run-despacho.sh
```

Requieren Python 3, acceso a `V$SESSION`, `V$TRANSACTION` y `V$LOCK`, y dos
sedes sin orden activa. Crean usuarios y productos sintéticos identificados,
confirman temporalmente el fixture y lo eliminan; las secuencias avanzan. Una
interrupción puede exigir inspeccionar la marca mostrada antes de limpiar. Las
sesiones APEX son sintéticas y no prueban autenticación real.

**No utilizar operacionalmente ni desplegar.** Falta la interfaz APEX de
despacho y su validación con usuarios autenticados. Las reservas usan
`INVENT_ENTRASLADO`, compartido con procesos anteriores: la prueba concurrente
solo cubre dos despachos nuevos. Sigue pendiente corregir y probar la
concurrencia con ventas, traslados y otras ediciones de inventario, así como
las validaciones aplazadas de las páginas existentes.
