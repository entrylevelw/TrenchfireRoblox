local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameState = require(script.Parent.GameState)
local Config = require(ReplicatedStorage.Shared.Config)

return function()
	local s = GameState.new()
	local folder = ReplicatedStorage:FindFirstChild("GameState")
	assert(folder and folder:GetAttribute("Gold") == Config.StartGold, "gold mirrored to attribute")
	assert(folder:GetAttribute("BaseHp") == Config.BaseHp and folder:GetAttribute("Phase") == "waiting", "initial attributes")

	assert(s:spend(90) == true and s:getGold() == 110, "spend succeeds once")
	assert(folder:GetAttribute("Gold") == 110, "attribute follows gold")
	assert(s:spend(120) == false and s:getGold() == 110, "insufficient spend leaves gold unchanged")
	s:addGold(5)
	assert(s:getGold() == 115, "addGold")

	s:damageBase(Config.BaseHp)
	assert(s:getBaseHp() == 0 and s:getPhase() == "lost", "zero base hp loses")
	s:setPhase("won")
	assert(s:getPhase() == "lost", "lost is terminal")

	local w = GameState.new()
	w:setPhase("won")
	w:setPhase("wave")
	assert(w:getPhase() == "won", "won is terminal")

	folder:Destroy()
end
