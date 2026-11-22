local Players = game:GetService("Players")

local Config = require(game.ServerScriptService.Configs.Rounds)
local LobbyController = require(game.ServerScriptService.Features.Lobby.LobbyController)

local RoundService = {}

local function EnoughPlayer()
    return #Players:GetPlayers() >= Config.MIN_PLAYERS
end

function RoundService:Init()
    -- Events and such tied here
end

function RoundService:Start()
    local controller = LobbyController.new()

   while true do
    if EnoughPlayer() then
        controller:Display({MESSAGE = "STARTING!",COUNTDOWN = Config.INTERMISSION_TIME}) --Yields
        print("Done!")
    end
    task.wait()
   end
   
end

return RoundService