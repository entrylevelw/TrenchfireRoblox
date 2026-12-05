local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Models = require(script.Parent.Models)

local EnemyService = {}
EnemyService.__index = EnemyService

function EnemyService.new(path, state)
	local folder = Instance.new("Folder")
	folder.Name = "Enemies"
	folder.Parent = workspace

	local self = setmetatable({ path = path, state = state, folder = folder, enemies = {}, nextId = 1 }, EnemyService)
	self.conn = RunService.Heartbeat:Connect(function(dt)
		self:step(dt)
	end)
	return self
end

function EnemyService.spawn(self, kind: string)
	local def = Config.Enemies[kind]
	assert(def, "unknown enemy: " .. tostring(kind))
	local model = Models.enemy(kind)
	model.Parent = self.folder
	local id = self.nextId
	self.nextId += 1
	self.enemies[id] = { id = id, def = def, model = model, hp = def.hp, distance = 0, dead = false }
	self:_place(self.enemies[id])
end

function EnemyService._place(self, enemy)
	local pos = self.path:positionAt(enemy.distance)
	local ahead = self.path:positionAt(enemy.distance + 1)
	local cf = if ahead ~= pos then CFrame.lookAt(pos, ahead) else CFrame.new(pos)
	enemy.model:PivotTo(cf)
end

-- The single exit for an enemy; the dead flag makes removal happen exactly once.
function EnemyService._remove(self, enemy)
	if enemy.dead then
		return false
	end
	enemy.dead = true
	self.enemies[enemy.id] = nil
	enemy.model:Destroy()
	return true
end

function EnemyService.step(self, dt: number)
	for _, enemy in self.enemies do
		if enemy.dead then
			continue
		end
		enemy.distance += enemy.def.speed * dt
		if enemy.distance >= self.path.length then
			if self:_remove(enemy) then
				self.state:damageBase(enemy.def.damage)
			end
		else
			self:_place(enemy)
		end
	end
end

function EnemyService.damage(self, id: number, amount: number)
	local enemy = self.enemies[id]
	if not enemy or enemy.dead then
		return
	end
	enemy.hp -= amount
	if enemy.hp <= 0 and self:_remove(enemy) then
		self.state:addGold(enemy.def.gold)
	end
end

function EnemyService.list(self)
	local out = {}
	for _, enemy in self.enemies do
		table.insert(out, { id = enemy.id, position = self.path:positionAt(enemy.distance), distance = enemy.distance })
	end
	return out
end

function EnemyService.count(self): number
	local n = 0
	for _ in self.enemies do
		n += 1
	end
	return n
end

function EnemyService.destroy(self)
	self.conn:Disconnect()
	self.folder:Destroy()
	table.clear(self.enemies)
end

return EnemyService
