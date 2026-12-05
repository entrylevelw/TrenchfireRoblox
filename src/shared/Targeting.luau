local Targeting = {}

-- Returns the index of the in-range enemy furthest along the path, or nil.
function Targeting.pick(towerPos: Vector3, range: number, minRange: number?, enemies: { { position: Vector3, distance: number } }): number?
	local best, bestDistance = nil, -math.huge
	for i, enemy in enemies do
		local d = (enemy.position - towerPos).Magnitude
		if d <= range and d >= (minRange or 0) and enemy.distance > bestDistance then
			best, bestDistance = i, enemy.distance
		end
	end
	return best
end

return Targeting
