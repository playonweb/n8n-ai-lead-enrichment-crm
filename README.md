# n8n AI Lead Enrichment & CRM Pipeline

Production-ready, self-hosted **n8n + PostgreSQL + OpenAI** workflow that automatically normalizes inbound leads, enriches company context from their website, scores ICP fit with strict JSON output, deduplicates records in Postgres, and notifies sales on Slack for high-fit leads.

Includes a companion **Global Error Handler** workflow so silent automation failures never drop leads.

## Business Outcome
- Eliminates manual lead research and copy-pasting into CRMs
- Filters free-mail domains (`gmail.com`, `outlook.com`) and deduplicates repeat submissions
- Surfaces high-fit leads (`lead_score >= 70`) in Slack within seconds with a personalized icebreaker
- Logs low-fit leads safely for nurture without polluting sales notifications

## Architecture

```mermaid
flowchart LR
  A["Webhook: Lead Intake"] --> B["Code: Normalize & Dedup Key"]
  B --> C["HTTP: Fetch Company Website"]
  C --> D["Code: Extract Meta & Clean HTML"]
  D --> E["OpenAI: Structured JSON Scoring"]
  E --> F{"IF: lead_score >= 70"}
  F -->|Yes| G["Postgres: Upsert Hot Lead"]
  F -->|Yes| H["Slack: Priority Sales Alert"]
  F -->|No| I["Postgres: Log Nurture Lead"]
  J["Global Error Trigger"] --> K["Slack: Failure Alert"]
```

## Quick Start

```bash
cp .env.example .env
# Edit .env with your Postgres password, encryption key, and Slack webhook URLs
docker compose up -d
```

1. Open n8n at `http://localhost:5678`.
2. Import `workflows/lead-enrichment-crm.json` and `workflows/error-handler.json`.
3. Configure your **OpenAI API** and **PostgreSQL** credentials inside n8n.
4. Set `Global Slack Error Handler` as the **Error Workflow** in `AI Lead Enrichment & CRM Pipeline` settings.
5. Activate both workflows.

## Test With Sample Webhook

```bash
curl -X POST http://localhost:5678/webhook/lead-intake \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Sarah Chen",
    "email": "sarah@acme-analytics.io",
    "company": "Acme Analytics",
    "company_url": "https://example.com",
    "role": "VP of Operations",
    "message": "We process ~400 inbound leads/week and want automated enrichment into Postgres and Slack.",
    "source": "landing_page"
  }'
```

## Example Enriched Output

```json
{
  "dedup_key": "a94f3c1e",
  "full_name": "Sarah Chen",
  "email": "sarah@acme-analytics.io",
  "company_name": "Acme Analytics",
  "lead_score": 88,
  "icp_fit": "high",
  "company_summary": "B2B analytics platform handling high-volume inbound leads requiring CRM automation.",
  "pain_points": [
    "Manual lead triage at 400+/week",
    "No automated enrichment or scoring before sales outreach"
  ],
  "personalized_icebreaker": "Saw you're handling ~400 inbound leads a week at Acme Analytics—happy to show how we automate enrichment and Slack routing."
}
```

## Repository Structure
- `workflows/lead-enrichment-crm.json` — Main lead intake, enrichment, scoring, and CRM sync workflow
- `workflows/error-handler.json` — Global n8n Error Trigger workflow for Slack alerting
- `sql/init.sql` — PostgreSQL schema with deduplication index
- `docker-compose.yml` — Self-hosted n8n + PostgreSQL stack
- `.env.example` — Environment variable template

## Tech Stack
- **n8n** (self-hosted, Docker)
- **PostgreSQL 16** (idempotent `ON CONFLICT` upserts)
- **OpenAI API** (`gpt-4o-mini` with JSON mode)
- **Slack Webhooks** (priority routing + error observability)
