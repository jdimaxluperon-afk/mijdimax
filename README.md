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

Semana 5: primer incremento funcional con CRUD sobre SQLite. Pendiente: revisión por pares; conectar con la API REST y PostgreSQL.
