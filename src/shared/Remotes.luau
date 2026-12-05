local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = {}

-- Server creates the events; the client waits for them.
function Remotes.get(): { PlaceTower: RemoteEvent }
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	if not folder then
		if RunService:IsServer() then
			folder = Instance.new("Folder")
			folder.Name = "Remotes"
			folder.Parent = ReplicatedStorage
		else
			folder = ReplicatedStorage:WaitForChild("Remotes")
		end
	end

	local event = folder:FindFirstChild("PlaceTower")
	if not event then
		if RunService:IsServer() then
			event = Instance.new("RemoteEvent")
			event.Name = "PlaceTower"
			event.Parent = folder
		else
			event = folder:WaitForChild("PlaceTower")
		end
	end
	return { PlaceTower = event }
end

return Remotes
