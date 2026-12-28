# Dos Ruedas Margarita

Sistema de gestión para Dos Ruedas Margarita, desarrollado con Oracle APEX y Oracle Database. La aplicación reúne operaciones comerciales, inventario por sede, administración y seguimiento de ventas, incluyendo circuitos de motocicletas.

El proyecto fue desarrollado en App Builder y, según el contexto proporcionado, está en producción en una instancia APEX separada del entorno de desarrollo. Este repositorio contiene una representación APEXLang de la aplicación; no demuestra por sí solo que ambos entornos estén sincronizados.

## Alcance de esta descripción

La descripción se basa en los archivos locales de la aplicación y en el inventario [db_model.md](db_model.md). Describe funcionalidades presentes en la exportación, no una certificación de su comportamiento en ejecución ni de su despliegue actual. El inventario del modelo está ignorado por Git, por lo que podría no estar disponible en otros clones; tampoco es un script de creación del esquema.

## Arquitectura

```text
Navegador / PWA instalable
        |
        v
Oracle APEX: páginas, componentes compartidos, sesión y seguridad
        |       SQL y PL/SQL; JavaScript y CSS en la interfaz
        v
Oracle Database: tablas, vistas, paquetes y funciones de negocio
```

- **Presentación y procesos:** las páginas APEX contienen informes interactivos, formularios, tarjetas, diálogos, acciones dinámicas, validaciones y procesos. Hay SQL y PL/SQL incrustados en las páginas y en componentes compartidos; parte de la lógica también reside en paquetes de base de datos.
- **Interfaz:** Universal Theme, página global, recursos estáticos y código JavaScript/CSS propio. La aplicación está configurada en español de Venezuela, con fechas en formato `DD/MM/RRRR` y zona horaria automática.
- **Contexto de sesión:** se calculan la sede del usuario y las tasas BCV y paralela a partir de parámetros de empresa. Las cestas usan elementos de aplicación y, al menos en el circuito principal, colecciones APEX.
- **Datos y negocio:** las páginas consultan tablas y vistas locales y llaman a paquetes como `MANAGE_ORDERS`, `DRM_QSYSAPP`, `DRM_QUSUARIO`, `DRM_QCASHEA`, `HAO_QORDERS` y `DMM_QORDERS`. La autenticación y el manejo de errores también dependen de paquetes de base de datos.
- **Características APEX:** la aplicación está configurada como PWA instalable con notificaciones push y dispone de retroalimentación, reportes de actividad y preferencias de usuario. También se referencia un servicio de IA generativa OCI; su configuración no demuestra que exista un flujo de negocio de IA operativo.

La definición declara **Release 0.9** y el metadato APEXLang indica **26.2.0+3479**. Esto identifica la versión del metadato de la exportación, no necesariamente las versiones instaladas en desarrollo y producción.

### Organización del repositorio

| Ruta | Contenido |
| --- | --- |
| [application.apx](application.apx) | Definición y configuración general de la aplicación. |
| [.apex/apexlang.json](.apex/apexlang.json) | Versión del metadato APEXLang. |
| [pages/](pages/) | Definiciones de páginas APEX; el número de página figura en el nombre del archivo. |
| [shared-components/](shared-components/) | Autenticaciones, autorizaciones, listas, LOV, procesos, automatizaciones, tema y recursos estáticos. |
| [workspace-components/](workspace-components/) | Definiciones de componentes de workspace, incluidas credenciales y servicio de IA. |
| [supporting-objects/](supporting-objects/) | Metadatos de objetos de soporte; el script de desinstalación está vacío y no hay scripts de instalación del esquema. |
| [deployments/](deployments/) | Metadatos de despliegue de la aplicación. |
| [database/](database/) | Proyecto SQLcl con definiciones exportadas del esquema de desarrollo; consultar su README para conocer el alcance y las exclusiones. |
| [page-groups.apx](page-groups.apx) | Grupos de páginas definidos en la exportación. |
| [db_model.md](db_model.md) | Inventario local de tablas y vistas, sus columnas y, cuando se documentan, restricciones e índices. Está excluido de Git. |

### Modelo de datos

El inventario agrupa entidades en tres familias que comparten datos maestros:

