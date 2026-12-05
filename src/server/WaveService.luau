local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local WaveService = {}
WaveService.__index = WaveService

-- config is injectable so the spec can run the whole wave flow instantly.
function WaveService.new(enemies, state, config)
	return setmetatable({ enemies = enemies, state = state, config = config or Config }, WaveService)
end

function WaveService._lost(self): boolean
	return self.state:getPhase() == "lost"
end

-- Blocks (yields) until the game is won or lost.
function WaveService.start(self)
	local config = self.config
	task.wait(config.FirstWaveDelay)

	for number, groups in config.Waves do
		if self:_lost() then
			return
		end
		self.state:setWave(number)
		self.state:setPhase("wave")

		for _, group in groups do
			for _ = 1, group.count do
				if self:_lost() then
					return
				end
				self.enemies:spawn(group.enemy)
				task.wait(group.interval)
			end
		end

		while self.enemies:count() > 0 do
			if self:_lost() then
				return
			end
			task.wait(0.25)
		end

		if number < #config.Waves then
			self.state:setPhase("waiting")
			task.wait(config.WaveBreak)
		end
	end

	-- setPhase ignores this once the phase is "lost".
	self.state:setPhase("won")
end

return WaveService
