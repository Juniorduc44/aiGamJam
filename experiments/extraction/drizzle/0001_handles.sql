CREATE TABLE `challenges` (
	`nonce` text PRIMARY KEY NOT NULL,
	`score_hash` text NOT NULL,
	`player_key` text NOT NULL,
	`kind` text NOT NULL,
	`user_id` text NOT NULL,
	`deadline` integer NOT NULL
);
--> statement-breakpoint
CREATE INDEX `challenge_deadline` ON `challenges` (`deadline`);--> statement-breakpoint
CREATE TABLE `players` (
	`player_key` text PRIMARY KEY NOT NULL,
	`user_id` text NOT NULL,
	`credential` text NOT NULL,
	`public_key` text NOT NULL,
	`counter` integer NOT NULL
);
--> statement-breakpoint
CREATE UNIQUE INDEX `players_user_id_unique` ON `players` (`user_id`);--> statement-breakpoint
CREATE UNIQUE INDEX `players_credential_unique` ON `players` (`credential`);--> statement-breakpoint
ALTER TABLE `scores` ADD `player_key` text;