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
