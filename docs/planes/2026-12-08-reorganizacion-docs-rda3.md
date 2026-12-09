# Plan de implementación: documentación a `docs/` y README con RDA3

- **Fecha:** 2026-12-08
- **Agente:** Claude Code Desktop
- **Área:** otra (documentación)
- **Rama:** `vuelos`

## Objetivo
Que el repositorio se lea mejor: toda la documentación en un `docs/` en la raíz, ordenada por tipo y por etapa, y los
README con lo añadido en RDA3. Sin afectar al backend, al frontend ni a la conexión con Booking.

## Alcance
- Incluye: mover `src/modules/vuelos/docs/` a `docs/` (`01-requisitos`, `02-arquitectura`, `03-guias`, `04-equipo`,
  `RDA1`, `RDA2`, `RDA3`, `planes`), reescribir enlaces, README nuevos (`docs/`, cada subcarpeta, `docs/RDA3`,
  `etl/`, `ecommerce/interop/`) y secciones RDA3 en los README existentes.
- No incluye: mover carpetas de código. `src/`, `frontend/`, `app_flutter/`, `contracts/`, `deploy/`, `docker/` y
  `scripts/` quedan donde están: Dockerfile, CI, Netlify, Nest y `package.json` leen esas rutas.

## Contexto y referencias
Pedido del usuario del 2026-12-08. `.dockerignore` excluye `*.md`: la imagen de la API no cambia.

## Cambios previstos
| Archivo / módulo | Cambio |
|------------------|--------|
| `src/modules/vuelos/docs/**` → `docs/**` | `git mv` (conserva el historial) |
| `*.md` del repositorio, `.claude/agents/*.md` | Enlaces relativos y menciones de ruta recalculados |
| `scripts/export-modelo-datos.ts` | Escribe en `docs/02-arquitectura/MODELO-DE-DATOS.md` |
| Comentarios en `netlify-build.sh`, `accessibility_test.dart`, `docker-compose.microservicios.yml`, `index.css`, `vuelos-config.ts` | Ruta nueva |
| `CLAUDE.md`, `docs/04-equipo/AGENTES.md` | Rutas nuevas (planes en `docs/planes/`) |
| `.gitignore` | `docs/RDA3/Doc_RDA3_Implementar/` y `docs/lab-capturas/` (repositorio público) |

## Impacto en la API / contrato
Ninguno.

## Pasos
1. Mover con `git mv`.
2. Reescribir enlaces con un script y comprobarlos con otro (0 rotos).
3. Actualizar referencias fuera de Markdown, `CLAUDE.md` y agentes.
4. README nuevos y secciones RDA3.

## Riesgos y decisiones abiertas
- Enlaces externos a las rutas viejas en GitHub dejan de funcionar (el historial se conserva con `git log --follow`).

## Verificación
Comprobador de enlaces en 0 rotos, `git grep "vuelos/docs\|RDA[123]-docs"` vacío, `npm run lint`, `npm run build`,
`npm test`, `npm run contract:v2:build` sin cambios, `flutter analyze`, CI en verde.
