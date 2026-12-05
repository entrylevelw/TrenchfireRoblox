local Path = {}
Path.__index = Path

function Path.new(points: { Vector3 })
	local cumulative = { 0 }
	for i = 2, #points do
		cumulative[i] = cumulative[i - 1] + (points[i] - points[i - 1]).Magnitude
	end
	return setmetatable({ points = points, cumulative = cumulative, length = cumulative[#points] }, Path)
end

function Path.positionAt(self, distance: number): Vector3
	distance = math.clamp(distance, 0, self.length)
	local points, cumulative = self.points, self.cumulative
	for i = 2, #points do
		if distance <= cumulative[i] then
			local seg = cumulative[i] - cumulative[i - 1]
			local t = seg > 0 and (distance - cumulative[i - 1]) / seg or 0
			return points[i - 1]:Lerp(points[i], t)
		end
	end
	return points[#points]
end

return Path
