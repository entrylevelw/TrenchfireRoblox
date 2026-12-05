local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Path = require(ReplicatedStorage.Shared.Path)
local Models = require(script.Parent.Models)

local MapBuilder = {}

local PATH_Y = 0.2
local WAYPOINTS = {
	Vector3.new(-70, PATH_Y, -60),
	Vector3.new(-70, PATH_Y, -15),
	Vector3.new(-25, PATH_Y, -15),
	Vector3.new(-25, PATH_Y, -60),
	Vector3.new(25, PATH_Y, -60),
	Vector3.new(25, PATH_Y, 15),
	Vector3.new(-25, PATH_Y, 15),
	Vector3.new(-25, PATH_Y, 60),
	Vector3.new(70, PATH_Y, 60),
}
-- Each slot sits ~12 studs from two path legs so a knight (range 16) covers both.
local SLOT_POSITIONS = {
	Vector2.new(-37, -27),
	Vector2.new(-59, -27),
	Vector2.new(13, -48),
	Vector2.new(-12, -48),
	Vector2.new(36, 5),
	Vector2.new(-14, 28),
	Vector2.new(-12, 48),
	Vector2.new(-47, -3),
}

local function block(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.Locked = true
	p.Parent = parent
	return p
end

function MapBuilder.build()
	local old = workspace:FindFirstChild("Map")
	if old then
		old:Destroy()
	end
	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate then
		baseplate:Destroy()
	end

	local map = Instance.new("Folder")
	map.Name = "Map"
	map.Parent = workspace

	block(map, "Ground", Vector3.new(200, 2, 200), CFrame.new(0, -1, 0), Color3.fromRGB(95, 160, 80))

	local pathFolder = Instance.new("Folder")
	pathFolder.Name = "Path"
	pathFolder.Parent = map
	local tan = Color3.fromRGB(205, 175, 125)
	for i, point in WAYPOINTS do
		block(pathFolder, tostring(i), Vector3.new(8, 0.4, 8), CFrame.new(point), tan)
		local nextPoint = WAYPOINTS[i + 1]
		if nextPoint then
			local mid = (point + nextPoint) / 2
			local len = (nextPoint - point).Magnitude
			block(pathFolder, "Seg" .. i, Vector3.new(8, 0.4, len), CFrame.lookAt(mid, nextPoint), tan)
		end
	end

	local last = WAYPOINTS[#WAYPOINTS]
	local base = Instance.new("Model")
	base.Name = "Base"
	local keep = block(base, "Keep", Vector3.new(12, 10, 12), CFrame.new(last.X + 10, 5, last.Z), Models.Palette.stone)
	block(base, "Roof", Vector3.new(14, 2, 14), CFrame.new(last.X + 10, 11, last.Z), Models.Palette.red)
	block(base, "Flag", Vector3.new(0.6, 5, 0.6), CFrame.new(last.X + 10, 14.5, last.Z), Models.Palette.wood)
	base.PrimaryPart = keep
	base.Parent = map

	local slotsFolder = Instance.new("Folder")
	slotsFolder.Name = "Slots"
	slotsFolder.Parent = map
	local slots = {}
	for i, xz in SLOT_POSITIONS do
		local slot = block(slotsFolder, "Slot" .. i, Vector3.new(8, 0.5, 8), CFrame.new(xz.X, 0.25, xz.Y), Color3.fromRGB(80, 120, 200))
		slot.Transparency = 0.3
		CollectionService:AddTag(slot, "TowerSlot")
		table.insert(slots, slot)
	end

	return { path = Path.new(WAYPOINTS), slots = slots }
end

return MapBuilder
