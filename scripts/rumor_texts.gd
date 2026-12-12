class_name RumorTexts
extends RefCounted















const HINTS:= {
	"gear": [
		"rumor.hints.gear.0",
		"rumor.hints.gear.1",
		"rumor.hints.gear.2",
		"rumor.hints.gear.3",
	],
	"way": [
		"rumor.hints.way.0",
		"rumor.hints.way.1",
		"rumor.hints.way.2",
		"rumor.hints.way.3",
	],
	"supply": [
		"rumor.hints.supply.0",
		"rumor.hints.supply.1",
		"rumor.hints.supply.2",
		"rumor.hints.supply.3",
	],
	"fitting": [
		"rumor.hints.fitting.0",
		"rumor.hints.fitting.1",
		"rumor.hints.fitting.2",
		"rumor.hints.fitting.3",
	],
	"gold": [
		"rumor.hints.gold.0",
		"rumor.hints.gold.1",
		"rumor.hints.gold.2",
		"rumor.hints.gold.3",
	],
	"heal": [
		"rumor.hints.heal.0",
		"rumor.hints.heal.1",
		"rumor.hints.heal.2",
		"rumor.hints.heal.3",
	],
	"merit": [
		"rumor.hints.merit.0",
		"rumor.hints.merit.1",
		"rumor.hints.merit.2",
		"rumor.hints.merit.3",
	],
	"recruit": [
		"rumor.hints.recruit.0",
		"rumor.hints.recruit.1",
		"rumor.hints.recruit.2",
		"rumor.hints.recruit.3",
	],
	"power": [
		"rumor.hints.power.0",
		"rumor.hints.power.1",
		"rumor.hints.power.2",
		"rumor.hints.power.3",
	],
	"fight": [
		"rumor.hints.fight.0",
		"rumor.hints.fight.1",
		"rumor.hints.fight.2",
		"rumor.hints.fight.3",
	],

	"trouble": [
		"rumor.hints.trouble.0",
		"rumor.hints.trouble.1",
		"rumor.hints.trouble.2",
		"rumor.hints.trouble.3",
	],

	"chain": [
		"rumor.hints.chain.0",
		"rumor.hints.chain.1",
		"rumor.hints.chain.2",
		"rumor.hints.chain.3",
	],
}

const JACKPOT_PREFIX:= "rumor.jackpot_prefix"

const ALSO:= "rumor.also"
const KIND_NOUNS:= {
	"gear": "rumor.kind_nouns.gear", "supply": "rumor.kind_nouns.supply", "fitting": "rumor.kind_nouns.fitting", "gold": "rumor.kind_nouns.gold", "heal": "rumor.kind_nouns.heal", "merit": "rumor.kind_nouns.merit",
	"recruit": "rumor.kind_nouns.recruit", "power": "rumor.kind_nouns.power", "fight": "rumor.kind_nouns.fight", "trouble": "rumor.kind_nouns.trouble", "chain": "rumor.kind_nouns.chain", "way": "rumor.kind_nouns.way",
}

const SIDE_LEFT:= "rumor.side_left"
const SIDE_RIGHT:= "rumor.side_right"

const BRIDGES:= [
	"rumor.bridges.0",
	"rumor.bridges.1",
	"rumor.bridges.2",
	"rumor.bridges.3",
]




const FALLBACK:= {
	"boss": [
		"rumor.fallback.boss.0",
		"rumor.fallback.boss.1",
		"rumor.fallback.boss.2",
		"rumor.fallback.boss.3",
	],
	"elite": [
		"rumor.fallback.elite.0",
		"rumor.fallback.elite.1",
		"rumor.fallback.elite.2",
		"rumor.fallback.elite.3",
	],
	"town": [
		"rumor.fallback.town.0",
		"rumor.fallback.town.1",
		"rumor.fallback.town.2",
		"rumor.fallback.town.3",
	],
	"armor": [
		"rumor.fallback.armor.0",
		"rumor.fallback.armor.1",
	],
	"sturdy": [
		"rumor.fallback.sturdy.0",
		"rumor.fallback.sturdy.1",
	],
	"windup": [
		"rumor.fallback.windup.0",
		"rumor.fallback.windup.1",
	],
	"plain": [
		"rumor.fallback.plain.0",
		"rumor.fallback.plain.1",
		"rumor.fallback.plain.2",
		"rumor.fallback.plain.3",
	],
}






