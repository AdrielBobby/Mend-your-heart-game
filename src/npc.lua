-- NPC module: sprite-based rendering with directional views
local NPC = {}
NPC.__index = NPC

-- Shared spritesheet loaded once
local spritesheet = nil
local npcQuads = {}  -- [npcIndex][direction] = quad
local imgW, imgH = 0, 0
local cellW, cellH = 0, 0
local npcScale = 1

-- NPC row indices in the spritesheet (9 NPCs, 5 cols each: down,up,left,right,emotion)
local NPC_NAMES_ORDER = {
    "Coach Raj", "Lily", "Arun", "Meera", "Dev",
    "Priya", "Uncle Mohan", "Sam", "Dr. Asha"
}

function NPC.loadSpritesheet()
    if spritesheet then return end
    spritesheet = love.graphics.newImage("assets/sprites/npcs.png")
    spritesheet:setFilter("nearest", "nearest")

    imgW, imgH = spritesheet:getDimensions()
    -- The NPC sheet is ~640x640 with 5 columns and 9 rows
    cellW = imgW / 5   -- ~128px per col
    cellH = imgH / 9   -- ~71px per row
    npcScale = 32 / cellH  -- scale to draw at 32px height

    for row = 0, 8 do
        local name = NPC_NAMES_ORDER[row + 1]
        npcQuads[name] = {
            down  = love.graphics.newQuad(0 * cellW, row * cellH, cellW, cellH, imgW, imgH),
            up    = love.graphics.newQuad(1 * cellW, row * cellH, cellW, cellH, imgW, imgH),
            left  = love.graphics.newQuad(2 * cellW, row * cellH, cellW, cellH, imgW, imgH),
            right = love.graphics.newQuad(3 * cellW, row * cellH, cellW, cellH, imgW, imgH),
            emotion = love.graphics.newQuad(4 * cellW, row * cellH, cellW, cellH, imgW, imgH),
        }
    end
end

function NPC.new(config)
    NPC.loadSpritesheet()

    local self = setmetatable({}, NPC)
    self.x = config.x or 0
    self.y = config.y or 0
    self.w = 20
    self.h = 20
    self.name = config.name or "Villager"
    self.dialogueId = config.dialogueId or "default"
    self.minigameId = config.minigameId or nil
    self.heartPiece = config.heartPiece or false
    self.heartCollected = false
    self.interacted = false
    self.interactRadius = 50
    self.requiredHearts = config.requiredHearts or 0
    self.visible = (self.requiredHearts == 0)

    -- Visual
    self.skinColor = config.skinColor or {0.85, 0.70, 0.55}
    self.hairColor = config.hairColor or {0.5, 0.3, 0.1}
    self.shirtColor = config.shirtColor or {0.8, 0.3, 0.3}
    self.dir = config.dir or "down"

    -- Idle animation
    self.animTimer = math.random() * 3
    self.bobOffset = 0

    -- Appear animation
    self.appearTimer = 0
    self.appearing = false

    return self
end

function NPC:update(dt)
    self.animTimer = self.animTimer + dt
    self.bobOffset = math.sin(self.animTimer * 1.5) * 1.5

    -- Occasionally change facing direction for life
    if math.random() < 0.002 then
        local dirs = {"down", "left", "right", "down"}
        self.dir = dirs[math.random(#dirs)]
    end
end

function NPC:isPlayerNear(player)
    local dx = (self.x + self.w/2) - player:getCenterX()
    local dy = (self.y + self.h/2) - player:getCenterY()
    return (dx * dx + dy * dy) < self.interactRadius * self.interactRadius
end

function NPC:draw()
    -- Shadow
    love.graphics.setColor(0, 0, 0, 0.2)
    love.graphics.ellipse("fill", self.x + self.w/2, self.y + self.h + 2, 10, 4)

    love.graphics.setColor(1, 1, 1)

    -- Try spritesheet first
    local quads = npcQuads[self.name]
    if quads and spritesheet then
        local quad = quads[self.dir] or quads.down
        local drawX = self.x + self.w/2 - (cellW * npcScale)/2
        local drawY = self.y + self.h - (cellH * npcScale) + self.bobOffset
        love.graphics.draw(spritesheet, quad, drawX, drawY, 0, npcScale, npcScale)
    else
        -- Fallback: procedural drawing
        self:drawProcedural()
    end

    -- Heart indicator
    if self.heartPiece and not self.heartCollected then
        local glow = math.sin(self.animTimer * 3) * 0.3 + 0.7
        love.graphics.setColor(1, 0.3, 0.5, glow)
        local hx = self.x + self.w / 2
        local hy = self.y - 12 + self.bobOffset
        love.graphics.circle("fill", hx - 3, hy, 4)
        love.graphics.circle("fill", hx + 3, hy, 4)
        love.graphics.polygon("fill", hx - 6, hy + 1, hx + 6, hy + 1, hx, hy + 7)
    end

    -- Name tag
    love.graphics.setColor(0, 0, 0, 0.6)
    local nameW = love.graphics.getFont():getWidth(self.name)
    love.graphics.rectangle("fill", self.x + self.w/2 - nameW/2 - 3, self.y + self.h + 6, nameW + 6, 14, 3, 3)
    love.graphics.setColor(1, 1, 0.9)
    love.graphics.printf(self.name, self.x + self.w/2 - nameW/2, self.y + self.h + 8, nameW + 2, "center")
    love.graphics.setColor(1, 1, 1)
end

function NPC:drawProcedural()
    -- Fallback procedural drawing (same as before)
    local cx = self.x + self.w / 2
    local cy = self.y + self.h / 2 + self.bobOffset

    -- Body
    love.graphics.setColor(self.shirtColor)
    love.graphics.rectangle("fill", cx - 7, cy - 2, 14, 10)

    -- Head
    love.graphics.setColor(self.skinColor)
    love.graphics.circle("fill", cx, cy - 7, 7)

    -- Hair
    love.graphics.setColor(self.hairColor)
    love.graphics.arc("fill", cx, cy - 8, 7.5, math.pi, 2 * math.pi)

    -- Eyes
    if self.dir == "down" then
        love.graphics.setColor(1, 1, 1)
        love.graphics.circle("fill", cx - 3, cy - 7, 2)
        love.graphics.circle("fill", cx + 3, cy - 7, 2)
        love.graphics.setColor(0.15, 0.15, 0.15)
        love.graphics.circle("fill", cx - 3, cy - 6.5, 1)
        love.graphics.circle("fill", cx + 3, cy - 6.5, 1)
    end

    -- Legs
    love.graphics.setColor(0.3, 0.3, 0.4)
    love.graphics.rectangle("fill", cx - 5, cy + 8, 4, 8)
    love.graphics.rectangle("fill", cx + 1, cy + 8, 4, 8)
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
