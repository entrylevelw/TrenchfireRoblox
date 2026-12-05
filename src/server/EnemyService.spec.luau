local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Path = require(ReplicatedStorage.Shared.Path)
local GameState = require(script.Parent.GameState)
local EnemyService = require(script.Parent.EnemyService)

return function()
	local path = Path.new({ Vector3.new(0, 0, 0), Vector3.new(100, 0, 0) })
	local state = GameState.new()
	local svc = EnemyService.new(path, state)

	svc:spawn("beetle")
	svc:step(1)
	local e = svc:list()[1]
	assert(e.distance == Config.Enemies.beetle.speed and e.position.X == e.distance, "advances by speed * dt")

	svc:step(10)
	assert(svc:count() == 0 and state:getBaseHp() == Config.BaseHp - 1, "beetle reaching end costs 1 hp")

	svc:spawn("orc")
	svc:step(100)
	assert(state:getBaseHp() == Config.BaseHp - 3, "orc costs 2 hp")

	-- dies one frame before the end: no base damage, gold once
	local gold = state:getGold()
	svc:spawn("beetle")
	svc:step(3.9)
	local id = svc:list()[1].id
	svc:damage(id, 1000)
	svc:damage(id, 1000)
	svc:step(1)
	assert(svc:count() == 0, "removed")
	assert(state:getBaseHp() == Config.BaseHp - 3, "no base damage after death")
	assert(state:getGold() == gold + Config.Enemies.beetle.gold, "gold awarded once")

	svc:damage(9999, 5) -- unknown id is ignored

	svc:destroy()
	state.folder:Destroy()
end
