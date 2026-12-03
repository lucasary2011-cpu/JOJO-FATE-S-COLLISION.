--!strict
-- Original lobby/match HUD, based on familiar asymmetrical-horror UX patterns.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local abilityEvent = ReplicatedStorage:WaitForChild("JOJO_Remotes"):WaitForChild("Ability") :: RemoteEvent
local gui = Instance.new("ScreenGui")
gui.Name = "FatesCollisionUI"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local palette = {
	ink = Color3.fromRGB(13, 17, 25), panel = Color3.fromRGB(26, 31, 43),
	gold = Color3.fromRGB(235, 190, 105), cream = Color3.fromRGB(244, 235, 215), muted = Color3.fromRGB(166, 170, 179),
}
local function rounded(frame: GuiObject, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = frame
end
local function text(parent: Instance, name: string, value: string, size: UDim2, pos: UDim2, font: number, color: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name, t.Text, t.Size, t.Position = name, value, size, pos
	t.BackgroundTransparency = 1
	t.Font, t.TextSize, t.TextColor3 = Enum.Font.GothamBold, font, color
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = parent
	return t
end

local scrim = Instance.new("Frame")
scrim.Name, scrim.Size = "LobbyScrim", UDim2.fromScale(1, 1)
scrim.BackgroundColor3, scrim.BackgroundTransparency, scrim.BorderSizePixel = palette.ink, 0.79, 0
scrim.Parent = gui
local header = Instance.new("Frame")
header.Name, header.Size = "Header", UDim2.new(1, 0, 0, 78)
header.BackgroundColor3, header.BackgroundTransparency, header.BorderSizePixel = palette.ink, 0.08, 0
header.Parent = gui
text(header, "Title", "JOJO  /  FATE'S COLLISION", UDim2.new(0.6, 0, 0, 32), UDim2.new(0, 24, 0, 10), 22, palette.gold)
text(header, "Version", "BETA 0.1     •     PHANTOM BLOOD", UDim2.new(0.6, 0, 0, 22), UDim2.new(0, 25, 0, 44), 11, palette.muted)

local status = Instance.new("Frame")
status.Name, status.AnchorPoint, status.Position = "Status", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 95)
status.Size, status.BackgroundColor3, status.BackgroundTransparency = UDim2.fromOffset(390, 84), palette.ink, 0.1
status.BorderSizePixel, status.Parent = 0, gui
rounded(status, 12)
local phase = text(status, "Phase", "FUNDAÇÃO SPEEDWAGON", UDim2.new(1, -24, 0, 32), UDim2.new(0, 12, 0, 9), 19, palette.cream)
phase.TextXAlignment = Enum.TextXAlignment.Center
local timer = text(status, "Timer", "Aguardando jogadores", UDim2.new(1, -24, 0, 22), UDim2.new(0, 12, 0, 49), 14, palette.gold)
timer.TextXAlignment = Enum.TextXAlignment.Center
local objectiveText = text(gui, "ObjectiveProgress", "", UDim2.new(0, 260, 0, 28), UDim2.new(0.5, -130, 0, 188), 14, palette.cream)
objectiveText.TextXAlignment = Enum.TextXAlignment.Center

-- Side navigation and content card: similar information hierarchy, original styling.
local rail = Instance.new("Frame")
rail.Name, rail.Position, rail.Size = "MenuRail", UDim2.new(0, 18, 0.5, -165), UDim2.fromOffset(178, 330)
rail.BackgroundTransparency, rail.Parent = 1, gui
local panel = Instance.new("Frame")
panel.Name, panel.Position, panel.Size = "MenuCard", UDim2.new(0, 210, 0.5, -175), UDim2.fromOffset(460, 350)
panel.BackgroundColor3, panel.BackgroundTransparency, panel.BorderSizePixel = palette.ink, 0.08, 0
panel.Visible, panel.Parent = false, gui
rounded(panel, 12)
local panelTitle = text(panel, "PanelTitle", "PERSONAGENS", UDim2.new(1, -36, 0, 36), UDim2.new(0, 18, 0, 16), 21, palette.gold)
local panelText = text(panel, "PanelText", "", UDim2.new(1, -36, 1, -68), UDim2.new(0, 18, 0, 58), 16, palette.cream)
panelText.TextWrapped, panelText.TextYAlignment = true, Enum.TextYAlignment.Top
local contents = {
	Personagens = "DIO BRANDO  •  KILLER\nPoder vampírico e força brutal.\n\nJONATHAN JOESTAR  •  SOBREVIVENTE\nHamon com chamas douradas.\n\nElenco da Beta 0.1: dois personagens. Modelos, animações e habilidades serão conectados ao avançar a produção.",
	Loja = "LOJA\nA loja está em preparação. A Beta 0.1 não vende itens nem usa Robux.",
	Inventário = "INVENTÁRIO\nDIO Brando\nJonathan Joestar",
	Conquistas = "CONQUISTAS\nAs conquistas chegam em uma atualização futura.",
	Estatísticas = "ESTATÍSTICAS\nO registro de partidas chega em uma atualização futura.",
	Espectar = "ESPECTAR\nA câmera de espectador será ligada depois que o ciclo de eliminação estiver fechado.",
}
local active = ""
local function openTab(tab: string)
	if active == tab and panel.Visible then panel.Visible = false; active = ""; return end
	active, panel.Visible, panelTitle.Text, panelText.Text = tab, true, string.upper(tab), contents[tab]
end
for i, tab in ipairs({"Personagens", "Loja", "Inventário", "Conquistas", "Espectar", "Estatísticas"}) do
	local button = Instance.new("TextButton")
	button.Name, button.Text = tab, tab
	button.Position, button.Size = UDim2.new(0, 0, 0, (i - 1) * 58), UDim2.fromOffset(174, 49)
	button.BackgroundColor3, button.TextColor3 = palette.panel, palette.cream
	button.Font, button.TextSize, button.BorderSizePixel = Enum.Font.GothamBold, 15, 0
	button.Parent = rail
	rounded(button, 8)
	button.MouseButton1Click:Connect(function() openTab(tab) end)
end

local roster = Instance.new("Frame")
roster.Name, roster.AnchorPoint = "SurvivorRoster", Vector2.new(1, 0.5)
roster.Position, roster.Size = UDim2.new(1, -18, 0.5, 0), UDim2.fromOffset(200, 250)
roster.BackgroundColor3, roster.BackgroundTransparency, roster.BorderSizePixel = palette.ink, 0.14, 0
roster.Visible, roster.Parent = false, gui
rounded(roster, 10)
text(roster, "RosterHeading", "SOBREVIVENTES", UDim2.new(1, -20, 0, 28), UDim2.new(0, 10, 0, 10), 14, palette.gold)
local rosterText = text(roster, "RosterNames", "", UDim2.new(1, -20, 1, -48), UDim2.new(0, 10, 0, 42), 13, palette.cream)
rosterText.TextYAlignment, rosterText.TextWrapped = Enum.TextYAlignment.Top, true
text(gui, "MapHint", "MANSÃO JOESTAR   •   1 KILLER  /  ATÉ 8 SOBREVIVENTES", UDim2.new(0.7, 0, 0, 22), UDim2.new(0, 20, 1, -32), 11, palette.cream)
local abilityButton = Instance.new("TextButton")
abilityButton.Name, abilityButton.AnchorPoint = "AbilityButton", Vector2.new(0.5, 1)
abilityButton.Position, abilityButton.Size = UDim2.new(0.5, 0, 1, -28), UDim2.fromOffset(220, 58)
abilityButton.BackgroundColor3, abilityButton.TextColor3 = palette.gold, palette.ink
abilityButton.Font, abilityButton.TextSize, abilityButton.BorderSizePixel = Enum.Font.GothamBold, 17, 0
abilityButton.Visible, abilityButton.Parent = false, gui
rounded(abilityButton, 10)

local function useAbility()
	if player:GetAttribute("MatchRole") == "Killer" then abilityEvent:FireServer("DioFreeze")
	elseif player:GetAttribute("MatchRole") == "Survivor" then abilityEvent:FireServer("Hamon") end
end
abilityButton.Activated:Connect(useAbility)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.Q then useAbility()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and player:GetAttribute("MatchRole") == "Killer" then abilityEvent:FireServer("DioStrike") end
end)

