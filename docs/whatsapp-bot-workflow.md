# WhatsApp Deal Bot Workflow

## User journey
1. User sends product URL to bot.
2. Webhook validates sender and URL.
3. URL is normalized and tracked.
4. Bot responds with:
   - Product name
   - Current price
   - Lowest historical price
   - AI recommendation
5. Bot asks user to subscribe to alerts.

## Commands
- `track <url>`: track product.
- `status <url>`: latest recommendation.
- `alerts on|off`: toggle alerts.
- `digest daily|weekly`: alert cadence.

## Backend integration
- WhatsApp webhook -> Bot service -> Tracking API
- Bot service caches latest response in Redis for 5m
- Notification service dispatches WhatsApp template messages for significant updates

## Abuse prevention
- Rate limit per phone number.
- URL/domain allowlist.
- Message signing verification.
