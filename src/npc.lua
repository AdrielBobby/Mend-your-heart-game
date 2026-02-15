-- NPC module: sprite-based rendering with directional views
local NPC = {}
NPC.__index = NPC

-- Shared individual NPC images (loaded once)
local npcImages = {}  -- [npcName][direction] = image
local npcScales = {}  -- [npcName] = scale factor
local imgLoaded = false

-- NPC display name -> folder name mapping
local NPC_FOLDER_MAP = {
    ["Coach Raj"]    = "coach_raj",
    ["Lily"]         = "lily",
    ["Arun"]         = "arun",
    ["Meera"]        = "meera",
    ["Dev"]          = "dev",
    ["Priya"]        = "priya",
    ["Uncle Mohan"]  = "uncle_mohan",
    ["Sam"]          = "sam",
    ["Dr. Asha"]     = "dr_asha",
}

function NPC.loadSpritesheet()
    if imgLoaded then return end
    imgLoaded = true

    local dirs = {"down", "up", "left", "right", "emotion"}

    for displayName, folderName in pairs(NPC_FOLDER_MAP) do
        npcImages[displayName] = {}
        for _, dir in ipairs(dirs) do
            local path = "assets/sprites/npcs_individual/" .. folderName .. "/" .. dir .. ".png"
            local ok, img = pcall(love.graphics.newImage, path)
            if ok then
                img:setFilter("nearest", "nearest")
                npcImages[displayName][dir] = img
                if not npcScales[displayName] then
                    npcScales[displayName] = 32 / img:getHeight()
                end
            end
        end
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

    -- Try individual sprites first
    local imgs = npcImages[self.name]
    local scale = npcScales[self.name]
    if imgs and scale then
        local img = imgs[self.dir] or imgs["down"]
        if img then
            local iw, ih = img:getDimensions()
            local drawX = self.x + self.w/2 - (iw * scale)/2
            local drawY = self.y + self.h - (ih * scale) + self.bobOffset
            love.graphics.draw(img, drawX, drawY, 0, scale, scale)
        else
            self:drawProcedural()
        end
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
