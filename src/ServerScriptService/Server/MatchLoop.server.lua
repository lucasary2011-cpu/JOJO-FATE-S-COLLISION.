--!strict
-- First playable role loop. Combat and character kits are intentionally separate systems.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local function setState(value: string)
	Workspace:SetAttribute("MatchState", value)
end

local function teleportToSpawn(player: Player, spawnName: string)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local spawnPart = Workspace:FindFirstChild(spawnName, true)
	if root and spawnPart and spawnPart:IsA("BasePart") then
		(root :: BasePart).CFrame = spawnPart.CFrame + Vector3.new(0, 4, 0)
	end
end

local function survivorsRemain(): boolean
	for _, player in ipairs(Players:GetPlayers()) do
		if player:GetAttribute("MatchRole") == "Survivor" and player:GetAttribute("Alive") == true then
			return true
		end
	end
	return false
end

local function killerRemains(): boolean
	for _, player in ipairs(Players:GetPlayers()) do
		if player:GetAttribute("MatchRole") == "Killer" and player:GetAttribute("Alive") == true then
			return true
		end
	end
	return false
end

local function sendToLobby(player: Player)
	player:SetAttribute("MatchRole", nil)
	player:SetAttribute("Alive", nil)
	player:SetAttribute("SelectedCharacter", nil)
	if player.Character then
		task.wait()
		teleportToSpawn(player, "LobbySpawn")
	end
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		task.wait(0.25)
		if player:GetAttribute("MatchRole") == nil then teleportToSpawn(player, "LobbySpawn") end
	end)
end)

while true do
	setState("Lobby")
	while #Players:GetPlayers() < GameConfig.MinimumPlayers do
		task.wait(1)
	end

	local cancelled = false
	for remaining = GameConfig.LobbyCountdown, 1, -1 do
		Workspace:SetAttribute("Countdown", remaining)
		if #Players:GetPlayers() < GameConfig.MinimumPlayers then
			cancelled = true
			break
		end
		task.wait(1)
	end
	if cancelled then continue end

	local roster = Players:GetPlayers()
	if #roster < GameConfig.MinimumPlayers then continue end
	local killerIndex = math.random(1, #roster)
	setState("InRound")
	Workspace:SetAttribute("ObjectivesCompleted", 0)
	for index, player in ipairs(roster) do
		local role = if index == killerIndex then "Killer" else "Survivor"
		player:SetAttribute("MatchRole", role)
		player:SetAttribute("Alive", true)
		player:SetAttribute("SelectedCharacter", if role == "Killer" then "DIO Brando" else "Jonathan Joestar")
		player:LoadCharacter()
	end
	task.wait(2)
	local survivorSpawnIndex = 0
	for _, player in ipairs(roster) do
		if player.Parent == Players then
			local spawnName = "KillerSpawn"
			if player:GetAttribute("MatchRole") == "Survivor" then
				survivorSpawnIndex += 1
				spawnName = "SurvivorSpawn" .. survivorSpawnIndex
			end
			teleportToSpawn(player, spawnName)
			local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.Died:Connect(function() player:SetAttribute("Alive", false) end)
			end
		end
	end

	local outcome = "TimeUp"
	for remaining = GameConfig.RoundLength, 0, -1 do
		Workspace:SetAttribute("Countdown", remaining)
		if Workspace:GetAttribute("ObjectivesCompleted") >= GameConfig.ObjectivesRequired then
			outcome = "SurvivorsWon"
			break
		end
		if not killerRemains() then
			outcome = "SurvivorsWon"
			break
		end
		if not survivorsRemain() then
			outcome = "KillerWon"
			break
		end
		task.wait(1)
	end
	if outcome == "TimeUp" and survivorsRemain() then outcome = "SurvivorsWon" end
	Workspace:SetAttribute("LastRoundOutcome", outcome)
	setState("RoundEnded")
	for _, player in ipairs(Players:GetPlayers()) do
		player:LoadCharacter()
		task.delay(0.5, function()
			if player.Parent == Players then sendToLobby(player) end
		end)
	end
	task.wait(8)
end
