# C15 — Auditoría del sistema completo — 2026-12-08 (versión corta)

Versión completa: [AUDITORIA-2026-12-08-sistema-completo.md](AUDITORIA-2026-12-08-sistema-completo.md). Commits `35b0b5c`→`f26f28d` (20 commits). Alcance: backend, React, Flutter, contratos, CI/CD y producción (Azure + Netlify). Marcas: [V] releído · [E] exploración · [obs] ejecutado · [prod] producción.

## 1. Resumen ejecutivo
Base sólida: 658 pruebas backend, 412 frontend y 585 Flutter en verde; en producción salud, helmet, Swagger oculto, `/metrics` protegido y CORS cerrado [obs][prod]. Principal: token de socio válido en rutas v1 (A-1). Resto: dependencias vulnerables, web sin CSP, endurecimiento de login y despliegue.

| Crítica | Alta | Media | Baja |
|---|---|---|---|
| 0 | 3 | 15 | 11 |

## 2. Hallazgos
| ID | Hallazgo |
|---|---|
| A-1 | Token de socio aceptado en v1 sin `kind`/scopes [V] |
| A-2 | Dependencias: backend 1 crítica/14 altas, frontend 2 altas [obs] |
| A-3 | Web sin CSP/anti-framing y JWT en `sessionStorage` [prod] |
| M-1 · M-2 · M-3 | Imagen publicada sin CI [V] · Postgres abierto a todo Azure [prod] · sin DR probado [prod] |
| M-4 · M-5 | Webhook de Booking sin anti-replay [E] · `LIKE` con `_` comodín en suscripciones [V] |
| M-6 · M-7 · M-8 · M-9 | Login 423 enumera/bloquea · registro enumera · kill-switch no revoca tokens · PNR en verificación pública [E] |
| M-10 · M-11 · M-12 | Saga reabre a 120 s [V] · RabbitMQ reencola sin fin [E] · migra+seed en cada arranque [E] |
| M-13 · M-14 · M-15 | Acciones sin SHA/permisos · release Flutter a localhost y firma debug · React cae en Render y tarjetas de prueba activas [E] |
| B-1…B-11 | Puertos demo abiertos · secretos temporales · cotización con owner admin · 403 vs 404 · `/metrics` sin rate limit (aceptado) · doc HAL · rol 1 h (aceptado) · fechas UTC · `allowBackup` · test contrato Flutter laxo · `minReplicas` 1 vs doc 0 y latencia |

## 3. Evidencia (principal)
| ID | Archivo:elemento |
|---|---|
| A-1 | `auth/jwt-auth.guard.ts:33`; `vuelos.controller.ts:121` |
| A-2 | `npm audit --omit=dev` raíz y `frontend/` |
| A-3 | `frontend/src/lib/storage.ts:18,30,46`; sin `_headers`; `curl -I ram-alliance.netlify.app` |
| M-1 · M-2 · M-3 | `container.yml:5-7,31-33`, `crear.sh:16` · regla 0.0.0.0 · backup 7 d sin geo/HA |
| M-4 · M-5 | `booking-inbound-v2.controller.ts:34-41` · `webhooks.service.ts:120` |
| M-6…M-9 | `identidad.service.ts:176-180,80` · `partner-auth.service.ts:52` · `ordenes.service.ts:159,285` |
| M-10…M-15 | `ofertas.service.ts:56`, `idempotency.service.ts:31-34,128` · `rabbitmq.transport.ts:231-234` · `package.json:31` · workflows · `app_config.dart:25`, `build.gradle.kts:55-60` · `client.ts:17`, `cards.ts:185-188` |
| B-1…B-11 | Detalle por ID en la sección 3 de la versión completa |

## 4. Recomendaciones
| ID | Recomendación |
|---|---|
| A-1 | 403 a tokens `service` en v1 + test |
| A-2 | Actualizar dependencias y `npm audit --audit-level=high` en CI |
| A-3 | `_headers` con CSP en Netlify; sacar el pedido de `sessionStorage`; cookie HttpOnly a medio plazo |
| M-1…M-3 | Imagen solo tras CI verde, sin `:latest` · firewall a IP de salida · runbook de restauración probado |
| M-4…M-9 | Timestamp ±5 min + id de evento · escapar LIKE · 401 uniforme y límite por correo · registro uniforme · revisar `activo` en guard · sin PNR público, apellido completo |
| M-10…M-15 | Subir umbral/fencing · DLQ tras N · migrar como paso aparte · SHA y `permissions` · release falla sin URL/firma · build falla sin `VITE_API_URL`, tarjetas tras flag |
| B-1…B-11 | Ver sección 4 de la versión completa |

## 5. Pruebas a repetir
- A-1: token `service` contra `POST /api/v1/offers/hold` → 403. A-2: `npm audit` sin altas. A-3: `curl -I` con CSP.
- M-1: push con test rojo → sin imagen. M-4: webhook de hace 10 min → 401. M-5: socios `ram_a`/`ramXa` aislados. M-6/M-7: respuestas uniformes.
- M-10: dos compras a >120 s → una autorización. M-14/M-15: builds sin variables fallan.
- Regresión: `npm run lint && npm run build && npm test`, frontend lint/test/pact/e2e/build, `flutter analyze && flutter test`, sondeos de producción.
