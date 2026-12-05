local Targeting = require(script.Parent.Targeting)

local function e(x: number, distance: number)
	return { position = Vector3.new(x, 0, 0), distance = distance }
end

return function()
	local origin = Vector3.zero
	assert(Targeting.pick(origin, 30, nil, {}) == nil, "empty list")
	assert(Targeting.pick(origin, 30, nil, { e(5, 10), e(10, 50), e(8, 30) }) == 2, "furthest along wins")
	assert(Targeting.pick(origin, 30, nil, { e(5, 10), e(100, 99) }) == 1, "out of range ignored")
	assert(Targeting.pick(origin, 60, 28, { e(10, 99), e(40, 5) }) == 2, "inside minRange ignored")
	assert(Targeting.pick(origin, 30, 28, { e(10, 99) }) == nil, "only inside minRange gives nil")
end
