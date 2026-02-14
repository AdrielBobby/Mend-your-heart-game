-- NPC module: definitions, proximity detection, interaction
local NPC = {}
NPC.__index = NPC

function NPC.new(config)
    local self = setmetatable({}, NPC)
    self.x = config.x or 0
    self.y = config.y or 0
    self.w = 20
    self.h = 20
    self.name = config.name or "Villager"
    self.dialogueId = config.dialogueId or "default"
    self.minigameId = config.minigameId or nil  -- nil = dialogue only
    self.heartPiece = config.heartPiece or false
    self.heartCollected = false
    self.interacted = false
    self.interactRadius = 50

    -- Visual
    self.skinColor = config.skinColor or {0.85, 0.70, 0.55}
    self.hairColor = config.hairColor or {0.5, 0.3, 0.1}
    self.shirtColor = config.shirtColor or {0.8, 0.3, 0.3}
    self.dir = config.dir or "down"

    -- Idle animation
    self.animTimer = math.random() * 3
    self.bobOffset = 0

    return self
end

function NPC:update(dt)
    self.animTimer = self.animTimer + dt
    self.bobOffset = math.sin(self.animTimer * 1.5) * 0.8
end

function NPC:isPlayerNear(player)
    local px = player:getCenterX()
    local py = player:getCenterY()
    local nx = self.x + self.w / 2
    local ny = self.y + self.h / 2
    local dist = math.sqrt((px - nx)^2 + (py - ny)^2)
    return dist < self.interactRadius
end

function NPC:draw()
    local cx = self.x + self.w / 2
    local cy = self.y + self.h / 2 + self.bobOffset

    -- Shadow
    love.graphics.setColor(0, 0, 0, 0.2)
    love.graphics.ellipse("fill", cx, self.y + self.h + 6, 10, 4)

    -- Legs
    love.graphics.setColor(0.30, 0.30, 0.45)
    love.graphics.rectangle("fill", cx - 5, cy + 6, 4, 8)
    love.graphics.rectangle("fill", cx + 1, cy + 6, 4, 8)

    -- Body
    love.graphics.setColor(self.shirtColor)
    love.graphics.rectangle("fill", cx - 7, cy - 2, 14, 10)

    -- Arms
    love.graphics.setColor(self.shirtColor[1]*0.9, self.shirtColor[2]*0.9, self.shirtColor[3]*0.9)
    love.graphics.rectangle("fill", cx - 10, cy, 3, 8)
    love.graphics.rectangle("fill", cx + 7, cy, 3, 8)

    -- Head
    love.graphics.setColor(self.skinColor)
    love.graphics.circle("fill", cx, cy - 7, 7)

    -- Hair
    love.graphics.setColor(self.hairColor)
    love.graphics.arc("fill", cx, cy - 8, 7.5, math.pi, 2 * math.pi)

    -- Eyes
    love.graphics.setColor(1, 1, 1)
    love.graphics.circle("fill", cx - 3, cy - 7, 2)
    love.graphics.circle("fill", cx + 3, cy - 7, 2)
    love.graphics.setColor(0.15, 0.15, 0.15)
    love.graphics.circle("fill", cx - 3, cy - 6.5, 1)
    love.graphics.circle("fill", cx + 3, cy - 6.5, 1)

    -- Name tag
    love.graphics.setColor(1, 1, 1, 0.9)
    local font = love.graphics.getFont()
    local tw = font:getWidth(self.name)
    love.graphics.print(self.name, cx - tw/2, self.y - 16)

    -- Interaction hint (if heart piece available and not collected)
    if self.heartPiece and not self.heartCollected then
        love.graphics.setColor(1, 0.3, 0.4, 0.5 + math.sin(love.timer.getTime() * 3) * 0.4)
        love.graphics.circle("fill", cx, self.y - 26, 5)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("<3", cx - 6, self.y - 30, 12, "center")
    end

    love.graphics.setColor(1, 1, 1)
end

function NPC:drawInteractPrompt()
    local cx = self.x + self.w / 2
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", cx - 30, self.y - 42, 60, 18, 4, 4)
    love.graphics.setColor(1, 1, 0.6)
    love.graphics.printf("Press E", cx - 30, self.y - 40, 60, "center")
    love.graphics.setColor(1, 1, 1)
end

return NPC
