-- Player module: individual sprite per direction, Pokemon-style rendering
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

    -- Animation
    self.animTimer = 0
    self.animFrame = 1
    self.animSpeed = 0.15

    -- Visual size
    self.drawW = 32
    self.drawH = 32

    -- Load individual direction sprites
    self.sprites = {
        down  = love.graphics.newImage("assets/sprites/player/down.png"),
        up    = love.graphics.newImage("assets/sprites/player/up.png"),
        left  = love.graphics.newImage("assets/sprites/player/left.png"),
        right = love.graphics.newImage("assets/sprites/player/right.png"),
    }

    for _, img in pairs(self.sprites) do
        img:setFilter("nearest", "nearest")
    end

    -- Precompute scales per direction
    self.scales = {}
    for dir, img in pairs(self.sprites) do
        local w, h = img:getDimensions()
        self.scales[dir] = {
            sx = self.drawW / w,
            sy = self.drawH / h,
        }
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

    -- Walk animation (bob effect)
    if self.moving then
        self.animTimer = self.animTimer + dt
        if self.animTimer >= self.animSpeed then
            self.animTimer = 0
            self.animFrame = self.animFrame % 4 + 1
        end
    else
        self.animFrame = 1
        self.animTimer = 0
    end
end

function Player:draw()
    local drawX = self.x + self.w/2 - self.drawW/2
    local drawY = self.y + self.h - self.drawH

    -- Bob when walking
    local bob = 0
    if self.moving then
        bob = math.sin(love.timer.getTime() * 10) * 1.5
    end

    -- Shadow
    love.graphics.setColor(0, 0, 0, 0.2)
    love.graphics.ellipse("fill", drawX + self.drawW/2, drawY + self.drawH - 2, 10, 4)

    -- Draw current direction sprite
    love.graphics.setColor(1, 1, 1)
    local sprite = self.sprites[self.dir]
    local sc = self.scales[self.dir]
    if sprite and sc then
        love.graphics.draw(sprite, drawX, drawY + bob, 0, sc.sx, sc.sy)
    end

    love.graphics.setColor(1, 1, 1)
end

return Player