| Familia | Responsabilidad observable |
| --- | --- |
| `DRM_*` | Empresa, sedes, usuarios y roles; clientes, marcas, categorías, productos e inventario; órdenes, pagos, devoluciones, traslados, bancos, auditoría y notificaciones. |
| `HAO_*` | Categorías, productos, unidades de moto, órdenes, detalles y formas de pago del circuito identificado históricamente como HAOJIN. |
| `DMM_*` | Categorías, productos, unidades de moto, órdenes, detalles y pagos del circuito MultiMarca; incluye atributos compartidos de color y condición. |

Por ejemplo, `DRM_TINVENT` relaciona productos con sedes; `DRM_TORDENINVENT` vincula órdenes con inventario. En HAO y DMM las órdenes tienen tablas propias de detalle y pago, y se relacionan con clientes, sedes y usuarios DRM. Hay vistas de consulta y consolidación, así como tablas para mensajes de redes sociales y registros de webhooks. El inventario incluye también tablas auxiliares, de error y de respaldo: su presencia no implica que formen parte del flujo operativo vigente.

## Funcionalidad operativa

El acceso a las opciones depende de las autorizaciones y condiciones configuradas; una página presente en la exportación no necesariamente es visible para todos los usuarios.

| Área | Funciones identificadas | Páginas de referencia |
| --- | --- | --- |
| Catálogos y configuración | Productos, categorías, marcas, clientes, sedes, empresas, formas de pago, usuarios, roles y parámetros. | [Productos](pages/p00002-maestro-de-productos.apx), [clientes](pages/p00027-clientes.apx), [usuarios](pages/p00009-usuarios.apx), [parámetros](pages/p00807-parametros-operacionales.apx). |
| Inventario | Consulta y mantenimiento de existencias por sede, carga de inventario, solicitudes de productos, depósitos, monitoreo y auditoría. | [Carga](pages/p00033-carga-inventarios.apx), [solicitudes](pages/p00832-solicitudes-requerimientos-productos.apx), [monitor](pages/p08112-monitor-inventarios.apx), [auditoría](pages/p10060-auditoria-inventario.apx). |
| Ventas principales | Selección de productos, preorden y cesta; registro de cliente, sede, precios, divisas y formas de pago; consulta de órdenes. | [Ventas](pages/p00040-ventas.apx), [producto](pages/p00041-venta-producto.apx), [cesta](pages/p00042-orden-de-venta.apx), [órdenes](pages/p00812-ordenes-de-venta.apx). |
| Devoluciones y traslados | Devolución o anulación de órdenes con procesos de nota de crédito; solicitud, envío y recepción de traslados entre sedes. | [Devolución](pages/p00050-devolución.apx), [traslados](pages/p00060-traslado-entre-sedes.apx), [acción de traslado](pages/p00061-accion-traslado.apx). |
| Motocicletas y multimarcas | Productos y unidades de motos, atributos como color y condición, selección de productos, cesta, órdenes y estadísticas. | [Área HAO](pages/p00501-tienda-haojin.apx), [ventas HAO](pages/p00562-venta-productos-haojin.apx), [cesta HAO](pages/p00565-cesta-orden-de-venta-haojin.apx). |
| Administración comercial y financiera | Reportes y tableros, órdenes fiscales, bancos y movimientos, y conciliación o pago de saldos de órdenes CASHEA. | [Dashboard](pages/p00800-administración-dashboard.apx), [órdenes fiscales](pages/p00813-ordenes-de-venta-fiscales.apx), [bancos](pages/p00910-bancos-cuentas-movimientos.apx), [saldos CASHEA](pages/p00961-pagar-saldos-ordenes-cashea.apx). |
| Comunicación y seguimiento | Libro de notas, comentarios de redes sociales, notificaciones internas y opciones de notificación push. | [Libro de notas](pages/p00070-libro-notas.apx), [redes sociales](pages/p00075-comentarios-redes-sociales.apx), [notificaciones](pages/p00100-notificaciones.apx), [push](pages/p12000-enviar-notificacion-push.apx). |

### Flujos principales

