import { hkdfSync } from 'node:crypto';
import { ConfigService } from '@nestjs/config';
import { parseServiceRole } from './service-role';

export const VUELOS_CONFIG = Symbol('VUELOS_CONFIG');

export interface VuelosConfig {
  /** Flat tax percentage in [0, 1). Stand-in for a real tax table (RN-07). */
  taxRate: number;
  /** ISO-4217 currency of the flight inventory prices (RN-14). */
  currency: string;
  offerTtlMinutes: number;
  holdTtlMinutes: number;
  /** Cap on leg combinations bundled into a single /search response. */
  maxOfferCombinations: number;
  /** RN-05: maximum passengers per order/booking (SRS open issue A-01). */
  maxPassengersPerOrder: number;
  /** HS256 signing secret shared with the identity service (no external IdP in RDA1). */
  jwtSecret: string;
  jwtTtlSeconds: number;
  /** AES-256 key for personal data at rest (RNF-18); 32 bytes. */
  dataEncryptionKey: Buffer;
  postSale: PostSaleConfig;
  webhooks: WebhooksConfig;
  integraciones: IntegracionesConfig;
  /** How this node presents itself to Booking (contract v2): health `nodo_id`, CloudEvents `source` and the gRPC stock `service_id`. */
  nodeId: string;
  nodeSource: string;
  /** Booking's gRPC stock ingestion endpoint (`host:port`); empty = no gRPC push. */
  stockGrpcUrl: string;
  /** How far ahead and how often the stock is pushed (both transports). */
  stockPush: StockPushConfig;
  /** What Booking Prototipo gave us for the integration; every field is empty when not configured. */
  booking: BookingConfig;
  /** The event feed (`GET /eventos`) only lists events at least this old, so a late commit is never skipped. 2000 by default. */
  outboxFeedDelayMs: number;
  /** Chaos injection for resilience drills (off by default, refused in production). Always set by `loadVuelosConfig`. */
  chaos?: ChaosConfig;
}

export interface ChaosConfig {
  enabled: boolean;
  /** Probability (0..1) that an affected call fails. */
  failRate: number;
  /** Latency added to every affected call. */
  latencyMs: number;
  /** Destinations affected (`booking-stock`, `webhooks`, `estado-vuelo`); `*` = all. */
  targets: string[];
}

export interface BookingConfig {
  /** Where our webhooks (CloudEvents) are delivered, and the secret that signs them. Both or neither. */
  webhookUrl: string;
  webhookSecret: string;
  /** Booking's HTTP stock endpoint (`POST .../api/v2/inventory/stock`); when set it wins over gRPC. */
  stockHttpUrl: string;
  /** Sent as `x-api-key` on the stock push (gRPC metadata or HTTP header) when set. */
  stockApiKey: string;
  /** Booking's payments key. Kept for when a call to their payments API exists: Booking charges, we only receive a reference. */
  pagosApiKey: string;
}

export interface StockPushConfig {
  /** Only flights departing within this many days are pushed (the network has hundreds of flights a day). */
  horizonDays: number;
  /** Every how many minutes the absolute stock of every flight is sent again (between them, only what changed). */
  fullResyncMinutes: number;
}

/** Calls to partner services (providers): bounded in time and size, and private hosts only for the course network and tests. */
export interface IntegracionesConfig {
  /** Allow http and private/loopback addresses for provider URLs. Refused in production (SSRF). */
  allowPrivateHosts: boolean;
  timeoutMs: number;
  maxResponseBytes: number;
  /** Most products one synchronisation imports. */
  syncMaxItems: number;
  /** How long an open circuit stays open before one trial call. */
  breakerResetMs: number;
}

/**
 * Business rules of the after-sale operations. The contract and the SRS fix none of these numbers, so they are
 * team decisions: documented in docs/planes/2026-10-07-posventa-checkin-webhooks.md and overridable by env var.
 * Money is in minor units (USD cents).
 */
export interface PostSaleConfig {
  /** Price of one extra checked bag on one leg. */
  baggagePriceMinor: number;
  /** Most extra bags one passenger can buy on one leg. */
  baggageMaxPerLeg: number;
  /** Baggage purchase, date change and cancellation close this many hours before departure. */
  cutoffHours: number;
  /** Flat fee charged on top of the fare difference when a date is changed. */
  changeFeeMinor: number;
  /** Share (percent) of the total kept when a refundable fare is cancelled. */
  cancelPenaltyPercent: number;
  /** Life of a change offer or a cancellation quote. */
  quoteTtlMinutes: number;
  checkInOpensHours: number;
  checkInClosesHours: number;
  /** A flight reads BOARDING this many minutes before departure (flight status). */
  boardingWindowMinutes: number;
}

