--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Config = require(ServerScriptService.Configs.Levels)
local LootService = require(ServerScriptService.Features.LootService)

local LevelController = {}
LevelController.__index = LevelController

type Quota = {
    Current: number,
    Progress: number,
}

type Fields = {
    CurrentLevel: number,
    MaxLevel: number,
    Quota : Quota,
    PlayerAchievements: { [Player]: { any } },
    Data: { [string]: any },
}

type Placed = { Pos: Vector3, Size: Vector3 }

export type LevelController = typeof(setmetatable({} :: Fields, LevelController))

function LevelController.new(): LevelController
    local self = setmetatable({
        CurrentLevel = Config.MIN_LEVEL,
        MaxLevel = Config.MAX_LEVEL,
        Quota = {},
        PlayerAchievements = {},
        Data = {},
    } :: Fields, LevelController)
    return self
end

local Lobby = Workspace:WaitForChild("Lobby")
local Hatch = Lobby:WaitForChild("Hatch") :: BasePart
local rng = Random.new()

local function makePart(size: Vector3, cf: CFrame, parent: Instance): Part
    local p = Instance.new("Part")
    p.Anchored = true
    p.Size = size
    p.CFrame = cf
    p.Parent = parent -- parent last
    return p
end

local function BuildWalls(folder: Folder, depth: number)
    local s = Hatch.Size
    local y = -(depth / 2 + s.Y / 2)-1
    for _, sign in { 1, -1 } do
        makePart(Vector3.new(s.X, depth, 1), Hatch.CFrame * CFrame.new(0, y, sign * s.Z / 2), folder)
        makePart(Vector3.new(1, depth, s.Z), Hatch.CFrame * CFrame.new(sign * s.X / 2, y, 0), folder)
    end
end

local function BuildFloor(folder: Folder, depth: number): BasePart
    local floor = Hatch:Clone()
    floor.Transparency = 0
    floor.CanCollide = true
    floor.CFrame = Hatch.CFrame * CFrame.new(0, -depth, 0)
    floor.Parent = folder
    return floor
end

local function isClear(placed: { BasePart }, platform : BasePart, pos: Vector3): boolean
   local pad = Config.PADDING
	for _, other in placed do
		-- per-axis gap between the two boxes' surfaces (negative = overlapping on that axis)
		local gap = (pos - other.Position):Abs() - (platform.Size + other.Size) / 2
		if gap.X < pad and gap.Y < pad and gap.Z < pad then
			return false -- padded boxes overlap
		end
	end
	return true
end

local function findPosition(platform: BasePart, placed: { BasePart }, depth: number): Vector3?
    local halfX = Hatch.Size.X / 2 - platform.Size.X / 2
    local halfZ = Hatch.Size.Z / 2 - platform.Size.Z / 2
    for _ = 1, Config.GENERATION_ATTEMPTS do -- bounded, no yield
        local pos = Vector3.new(
            rng:NextNumber(-halfX, halfX),
            -rng:NextNumber(5, math.max(5, depth - 5)),
            rng:NextNumber(-halfZ, halfZ)
        )
        if isClear(placed, platform, pos) then
            return pos
        end
    end
    return nil
end

local function BuildAssets(mapName: string, depth: number, mapFolder: Folder)
    local mapAssets = ReplicatedStorage.Assets.Maps[mapName]
    local templates = mapAssets.Platforms:GetChildren()
    local loot = mapAssets.Loot

    local folder = Instance.new("Folder")
    folder.Name = "Assets"
    folder.Parent = mapFolder

    local count = math.max(1, math.round(Config.MAX_PLATFORM_COUNT * depth * 0.02))
    local placed: { BasePart } = {}

    for _ = 1, count do
        local template = templates[rng:NextInteger(1, #templates)] :: BasePart
        local ChoosenLoot = nil

        if template:HasTag(Config.SPAWNPAD_TAG) then
            -- do this first as platforms with items require MORE padding than regular ones.
            local lootName = LootService:Roll(mapName)
            print(lootName)

            if lootName ~= nil then
                ChoosenLoot = loot:FindFirstChild(lootName):Clone() or nil
            end
        end

        if ChoosenLoot ~= nil then
            -- clone into work place above the choosen include into depth
        end
        
        local offset = findPosition(template, placed, depth)
        if not offset then continue end

        local platform = template:Clone() -- same one you sized against

        table.insert(placed, platform)

        platform.CFrame = Hatch.CFrame * CFrame.new(offset)
        platform.Parent = folder

        if ChoosenLoot ~= nil then
            ChoosenLoot.CFrame = Hatch.CFrame * CFrame.new(offset)
            ChoosenLoot.Parent = folder
        end

        
    end
end

function LevelController:Build(MAP_NAME : string) -- found in server storage
    if game.Workspace:FindFirstChild("CURRENT_MAP") then workspace.CURRENT_MAP:Destroy() end

    local map_data = require(ServerScriptService.Configs.Maps)[MAP_NAME]

    local runtimeFolder = Instance.new("Folder", workspace)
    runtimeFolder.Name = "CURRENT_MAP"

    local depth = map_data.STARTING_DEPTH*self.CurrentLevel -- Gets deeper every level. No check yet

    BuildWalls(runtimeFolder, depth)
    BuildFloor(runtimeFolder, depth)
    BuildAssets(MAP_NAME, depth, runtimeFolder)
end

function LevelController.PassesLevel(self : LevelController)
    
end

function LevelController.AdvanceLevel(self: LevelController)
    if self.CurrentLevel >= self.MaxLevel then return end
    self.CurrentLevel += 1
    self.Quota.Progress = 0
    local mult = Random.new():NextNumber(Config.QUOTA_INCREASE[1], Config.QUOTA_INCREASE[2])
    self.Quota.Current = math.round(self.Quota.Current * mult)
end

function LevelController.End(self: LevelController)
    self.CurrentLevel = Config.MIN_LEVEL
    self.MaxLevel = Config.MAX_LEVEL
end

return LevelController