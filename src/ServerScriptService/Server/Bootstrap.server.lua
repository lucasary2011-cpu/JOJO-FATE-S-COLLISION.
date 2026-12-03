--!strict
-- Early server-side guardrails for the public 9-player server target.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

assert(GameConfig.MaxPlayers == GameConfig.MaxKillers + GameConfig.MaxSurvivors,
	"Player capacity must equal killer plus survivor capacity")

if Players.MaxPlayers ~= GameConfig.MaxPlayers then
	warn(string.format("[JOJO] Configure this place for %d players in Roblox settings (currently %d).",
		GameConfig.MaxPlayers, Players.MaxPlayers))
end

print(string.format("[JOJO] Beta %s server ready (%d player slots).", GameConfig.Version, GameConfig.MaxPlayers))