export interface WebhooksConfig {
  maxPerOwner: number;
  /** Dev/test only: lets deliveries reach loopback/private hosts. Refused at boot in production. */
  allowPrivateHosts: boolean;
  /** DEAD deliveries above which `webhook.dead.alerta` is logged (`WEBHOOKS_DEAD_ALERT_THRESHOLD`, default 10). Always set by `loadVuelosConfig`. */
  deadAlertThreshold?: number;
}

function parseNumber(
  config: ConfigService,
  key: string,
  fallback: string,
  errors: string[],
  rule: (value: number) => boolean,
  expectation: string,
): number {
  const raw = config.get<string>(key, fallback);
  const value = Number(raw);
  if (raw === '' || !Number.isFinite(value) || !rule(value)) {
    errors.push(`${key}="${raw}" is invalid: expected ${expectation}`);
    return Number.NaN;
  }
  return value;
}

/**
 * Validates every Vuelos-specific env var once, at boot, so a typo fails fast with a
 * readable message instead of surfacing later as NaN prices or an Invalid Date expiry.
 */
export function loadVuelosConfig(config: ConfigService): VuelosConfig {
  const errors: string[] = [];
  const isPositiveInt = (v: number) => Number.isInteger(v) && v > 0;

  const taxRate = parseNumber(config, 'TAX_RATE', '0.15', errors, (v) => v >= 0 && v < 1, 'a number in [0, 1)');
  const offerTtlMinutes = parseNumber(config, 'OFFER_TTL_MINUTES', '15', errors, (v) => isPositiveInt(v) && v <= 1440, 'an integer in 1..1440');
  const holdTtlMinutes = parseNumber(config, 'HOLD_TTL_MINUTES', '15', errors, (v) => isPositiveInt(v) && v <= 1440, 'an integer in 1..1440');
  const maxOfferCombinations = parseNumber(config, 'OFFER_MAX_COMBINATIONS', '5', errors, (v) => isPositiveInt(v) && v <= 50, 'an integer in 1..50');
  const maxPassengersPerOrder = parseNumber(config, 'MAX_PASSENGERS_PER_ORDER', '9', errors, (v) => isPositiveInt(v) && v <= 50, 'an integer in 1..50');
  const jwtTtlSeconds = parseNumber(config, 'JWT_TTL_SECONDS', '3600', errors, (v) => isPositiveInt(v) && v <= 86_400, 'an integer in 1..86400');

  const usdToMinor = (usd: number) => Math.round(usd * 100);
  const baggagePriceUsd = parseNumber(config, 'POSTSALE_BAGGAGE_PRICE_USD', '40', errors, (v) => v >= 0 && v <= 10_000, 'a number in 0..10000');
  const changeFeeUsd = parseNumber(config, 'POSTSALE_CHANGE_FEE_USD', '30', errors, (v) => v >= 0 && v <= 10_000, 'a number in 0..10000');
  const postSale: PostSaleConfig = {
    baggagePriceMinor: usdToMinor(baggagePriceUsd),
    baggageMaxPerLeg: parseNumber(config, 'POSTSALE_BAGGAGE_MAX_PER_LEG', '2', errors, (v) => isPositiveInt(v) && v <= 10, 'an integer in 1..10'),
    cutoffHours: parseNumber(config, 'POSTSALE_CUTOFF_HOURS', '3', errors, (v) => Number.isInteger(v) && v >= 0 && v <= 168, 'an integer in 0..168'),
    changeFeeMinor: usdToMinor(changeFeeUsd),
    cancelPenaltyPercent: parseNumber(config, 'POSTSALE_CANCEL_PENALTY_PERCENT', '10', errors, (v) => v >= 0 && v <= 100, 'a number in 0..100'),
    quoteTtlMinutes: parseNumber(config, 'POSTSALE_QUOTE_TTL_MINUTES', '15', errors, (v) => isPositiveInt(v) && v <= 1440, 'an integer in 1..1440'),
    checkInOpensHours: parseNumber(config, 'CHECKIN_OPENS_HOURS', '48', errors, (v) => isPositiveInt(v) && v <= 720, 'an integer in 1..720'),
    checkInClosesHours: parseNumber(config, 'CHECKIN_CLOSES_HOURS', '1', errors, (v) => Number.isInteger(v) && v >= 0 && v <= 48, 'an integer in 0..48'),
    boardingWindowMinutes: parseNumber(config, 'BOARDING_WINDOW_MINUTES', '30', errors, (v) => isPositiveInt(v) && v <= 240, 'an integer in 1..240'),
  };
  if (Number.isFinite(postSale.checkInOpensHours) && postSale.checkInClosesHours >= postSale.checkInOpensHours) {
    errors.push('CHECKIN_CLOSES_HOURS must be smaller than CHECKIN_OPENS_HOURS');
  }

  const allowPrivateHosts = config.get<string>('WEBHOOKS_ALLOW_PRIVATE_HOSTS', 'false') === 'true';
  if (allowPrivateHosts && config.get<string>('NODE_ENV') === 'production') {
    errors.push('WEBHOOKS_ALLOW_PRIVATE_HOSTS=true is not allowed in production (it would open the server to SSRF through webhook URLs)');
  }
  const webhooks: WebhooksConfig = {
    maxPerOwner: parseNumber(config, 'WEBHOOKS_MAX_PER_OWNER', '10', errors, (v) => isPositiveInt(v) && v <= 100, 'an integer in 1..100'),
    allowPrivateHosts,
    deadAlertThreshold: parseNumber(config, 'WEBHOOKS_DEAD_ALERT_THRESHOLD', '10', errors, (v) => Number.isInteger(v) && v >= 0 && v <= 1_000_000, 'an integer in 0..1000000'),
  };

  // Chaos injection (game day): never in production, where a mistaken env var would break real traffic on purpose.
  const chaosEnabled = config.get<string>('CHAOS_ENABLED', 'false') === 'true';
  if (chaosEnabled && config.get<string>('NODE_ENV') === 'production') {
    errors.push('CHAOS_ENABLED=true is not allowed in production (it injects failures and latency into real calls)');
  }
  const chaosTargets = config
    .get<string>('CHAOS_TARGETS', 'booking-stock,webhooks,estado-vuelo')
    .split(',')
    .map((t) => t.trim())
    .filter(Boolean);
  const badTarget = chaosTargets.find((t) => !/^[a-z0-9*:_.-]+$/i.test(t));
  if (badTarget) errors.push(`CHAOS_TARGETS contains "${badTarget}": expected a comma list of names such as booking-stock,webhooks,estado-vuelo`);
  const chaos: ChaosConfig = {
    enabled: chaosEnabled,
    failRate: parseNumber(config, 'CHAOS_FAIL_RATE', '0.3', errors, (v) => v >= 0 && v <= 1, 'a number in [0, 1]'),
    latencyMs: parseNumber(config, 'CHAOS_LATENCY_MS', '0', errors, (v) => v >= 0 && v <= 60_000, 'a number in 0..60000'),
    targets: chaosTargets,
  };

  const providersPrivate = config.get<string>('PROVEEDORES_ALLOW_PRIVATE_HOSTS', 'false') === 'true';
  if (providersPrivate && config.get<string>('NODE_ENV') === 'production') {
    errors.push('PROVEEDORES_ALLOW_PRIVATE_HOSTS=true is not allowed in production (it would open the server to SSRF through provider URLs)');
  }
  const integraciones: IntegracionesConfig = {
    allowPrivateHosts: providersPrivate,
    timeoutMs: parseNumber(config, 'PROVEEDORES_TIMEOUT_MS', '8000', errors, (v) => isPositiveInt(v) && v <= 60_000, 'an integer in 1..60000'),
    maxResponseBytes: parseNumber(config, 'PROVEEDORES_MAX_RESPONSE_BYTES', '2000000', errors, (v) => isPositiveInt(v) && v <= 20_000_000, 'an integer in 1..20000000'),
    syncMaxItems: parseNumber(config, 'PROVEEDORES_SYNC_MAX_ITEMS', '500', errors, (v) => isPositiveInt(v) && v <= 5000, 'an integer in 1..5000'),
    breakerResetMs: parseNumber(config, 'PROVEEDORES_BREAKER_RESET_MS', '30000', errors, (v) => isPositiveInt(v) && v <= 3_600_000, 'an integer in 1..3600000'),
  };

  const currency = config.get<string>('DEFAULT_CURRENCY', 'USD');
  if (!/^[A-Z]{3}$/.test(currency)) {
    errors.push(`DEFAULT_CURRENCY="${currency}" is invalid: expected a 3-letter ISO-4217 code`);
  }

  const jwtSecret = config.get<string>('JWT_SECRET', '');
  if (jwtSecret.length < 32) {
    errors.push('JWT_SECRET is missing or shorter than 32 characters (set it in .env; see .env.example)');
  } else if (config.get<string>('NODE_ENV') === 'production' && jwtSecret.startsWith('change-me')) {
    errors.push('JWT_SECRET is still the placeholder from .env.example; set a real random secret in production');
  }

  // Token of the Prometheus scrape (GET /api/v1/metrics). Optional: without it only an ADMIN access token is accepted.
  const metricsToken = config.get<string>('METRICS_TOKEN', '').trim();
  if (metricsToken && metricsToken.length < 24) {
    errors.push('METRICS_TOKEN must have at least 24 characters when set');
  }

  // Personal data at rest: an explicit key in production; in development a key derived from
  // JWT_SECRET keeps the setup to one secret (HKDF, so the two uses never share raw material).
  let dataEncryptionKey = Buffer.alloc(0);
  const rawKey = config.get<string>('DATA_ENCRYPTION_KEY', '');
  if (rawKey) {
    dataEncryptionKey = Buffer.from(rawKey, 'base64');
    if (dataEncryptionKey.length !== 32) {
      errors.push('DATA_ENCRYPTION_KEY must be 32 bytes encoded as base64 (e.g. `openssl rand -base64 32`)');
    }
  } else if (config.get<string>('NODE_ENV') === 'production') {
    errors.push('DATA_ENCRYPTION_KEY is required in production (32 bytes, base64)');
  } else if (jwtSecret.length >= 32) {
    dataEncryptionKey = Buffer.from(hkdfSync('sha256', jwtSecret, '', 'vuelos-data-encryption', 32));
  }

  const booking: BookingConfig = {
    webhookUrl: config.get<string>('BOOKING_WEBHOOK_URL', '').trim(),
    webhookSecret: config.get<string>('BOOKING_WEBHOOK_SECRET', '').trim(),
    stockHttpUrl: config.get<string>('BOOKING_STOCK_URL', '').trim(),
    stockApiKey: config.get<string>('BOOKING_STOCK_API_KEY', '').trim(),
    pagosApiKey: config.get<string>('BOOKING_PAGOS_API_KEY', '').trim(),
  };
  // A placeholder such as http://<IP-Tailscale>:<puerto>/... is "not configured yet", not an error.
  if (booking.webhookUrl.includes('<')) booking.webhookUrl = '';
  if (booking.webhookUrl && booking.webhookSecret.length < 16) errors.push('BOOKING_WEBHOOK_SECRET must have at least 16 characters when BOOKING_WEBHOOK_URL is set');
  if (booking.stockHttpUrl && !/^https?:\/\/[^\s]+$/.test(booking.stockHttpUrl)) errors.push('BOOKING_STOCK_URL must be an http(s) URL');
  const stockPush: StockPushConfig = {
    horizonDays: parseNumber(config, 'STOCK_PUSH_HORIZON_DAYS', '14', errors, (v) => isPositiveInt(v) && v <= 45, 'an integer in 1..45'),
    fullResyncMinutes: parseNumber(config, 'STOCK_PUSH_FULL_RESYNC_MINUTES', '60', errors, (v) => isPositiveInt(v) && v <= 1440, 'an integer in 1..1440'),
  };

  const outboxFeedDelayMs = parseNumber(config, 'OUTBOX_FEED_DELAY_MS', '2000', errors, (v) => Number.isInteger(v) && v >= 0 && v <= 60_000, 'an integer in 0..60000');

  // Which part of the platform this process runs (common/service-role.ts); unset = the monolith.
  try {
    parseServiceRole(config.get<string>('SERVICE_ROLE', ''));
  } catch (error) {
    errors.push(error instanceof Error ? error.message : String(error));
  }

  if (errors.length > 0) {
    throw new Error(`Invalid Vuelos configuration:\n - ${errors.join('\n - ')}`);
  }

  return {
    taxRate,
    currency,
    offerTtlMinutes,
    holdTtlMinutes,
    maxOfferCombinations,
    maxPassengersPerOrder,
    jwtSecret,
    jwtTtlSeconds,
    dataEncryptionKey,
    postSale,
    webhooks,
    integraciones,
    nodeId: config.get<string>('NODE_ID', 'NODE_VUE_RAM_ALLIANCE'),
    nodeSource: config.get<string>('NODE_SOURCE', '/aerolineas/ram-alliance/vuelos'),
    stockGrpcUrl: config.get<string>('GRPC_STOCK_URL', ''),
    stockPush,
    booking,
    outboxFeedDelayMs,
    chaos,
  };
}
