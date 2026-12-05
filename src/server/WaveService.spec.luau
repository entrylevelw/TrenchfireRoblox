local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local GameState = require(script.Parent.GameState)
local WaveService = require(script.Parent.WaveService)

local function fakeEnemies(onSpawn: (() -> ())?)
	local fake = { spawns = 0 }
	function fake.spawn()
		fake.spawns += 1
		if onSpawn then
			onSpawn()
		end
	end
	function fake.count()
		return 0 -- every enemy dies instantly
	end
	return fake
end

local function config(waves)
	return { FirstWaveDelay = 0, WaveBreak = 0, Waves = waves }
end

return function()
	local twoWaves = config({
		{ { enemy = "beetle", count = 2, interval = 0 } },
		{ { enemy = "beetle", count = 1, interval = 0 } },
	})

	-- all waves cleared: won
	local state = GameState.new()
	local enemies = fakeEnemies()
	WaveService.new(enemies, state, twoWaves):start()
	assert(state:getPhase() == "won", "clearing every wave wins")
	assert(enemies.spawns == 3, "spawned every enemy")
	assert(state.folder:GetAttribute("Wave") == 2, "wave number mirrored")

	-- last enemy cleared with the base at 1 hp: still a win
	state = GameState.new()
	state:damageBase(Config.BaseHp - 1)
	assert(state:getBaseHp() == 1 and state:getPhase() ~= "lost", "setup: base at 1 hp")
	WaveService.new(fakeEnemies(), state, twoWaves):start()
	assert(state:getPhase() == "won", "win at 1 hp")

	-- base destroyed mid-wave: loss, spawning stops
	state = GameState.new()
	enemies = fakeEnemies(function()
		state:damageBase(1000)
	end)
	WaveService.new(enemies, state, twoWaves):start()
	assert(state:getPhase() == "lost", "base at 0 loses")
	assert(enemies.spawns == 1, "no spawning after loss")

	state.folder:Destroy()
end
