local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local Remotes = require(game:GetService("ReplicatedStorage").Shared.Remotes)

local Placement = {}

-- Sends the tapped slot and selected tower to the server; the server decides everything.
function Placement.new(getSelected: () -> string)
	local remote = Remotes.get().PlaceTower
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include

	local function tapAt(point: Vector2)
		local camera = workspace.CurrentCamera
		params.FilterDescendantsInstances = CollectionService:GetTagged("TowerSlot")
		local ray = camera:ViewportPointToRay(point.X, point.Y)
		local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000, params)
		if hit then
			remote:FireServer(hit.Instance.Name, getSelected())
		end
	end

	UserInputService.TouchTapInWorld:Connect(function(position: Vector2, processedByUI: boolean)
		if not processedByUI then
			tapAt(position)
		end
	end)
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and not processed then
			tapAt(Vector2.new(input.Position.X, input.Position.Y))
		end
	end)
end

return Placement
