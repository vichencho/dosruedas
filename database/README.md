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

## Ambiente de pruebas

El workspace `WS_DOSRM_TEST` utiliza el esquema `WKSP_WSDOSRMTEST` en la misma
base de datos de desarrollo. Se cargaron objetos y datos de desarrollo mediante
Data Pump con remapeo de esquema. No se importó la aplicación APEX.

Se excluyeron los objetos de webhook y redes sociales identificados, los objetos
internos `DBTOOLS$`, los enlaces de base de datos y los trabajos programados.
No se importaron objetos de credenciales externas ni se configuró ORDS; no se
ha descartado que existan referencias sensibles en datos o código. Se concedió
al esquema de pruebas ejecución de `SYS.DBMS_CRYPTO`, requerida por el código.

Los objetos importados se verificaron como válidos y se compararon conteos de
algunas tablas y valores de algunas secuencias. Esto no sustituye una comparación
integral de restricciones, dependencias, datos e identidades ni pruebas
funcionales. Los usuarios de aplicación se copiaron con sus datos; tratarlos
como credenciales y restringir el acceso al ambiente de pruebas.

El conteo global de restricciones de clave primaria difiere entre origen y
destino; debe investigarse considerando los objetos excluidos antes de asumir
equivalencia estructural.

Tras la importación se detectaron 36 defaults de secuencias que seguían
apuntando al esquema de desarrollo. Se corrigieron 34 para usar las secuencias
de `WKSP_WSDOSRMTEST`, conservando `DEFAULT ON NULL`. Se verificaron los
máximos existentes y se probó el default de auditoría con una inserción
revertida; las comprobaciones consumieron valores de secuencias de pruebas.

**Pendiente:** `DRM_TSEDE.SEDE_ID` y `DRM_TCLASEMOV.CLASEMOV_ID` conservan
los defaults que apuntan a desarrollo, por decisión del usuario de no
modificar todavía sus secuencias. No usar esos defaults en pruebas: podrían
consumir secuencias de desarrollo. En pruebas, `DRM_SSEDE` continuaba en 6
aunque existe la sede 999; `DRM_SCLASEMOV` continuaba en 8, un ID ya existente.
Es necesario resolver ambas secuencias y corregir sus defaults antes de usar
esas columnas con generación automática.

En una revisión textual de 90 paquetes, procedimientos, funciones, triggers y
vistas de pruebas, las únicas referencias explícitas al esquema de desarrollo
aparecieron en comentarios de `DRM_QUSUARIO`. Esta revisión no garantiza la
ausencia de dependencias dinámicas o indirectas.

El esquema de pruebas comparte la base con desarrollo: no se debe asumir
aislamiento de red ni que una operación sobre la base completa sea inocua.
