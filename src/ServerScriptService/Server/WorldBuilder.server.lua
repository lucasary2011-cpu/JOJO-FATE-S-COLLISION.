--!strict
-- Procedural first-pass blockout. All geometry is original Roblox Parts.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local oldWorld = Workspace:FindFirstChild("JOJO_World")
if oldWorld then oldWorld:Destroy() end

local world = Instance.new("Folder")
world.Name = "JOJO_World"
world.Parent = Workspace

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, anchored: boolean?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = anchored ~= false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function spawn(parent: Instance, name: string, position: Vector3, color: Color3)
	local s = Instance.new("SpawnLocation")
	s.Name = name
	s.Size = Vector3.new(7, 1, 7)
	s.Position = position
	s.Anchored = true
	s.Neutral = true
	s.Color = color
	s.Material = Enum.Material.Neon
	s.Transparency = 0.35
	s.Parent = parent
end

-- Shared island and a separate Foundation lobby, offset from the mansion.
local lobby = Instance.new("Model")
lobby.Name = "SpeedwagonFoundationLobby"
lobby.Parent = world
part(lobby, "FoundationFloor", Vector3.new(150, 2, 110), CFrame.new(300, -1, 0), Color3.fromRGB(39, 48, 57), Enum.Material.Slate)
part(lobby, "LobbyRoof", Vector3.new(146, 2, 106), CFrame.new(300, 30, 0), Color3.fromRGB(25, 36, 48), Enum.Material.Metal)
-- Open pavilion keeps the spawn area visible and easy to navigate.
for _, x in ipairs({228, 372}) do
	part(lobby, "GlassWall", Vector3.new(2, 28, 104), CFrame.new(x, 14, 0), Color3.fromRGB(92, 177, 204), Enum.Material.Glass)
end
for _, z in ipairs({-52, 52}) do
	part(lobby, "FoundationWall", Vector3.new(146, 28, 2), CFrame.new(300, 14, z), Color3.fromRGB(58, 75, 89), Enum.Material.Metal)
end
part(lobby, "FoundationSign", Vector3.new(48, 9, 1), CFrame.new(300, 25, -50), Color3.fromRGB(16, 94, 121), Enum.Material.Neon)
part(lobby, "ReceptionDesk", Vector3.new(28, 5, 8), CFrame.new(300, 2.5, -24), Color3.fromRGB(126, 91, 58), Enum.Material.Wood)
part(lobby, "BriefingTable", Vector3.new(32, 2, 12), CFrame.new(300, 1, 24), Color3.fromRGB(77, 94, 104), Enum.Material.Metal)
spawn(lobby, "LobbySpawn", Vector3.new(300, 1, 0), Color3.fromRGB(73, 220, 255))

-- Joestar Mansion: a symmetrical stone manor blockout with a grand central hall.
local mansion = Instance.new("Model")
mansion.Name = "JoestarMansion"
mansion.Parent = world
local stone = Color3.fromRGB(177, 166, 145)
local darkStone = Color3.fromRGB(83, 76, 69)
local wood = Color3.fromRGB(94, 53, 35)
part(mansion, "Foundation", Vector3.new(190, 4, 150), CFrame.new(0, 0, 0), darkStone, Enum.Material.Slate)
part(mansion, "MainFloor", Vector3.new(184, 1, 144), CFrame.new(0, 2.5, 0), Color3.fromRGB(117, 103, 87), Enum.Material.Marble)

-- Outer shell: front/back sections leave a wide central entrance; side walls close the plan.
part(mansion, "NorthWall", Vector3.new(184, 30, 4), CFrame.new(0, 18, -72), stone, Enum.Material.Slate)
part(mansion, "SouthLeft", Vector3.new(62, 30, 4), CFrame.new(-61, 18, 72), stone, Enum.Material.Slate)
part(mansion, "SouthRight", Vector3.new(62, 30, 4), CFrame.new(61, 18, 72), stone, Enum.Material.Slate)
part(mansion, "EastWall", Vector3.new(4, 30, 144), CFrame.new(92, 18, 0), stone, Enum.Material.Slate)
part(mansion, "WestWall", Vector3.new(4, 30, 144), CFrame.new(-92, 18, 0), stone, Enum.Material.Slate)

