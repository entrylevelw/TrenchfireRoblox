local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local Hud = {}

local TOWER_ORDER = { "archer", "knight", "mortar" }
local BUTTON = Vector2.new(112, 64) -- at least 48x48 for touch
local SELECTED = Color3.fromRGB(235, 190, 70)
local NORMAL = Color3.fromRGB(60, 75, 110)
local DISABLED = Color3.fromRGB(80, 80, 85)

local function make(class: string, props: { [string]: any }, parent: Instance): any
	local inst = Instance.new(class)
	for k, v in props do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

local function label(name: string, text: string, size: UDim2, parent: Instance)
	return make("TextLabel", {
		Name = name,
		Text = text,
		Size = size,
		BackgroundTransparency = 1,
		TextColor3 = Color3.new(1, 1, 1),
		TextStrokeTransparency = 0.5,
		Font = Enum.Font.GothamBold,
		TextScaled = true,
	}, parent)
end

-- Builds the HUD under playerGui and returns an object with :getSelected().
function Hud.new(playerGui: PlayerGui)
	local state = ReplicatedStorage:WaitForChild("GameState")
	local selected = TOWER_ORDER[1]

	local gui = make("ScreenGui", { Name = "Hud", ResetOnSpawn = false, IgnoreGuiInset = true }, playerGui)

	local top = make("Frame", {
		Name = "TopBar",
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = Color3.fromRGB(25, 25, 30),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
	}, gui)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 12),
	}, top)
	local gold = label("Gold", "", UDim2.new(0.3, 0, 0.8, 0), top)
	local baseHp = label("BaseHp", "", UDim2.new(0.3, 0, 0.8, 0), top)
	local wave = label("Wave", "", UDim2.new(0.3, 0, 0.8, 0), top)

	local banner = label("Banner", "", UDim2.new(0.8, 0, 0, 90), gui)
	banner.AnchorPoint = Vector2.new(0.5, 0.5)
	banner.Position = UDim2.fromScale(0.5, 0.4)
	banner.Visible = false

	local row = make("Frame", {
		Name = "Towers",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.new(1, 0, 0, BUTTON.Y),
		BackgroundTransparency = 1,
	}, gui)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 10),
	}, row)

	local buttons = {}
	for _, id in TOWER_ORDER do
		local def = Config.Towers[id]
		local button = make("TextButton", {
			Name = id,
			Size = UDim2.fromOffset(BUTTON.X, BUTTON.Y),
			Text = ("%s\n%dg"):format(def.name, def.cost),
			Font = Enum.Font.GothamBold,
			TextSize = 18,
			TextColor3 = Color3.new(1, 1, 1),
			AutoButtonColor = false,
		}, row)
		make("UICorner", { CornerRadius = UDim.new(0, 8) }, button)
		make("UIStroke", { Name = "Outline", Thickness = 3, Color = SELECTED, Enabled = false }, button)
		button.Activated:Connect(function()
			selected = id
			Hud._refreshButtons(buttons, state, selected)
		end)
		buttons[id] = button
	end

	local function refresh()
		gold.Text = "Gold: " .. tostring(state:GetAttribute("Gold") or 0)
		baseHp.Text = "Base: " .. tostring(state:GetAttribute("BaseHp") or 0)
		wave.Text = ("Wave: %d/%d"):format(state:GetAttribute("Wave") or 0, #Config.Waves)
		local phase = state:GetAttribute("Phase")
		banner.Visible = phase == "won" or phase == "lost"
		banner.Text = phase == "won" and "VICTORY!" or "DEFEAT"
		banner.TextColor3 = phase == "won" and SELECTED or Color3.fromRGB(220, 70, 60)
		Hud._refreshButtons(buttons, state, selected)
	end
	for _, attr in { "Gold", "BaseHp", "Wave", "Phase" } do
		state:GetAttributeChangedSignal(attr):Connect(refresh)
	end
	refresh()

	return {
		getSelected = function(): string
			return selected
		end,
	}
end

function Hud._refreshButtons(buttons, state: Instance, selected: string)
	local gold = state:GetAttribute("Gold") or 0
	for id, button in buttons do
		local affordable = gold >= Config.Towers[id].cost
		button.BackgroundColor3 = if not affordable then DISABLED elseif id == selected then SELECTED else NORMAL
		button.TextColor3 = if id == selected and affordable then Color3.new(0, 0, 0) else Color3.new(1, 1, 1)
		button.TextTransparency = if affordable then 0 else 0.5
		button.Outline.Enabled = id == selected
	end
end

return Hud
