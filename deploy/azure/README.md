# deploy/azure/ — despliegue en Azure Container Apps (producción, cuenta de estudiante, coste mínimo)

## Qué hay aquí

| Archivo | Qué hace |
|---|---|
| `crear.sh` | Crea o actualiza grupo de recursos, entorno y app (`westus`, `MIN_REPLICAS`, imagen `:latest` por defecto) |
| `desplegar.sh` | Nueva revisión con la imagen `:<sha>` de GHCR (sha de HEAD o el que pases) |
| `generar-app.js` | Genera la definición de la app desde `.env.azure` (secretos como `secretRef`) |
| `.env.azure.example` | Plantilla de variables; copia a `.env.azure` (no se sube) |

## Cómo se conecta

Imagen: `Dockerfile` raíz → `.github/workflows/container.yml` → GHCR. Base: Azure Database for PostgreSQL (brazilsouth). Frontend: Netlify. Ver [deploy/README](../README.md) y [workflows](../../.github/workflows/README.md). Auditoría: [C05](../../src/modules/vuelos/docs/RDA2-docs/auditorias/C05-AUDITORIA-2026-11-05-azure-container-apps.md).

## Detalle

El backend corre como contenedor en **Azure Container Apps** (plan de consumo, sin Log Analytics). La base de datos es Azure Database for PostgreSQL Flexible Server (ver [Base de datos](#base-de-datos)) y el frontend está en Netlify.

- 0,25 vCPU / 0,5 GiB, **máximo 1 réplica** (los jobs, el debounce del stock y los límites viven en memoria: dos réplicas los duplicarían).
- **Escala a cero** por defecto (`MIN_REPLICAS=0`): coste casi nulo, pero mientras duerme no se envía stock a Booking ni corren la reconciliación y los webhooks, y la primera llamada espera el arranque (migración + seed + Nest, unos 15–30 s). Cada despertar vuelve a enviar todo el stock. Para tenerla siempre encendida: `MIN_REPLICAS=1 ./crear.sh` (≈ 3–10 USD/mes). **Para una sesión de pruebas con Booking úsalo siempre**: dormida no llegan a Booking ni el stock ni los webhooks (check-in, cancelación, estado del vuelo).
- La imagen se construye en GitHub Actions (`.github/workflows/container.yml`) y se publica en GitHub Container Registry. El despliegue a Azure lo haces tú con `az`, sin secretos de Azure en GitHub.

- **Arranque:** el contenedor ejecuta `npm run start:container`: migra, lanza el seed **en segundo plano** y arranca la API sin esperarlo (con la base lejos, el seed puede tardar minutos y la sonda de arranque reiniciaría el contenedor). Las líneas del seed (`Flights: … (N s)`, `Demo scenarios: …`) salen en el log después de `Nest application successfully started`.
- **Regiones:** la suscripción Azure for Students solo permite `westus`, `chilecentral`, `francecentral`, `spaincentral` y `brazilsouth` (la API va en `westus`; la base está en `brazilsouth` porque westus no ofrece B1ms a Azure for Students: hay ~150-170 ms por consulta entre regiones. Conocido y aceptado).

## Una sola vez

1. **Crédito:** portal.azure.com → Cost Management → Credits. Crea una alerta de presupuesto de ~5 USD.
2. **Azure CLI:** instálalo y ejecuta `az login`. Si tu cuenta limita regiones, prueba otra: `LOCATION=centralus ./crear.sh`.
3. **Imagen pública:** tras el primer push a `vuelos`, en GitHub → tu perfil/organización → Packages → `proyect-flights-rda1-plantilla` → Package settings → *Change visibility* → **Public** (así Azure la descarga sin credenciales). El nombre debe estar en minúsculas.
4. **Variables:** `cp .env.azure.example .env.azure` y rellénalo con los valores de tu `.env`. Nunca regeneres `DATA_ENCRYPTION_KEY` si la base ya tiene órdenes.
5. **Crear:**
   ```bash
   cd deploy/azure
   ./crear.sh
   ```
   Imprime la URL base v2, la del token y las IP salientes.
6. **Base de datos:** crea el servidor PostgreSQL (sección siguiente) y pon su cadena en `DATABASE_URL`. La regla "Allow Azure services" ya deja pasar a la app.
7. **Netlify:** pon `VITE_API_URL=https://<fqdn>/api/v1` y vuelve a desplegar el frontend; añade el origen de Netlify en `CORS_ORIGINS`.
8. **Booking:** avísales de la URL nueva (`https://<fqdn>/api/v2/vuelos` y `.../api/v2/oauth2/token`) y de que la primera llamada tras un reposo tarda unos segundos.
9. Railway ya no se usa; no dejes un segundo servidor activo (enviaría el mismo stock y duplicaría jobs).

## Base de datos

Producción usa **Azure Database for PostgreSQL Flexible Server** `vuelos-pg-a02cde` (grupo `rg-ram-alliance`, región `brazilsouth`). Sustituye a Aiven, cuya prueba terminó y quedó apagado (los datos no se recuperaron). Es gratis 12 meses con Azure for Students (750 h de B1ms + 32 GB).

- Standard_B1ms Burstable, 32 GB, PostgreSQL 16, base `vuelos`, backups de 7 días, sin HA.
- Acceso público solo con la regla "Allow Azure services" (0.0.0.0).
- Extensión `UUID-OSSP` permitida con el parámetro `azure.extensions`.
- Certificado público: **no se configura `DB_SSL_CA`**. `DATABASE_URL` termina en `?sslmode=require` y `common/db-ssl.ts` deja decidir al driver.
- `brazilsouth` porque westus no ofrece B1ms a Azure for Students y las regiones del oeste de EE. UU. están bloqueadas por política. La API sigue en `westus` (~150-170 ms por consulta entre regiones).

Crear (una sola vez):

```bash
az provider register --namespace Microsoft.DBforPostgreSQL      # una vez por suscripción
az postgres flexible-server create -g rg-ram-alliance -n <srv> --location brazilsouth \
  --tier Burstable --sku-name Standard_B1ms --storage-size 32 --version 16 \
  --admin-user <usuario> --admin-password <clave> \
  --public-access 0.0.0.0 --backup-retention 7
az postgres flexible-server db create -g rg-ram-alliance -s <srv> -n vuelos
az postgres flexible-server parameter set -g rg-ram-alliance --server-name <srv> \
  --name azure.extensions --value UUID-OSSP
```

Cambiar la base en la Container App (`desplegar.sh` solo cambia la imagen; los secretos y variables se cambian aparte):

```bash
az containerapp secret set -g rg-ram-alliance -n vuelos-api --secrets <nombre-del-secreto>="postgres://<usuario>:<clave>@<srv>.postgres.database.azure.com:5432/vuelos?sslmode=require"
az containerapp update -g rg-ram-alliance -n vuelos-api --remove-env-vars DB_SSL_CA   # solo si quedó la CA antigua de Aiven
```

Usa el nombre del secreto que ya tiene la app para `DATABASE_URL` (`az containerapp show ... --query properties.configuration.secrets[].name`; no imprimas sus valores). Actualiza también `.env.azure` (no se sube).

Seed manual en una base nueva: el seed del contenedor corre en segundo plano y puede cortarse si la réplica escala a cero (`minReplicas` 0). Ejecútalo una vez desde local con una regla de firewall temporal para tu IP:

```bash
az postgres flexible-server firewall-rule create -g rg-ram-alliance -s <srv> -n temp-seed-local \
  --start-ip-address <tu-ip> --end-ip-address <tu-ip>
# con las variables de .env.azure cargadas en el entorno:
SEED_DEMO_SCENARIOS=false WEBHOOKS_ALLOW_PRIVATE_HOSTS=false NODE_ENV=production \
  node dist/modules/vuelos/seed/seed.js
az postgres flexible-server firewall-rule delete -g rg-ram-alliance -s <srv> -n temp-seed-local --yes
```

## Cada versión nueva

Tras un push a `vuelos` y cuando el workflow *Container image* termine:

```bash
./desplegar.sh          # la imagen del commit actual (HEAD)
./desplegar.sh <sha>    # una concreta
```

Se usa el sha y no `latest` porque, si la etiqueta no cambia, Container Apps no crea revisión nueva.

Si cambias variables, edita `.env.azure` y vuelve a ejecutar `./crear.sh` (actualiza la app).

## Verificar

```bash
curl https://<fqdn>/api/v1/health/live
curl https://<fqdn>/api/v2/vuelos/health
az containerapp logs show -g rg-ram-alliance -n vuelos-api --follow   # logs en vivo (no hay histórico)
```

En los logs debe salir `Stock push round: … sent`. Tras ~5 min sin tráfico la réplica baja a 0; una nueva llamada la despierta.

## Probar la imagen en local

```bash
docker build -t vuelos .
docker run --env-file .env -p 3000:3000 vuelos
```

## Más a fondo

- [CONTENEDORES-POR-MICROSERVICIO](../../src/modules/vuelos/docs/RDA2-docs/CONTENEDORES-POR-MICROSERVICIO.md) · [DESPLIEGUE-NORMALIZACION](../../src/modules/vuelos/docs/DESPLIEGUE-NORMALIZACION.md)

← Volver a [deploy/README](../README.md)