-- Room partitions form a foyer, two side wings, and a rear gallery.
part(mansion, "FoyerDividerLeft", Vector3.new(4, 22, 42), CFrame.new(-31, 14, 39), stone, Enum.Material.Slate)
part(mansion, "FoyerDividerRight", Vector3.new(4, 22, 42), CFrame.new(31, 14, 39), stone, Enum.Material.Slate)
part(mansion, "LeftWingDivider", Vector3.new(52, 22, 4), CFrame.new(-64, 14, 8), stone, Enum.Material.Slate)
part(mansion, "RightWingDivider", Vector3.new(52, 22, 4), CFrame.new(64, 14, 8), stone, Enum.Material.Slate)
part(mansion, "GalleryDivider", Vector3.new(132, 22, 4), CFrame.new(0, 14, -34), stone, Enum.Material.Slate)

-- Grand staircase is decorative blockout geometry with a playable central route.
for step = 1, 9 do
	part(mansion, "StairStep", Vector3.new(22, 1.3, 4), CFrame.new(0, 3.2 + step * 1.25, 35 - step * 4), Color3.fromRGB(132, 113, 91), Enum.Material.Marble)
end
for _, x in ipairs({-76, -50, 50, 76}) do
	part(mansion, "EntryColumn", Vector3.new(5, 24, 5), CFrame.new(x, 14, 62), Color3.fromRGB(211, 198, 173), Enum.Material.Marble)
	part(mansion, "ColumnCapital", Vector3.new(8, 2, 8), CFrame.new(x, 26, 62), darkStone, Enum.Material.Slate)
end

-- Warm fixtures and windows establish the Phantom Blood era mood without copied assets.
for _, x in ipairs({-70, -35, 35, 70}) do
	for _, z in ipairs({-70, 70}) do
		local window = part(mansion, "TallWindow", Vector3.new(11, 15, 0.6), CFrame.new(x, 19, z), Color3.fromRGB(112, 169, 187), Enum.Material.Glass)
		window.Transparency = 0.3
	end
	local fixture = part(mansion, "Chandelier", Vector3.new(4, 1, 4), CFrame.new(x, 28, 0), Color3.fromRGB(255, 210, 126), Enum.Material.Neon)
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 194, 119)
	light.Brightness = 1.5
	light.Range = 34
	light.Parent = fixture
end
part(mansion, "MansionRoof", Vector3.new(194, 4, 154), CFrame.new(0, 35, 0), Color3.fromRGB(62, 57, 56), Enum.Material.Slate)
part(mansion, "FrontDoor", Vector3.new(18, 20, 2), CFrame.new(0, 13, 70), wood, Enum.Material.Wood)

local spawnFolder = Instance.new("Folder")
spawnFolder.Name = "SurvivorSpawns"
spawnFolder.Parent = mansion
for i = 1, 8 do
	local angle = (i - 1) * math.pi / 4
	spawn(spawnFolder, "SurvivorSpawn" .. i, Vector3.new(math.cos(angle) * 48, 4, math.sin(angle) * 42 - 2), Color3.fromRGB(245, 207, 112))
end
spawn(mansion, "KillerSpawn", Vector3.new(0, 4, -54), Color3.fromRGB(197, 63, 74))

Lighting.ClockTime = 17.4
Lighting.Brightness = 1.6
Lighting.Ambient = Color3.fromRGB(91, 83, 92)
Lighting.OutdoorAmbient = Color3.fromRGB(104, 109, 126)
print("[JOJO] Original mansion blockout and Speedwagon Foundation lobby created.")
