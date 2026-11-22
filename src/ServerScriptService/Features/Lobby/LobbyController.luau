--!strict
-- Manipulate parts of the Lobby / Visual Aid

local LobbyController = {}
LobbyController.__index = LobbyController

function LobbyController.new()
    local self =  setmetatable({}, LobbyController)
    self.Lobby = game.Workspace:WaitForChild("Lobby")
    self.MessageBoard = self.Lobby.Hatch.Attachment.BillboardGui.QuotaFrame.TextLabel
    self.CountDown = self.Lobby.Hatch.Attachment.BillboardGui.Timer.TextLabel

    self.State = "idle"

    return self
end

type DisplayProps = {
    MESSAGE : string?,
    COUNTDOWN : number
} 

function LobbyController:Display(props : DisplayProps)
    if self.State ~= "idle" then return end
    self.State = "busy"

    self.MessageBoard.Text = props.MESSAGE or ""
    for i = props.COUNTDOWN, 0, -1 do
        self.CountDown.Text = tostring(i)
        if i > 0 then task.wait(1) end
    end

    self.State = "idle"
end

return LobbyController