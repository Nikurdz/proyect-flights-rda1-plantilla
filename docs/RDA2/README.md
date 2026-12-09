# docs/RDA2 — documentos de la etapa RDA2

Resultado de aprendizaje: *ecosistema de microservicios con APIs REST, API Gateway y bus de eventos, con contratos, pruebas, observabilidad y seguridad.* Material base: `RDA2_Guia_Semanas_6-11_Integracion_de_Sistemas.md`.

| Documento | Contenido |
|---|---|
| [MAPEO-GUIA-RDA2.md](MAPEO-GUIA-RDA2.md) | Qué pide cada semana (6 y 7 aplicadas; 8–11 pendientes) y dónde queda cubierto en el sistema |
| [CUMPLIMIENTO-SEMANAS-6-11.md](CUMPLIMIENTO-SEMANAS-6-11.md) | Cumplimiento de las semanas 6-11 frente a la guía: evidencia por requisito, OWASP, matriz RBAC, test doubles y pendientes |
| [COMPARACION-CONTRATOS-V1-V2.md](COMPARACION-CONTRATOS-V1-V2.md) | Contrato v1.5 vs v2 (`vuelos-openapi-v2.yaml`): qué era igual, qué cambió y cómo quedó |
| [DESCOMPOSICION-MICROSERVICIOS.md](DESCOMPOSICION-MICROSERVICIOS.md) | Qué tablas pueden ser microservicios, qué las ata hoy y en qué orden separarlas |
| [CONTRATOS-DE-EVENTOS.md](CONTRATOS-DE-EVENTOS.md) | Esquemas de eventos, validación, versionado y compatibilidad |
| [GUIA-PRUEBA-BOOKING.md](GUIA-PRUEBA-BOOKING.md) | Runbook de la prueba de punta a punta con Booking: preparación, las 12 pruebas y dónde mirar cada una |
| [../planes/2026-10-26-eventos-contratos-microservicios.md](../planes/2026-10-26-eventos-contratos-microservicios.md) | Plan de implementación de esta ronda |

Artefactos fuera de esta carpeta: `contracts/eventos/` (JSON Schema por evento), `contracts/vuelos-eventos-asyncapi.yaml`, `scripts/check-schema-compat.ts`, `.github/workflows/ci.yml`. El diagrama general es `../02-arquitectura/arquitectura-completa-vuelos.mermaid`.

Las auditorías anteriores están en `../RDA1/`.

## Más a fondo

- Subcarpetas: [auditorias/](auditorias/README.md) (C01-C14) y [RETO-2-CUADERNO/](auditorias/RETO-2-CUADERNO/README.md) (cuaderno del Reto 2).
- Otros documentos de la etapa: [CONTENEDORES-POR-MICROSERVICIO.md](CONTENEDORES-POR-MICROSERVICIO.md) · [HEURISTICAS-NIELSEN.md](HEURISTICAS-NIELSEN.md) · [Auditorías RDA1](../RDA1/README.md)

← Volver a [docs/README.md](../README.md)
