--!strict
-- Three mansion mechanisms give survivors a shared win goal.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local world = Workspace:WaitForChild("JOJO_World")
local mansion = world:WaitForChild("JoestarMansion")
local objectives = Instance.new("Folder")
objectives.Name = "MansionObjectives"
objectives.Parent = mansion

local points = {
	Vector3.new(-67, 4, 45),
	Vector3.new(0, 4, -54),
	Vector3.new(67, 4, 45),
}
local completed = 0
local function resetObjectives()
	completed = 0
	Workspace:SetAttribute("ObjectivesCompleted", 0)
	for _, object in ipairs(objectives:GetChildren()) do
		if object:IsA("BasePart") then object:SetAttribute("Complete", false) end
	end
end

for index, position in ipairs(points) do
	local station = Instance.new("Part")
	station.Name = "HamonCircuit" .. index
	station.Size = Vector3.new(4, 5, 2)
	station.Position = position
	station.Anchored = true
	station.Material = Enum.Material.Metal
	station.Color = Color3.fromRGB(77, 89, 91)
	station.Parent = objectives
	station:SetAttribute("Complete", false)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Reativar circuito"
	prompt.ObjectText = "Mecanismo da Mansão"
	prompt.HoldDuration = 4
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Parent = station
	prompt.Triggered:Connect(function(player)
		if Workspace:GetAttribute("MatchState") ~= "InRound" then return end
		if player:GetAttribute("MatchRole") ~= "Survivor" or player:GetAttribute("Alive") ~= true then return end
		if station:GetAttribute("Complete") == true then return end
		station:SetAttribute("Complete", true)
		station.Color = Color3.fromRGB(239, 190, 87)
		station.Material = Enum.Material.Neon
		completed += 1
		Workspace:SetAttribute("ObjectivesCompleted", completed)
		prompt.Enabled = false
	end)
end

Workspace:GetAttributeChangedSignal("MatchState"):Connect(function()
	local active = Workspace:GetAttribute("MatchState") == "InRound"
	if active then resetObjectives() end
	for _, object in ipairs(objectives:GetChildren()) do
		local prompt = object:FindFirstChildOfClass("ProximityPrompt")
		if prompt then prompt.Enabled = active and object:GetAttribute("Complete") ~= true end
	end
end)
