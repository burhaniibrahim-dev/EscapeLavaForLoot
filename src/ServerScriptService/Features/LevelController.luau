--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Config = require(ServerScriptService.Configs.Levels)
local Lobby = Workspace:WaitForChild("Lobby")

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

local function BuildWall(folder :Folder, X_sign : number, Z_sign : number, Depth : number)
    local center = Lobby:FindFirstChild("Hatch")

    local part1 = Instance.new("Part", folder)
    local part2 = Instance.new("Part", folder)

    part1.Anchored = true
    part2.Anchored = true
    
    local x = X_sign*(center.Size.X/2)
    local y = (Depth/2) + (center.Size.Y/2) 
    local z = Z_sign*(center.Size.Z/2)
    local newvector = Vector3.new(x, -y, z)

    part1.Size = Vector3.new(center.Size.X,Depth,1)
    part2.Size = Vector3.new(1,Depth,center.Size.Z)

    part1.CFrame = center.CFrame:ToObjectSpace(CFrame.new(newvector))
    part2.CFrame = center.CFrame:ToObjectSpace(CFrame.new(newvector))
end

local function BuildFloor(folder, Depth)
    local center = Lobby:FindFirstChild("Hatch")

    local floor = center:Clone()
    floor.Transparency = 0
    floor.CanCollide = true

    floor.Parent = folder
    floor.CFrame = center.CFrame:ToObjectSpace(CFrame.new(Vector3.new(0, -Depth, 0)))
    return floor --we'll use this to make the lava
end

local function BuildAssets(MAP_NAME, depth : number, folder)
    local center = game.Workspace:WaitForChild("Lobby").Hatch

    local Assets = ReplicatedStorage.Assets.Maps:FindFirstChild(MAP_NAME)
    local asset_folder = Instance.new("Folder", folder)
    asset_folder.Name = "Assets"

    -- Generate random platforms in the area of the spawn zone
    local Platforms = Assets.Platforms:GetChildren()
    local count = Config.PLATFORM_COUNT * math.round((depth * 0.02))

    for _ = 1, count do
        local platform = Platforms[math.random(1, #Platforms)]:Clone() :: BasePart
        platform.Anchored = true

        local x_pos = math.random(-(center.Size.X/2)+3, (center.Size.X/2)-3)
        local z_pos = math.random(-(center.Size.Z/2)+3, (center.Size.Z/2)-3)

        platform.CFrame = CFrame.new(Vector3.new(x_pos,-math.random(0, depth-5),z_pos))
        platform.Parent = asset_folder
    end
end

function LevelController:Build(MAP_NAME : string) -- found in server storage
    if game.Workspace:FindFirstChild("CURRENT_MAP") then workspace.CURRENT_MAP:Destroy() end
    
    local data = require(ServerScriptService.Configs.Maps)[MAP_NAME]
    local folder = Instance.new("Folder", workspace)
    folder.Name = "CURRENT_MAP"

    local depth = data.STARTING_DEPTH*self.CurrentLevel --Studs

    local nums = {1, -1}
    for index, x_sign in ipairs(nums) do
        for index2, z_sign in ipairs(nums) do
            BuildWall(folder, x_sign, z_sign, depth)
        end
    end
    BuildFloor(folder, depth)

    --Build Assets
    BuildAssets(MAP_NAME, depth, folder)

    -- Build React UI
    local lava = BuildFloor(folder, depth + 3) --add a little leway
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