# SBDE System Architecture

## 1) High-level Architecture

```mermaid
flowchart LR
  U[Users] --> CE[Chrome Extension]
  U --> MA[Mobile App]
  U --> WD[Web Dashboard]
  U --> WA[WhatsApp Bot]

  CE --> AG[API Gateway]
  MA --> AG
  WD --> AG
  WA --> AG

  AG --> US[User Service]
  AG --> TS[Tracking Service]
  AG --> RS[Recommendation Service]
  AG --> NS[Notification Service]
  AG --> DS[Deal Radar Service]

  TS --> PG[(PostgreSQL)]
  TS --> R[(Redis)]
  TS --> MQ[(Kafka/SQS)]

  MQ --> SC[Scraper Orchestrator]
  SC --> WK[Playwright Workers]
  WK --> TS

  RS --> FE[Feature Store]
  RS --> ML[Model/Rules Engine]
  RS --> PG

  DS --> PG
  DS --> R

  NS --> FCM[FCM]
  NS --> SG[SendGrid]
  NS --> TG[Telegram API]
  NS --> WBA[WhatsApp Business API]
```

## 2) Service boundaries

- **API Gateway/BFF**: auth, request shaping, rate limits.
- **User Service**: profile, subscriptions, preferences.
- **Tracking Service**: add/remove products, normalize URLs, deduplicate entities.
- **Scraper Orchestrator**: schedules scraping jobs with anti-blocking policies.
- **Price Intelligence Service**: computes historical stats and volatility.
- **Recommendation Service**: Buy/Wait/Great Deal outcomes.
- **Deal Radar Service**: trending deals from product/activity signals.
- **Notification Service**: orchestrates multichannel alerts.
- **Affiliate Service**: click attribution and conversion tracking.

## 3) Scalable data model strategy

- **Product canonicalization** with `canonical_product_id` and per-platform `sku_external_id`.
- **Price history partitioning** by month and platform.
- **Hot-path caching** in Redis for latest price, recommendation, and trending feed.
- **Event-driven updates** using message queue topics:
  - `product.tracked`
  - `scrape.requested`
  - `price.updated`
  - `recommendation.updated`
  - `deal.trending.updated`
  - `notification.dispatch`

## 4) Multi-platform extensibility

Adapter interface per platform:
- URL matcher
- Extractor (name, image, seller, list price, sale price, coupon)
- Anti-bot profile
- Retry + fallback strategy

A new platform requires only registering a new adapter implementation + tests.

## 5) Resilience and anti-blocking scraping

- Rotating residential/DC proxies.
- User-agent and browser fingerprint pools.
- Human-like pacing + jitter.
- Cache-control and scrape backoff strategy.
- Fail-open with stale data tag when scraping unavailable.
- Priority queues (VIP user and fast-moving deals first).

## 6) Security and privacy

- OAuth2/JWT with rotating refresh tokens.
- PII encryption at rest and in transit.
- Signed webhooks for WhatsApp/Telegram.
- Bot abuse controls (IP/device rate limits, behavioral scoring).

## 7) Global scale blueprint

- Multi-region active-passive initially; active-active at scale.
- Read replicas near user regions.
- CDN for web and static assets.
- Localized currency, timezone-aware sale predictions, region-specific marketplace adapters.

