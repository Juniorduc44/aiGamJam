ALTER TABLE scores ADD game_version text;
--> statement-breakpoint
CREATE TABLE admin_audit (
 id text PRIMARY KEY NOT NULL,
 action text NOT NULL,
 target_hash text,
 created integer NOT NULL
);
--> statement-breakpoint
CREATE TABLE reserved_names (
 name_hash text PRIMARY KEY NOT NULL
);
--> statement-breakpoint
CREATE TABLE reset_epochs (
 scope text PRIMARY KEY NOT NULL,
 revision integer NOT NULL
);