local function playEffect(kind: string, position: Vector3)
	local holder = Instance.new("Part")
	holder.Name, holder.Anchored, holder.CanCollide = "AbilityVisual", true, false
	holder.Transparency, holder.Size, holder.CFrame = 1, Vector3.one, CFrame.new(position)
	holder.Parent = Workspace
	local attachment = Instance.new("Attachment")
	attachment.Parent = holder
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = if kind == "DioFreezeFX" then ColorSequence.new(Color3.fromRGB(101, 210, 255), Color3.fromRGB(216, 248, 255)) else ColorSequence.new(Color3.fromRGB(255, 203, 73), Color3.fromRGB(255, 239, 159))
	emitter.LightEmission, emitter.Lifetime = 0.8, NumberRange.new(0.45, 0.9)
	emitter.Speed, emitter.SpreadAngle = NumberRange.new(6, 12), Vector2.new(180, 180)
	emitter.Rate, emitter.Parent = 0, attachment
	emitter:Emit(if kind == "HamonFX" then 42 else 28)
	Debris:AddItem(holder, 1.5)
end
abilityEvent.OnClientEvent:Connect(function(kind: any, position: any)
	if typeof(kind) == "string" and typeof(position) == "Vector3" then playEffect(kind, position) end
end)

local function refresh()
	local state = Workspace:GetAttribute("MatchState") or "Lobby"
	local role = player:GetAttribute("MatchRole")
	local left = Workspace:GetAttribute("Countdown")
	local objectiveCount = Workspace:GetAttribute("ObjectivesCompleted") or 0
	phase.Text = if state == "InRound" then "MANSÃO JOESTAR" elseif state == "RoundEnded" then "PARTIDA ENCERRADA" else "FUNDAÇÃO SPEEDWAGON"
	if typeof(left) == "number" then
		timer.Text = string.format("%s   %02d:%02d", if role == "Killer" then "DIO  •  KILLER" elseif role == "Survivor" then "JONATHAN  •  SOBREVIVENTE" else "AGUARDANDO", math.floor(left / 60), left % 60)
	elseif #Players:GetPlayers() < 2 then
		timer.Text = string.format("Aguardando jogadores  •  %d/2", #Players:GetPlayers())
	else
		timer.Text = "Próxima partida em breve"
	end
	local outcome = Workspace:GetAttribute("LastRoundOutcome")
	if state == "RoundEnded" and outcome == "KillerWon" then timer.Text = "DIO venceu" end
	if state == "RoundEnded" and outcome == "SurvivorsWon" then timer.Text = "Os sobreviventes venceram" end
	roster.Visible = state == "InRound"
	objectiveText.Visible = state == "InRound" and role == "Survivor"
	objectiveText.Text = string.format("Circuitos da Mansão: %d / 3", objectiveCount)
	abilityButton.Visible = state == "InRound" and (role == "Killer" or role == "Survivor")
	abilityButton.Text = if role == "Killer" then "Q   •   CONGELAMENTO  |  CLIQUE: GOLPE" else "Q   •   RESPIRAÇÃO HAMON"
	if roster.Visible then
		local names = {}
		for _, other in ipairs(Players:GetPlayers()) do
			if other:GetAttribute("MatchRole") == "Survivor" then
				table.insert(names, string.format("%s  %s", if other:GetAttribute("Alive") then "●" else "○", other.DisplayName))
			end
		end
		rosterText.Text = table.concat(names, "\n")
	end
end
for _, attr in ipairs({"MatchState", "Countdown", "LastRoundOutcome", "ObjectivesCompleted"}) do Workspace:GetAttributeChangedSignal(attr):Connect(refresh) end
for _, attr in ipairs({"MatchRole", "Alive"}) do player:GetAttributeChangedSignal(attr):Connect(refresh) end
Players.PlayerAdded:Connect(refresh)
Players.PlayerRemoving:Connect(refresh)
refresh()
