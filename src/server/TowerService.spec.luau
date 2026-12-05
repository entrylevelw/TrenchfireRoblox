local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Path = require(ReplicatedStorage.Shared.Path)
local GameState = require(script.Parent.GameState)
local EnemyService = require(script.Parent.EnemyService)
local TowerService = require(script.Parent.TowerService)

local function slot(name: string, x: number, z: number)
	local p = Instance.new("Part")
	p.Name = name
	p.Position = Vector3.new(x, 0.25, z)
	return p
end

return function()
	local path = Path.new({ Vector3.new(0, 0, 0), Vector3.new(200, 0, 0) })
	local state = GameState.new()
	local enemies = EnemyService.new(path, state)
	local slots = { slot("A", 50, 10), slot("B", 57, 40) }
	local towers = TowerService.new(slots, enemies, state)
	local gold = Config.StartGold

	-- the same slot twice: one tower, one charge
	assert(towers:place(nil, "A", "archer") == true, "first place succeeds")
	assert(towers:place(nil, "A", "archer") == false, "second place on same slot fails")
	assert(state:getGold() == gold - Config.Towers.archer.cost, "charged once")

	-- bad input is ignored without error or charge
	local before = state:getGold()
	assert(towers:place(nil, nil, "archer") == false, "nil slot")
	assert(towers:place(nil, 5, "archer") == false, "number slot")
	assert(towers:place(nil, "B", nil) == false, "nil tower id")
	assert(towers:place(nil, "B", {}) == false, "table tower id")
	assert(towers:place(nil, "B", "dragon") == false, "bogus tower id")
	assert(towers:place(nil, "Z", "archer") == false, "unknown slot")
	assert(towers:place(nil, "B", "mortar") == false, "mortar unaffordable")
	assert(state:getGold() == before, "no charge on rejected placements")

	-- archer kills a beetle in range and gold rises
	enemies:spawn("beetle")
	enemies:step(2) -- distance 50, 10 studs from slot A
	for _ = 1, 100 do
		towers:step(0.1)
	end
	assert(enemies:count() == 0, "archer killed the beetle")
	assert(state:getGold() == before + Config.Enemies.beetle.gold, "kill paid gold")

	-- mortar splash hits a neighbour of its target
	state:addGold(500)
	assert(towers:place(nil, "B", "mortar") == true, "mortar placed")
	enemies:spawn("beetle")
	enemies:step(0.24)
	enemies:spawn("beetle")
	enemies:step(2.16) -- beetles at 60 and 54, mortar at 57: both in range, 6 studs apart
	for _ = 1, 40 do
		towers:step(0.1)
	end
	assert(enemies:count() == 0, "one mortar volley killed both via splash")

	towers:destroy()
	enemies:destroy()
	state.folder:Destroy()
	local r = ReplicatedStorage:FindFirstChild("Remotes")
	if r then
		r:Destroy()
	end
end
