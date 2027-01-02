CREATE TABLE `scores` (
	`hash` text PRIMARY KEY NOT NULL,
	`payload` text NOT NULL,
	`waves` integer NOT NULL,
	`kills` integer NOT NULL,
	`seconds` integer NOT NULL,
	`created` integer NOT NULL
);
--> statement-breakpoint
CREATE INDEX `ranking` ON `scores` (`waves`,`kills`,`seconds`,`created`);