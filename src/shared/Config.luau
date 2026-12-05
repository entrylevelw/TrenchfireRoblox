local Config = {}

Config.StartGold = 200
Config.BaseHp = 20
Config.FirstWaveDelay = 10
Config.WaveBreak = 5

Config.Towers = {
	archer = { name = "Archers", cost = 90, range = 30, cooldown = 0.75, damage = 10 },
	knight = { name = "Knights", cost = 100, range = 18, cooldown = 0.95, damage = 26 },
	mortar = { name = "Mortar", cost = 220, range = 55, cooldown = 2.75, damage = 42, minRange = 28, splash = 10 },
}

Config.Enemies = {
	beetle = { hp = 30, speed = 20, gold = 6, damage = 1 },
	goblin = { hp = 24, speed = 28, gold = 6, damage = 1 }, -- fast and fragile
	orc = { hp = 200, speed = 15, gold = 15, damage = 2 },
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
	{ { enemy = "goblin", count = 24, interval = 0.6 }, { enemy = "orc", count = 10, interval = 1.6 } },
	{ { enemy = "orc", count = 18, interval = 1.3 }, { enemy = "beetle", count = 24, interval = 0.5 } },
	{ { enemy = "goblin", count = 26, interval = 0.5 }, { enemy = "orc", count = 20, interval = 1.2 } },
}

return Config