const WORLD:= {

	"life": [
		"rumor.world.life.0",
		"rumor.world.life.1",
		"rumor.world.life.2",
		"rumor.world.life.3",
		"rumor.world.life.4",
		"rumor.world.life.5",
		"rumor.world.life.6",
		"rumor.world.life.7",
		"rumor.world.life.8",
		"rumor.world.life.9",
		"rumor.world.life.10",
		"rumor.world.life.11",
	],

	"lords": [
		"rumor.world.lords.0",
		"rumor.world.lords.1",
		"rumor.world.lords.2",
		"rumor.world.lords.3",
		"rumor.world.lords.4",
		"rumor.world.lords.5",
		"rumor.world.lords.6",
		"rumor.world.lords.7",
		"rumor.world.lords.8",
		"rumor.world.lords.9",
		"rumor.world.lords.10",
		"rumor.world.lords.11",
	],

	"mercs": [
		"rumor.world.mercs.0",
		"rumor.world.mercs.1",
		"rumor.world.mercs.2",
		"rumor.world.mercs.3",
		"rumor.world.mercs.4",
		"rumor.world.mercs.5",
		"rumor.world.mercs.6",
		"rumor.world.mercs.7",
		"rumor.world.mercs.8",
		"rumor.world.mercs.9",
		"rumor.world.mercs.10",
	],

	"lore": [
		"rumor.world.lore.0",
		"rumor.world.lore.1",
		"rumor.world.lore.2",
		"rumor.world.lore.3",
		"rumor.world.lore.4",
		"rumor.world.lore.5",
		"rumor.world.lore.6",
		"rumor.world.lore.7",
		"rumor.world.lore.8",
		"rumor.world.lore.9",
		"rumor.world.lore.10",
		"rumor.world.lore.11",

		"rumor.world.lore.12",
		"rumor.world.lore.13",
		"rumor.world.lore.14",
		"rumor.world.lore.15",
		"rumor.world.lore.16",
	],

	"omen": [
		"rumor.world.omen.0",
		"rumor.world.omen.1",
		"rumor.world.omen.2",
		"rumor.world.omen.3",
		"rumor.world.omen.4",
		"rumor.world.omen.5",
		"rumor.world.omen.6",
		"rumor.world.omen.7",
		"rumor.world.omen.8",
	],

	"serpent": [
		"rumor.world.serpent.0",
		"rumor.world.serpent.1",
		"rumor.world.serpent.2",
		"rumor.world.serpent.3",
		"rumor.world.serpent.4",
		"rumor.world.serpent.5",
		"rumor.world.serpent.6",
		"rumor.world.serpent.7",
		"rumor.world.serpent.8",
	],
}


const FACTIONS:= {
	"bandit": [
		"rumor.factions.bandit.0",
		"rumor.factions.bandit.1",
		"rumor.factions.bandit.2",
	],
	"beast": [
		"rumor.factions.beast.0",
		"rumor.factions.beast.1",
		"rumor.factions.beast.2",
		"rumor.factions.beast.3",
		"rumor.factions.beast.4",
	],
	"greenskin": [
		"rumor.factions.greenskin.0",
		"rumor.factions.greenskin.1",
		"rumor.factions.greenskin.2",
	],
	"undead": [
		"rumor.factions.undead.0",
		"rumor.factions.undead.1",
		"rumor.factions.undead.2",

		"rumor.factions.undead.3",
	],
	"north": [
		"rumor.factions.north.0",
		"rumor.factions.north.1",
		"rumor.factions.north.2",
	],
	"cult": [
		"rumor.factions.cult.0",
		"rumor.factions.cult.1",
		"rumor.factions.cult.2",
	],
}


const CALAMITIES:= {
	"black_banner": [
		"rumor.calamities.black_banner.0",
		"rumor.calamities.black_banner.1",
		"rumor.calamities.black_banner.2",
	],
	"green_tide": [
		"rumor.calamities.green_tide.0",
		"rumor.calamities.green_tide.1",
		"rumor.calamities.green_tide.2",
	],
	"dead_march": [
		"rumor.calamities.dead_march.0",
		"rumor.calamities.dead_march.1",
		"rumor.calamities.dead_march.2",
	],
	"dragon": [
		"rumor.calamities.dragon.0",
		"rumor.calamities.dragon.1",
		"rumor.calamities.dragon.2",
	],
}


const LAYERS:= [
	[
		"rumor.layers.0.0",
		"rumor.layers.0.1",
		"rumor.layers.0.2",
	],
	[
		"rumor.layers.1.0",
		"rumor.layers.1.1",
		"rumor.layers.1.2",
	],
	[
		"rumor.layers.2.0",
		"rumor.layers.2.1",
		"rumor.layers.2.2",
	],
	[
		"rumor.layers.3.0",
		"rumor.layers.3.1",
		"rumor.layers.3.2",
		"rumor.layers.3.3",
	],
]


const NOTABLES:= {
	"siegbert": ["rumor.notables.siegbert.0"],
	"ottmar": ["rumor.notables.ottmar.0"],
	"heinz": [
		"rumor.notables.heinz.0",
		"rumor.notables.heinz.1",
	],
	"ilse": ["rumor.notables.ilse.0"],
	"gunhild": ["rumor.notables.gunhild.0"],
	"wenzel": ["rumor.notables.wenzel.0"],
	"lutz": ["rumor.notables.lutz.0"],
	"foundling": ["rumor.notables.foundling.0"],

	"ekkehard": ["rumor.notables.ekkehard.0"],
	"margarete": ["rumor.notables.margarete.0"],
	"bruno": ["rumor.notables.bruno.0"],
	"joachim": ["rumor.notables.joachim.0"],
	"anselm": ["rumor.notables.anselm.0"],
	"dorothea": ["rumor.notables.dorothea.0"],
	"reinhard": ["rumor.notables.reinhard.0"],
	"glick": ["rumor.notables.glick.0"],

	"gottfried": ["rumor.notables.gottfried.0"],
}








