-- SBDE Core Schema (PostgreSQL)

CREATE TABLE users (
  id BIGSERIAL PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(32) UNIQUE,
  name VARCHAR(120),
  locale VARCHAR(12) DEFAULT 'en-IN',
  timezone VARCHAR(64) DEFAULT 'Asia/Kolkata',
  plan VARCHAR(32) DEFAULT 'free',
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE products (
  id BIGSERIAL PRIMARY KEY,
  canonical_product_key TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  brand VARCHAR(120),
  category VARCHAR(120),
  image_url TEXT,
  metadata JSONB DEFAULT '{}'::JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE product_listings (
  id BIGSERIAL PRIMARY KEY,
  product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  platform VARCHAR(64) NOT NULL,
  external_sku VARCHAR(255),
  product_url TEXT NOT NULL,
  seller_name VARCHAR(255),
  currency VARCHAR(8) DEFAULT 'INR',
  is_active BOOLEAN DEFAULT TRUE,
  UNIQUE(platform, external_sku),
  UNIQUE(platform, product_url)
);

CREATE TABLE tracked_products (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  product_listing_id BIGINT NOT NULL REFERENCES product_listings(id) ON DELETE CASCADE,
  target_price NUMERIC(12,2),
  notify_price_drop BOOLEAN DEFAULT TRUE,
  notify_recommendation_change BOOLEAN DEFAULT TRUE,
  notify_flash_sale BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, product_listing_id)
);

CREATE TABLE price_history (
  id BIGSERIAL,
  product_listing_id BIGINT NOT NULL REFERENCES product_listings(id) ON DELETE CASCADE,
  observed_at TIMESTAMPTZ NOT NULL,
  current_price NUMERIC(12,2) NOT NULL,
  list_price NUMERIC(12,2),
  discount_pct NUMERIC(6,2),
  coupon_text TEXT,
  coupon_value NUMERIC(12,2),
  stock_status VARCHAR(64),
  scrape_source VARCHAR(64) DEFAULT 'playwright',
  PRIMARY KEY (id, observed_at)
) PARTITION BY RANGE (observed_at);

CREATE TABLE recommendations (
  id BIGSERIAL PRIMARY KEY,
  product_listing_id BIGINT NOT NULL REFERENCES product_listings(id) ON DELETE CASCADE,
  recommendation VARCHAR(32) NOT NULL,
  confidence NUMERIC(5,2) NOT NULL,
  rationale JSONB NOT NULL,
  expected_next_drop_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE notifications (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  product_listing_id BIGINT REFERENCES product_listings(id) ON DELETE SET NULL,
  channel VARCHAR(32) NOT NULL,
  type VARCHAR(64) NOT NULL,
  payload JSONB NOT NULL,
  status VARCHAR(32) DEFAULT 'queued',
  sent_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE deal_trends (
  id BIGSERIAL PRIMARY KEY,
  product_listing_id BIGINT NOT NULL REFERENCES product_listings(id) ON DELETE CASCADE,
  trend_date DATE NOT NULL,
  watcher_count INT DEFAULT 0,
  price_drop_velocity NUMERIC(8,2) DEFAULT 0,
  purchase_intent_score NUMERIC(8,2) DEFAULT 0,
  trend_score NUMERIC(8,2) NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(product_listing_id, trend_date)
);

CREATE TABLE affiliate_clicks (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
  product_listing_id BIGINT REFERENCES product_listings(id) ON DELETE SET NULL,
  source VARCHAR(64) NOT NULL,
  campaign VARCHAR(128),
  click_ref VARCHAR(128) UNIQUE,
  converted BOOLEAN DEFAULT FALSE,
  conversion_value NUMERIC(12,2),
  clicked_at TIMESTAMPTZ DEFAULT NOW(),
  converted_at TIMESTAMPTZ
);

CREATE INDEX idx_price_history_listing_time ON price_history (product_listing_id, observed_at DESC);
CREATE INDEX idx_tracked_products_user ON tracked_products (user_id);
CREATE INDEX idx_notifications_user_status ON notifications (user_id, status, created_at DESC);
CREATE INDEX idx_deal_trends_date_score ON deal_trends (trend_date DESC, trend_score DESC);
