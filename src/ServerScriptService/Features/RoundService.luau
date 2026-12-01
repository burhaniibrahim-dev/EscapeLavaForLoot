local Players = game:GetService("Players")

local Config = require(game.ServerScriptService.Configs.Rounds)
local LobbyController = require(game.ServerScriptService.Features.LobbyController)
local LevelController = require(game.ServerScriptService.Features.LevelController)

local RoundService = {}

local function EnoughPlayer()
    return #Players:GetPlayers() >= Config.MIN_PLAYERS
end

function RoundService:Init()
    -- Events and such tied here
end

local function SendOutVote()
    -- Fires a UI to all clients to vote for a map
    -- returns string of the choosen map

    return "Volcano" -- STRING THAT'S THE RESULT
end

function RoundService:Start()
    local controller = LobbyController.new()
    local level = LevelController.new()

   while true do
    if EnoughPlayer() then

        --controller:Display({MESSAGE = "STARTING!",COUNTDOWN = Config.INTERMISSION_TIME}) --Yields
        controller:HatchEnabled(false)

        -- vote for avaliable maps
        -- Level Builder (Spawns Loot, Randomizes Size, Implements Walls
        local mapResult = SendOutVote()
        level:Build(mapResult) -- Collects the string
        controller:Display({COUNTDOWN = Config.ROUND_TIME})

    end

    task.wait()
   end
end

return RoundService