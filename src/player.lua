-- Player module: individual sprites per direction with full 4-frame walk cycle
-- Walk cycle: idle → walk1 → walk2 → walk3 (repeating)
local Player = {}
Player.__index = Player

function Player.new(x, y)
    local self = setmetatable({}, Player)
    self.x = x or 100
    self.y = y or 100
    self.w = 20
    self.h = 20
    self.speed = 140
    self.dir = "down"
    self.moving = false

    -- Walk animation: 4-frame cycle
    self.animTimer = 0
    self.animFrame = 1  -- 1=idle, 2=walk1, 3=walk2, 4=walk3
    self.animSpeed = 0.1  -- seconds per frame (faster for smoother walk)

    -- Visual size
    self.drawW = 32
    self.drawH = 32

    -- Load all sprites: 4 idle + 12 walk frames = 16 total
    -- Each is an individual 640x640 high-res image
    local dirs = {"down", "up", "left", "right"}
    self.sprites = {}  -- sprites[dir][frame] where frame: 1=idle, 2=walk1, 3=walk2, 4=walk3

    for _, dir in ipairs(dirs) do
        self.sprites[dir] = {}

        -- Frame 1: idle
        local idlePath = "assets/sprites/player/" .. dir .. ".png"
        local ok, img = pcall(love.graphics.newImage, idlePath)
        if ok then
            img:setFilter("nearest", "nearest")
            self.sprites[dir][1] = img
        end

        -- Frames 2-4: walk1, walk2, walk3
        for f = 1, 3 do
            local walkPath = "assets/sprites/player/walk/" .. dir .. "_walk" .. f .. ".png"
            local ok2, img2 = pcall(love.graphics.newImage, walkPath)
            if ok2 then
                img2:setFilter("nearest", "nearest")
                self.sprites[dir][f + 1] = img2
            end
        end
    end

    -- Precompute scales per sprite
    self.scales = {}
    for _, dir in ipairs(dirs) do
        self.scales[dir] = {}
        for f = 1, 4 do
            local img = self.sprites[dir][f]
            if img then
                local w = img:getWidth()
                self.scales[dir][f] = self.drawW / w
            end
        end
    end

    return self
end

function Player:getCenterX()
    return self.x + self.w / 2
end

function Player:getCenterY()
    return self.y + self.h / 2
end

function Player:update(dt, tilemap)
    local dx, dy = 0, 0
    self.moving = false

    if love.keyboard.isDown("w") or love.keyboard.isDown("up") then
        dy = -1; self.dir = "up"; self.moving = true
    elseif love.keyboard.isDown("s") or love.keyboard.isDown("down") then
        dy = 1; self.dir = "down"; self.moving = true
    end

    if love.keyboard.isDown("a") or love.keyboard.isDown("left") then
        dx = -1; self.dir = "left"; self.moving = true
    elseif love.keyboard.isDown("d") or love.keyboard.isDown("right") then
        dx = 1; self.dir = "right"; self.moving = true
    end

    -- Normalize diagonal
    if dx ~= 0 and dy ~= 0 then
        local len = math.sqrt(dx*dx + dy*dy)
        dx = dx / len
        dy = dy / len
    end

    -- Move with collision
    local newX = self.x + dx * self.speed * dt
    if not tilemap:checkCollision(newX, self.y, self.w, self.h) then
        self.x = newX
    end

    local newY = self.y + dy * self.speed * dt
    if not tilemap:checkCollision(self.x, newY, self.w, self.h) then
        self.y = newY
    end

    -- Walk animation cycle: idle → walk1 → walk2 → walk3 → idle → ...
    if self.moving then
        self.animTimer = self.animTimer + dt
        if self.animTimer >= self.animSpeed then
            self.animTimer = self.animTimer - self.animSpeed
            self.animFrame = self.animFrame % 4 + 1
        end
    else
        self.animFrame = 1  -- reset to idle
        self.animTimer = 0
    end
end

function Player:draw()
    local drawX = self.x + self.w/2 - self.drawW/2
    local drawY = self.y + self.h - self.drawH

    -- Shadow
    love.graphics.setColor(0, 0, 0, 0.2)
    love.graphics.ellipse("fill", drawX + self.drawW/2, drawY + self.drawH - 2, 10, 4)

    -- Current sprite
    love.graphics.setColor(1, 1, 1)
    local sprite = self.sprites[self.dir] and self.sprites[self.dir][self.animFrame]
    local scale = self.scales[self.dir] and self.scales[self.dir][self.animFrame]

    if sprite and scale then
        love.graphics.draw(sprite, drawX, drawY, 0, scale, scale)
    else
        -- Fallback: colored rectangle
        love.graphics.setColor(0.3, 0.55, 0.85)
        love.graphics.rectangle("fill", self.x, self.y, self.w, self.h)
    end

    love.graphics.setColor(1, 1, 1)
end

return Player
