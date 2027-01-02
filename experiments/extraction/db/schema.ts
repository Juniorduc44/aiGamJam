import {sqliteTable,text,integer,index} from 'drizzle-orm/sqlite-core'
export const scores=sqliteTable('scores',{
 hash:text('hash').primaryKey(),
 payload:text('payload').notNull(),
 waves:integer('waves').notNull(),
 kills:integer('kills').notNull(),
 seconds:integer('seconds').notNull(),
 playerKey:text('player_key'),
 gameVersion:text('game_version'),
 aliasId:text('alias_id'),
 created:integer('created').notNull()
},t=>[index('ranking').on(t.waves,t.kills,t.seconds,t.created),index('score_alias_rank').on(t.aliasId,t.waves,t.kills,t.seconds,t.created)])
export const players=sqliteTable('players',{
 playerKey:text('player_key').primaryKey(),
 userId:text('user_id').notNull().unique(),
 credential:text('credential').notNull().unique(),
 publicKey:text('public_key').notNull(),
 counter:integer('counter').notNull()
})
export const challenges=sqliteTable('challenges',{
 nonce:text('nonce').primaryKey(),
 scoreHash:text('score_hash').notNull(),
 playerKey:text('player_key').notNull(),
 kind:text('kind').notNull(),
 userId:text('user_id').notNull(),
 deadline:integer('deadline').notNull()
},t=>[index('challenge_deadline').on(t.deadline)])

export const adminAudit=sqliteTable('admin_audit',{id:text('id').primaryKey(),action:text('action').notNull(),targetHash:text('target_hash'),created:integer('created').notNull()})
export const reservedNames=sqliteTable('reserved_names',{nameHash:text('name_hash').primaryKey()})
export const resetEpochs=sqliteTable('reset_epochs',{scope:text('scope').primaryKey(),revision:integer('revision').notNull()})

export const arcadeAliases=sqliteTable('arcade_aliases',{aliasId:text('alias_id').primaryKey(),name:text('name').notNull().unique(),userId:text('user_id').notNull().references(()=>players.userId)},t=>[index('arcade_alias_owner').on(t.userId)])
