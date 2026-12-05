-- Blocky models: 4-8 chunky Parts, limited palette, feet at local y = 0.
local Models = {}

local Palette = {
	stone = Color3.fromRGB(150, 150, 155),
	wood = Color3.fromRGB(120, 85, 55),
	red = Color3.fromRGB(190, 60, 55),
	green = Color3.fromRGB(80, 150, 70),
	dark = Color3.fromRGB(55, 50, 55),
	gold = Color3.fromRGB(235, 190, 70),
	blue = Color3.fromRGB(70, 110, 190),
	bone = Color3.fromRGB(235, 225, 200),
}
Models.Palette = Palette

local function add(model: Model, size: Vector3, center: Vector3, color: Color3, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Size = size
	p.Position = center
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Parent = model
	return p
end

-- Sets PrimaryPart so the model pivots at its feet (y = 0).
local function finish(model: Model, body: Part): Model
	body.PivotOffset = CFrame.new(0, -body.Position.Y, 0)
	model.PrimaryPart = body
	return model
end

local builders: { [string]: (Model) -> Part } = {}

function builders.beetle(m)
	local body = add(m, Vector3.new(3.5, 2, 4.5), Vector3.new(0, 1.4, 0), Palette.red)
	add(m, Vector3.new(2.4, 1.4, 1.6), Vector3.new(0, 1.2, -2.6), Palette.dark)
	add(m, Vector3.new(0.5, 0.5, 0.5), Vector3.new(-0.7, 1.6, -3.4), Palette.bone)
	add(m, Vector3.new(0.5, 0.5, 0.5), Vector3.new(0.7, 1.6, -3.4), Palette.bone)
	add(m, Vector3.new(4.4, 0.6, 1), Vector3.new(0, 0.3, -0.8), Palette.dark)
	add(m, Vector3.new(4.4, 0.6, 1), Vector3.new(0, 0.3, 1.2), Palette.dark)
	return body
end

function builders.goblin(m)
	local body = add(m, Vector3.new(2, 2.4, 1.4), Vector3.new(0, 2.2, 0), Palette.green)
	add(m, Vector3.new(2.2, 1.8, 1.8), Vector3.new(0, 4.3, 0), Palette.green)
	add(m, Vector3.new(0.4, 0.4, 0.4), Vector3.new(-0.5, 4.5, -0.95), Palette.gold)
	add(m, Vector3.new(0.4, 0.4, 0.4), Vector3.new(0.5, 4.5, -0.95), Palette.gold)
	add(m, Vector3.new(0.8, 1, 0.8), Vector3.new(-0.5, 0.5, 0), Palette.dark)
	add(m, Vector3.new(0.8, 1, 0.8), Vector3.new(0.5, 0.5, 0), Palette.dark)
	return body
end

function builders.orc(m)
	local body = add(m, Vector3.new(3.6, 3.6, 2.2), Vector3.new(0, 3.2, 0), Palette.stone)
	add(m, Vector3.new(2.6, 2.2, 2.4), Vector3.new(0, 6, 0), Palette.green)
	add(m, Vector3.new(0.5, 0.5, 0.5), Vector3.new(-0.6, 6.2, -1.3), Palette.red)
	add(m, Vector3.new(0.5, 0.5, 0.5), Vector3.new(0.6, 6.2, -1.3), Palette.red)
	add(m, Vector3.new(1.4, 1.4, 1.4), Vector3.new(-0.9, 0.7, 0), Palette.dark)
	add(m, Vector3.new(1.4, 1.4, 1.4), Vector3.new(0.9, 0.7, 0), Palette.dark)
	add(m, Vector3.new(1, 3, 1), Vector3.new(2.6, 3.4, -0.6), Palette.wood)
	return body
end

function builders.archer(m)
	local body = add(m, Vector3.new(4, 7, 4), Vector3.new(0, 3.5, 0), Palette.wood)
	add(m, Vector3.new(5.6, 0.8, 5.6), Vector3.new(0, 7.4, 0), Palette.stone)
	add(m, Vector3.new(1.4, 2.4, 1.4), Vector3.new(0, 9, 0), Palette.blue)
	add(m, Vector3.new(1.2, 1.2, 1.2), Vector3.new(0, 10.7, 0), Palette.bone)
	add(m, Vector3.new(0.4, 2.6, 0.4), Vector3.new(1.4, 9, -0.8), Palette.wood)
	return body
end

function builders.knight(m)
	local body = add(m, Vector3.new(6, 4, 6), Vector3.new(0, 2, 0), Palette.stone)
	add(m, Vector3.new(6.4, 0.8, 6.4), Vector3.new(0, 4.4, 0), Palette.dark)
	add(m, Vector3.new(0.4, 5, 0.4), Vector3.new(0, 7, 0), Palette.wood)
	add(m, Vector3.new(2.4, 1.6, 0.2), Vector3.new(1.4, 8.2, 0), Palette.red)
	add(m, Vector3.new(1.6, 2.4, 1.6), Vector3.new(0, 5.8, 2), Palette.blue)
	return body
end

function builders.mortar(m)
	local body = add(m, Vector3.new(5.4, 2, 5.4), Vector3.new(0, 1, 0), Palette.stone)
	add(m, Vector3.new(3.4, 1.4, 3.4), Vector3.new(0, 2.7, 0), Palette.dark)
	local barrel = add(m, Vector3.new(4, 3.2, 3.2), Vector3.new(0, 4.6, 0), Palette.dark, Enum.PartType.Cylinder)
	barrel.CFrame = CFrame.new(0, 4.6, 0) * CFrame.Angles(0, 0, math.rad(60))
	add(m, Vector3.new(1.6, 1.6, 1.6), Vector3.new(1.6, 6, 0), Palette.gold, Enum.PartType.Ball)
	return body
end

local function make(kind: string, namePrefix: string): Model
	local build = builders[kind]
	assert(build, "unknown model: " .. kind)
	local m = Instance.new("Model")
	m.Name = namePrefix .. kind
	return finish(m, build(m))
end

function Models.enemy(kind: string): Model
	return make(kind, "Enemy_")
end

function Models.tower(id: string): Model
	return make(id, "Tower_")
end

return Models
