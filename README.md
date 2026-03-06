# Smart Buying Decision Engine (SBDE)

SBDE is an AI-powered shopping decision platform that tells users **when and where to buy** across major ecommerce platforms.

## Modules
- Chrome Extension (Manifest V3)
- Mobile App (React Native)
- Web Dashboard (Next.js/React)
- AI Price Intelligence Engine (FastAPI + Python analytics)
- Community Deal Radar
- WhatsApp Deal Bot

## Repository Layout
- `docs/`: Architecture, product flows, scaling strategy.
- `backend/`: FastAPI microservice contracts and service skeleton.
- `backend/db/`: Database schema and partitioning/index strategy.
- `chrome-extension/`: MV3 extension structure for product capture.
- `mobile-app/docs/`: Mobile wireframes and app flow.
- `web-dashboard/docs/`: Web dashboard wireframes and UX.
- `ai-engine/`: Recommendation and trend scoring logic.
- `whatsapp-bot/`: WhatsApp bot webhook workflow.
- `infra/`: Deployment and cloud topology.

## Quick Start (Architecture Pack)
1. Read `docs/system-architecture.md`
2. Apply `backend/db/schema.sql`
3. Import `backend/openapi.yaml`
4. Implement services according to `infra/deployment-plan.md`
