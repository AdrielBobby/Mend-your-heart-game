-- Player module: movement, animation, collision
local Player = {}
Player.__index = Player

function Player.new(x, y)
    local self = setmetatable({}, Player)
    self.x = x or 100
    self.y = y or 100
    self.w = 20  -- hitbox width (smaller than sprite)
    self.h = 20  -- hitbox height
    self.speed = 140
    self.dir = "down" -- facing direction
    self.moving = false

    -- Animation
    self.animTimer = 0
    self.animFrame = 1
    self.animSpeed = 0.15

    -- Visual size (drawn larger than hitbox)
    self.drawW = 32
    self.drawH = 32

    -- Colors for procedural character
    self.skinColor = {0.92, 0.75, 0.60}
    self.hairColor = {0.25, 0.18, 0.12}
    self.shirtColor = {0.30, 0.55, 0.85}
    self.pantsColor = {0.25, 0.25, 0.40}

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

    -- Move with collision (X then Y separately)
    local newX = self.x + dx * self.speed * dt
    if not tilemap:checkCollision(newX, self.y, self.w, self.h) then
        self.x = newX
    end

    local newY = self.y + dy * self.speed * dt
    if not tilemap:checkCollision(self.x, newY, self.w, self.h) then
        self.y = newY
    end

    -- Animation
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

    -- Bob animation
    local bob = 0
    if self.moving then
        bob = math.sin(love.timer.getTime() * 10) * 1.5
    end

    -- Shadow
    love.graphics.setColor(0, 0, 0, 0.2)
    love.graphics.ellipse("fill", drawX + self.drawW/2, drawY + self.drawH - 2, 10, 4)

    local cx = drawX + self.drawW / 2
    local cy = drawY + self.drawH / 2 + bob

    -- Legs
    love.graphics.setColor(self.pantsColor)
    if self.moving then
        local legOff = math.sin(love.timer.getTime() * 10) * 3
        love.graphics.rectangle("fill", cx - 6, cy + 6, 4, 10)
        love.graphics.rectangle("fill", cx + 2, cy + 6 + legOff * 0.3, 4, 10)
    else
        love.graphics.rectangle("fill", cx - 6, cy + 6, 4, 10)
        love.graphics.rectangle("fill", cx + 2, cy + 6, 4, 10)
    end

    -- Body
    love.graphics.setColor(self.shirtColor)
    love.graphics.rectangle("fill", cx - 7, cy - 2, 14, 10)

    -- Arms
    if self.moving then
        local armSwing = math.sin(love.timer.getTime() * 10) * 4
        love.graphics.rectangle("fill", cx - 10, cy + armSwing * 0.3, 3, 8)
        love.graphics.rectangle("fill", cx + 7, cy - armSwing * 0.3, 3, 8)
    else
        love.graphics.rectangle("fill", cx - 10, cy, 3, 8)
        love.graphics.rectangle("fill", cx + 7, cy, 3, 8)
    end

    -- Head
    love.graphics.setColor(self.skinColor)
    love.graphics.circle("fill", cx, cy - 7, 7)

    -- Hair
    love.graphics.setColor(self.hairColor)
    if self.dir == "down" then
        love.graphics.arc("fill", cx, cy - 8, 7.5, math.pi, 2 * math.pi)
    elseif self.dir == "up" then
        love.graphics.circle("fill", cx, cy - 7, 7.5)
    elseif self.dir == "left" then
        love.graphics.arc("fill", cx, cy - 8, 7.5, math.pi * 0.7, math.pi * 1.8)
    elseif self.dir == "right" then
        love.graphics.arc("fill", cx, cy - 8, 7.5, -math.pi * 0.8, math.pi * 0.3)
    end

    -- Eyes (only when facing down or side)
    if self.dir == "down" then
        love.graphics.setColor(1, 1, 1)
        love.graphics.circle("fill", cx - 3, cy - 7, 2)
        love.graphics.circle("fill", cx + 3, cy - 7, 2)
        love.graphics.setColor(0.15, 0.15, 0.15)
        love.graphics.circle("fill", cx - 3, cy - 6.5, 1)
        love.graphics.circle("fill", cx + 3, cy - 6.5, 1)
    elseif self.dir == "left" then
        love.graphics.setColor(1, 1, 1)
        love.graphics.circle("fill", cx - 4, cy - 7, 2)
        love.graphics.setColor(0.15, 0.15, 0.15)
        love.graphics.circle("fill", cx - 4.5, cy - 6.5, 1)
    elseif self.dir == "right" then
        love.graphics.setColor(1, 1, 1)
        love.graphics.circle("fill", cx + 4, cy - 7, 2)
        love.graphics.setColor(0.15, 0.15, 0.15)
        love.graphics.circle("fill", cx + 4.5, cy - 6.5, 1)
    end

    love.graphics.setColor(1, 1, 1)
end

return Player
