local Config = {}

Config.StartGold = 200
Config.BaseHp = 20
Config.FirstWaveDelay = 10
Config.WaveBreak = 5

Config.Towers = {
	archer = { name = "Archers", cost = 90, range = 30, cooldown = 0.8, damage = 8 },
	knight = { name = "Knights", cost = 100, range = 16, cooldown = 1.0, damage = 22 },
	mortar = { name = "Mortar", cost = 220, range = 55, cooldown = 3.0, damage = 40, minRange = 28, splash = 10 },
}

Config.Enemies = {
	beetle = { hp = 34, speed = 25, gold = 5, damage = 1 },
	goblin = { hp = 34, speed = 25, gold = 5, damage = 1 },
	orc = { hp = 120, speed = 18, gold = 12, damage = 2 },
}

-- Each wave is a list of groups: {enemy, count, interval seconds between spawns}.
Config.Waves = {
	{ { enemy = "beetle", count = 6, interval = 1.5 } },
	{ { enemy = "beetle", count = 8, interval = 1.4 } },
	{ { enemy = "beetle", count = 6, interval = 1.2 }, { enemy = "goblin", count = 4, interval = 1.2 } },
	{ { enemy = "goblin", count = 10, interval = 1.1 } },
	{ { enemy = "beetle", count = 8, interval = 1.0 }, { enemy = "orc", count = 2, interval = 3 } },
	{ { enemy = "goblin", count = 10, interval = 1.0 }, { enemy = "orc", count = 3, interval = 3 } },
	{ { enemy = "beetle", count = 12, interval = 0.9 }, { enemy = "orc", count = 4, interval = 2.5 } },
	{ { enemy = "goblin", count = 14, interval = 0.8 }, { enemy = "orc", count = 5, interval = 2.5 } },
	{ { enemy = "orc", count = 8, interval = 2 }, { enemy = "beetle", count = 12, interval = 0.8 } },
	{ { enemy = "goblin", count = 14, interval = 0.8 }, { enemy = "orc", count = 10, interval = 2 } },
}

return Config
