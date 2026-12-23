CREATE TABLE action_ips (post_id TEXT NOT NULL REFERENCES posts(id) ON DELETE CASCADE, kind TEXT NOT NULL, user_id TEXT NOT NULL, ip TEXT NOT NULL, PRIMARY KEY(post_id,kind,user_id));
CREATE INDEX action_ips_ip ON action_ips(post_id,kind,ip);
ALTER TABLE post_moderation ADD COLUMN exempt INTEGER NOT NULL DEFAULT 0;
CREATE TABLE cloud_configs (user_id TEXT PRIMARY KEY, key_hash TEXT NOT NULL, data TEXT NOT NULL, size INTEGER NOT NULL, options INTEGER NOT NULL DEFAULT 0, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL);
CREATE TABLE cloud_recover (nonce_hash TEXT PRIMARY KEY, user_id TEXT NOT NULL, phrase TEXT NOT NULL, expires INTEGER NOT NULL);
