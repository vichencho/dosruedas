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
