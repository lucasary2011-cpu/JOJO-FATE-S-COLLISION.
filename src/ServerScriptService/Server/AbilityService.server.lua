--!strict
-- Server-authoritative first ability pass. Clients can request named actions only.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local events = ReplicatedStorage:FindFirstChild("JOJO_Remotes") or Instance.new("Folder")
events.Name = "JOJO_Remotes"
events.Parent = ReplicatedStorage
local abilityEvent = events:FindFirstChild("Ability") or Instance.new("RemoteEvent")
abilityEvent.Name = "Ability"
abilityEvent.Parent = events

local lastUse: {[Player]: {[string]: number}} = {}
local function rootOf(player: Player): BasePart?
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end
local function humanoidOf(character: Model): Humanoid?
	return character:FindFirstChildOfClass("Humanoid")
end
local function inRange(attacker: Player, wantedRole: string, range: number): (Player?, Humanoid?)
	local attackerRoot = rootOf(attacker)
	if not attackerRoot then return nil, nil end
	local nearest: Player? = nil
	local nearestHumanoid: Humanoid? = nil
	local nearestDistance = range
	for _, candidate in ipairs(Players:GetPlayers()) do
		if candidate ~= attacker and candidate:GetAttribute("MatchRole") == wantedRole and candidate:GetAttribute("Alive") == true then
			local targetRoot = rootOf(candidate)
			local targetHumanoid = candidate.Character and humanoidOf(candidate.Character)
			if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
				local distance = (targetRoot.Position - attackerRoot.Position).Magnitude
				local facing = attackerRoot.CFrame.LookVector:Dot((targetRoot.Position - attackerRoot.Position).Unit)
				if distance <= nearestDistance and facing > 0.15 then
					nearest, nearestHumanoid, nearestDistance = candidate, targetHumanoid, distance
				end
			end
		end
	end
	return nearest, nearestHumanoid
end
local function cooledDown(player: Player, action: string, seconds: number): boolean
	local now = os.clock()
	local playerUses = lastUse[player] or {}
	lastUse[player] = playerUses
	if now - (playerUses[action] or 0) < seconds then return false end
	playerUses[action] = now
	return true
end

abilityEvent.OnServerEvent:Connect(function(player: Player, action: any)
	if typeof(action) ~= "string" or player:GetAttribute("Alive") ~= true then return end
	if action == "DioFreeze" and player:GetAttribute("MatchRole") == "Killer" then
		if not cooledDown(player, action, GameConfig.Abilities.DioCooldown) then return end
		local target, humanoid = inRange(player, "Survivor", GameConfig.Abilities.DioRange)
		if target and humanoid then
			humanoid:TakeDamage(GameConfig.Abilities.DioDamage)
			local oldSpeed = humanoid.WalkSpeed
			humanoid.WalkSpeed = 0
			task.delay(GameConfig.Abilities.DioFreezeSeconds, function()
				if humanoid.Parent and humanoid.Health > 0 then humanoid.WalkSpeed = oldSpeed end
			end)
			abilityEvent:FireAllClients("DioFreezeFX", target.Character:GetPivot().Position)
		end
	elseif action == "DioStrike" and player:GetAttribute("MatchRole") == "Killer" then
		if not cooledDown(player, action, 1.8) then return end
		local target, humanoid = inRange(player, "Survivor", 8)
		if target and humanoid then
			humanoid:TakeDamage(28)
			abilityEvent:FireAllClients("DioStrikeFX", target.Character:GetPivot().Position)
		end
	elseif action == "Hamon" and player:GetAttribute("MatchRole") == "Survivor" then
		if not cooledDown(player, action, GameConfig.Abilities.HamonCooldown) then return end
		local character = player.Character
		local humanoid = character and humanoidOf(character)
		if not humanoid then return end
		local oldSpeed = humanoid.WalkSpeed
		humanoid.WalkSpeed = oldSpeed + 5
		abilityEvent:FireAllClients("HamonFX", character:GetPivot().Position)
		task.delay(GameConfig.Abilities.HamonSpeedSeconds, function()
			if humanoid.Parent and humanoid.Health > 0 then humanoid.WalkSpeed = oldSpeed end
		end)
		local target, targetHumanoid = inRange(player, "Killer", GameConfig.Abilities.HamonRange)
		if target and targetHumanoid then
			targetHumanoid:TakeDamage(GameConfig.Abilities.HamonDamage)
			abilityEvent:FireAllClients("HamonHitFX", target.Character:GetPivot().Position)
		end
	end
end)
Players.PlayerRemoving:Connect(function(player) lastUse[player] = nil end)
