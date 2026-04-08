DROP TABLE IF EXISTS threads;
CREATE TABLE threads (
  id TEXT PRIMARY KEY,
  rollout_path TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  source TEXT NOT NULL,
  model_provider TEXT NOT NULL,
  cwd TEXT NOT NULL,
  title TEXT NOT NULL,
  sandbox_policy TEXT NOT NULL,
  approval_mode TEXT NOT NULL,
  tokens_used INTEGER NOT NULL DEFAULT 0,
  has_user_event INTEGER NOT NULL DEFAULT 0,
  archived INTEGER NOT NULL DEFAULT 0,
  archived_at INTEGER,
  git_sha TEXT,
  git_branch TEXT,
  git_origin_url TEXT,
  cli_version TEXT NOT NULL DEFAULT '',
  first_user_message TEXT NOT NULL DEFAULT '',
  agent_nickname TEXT,
  agent_role TEXT,
  memory_mode TEXT NOT NULL DEFAULT 'enabled',
  model TEXT,
  reasoning_effort TEXT,
  agent_path TEXT
);

INSERT INTO threads (
  id, rollout_path, created_at, updated_at, source, model_provider, cwd, title,
  sandbox_policy, approval_mode, cli_version, first_user_message, model
) VALUES
(
  'session-openai-1',
  'tests/fixtures/session-a.jsonl',
  1775485000,
  1775485900,
  'vscode',
  'OpenAI',
  '/Users/demo/Developer/chess',
  'Switch Codex profile safely',
  'danger-full-access',
  'never',
  '0.118.0',
  'How do I switch to the test Codex account without losing work?',
  'gpt-5.4'
),
(
  'session-crs-1',
  'tests/fixtures/session-b.jsonl',
  1775608800,
  1775609100,
  'vscode',
  'crs',
  '/Users/demo/Developer/openclaw',
  'Repair ccswitch continuity',
  'danger-full-access',
  'never',
  '0.118.0',
  'I need to continue an older Codex thread after switching accounts.',
  'gpt-5.4'
);
