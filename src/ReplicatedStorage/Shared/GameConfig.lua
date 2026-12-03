--!strict
-- Beta 0.1 shared settings. Server scripts remain authoritative for match rules.

local GameConfig = {
	Version = "0.1.0",
	MaxPlayers = 9,
	MaxKillers = 1,
	MaxSurvivors = 8,
	Characters = {
		Killer = { "DIO Brando" },
		Survivor = { "Jonathan Joestar" },
	},
	Maps = {
		"Joestar Mansion",
	},
	Lobby = "Speedwagon Foundation",
	LobbyCountdown = 20,
	RoundLength = 300,
	MinimumPlayers = 2,
	ObjectivesRequired = 3,
	Abilities = {
		DioCooldown = 12,
		DioRange = 13,
	DioDamage = 22,
		DioFreezeSeconds = 2.5,
		HamonCooldown = 10,
		HamonRange = 15,
		HamonDamage = 18,
		HamonSpeedSeconds = 5,
	},
}

return table.freeze(GameConfig)
