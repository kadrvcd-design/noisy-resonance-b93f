-- Review existing D1 schema before applying this migration.
CREATE TABLE sources (
 id INTEGER PRIMARY KEY,
 name TEXT NOT NULL,
 base_url TEXT NOT NULL,
 fetch_type TEXT NOT NULL CHECK(fetch_type IN ('rss','html','api')),
 active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0,1)),
 last_success_at TEXT,
 last_error TEXT
);
CREATE TABLE jobs (
 id INTEGER PRIMARY KEY,
 source_id INTEGER NOT NULL REFERENCES sources(id),
 title TEXT NOT NULL,
 employer TEXT,
 wilaya TEXT,
 sector TEXT CHECK(sector IN ('عام','خاص')),
 category TEXT,
 description TEXT,
 requirements TEXT,
 published_at TEXT,
 deadline TEXT,
 source_url TEXT NOT NULL,
 content_hash TEXT NOT NULL UNIQUE,
 status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','approved','rejected','expired')),
 fetched_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 reviewed_at TEXT
);
CREATE INDEX idx_jobs_public ON jobs(status,wilaya,sector,deadline);
CREATE INDEX idx_jobs_source ON jobs(source_id);
