// Fixed public categories only. No player-controlled SQL identifiers.
export const categories={
 kills:{label:'Kills',path:'kills'},
 headshots:{label:'Headshots',path:'headshots'},
 wavesLasted:{label:'Waves lasted',path:'wavesLasted'},
 totalTimeSeconds:{label:'Total survival time',path:'totalTimeSeconds'},
 briefcasesExtracted:{label:'Briefcases extracted',path:'briefcasesExtracted'},
 stepsTaken:{label:'Steps taken',path:'stepsTaken'},
 xpEarned:{label:'Total XP',path:'xpEarned'},
 shotsHit:{label:'Shots hit',path:'shotsHit'},
 shotsFired:{label:'Shots fired',path:'shotsFired'},
 accuracyPct:{label:'Accuracy',path:'accuracyPct',minShots:10},
 damageDealt:{label:'Damage dealt',path:'damageDealt'},
 hitsTaken:{label:'Hits taken',path:'hitsTaken'},
 healsUsed:{label:'Heals used',path:'healsUsed'},
 ammoPickedUp:{label:'Ammo picked up',path:'ammoPickedUp'},
 m4Shots:{label:'M4 shots',path:'weaponUsage.M4.shots'},
 m4Kills:{label:'M4 kills',path:'weaponUsage.M4.kills'},
 glockShots:{label:'Glock shots',path:'weaponUsage.Glock.shots'},
 glockKills:{label:'Glock kills',path:'weaponUsage.Glock.kills'},
 knifeShots:{label:'Knife slashes',path:'weaponUsage.Knife.shots'},
 knifeKills:{label:'Knife kills',path:'weaponUsage.Knife.kills'}
}