1. **Venta DRM:** desde ventas se selecciona un producto y se prepara la cesta. En la página de orden se registran datos comerciales y pagos en USD y/o bolívares; el proceso de cierre invoca `MANAGE_ORDERS.CREATE_ORDER`. El circuito incorpora campos y cálculos para CASHEA.
2. **Venta de motos HAO:** la selección puede incluir atributos de moto y agrega productos mediante `HAO_QORDERS`; la cesta invoca `HAO_QORDERS.CREATE_ORDER`. La exportación conserva componentes y datos DMM, pero se retiraron las páginas de venta y cesta DMM.
3. **Movimiento entre sedes:** se solicita un traslado indicando inventarios de origen y destino, cantidad y observación; otra página presenta las etapas de solicitud, envío y recepción.
4. **Devolución o anulación:** la página permite buscar una orden y sus productos, validar la operación y ejecutar procesos asociados a la anulación o nota de crédito.
5. **Seguimiento:** los reportes consultan vistas de órdenes, productos e inventario; el sistema presenta notificaciones por usuario. La automatización de limpieza está configurada activa el día 15 de cada mes a las 23:00 y elimina notificaciones creadas durante el mes calendario anterior. Su ejecución efectiva depende del entorno.

Las etiquetas visibles no siempre coinciden con los nombres históricos de archivos y objetos: el menú identifica la entrada de la página 501 como **DR Multimarcas** aunque usa componentes `HAO_*`. La página 701, correspondiente al área DMM deprecada, fue retirada de la exportación.

## Seguridad y operación

- La autenticación activa es personalizada y utiliza `DRM_QUSUARIO.PASS_AUTHENTICATION`. Los esquemas de autorización consultan el rol del usuario en `DRM_TUSUARIO`; varios se evalúan por sesión. La visibilidad del menú no sustituye la autorización de páginas y procesos.
- El esquema denominado `Administration Rights` devuelve `true` en su definición. No debe asumirse que restringe el acceso administrativo: es necesario revisar dónde se aplica y validar los controles efectivos.
- La configuración exportada permite depuración en los metadatos de despliegue. Antes de promover a producción, revisar esta opción, los permisos, las credenciales, las configuraciones de PWA y los demás valores específicos de cada entorno.
- Los metadatos de despliegue y componentes de workspace pueden incluir información sensible o dependiente del entorno. Restringir su acceso, no copiar valores sensibles a documentación o incidencias y revisar su gestión antes de compartir el repositorio.
- El código presenta registros relacionados con webhooks y redes sociales, y una configuración de IA generativa. No se ha verificado aquí la conectividad, recepción o envío externos, ni su configuración efectiva en producción.

## Desarrollo y despliegue: estado y precauciones

**La exportación no es una instalación autocontenida.** Los archivos locales no incluyen el DDL completo del esquema ni las implementaciones de paquetes, funciones, vistas y posibles triggers que la aplicación utiliza. El inventario de datos es descriptivo y puede estar desactualizado. Tampoco se verificaron conexiones, privilegios, versiones instaladas, datos de configuración ni paridad entre ambientes.

Antes de desarrollar o desplegar cambios:

1. Confirmar con el equipo las versiones reales de APEX y Oracle Database, el workspace, el esquema de análisis y la correspondencia entre desarrollo y producción.
2. Identificar y versionar de forma controlada los objetos de base de datos y sus dependencias, sin incorporar datos de producción, credenciales ni secretos. Comparar la exportación con la aplicación y el esquema efectivos.
3. Acordar la fuente de verdad y un flujo de sincronización entre App Builder y los archivos APEXLang para evitar sobrescribir cambios realizados por otros desarrolladores.
4. Preparar cambios y migraciones reversibles, revisión de seguridad, respaldo y un plan de recuperación; validar en desarrollo y un entorno de pruebas representativo antes de cualquier promoción a producción.
5. Probar los recorridos afectados con perfiles y sedes pertinentes, especialmente ventas y pagos, inventario, traslados, devoluciones y notificaciones. Verificar autorizaciones y efectos sobre datos, además de la interfaz.
6. Usar únicamente procedimientos de importación/despliegue compatibles con la versión real y aprobados para cada entorno; no ejecutar scripts ni modificar producción solo a partir de este README.

No se ejecutaron pruebas funcionales ni se inspeccionó una base de datos o instancia APEX para elaborar esta descripción.
