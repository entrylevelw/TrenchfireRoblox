local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Hud = require(script.Hud)
local Placement = require(script.Placement)

-- Fixed overhead view so every slot is tappable on a phone. Bound every frame
-- because the default camera script resets the type when the character spawns.
local VIEW = CFrame.lookAt(Vector3.new(0, 190, 130), Vector3.new(0, 0, 25))
RunService:BindToRenderStep("OverheadCamera", Enum.RenderPriority.Camera.Value + 1, function()
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = VIEW
end)

local hud = Hud.new(Players.LocalPlayer:WaitForChild("PlayerGui"))
Placement.new(hud.getSelected)
