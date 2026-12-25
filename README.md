# MiJDIMAX – Portal de Autogestión para Clientes de un ISP

Proyecto de la asignatura **Seminario de Proyecto II (ISW-411)** – Universidad Abierta para Adultos (UAPA).

## Descripción

Los clientes de un proveedor de internet dependen de llamar, escribir por WhatsApp o ir a la oficina para consultar su balance, reportar un pago o dar seguimiento a una avería. **MiJDIMAX** les permite hacerlo desde el celular, y le da a la oficina un panel web para validar pagos y gestionar averías. Cliente piloto: JDIMAX, Santiago de los Caballeros, República Dominicana.

### Alcance de la versión 1
- Inicio de sesión del cliente con número de contrato + código OTP.
- Consulta de balance, estado del servicio y facturas.
- **Reporte de pago con foto del comprobante** y validación desde el panel (funcionalidad central).
- Reporte y seguimiento de averías.
- Importación de clientes, contratos y facturas por archivo CSV.

Quedan para la versión 2: notificaciones push, perfil editable, gestión de usuarios y roles, y reportes.

## Stack tecnológico

| Capa | Tecnología |
|------|------------|
| App móvil | Flutter (Dart) – Provider |
| Panel web | React + Vite |
| Backend | Node.js + Express (API REST, JWT + OTP) |
| Base de datos | PostgreSQL 16 |
| Despliegue | Docker en VPS, Nginx, Firebase App Distribution (APK) |
| Gestión | Git + GitHub, Trello (Scrum, sprints de 1 semana) |

## Arquitectura

- **App móvil:** patrón **MVVM** – `views/` → `viewmodels/` → `data/repositories/` → `data/services/` (API).
- **API:** arquitectura **en capas** – `routes/` → `controllers/` → `services/` → `repositories/` → PostgreSQL.
- **Panel web:** `pages/` → `hooks/` → `api/`.

![Diagrama de capas](docs/diagramas/arquitectura-capas.png)

Documentación completa en [`docs/`](docs/).

## Estructura del repositorio

```
mijdimax/
├── app-movil/   App Flutter (MVVM)
├── api/         API REST Node.js + Express (capas)
├── panel-web/   Panel React + Vite
└── docs/        Arquitectura, backlog y diagramas
```

## Integrantes

| Integrante | Rol |
|------------|-----|
| José Alexander González Cruz (100061052) | Líder del proyecto, análisis, diseño UI/UX, desarrollo y calidad/documentación |

## Versión beta 1.0.0 (Semana 6)

- **APK beta:** [descargar MiJDIMAX.apk](https://github.com/jdimaxluperon-afk/mijdimax/releases/download/beta-semana6/MiJDIMAX.apk) · usuario de prueba: contrato `C-10001`, código `123456`.
- **Todas las historias Must have de la app del cliente están completas (HU-01 a HU-07)**, incluida la foto real del comprobante (cámara o galería) guardada en la base de datos.
- Facturas vencidas marcadas automáticamente; migración de la BD sin perder datos (v1 → v2).
- 7 pruebas automáticas en cada compilación (GitHub Actions).
- Pendiente (Should have): panel web del personal y API con PostgreSQL. Bugs conocidos e informe técnico en [`docs/semana6/`](docs/semana6/).

| Reportar pago con foto | Pago guardado con su comprobante |
|---|---|
| ![](docs/capturas/semana6/pago_foto.png) | ![](docs/capturas/semana6/detalle_pago.png) |

## Primer incremento funcional (Semana 5)

- La app guarda y consulta todo en una **base de datos SQLite** en el celular (mismo modelo de la Semana 4).
- **CRUD de averías** de extremo a extremo (crear, ver, editar y eliminar) y **pagos** (crear, ver y cancelar).
- Manejo de errores sin cierres: mensajes, botón «Reintentar» y estados vacíos.
- 6 pruebas automáticas (repositorio CRUD contra SQLite real + navegación).
- **APK:** [descargar MiJDIMAX.apk](https://github.com/jdimaxluperon-afk/mijdimax/releases/download/incremento-semana5/MiJDIMAX.apk)

| Crear | Leer (tras recargar) | Editar | Eliminar |
|---|---|---|---|
| ![](docs/capturas/semana5/creada.png) | ![](docs/capturas/semana5/persistencia.png) | ![](docs/capturas/semana5/editada.png) | ![](docs/capturas/semana5/eliminada.png) |

## Prototipo navegable (Semana 4)

- **APK para Android:** [descargar MiJDIMAX.apk](https://github.com/jdimaxluperon-afk/mijdimax/releases/download/prototipo-semana4/MiJDIMAX.apk) ([Release](https://github.com/jdimaxluperon-afk/mijdimax/releases/tag/prototipo-semana4))
- **Versión web (demo):** https://jdimaxluperon-afk.github.io/mijdimax/
- **Usuario de prueba:** contrato `C-10001` · código `123456`
- 8 pantallas con navegación real (Tabs + Stack): inicio de sesión, inicio, facturas, detalle de factura, reportar pago, averías, reportar avería y perfil. Formularios con validación: inicio de sesión, reportar pago y reportar avería.
- El APK se compila automáticamente con GitHub Actions (`.github/workflows/build-app.yml`) en cada cambio de `app-movil/`.

| Inicio de sesión | Inicio | Facturas | Reportar pago |
|---|---|---|---|
| ![](docs/capturas/login.png) | ![](docs/capturas/inicio.png) | ![](docs/capturas/facturas.png) | ![](docs/capturas/pago.png) |

## Base de datos

- Script: [`api/db/migrations/001_crear_bd_mijdimax.sql`](api/db/migrations/001_crear_bd_mijdimax.sql) (PostgreSQL 16, 10 tablas en 3FN, datos de prueba).
- Diagrama ER: [`docs/diagramas/MiJDIMAX_Diagrama_ER.png`](docs/diagramas/MiJDIMAX_Diagrama_ER.png)

## Estado

Semana 6: versión beta 1.0.0 con todas las historias Must have. Siguiente: pruebas del otro equipo (Semana 7); después, API REST + PostgreSQL y panel web.
