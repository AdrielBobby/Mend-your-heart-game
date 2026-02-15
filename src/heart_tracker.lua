-- Heart Tracker module: tracks 8 heart pieces, renders the heart HUD
local HeartTracker = {}
HeartTracker.__index = HeartTracker

function HeartTracker.new()
    local self = setmetatable({}, HeartTracker)
    self.totalPieces = 8
    self.collected = 0
    self.pieces = {} -- which pieces are collected (1-8)
    for i = 1, self.totalPieces do
        self.pieces[i] = false
    end
    self.animTimer = 0
    self.flashTimer = 0
    self.justCollected = false
    
    -- Load heart piece images
    self.pieceImages = {}
    for i = 1, 5 do
        local path = "assets/sprites/items_individual/heart_piece" .. i .. ".png"
        local ok, img = pcall(love.graphics.newImage, path)
        if ok then
            table.insert(self.pieceImages, img)
        end
    end
    
    return self
end

function HeartTracker:collect(pieceIndex)
    if pieceIndex < 1 or pieceIndex > self.totalPieces then return false end
    if self.pieces[pieceIndex] then return false end -- already collected
    self.pieces[pieceIndex] = true
    self.collected = self.collected + 1
    self.flashTimer = 1.5
    self.justCollected = true
    return true
end

function HeartTracker:isComplete()
    return self.collected >= self.totalPieces
end

function HeartTracker:update(dt)
    self.animTimer = self.animTimer + dt
    if self.flashTimer > 0 then
        self.flashTimer = self.flashTimer - dt
        if self.flashTimer <= 0 then
            self.justCollected = false
        end
    end
end

function HeartTracker:draw()
    local x = 10
    local y = 10
    local heartSize = 18
    local spacing = 4

    -- Background panel
    local panelW = (heartSize + spacing) * 4 + spacing + 10
    local panelH = (heartSize + spacing) * 2 + spacing + 30
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", x - 5, y - 5, panelW, panelH, 6, 6)

    -- Title
    love.graphics.setColor(1, 0.85, 0.9)
    love.graphics.print("<3 Heart Pieces", x, y)

    -- Draw 8 heart pieces in 2 rows of 4
    local startY = y + 20
    for i = 1, self.totalPieces do
        local col = ((i - 1) % 4)
        local row = math.floor((i - 1) / 4)
        local hx = x + col * (heartSize + spacing)
        local hy = startY + row * (heartSize + spacing)

        if self.pieces[i] then
            -- Collected - glowing heart
            local glow = 0.7 + math.sin(self.animTimer * 2 + i) * 0.3
            love.graphics.setColor(1, 0.25, 0.4, glow)
            self:drawHeart(hx + heartSize/2, hy + heartSize/2, heartSize/2, i)

            -- Sparkle effect
            if self.justCollected and i == self.collected then
                local sparkle = self.flashTimer / 1.5
                love.graphics.setColor(1, 1, 0.8, sparkle)
                love.graphics.circle("fill", hx + heartSize/2, hy + heartSize/2, heartSize/2 + sparkle * 8)
            end
        else
            -- Not collected - gray silhouette
            love.graphics.setColor(0.2, 0.2, 0.2, 0.5)
            self:drawHeart(hx + heartSize/2, hy + heartSize/2, heartSize/2, i)
        end
    end

    -- Counter text
    love.graphics.setColor(1, 1, 1, 0.9)
    love.graphics.print(self.collected .. "/" .. self.totalPieces, x, startY + (heartSize + spacing) * 2 + 2)

    love.graphics.setColor(1, 1, 1)
end

function HeartTracker:drawHeart(cx, cy, size, pieceIndex)
    -- Determine which image to use (cycle through 1-5)
    local imgIndex = ((pieceIndex - 1) % #self.pieceImages) + 1
    local img = self.pieceImages[imgIndex]
    
    if img then
        local scale = (size * 2) / img:getWidth()
        -- center offset
        local ox = img:getWidth() / 2
        local oy = img:getHeight() / 2
        love.graphics.draw(img, cx, cy, 0, scale, scale, ox, oy)
    else
        -- Fallback procedural draw
        local r = size * 0.45
        love.graphics.circle("fill", cx - r * 0.6, cy - r * 0.3, r)
        love.graphics.circle("fill", cx + r * 0.6, cy - r * 0.3, r)
        love.graphics.polygon("fill",
            cx - size * 0.7, cy,
            cx + size * 0.7, cy,
            cx, cy + size * 0.7
        )
    end
end

return HeartTracker
