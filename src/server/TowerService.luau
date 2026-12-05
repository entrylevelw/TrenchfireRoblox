local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Targeting = require(ReplicatedStorage.Shared.Targeting)
local Models = require(script.Parent.Models)

local TowerService = {}
TowerService.__index = TowerService

function TowerService.new(slots: { BasePart }, enemies, state)
	local folder = Instance.new("Folder")
	folder.Name = "Towers"
	folder.Parent = workspace

	local slotsByName = {}
	for _, slot in slots do
		slotsByName[slot.Name] = slot
	end

	local self = setmetatable({ slots = slotsByName, enemies = enemies, state = state, folder = folder, towers = {} }, TowerService)
	self.remoteConn = Remotes.get().PlaceTower.OnServerEvent:Connect(function(player, slotName, towerId)
		self:place(player, slotName, towerId)
	end)
	self.stepConn = RunService.Heartbeat:Connect(function(dt)
		self:step(dt)
	end)
	return self
end

-- Client input is untrusted: every argument is validated, and the spend happens
-- last with no yield after the checks, so two same-frame requests cannot both pass.
function TowerService.place(self, _player: Player?, slotName: unknown, towerId: unknown): boolean
	if type(slotName) ~= "string" or type(towerId) ~= "string" then
		return false
	end
	local slot = self.slots[slotName]
	local def = Config.Towers[towerId]
	if not slot or not def or self.towers[slotName] then
		return false
	end
	local phase = self.state:getPhase()
	if phase == "won" or phase == "lost" then
		return false
	end
	if not self.state:spend(def.cost) then
		return false
	end

	local model = Models.tower(towerId)
	model:PivotTo(CFrame.new(slot.Position.X, slot.Position.Y + slot.Size.Y / 2, slot.Position.Z))
	model.Parent = self.folder
	self.towers[slotName] = { def = def, position = slot.Position, model = model, cooldown = 0 }
	return true
end

function TowerService.step(self, dt: number)
	for _, tower in self.towers do
		tower.cooldown -= dt
		if tower.cooldown > 0 then
			continue
		end
		local def = tower.def
		local list = self.enemies:list()
		local index = Targeting.pick(tower.position, def.range, def.minRange, list)
		if not index then
			tower.cooldown = 0
			continue
		end
		tower.cooldown = def.cooldown
		local target = list[index]
		self.enemies:damage(target.id, def.damage)
		if def.splash then
			for _, other in list do
				if other.id ~= target.id and (other.position - target.position).Magnitude <= def.splash then
					self.enemies:damage(other.id, def.damage)
				end
			end
		end
	end
end

function TowerService.destroy(self)
	self.remoteConn:Disconnect()
	self.stepConn:Disconnect()
	self.folder:Destroy()
	table.clear(self.towers)
end

return TowerService
