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

## Estado

Semana 3: estructura del proyecto configurada tras la clínica técnica. Siguiente paso (Semana 4): diseño de la base de datos.
