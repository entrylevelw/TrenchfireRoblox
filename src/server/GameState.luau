local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local GameState = {}
GameState.__index = GameState

export type Phase = "waiting" | "wave" | "won" | "lost"

function GameState.new()
	local folder = ReplicatedStorage:FindFirstChild("GameState")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "GameState"
		folder.Parent = ReplicatedStorage
	end
	local self = setmetatable({ folder = folder, gold = Config.StartGold, baseHp = Config.BaseHp, phase = "waiting" }, GameState)
	folder:SetAttribute("Gold", self.gold)
	folder:SetAttribute("BaseHp", self.baseHp)
	folder:SetAttribute("Phase", self.phase)
	folder:SetAttribute("Wave", 0)
	return self
end

function GameState.getGold(self): number
	return self.gold
end

function GameState.getBaseHp(self): number
	return self.baseHp
end

function GameState.getPhase(self): Phase
	return self.phase
end

function GameState.setWave(self, n: number)
	self.folder:SetAttribute("Wave", n)
end

function GameState.addGold(self, n: number)
	self.gold += n
	self.folder:SetAttribute("Gold", self.gold)
end

-- No yield between check and deduct, so same-frame callers cannot both pass.
function GameState.spend(self, n: number): boolean
	if n > self.gold then
		return false
	end
	self.gold -= n
	self.folder:SetAttribute("Gold", self.gold)
	return true
end

function GameState.setPhase(self, p: Phase)
	if self.phase == "won" or self.phase == "lost" then
		return
	end
	self.phase = p
	self.folder:SetAttribute("Phase", p)
end

function GameState.damageBase(self, n: number)
	if self.phase == "won" or self.phase == "lost" then
		return
	end
	self.baseHp = math.max(0, self.baseHp - n)
	self.folder:SetAttribute("BaseHp", self.baseHp)
	if self.baseHp == 0 then
		self:setPhase("lost")
	end
end

return GameState
