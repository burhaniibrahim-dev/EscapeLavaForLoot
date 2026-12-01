--!strict
-- Manipulate parts of the Lobby / Visual Aid

local Format = require(game.ServerScriptService.Util.Format)

local LobbyController = {}
LobbyController.__index = LobbyController

function LobbyController.new()
    local self =  setmetatable({}, LobbyController)

    self.Lobby = game.Workspace:WaitForChild("Lobby")
    self.Hatch = self.Lobby.Hatch

    self.MessageBoard = self.Lobby.Attachment.BillboardGui.QuotaFrame.TextLabel
    self.CountDown = self.Lobby.Attachment.BillboardGui.Timer.TextLabel

    self.State = "idle"

    return self
end

type DisplayProps = {
    MESSAGE : string?,
    COUNTDOWN : number,
    GAME_MODE : boolean?
} 

function LobbyController:HatchEnabled(state)
    if state == false then
        self.Hatch.Transparency = 1
        self.Hatch.CanCollide = false
    elseif state == true then
         self.Hatch.Transparency = 0
        self.Hatch.CanCollide = true
    end
end

function LobbyController:Display(props : DisplayProps)
    if self.State ~= "idle" then return end    
    self.State = "busy"

    self.MessageBoard.Text = props.MESSAGE or ""
    for i = props.COUNTDOWN, 0, -1 do
        self.CountDown.Text = Format.clock(i)
        if i > 0 then task.wait(1) end
    end

    self.State = "idle"
end

return LobbyController