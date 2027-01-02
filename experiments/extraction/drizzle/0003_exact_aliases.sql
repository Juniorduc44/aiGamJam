-- Preserve legacy account keys, credential IDs, counters, payloads and hashes.
CREATE TABLE arcade_aliases (
 alias_id text PRIMARY KEY NOT NULL,
 name text COLLATE BINARY NOT NULL UNIQUE,
 user_id text NOT NULL REFERENCES players(user_id)
);
--> statement-breakpoint
CREATE INDEX arcade_alias_owner ON arcade_aliases(user_id);
--> statement-breakpoint
ALTER TABLE scores ADD alias_id text;
--> statement-breakpoint
-- Only already authenticated rows may establish an alias. Prior spelling
-- variants were signed by the same account and now get separate IDs.
INSERT INTO arcade_aliases(alias_id,name,user_id)
SELECT lower(hex(randomblob(16))),history.name,history.user_id
FROM (
 SELECT DISTINCT json_extract(s.payload,'$.name') AS name,p.user_id
 FROM scores s JOIN players p ON p.player_key=s.player_key
) history;
--> statement-breakpoint
-- A registration without a run did not historically retain its display
-- spelling: preserve its original account key as its only known spelling.
INSERT INTO arcade_aliases(alias_id,name,user_id)
SELECT lower(hex(randomblob(16))),p.player_key,p.user_id
FROM players p WHERE NOT EXISTS (SELECT 1 FROM arcade_aliases a WHERE a.user_id=p.user_id);
--> statement-breakpoint
UPDATE scores SET alias_id=(
 SELECT a.alias_id FROM arcade_aliases a JOIN players p ON p.user_id=a.user_id
 WHERE a.name=json_extract(scores.payload,'$.name') AND p.player_key=scores.player_key
) WHERE player_key IS NOT NULL;
--> statement-breakpoint
CREATE INDEX score_alias_rank ON scores(alias_id,waves,kills,seconds,created);
--> statement-breakpoint
-- Fail closed rather than silently suppress a previously ranked record,
-- or guess at an older irreversible folded-name reservation.
CREATE TABLE exact_alias_migration_guard (ok integer CHECK(ok=1));
--> statement-breakpoint
INSERT INTO exact_alias_migration_guard VALUES (
 CASE WHEN EXISTS (SELECT 1 FROM scores WHERE player_key IS NOT NULL AND alias_id IS NULL)
 OR EXISTS (SELECT 1 FROM reserved_names) THEN 0 ELSE 1 END
);
--> statement-breakpoint
DROP TABLE exact_alias_migration_guard;
--> statement-breakpoint
-- Outstanding ephemeral challenges encoded old name semantics. Retry them.
DELETE FROM challenges;
--> statement-breakpoint
-- A legacy Worker may have an already-authorized write in flight while the
-- additive migration is applied. Attach only already-migrated aliases and
-- abort new or conflicting exact-name claims (including deleted aliases).
CREATE TRIGGER legacy_score_exact_alias AFTER INSERT ON scores
WHEN NEW.alias_id IS NULL AND NEW.player_key IS NOT NULL
BEGIN
 UPDATE scores SET alias_id=(
  SELECT a.alias_id FROM arcade_aliases a JOIN players p ON p.user_id=a.user_id
  WHERE a.name=json_extract(NEW.payload,'$.name') AND p.player_key=NEW.player_key
 ) WHERE hash=NEW.hash;
 SELECT CASE WHEN (SELECT alias_id FROM scores WHERE hash=NEW.hash) IS NULL
  THEN RAISE(ABORT,'Legacy score has no matching exact-name owner') END;
END;