const DEEDS_NOW:= {
	"one_blow": [
		"rumor.deeds_now.one_blow.0",
		"rumor.deeds_now.one_blow.1",
		"rumor.deeds_now.one_blow.2",
	],
	"big_kill": [
		"rumor.deeds_now.big_kill.0",
		"rumor.deeds_now.big_kill.1",
		"rumor.deeds_now.big_kill.2",
	],
	"streak": [
		"rumor.deeds_now.streak.0",
		"rumor.deeds_now.streak.1",
		"rumor.deeds_now.streak.2",
	],
	"last_stand": [
		"rumor.deeds_now.last_stand.0",
		"rumor.deeds_now.last_stand.1",
		"rumor.deeds_now.last_stand.2",
	],
	"hairline": [
		"rumor.deeds_now.hairline.0",
		"rumor.deeds_now.hairline.1",
		"rumor.deeds_now.hairline.2",
	],
	"flawless": [
		"rumor.deeds_now.flawless.0",
		"rumor.deeds_now.flawless.1",
		"rumor.deeds_now.flawless.2",
	],
	"duel_won": [
		"rumor.deeds_now.duel_won.0",
		"rumor.deeds_now.duel_won.1",
		"rumor.deeds_now.duel_won.2",
	],
	"collector": [
		"rumor.deeds_now.collector.0",
		"rumor.deeds_now.collector.1",
		"rumor.deeds_now.collector.2",
	],
	"epithet": [
		"rumor.deeds_now.epithet.0",
		"rumor.deeds_now.epithet.1",
		"rumor.deeds_now.epithet.2",
	],
	"boss_kill": [
		"rumor.deeds_now.boss_kill.0",
		"rumor.deeds_now.boss_kill.1",
		"rumor.deeds_now.boss_kill.2",
	],
	"fallen": [
		"rumor.deeds_now.fallen.0",
		"rumor.deeds_now.fallen.1",
		"rumor.deeds_now.fallen.2",
	],
}


const DEEDS_PAST:= {
	"one_blow": [
		"rumor.deeds_past.one_blow.0",
		"rumor.deeds_past.one_blow.1",
		"rumor.deeds_past.one_blow.2",
	],
	"big_kill": [
		"rumor.deeds_past.big_kill.0",
		"rumor.deeds_past.big_kill.1",
		"rumor.deeds_past.big_kill.2",
	],
	"streak": [
		"rumor.deeds_past.streak.0",
		"rumor.deeds_past.streak.1",
		"rumor.deeds_past.streak.2",
	],
	"last_stand": [
		"rumor.deeds_past.last_stand.0",
		"rumor.deeds_past.last_stand.1",
		"rumor.deeds_past.last_stand.2",
	],
	"hairline": [
		"rumor.deeds_past.hairline.0",
		"rumor.deeds_past.hairline.1",
		"rumor.deeds_past.hairline.2",
	],
	"flawless": [
		"rumor.deeds_past.flawless.0",
		"rumor.deeds_past.flawless.1",
		"rumor.deeds_past.flawless.2",
	],
	"duel_won": [
		"rumor.deeds_past.duel_won.0",
		"rumor.deeds_past.duel_won.1",
		"rumor.deeds_past.duel_won.2",
	],
	"collector": [
		"rumor.deeds_past.collector.0",
		"rumor.deeds_past.collector.1",
		"rumor.deeds_past.collector.2",
	],
	"epithet": [
		"rumor.deeds_past.epithet.0",
		"rumor.deeds_past.epithet.1",
		"rumor.deeds_past.epithet.2",
	],
	"boss_kill": [
		"rumor.deeds_past.boss_kill.0",
		"rumor.deeds_past.boss_kill.1",
		"rumor.deeds_past.boss_kill.2",
	],
	"fallen": [
		"rumor.deeds_past.fallen.0",
		"rumor.deeds_past.fallen.1",
		"rumor.deeds_past.fallen.2",
	],
}

const PAST_ENDS:= {
	"cleared": ["rumor.past_ends.cleared.0", "rumor.past_ends.cleared.1"],
	"wiped": ["rumor.past_ends.wiped.0", "rumor.past_ends.wiped.1"],
	"abandoned": ["rumor.past_ends.abandoned.0", "rumor.past_ends.abandoned.1"],
}


const GROUP_NAMES:= {
	"life": "rumor.group_names.life", "lords": "rumor.group_names.lords", "mercs": "rumor.group_names.mercs", "lore": "rumor.group_names.lore", "faction": "rumor.group_names.faction",
	"calamity": "rumor.group_names.calamity", "layer": "rumor.group_names.layer", "omen": "rumor.group_names.omen", "serpent": "rumor.group_names.serpent", "notable": "rumor.group_names.notable", "band": "rumor.group_names.band",
}
