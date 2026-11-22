
local Config = require(game.ServerScriptService.Configs.Rounds)


local STATUS = "Starting..."
local TimeRemaining = 0

local RoundService = {}

function RoundService:Init()
    -- Events and such tied here
end

function RoundService:Start()
   while true do
        task.wait(Config.INTERMISSION_TIME)
   end
end

return RoundService