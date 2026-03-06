# Price Scraping Infrastructure

## Pipeline
1. URL normalization + platform adapter detection.
2. Job enqueue with priority (tracked count, volatility, recent drop).
3. Playwright worker fetches listing data.
4. Parser extracts price metadata.
5. Write to `price_history` and update latest price cache.
6. Emit `price.updated` event.

## Worker pools
- **Realtime pool**: products with many watchers and flash sale risk.
- **Standard pool**: regular refresh (2-6h cadence).
- **Long-tail pool**: low-demand products (daily refresh).

## Anti-blocking controls
- Proxy rotation per domain.
- Concurrency caps per platform.
- Randomized delay windows.
- Automated selector fallback versions.
- Circuit-breaker per platform if failure rates spike.

## Data quality checks
- Price jump sanity checks.
- Duplicate-observation filtering.
- Currency normalization.
- Retry with alternate parser profile.
