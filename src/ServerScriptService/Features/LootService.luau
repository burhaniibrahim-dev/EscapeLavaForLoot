--!strict

local Maps = require(game.ServerScriptService.Configs.Maps)

local LootService = {}

-- Rolls loot table and determines the loot rarity based upon the depth and distance. Deeper = rarer loot

function LootService:Roll(mapName)
    local RNG = Random.new()
    local AvaliableLoot = Maps[mapName].Loot

    local Counter = 0
    for i, _ in pairs(AvaliableLoot) do
        Counter += AvaliableLoot[i][2]
    end

    local Chosen = RNG:NextNumber(0, Counter)
    for i, v in pairs(AvaliableLoot) do
	   Counter -= AvaliableLoot[i][2]
	   if Chosen > Counter then
		   return AvaliableLoot[i][1]
   	   end
    end

    return nil --if nothing is chosen or table is empty
end

return LootService