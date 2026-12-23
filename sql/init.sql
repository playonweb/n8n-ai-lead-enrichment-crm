CREATE TABLE IF NOT EXISTS enriched_leads (
  id BIGSERIAL PRIMARY KEY,
  dedup_key TEXT UNIQUE NOT NULL,
  full_name TEXT NOT NULL,
  email TEXT NOT NULL,
  company_name TEXT,
  company_domain TEXT,
  lead_score INTEGER NOT NULL DEFAULT 0,
  icp_fit TEXT NOT NULL DEFAULT 'low',
  company_summary TEXT,
  pain_points JSONB NOT NULL DEFAULT '[]'::jsonb,
  personalized_icebreaker TEXT,
  source TEXT,
  received_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_enriched_leads_score ON enriched_leads (lead_score DESC);
CREATE INDEX IF NOT EXISTS idx_enriched_leads_icp_fit ON enriched_leads (icp_fit);
