-- Camera module: follows the player with smooth lerp, clamped to map bounds
local Camera = {}
Camera.__index = Camera

function Camera.new(x, y)
    local self = setmetatable({}, Camera)
    self.x = x or 0
    self.y = y or 0
    self.targetX = self.x
    self.targetY = self.y
    self.smoothing = 5 -- higher = snappier
    self.screenW = love.graphics.getWidth()
    self.screenH = love.graphics.getHeight()
    return self
end

function Camera:follow(targetX, targetY, mapWidth, mapHeight)
    self.targetX = targetX - self.screenW / 2
    self.targetY = targetY - self.screenH / 2

    -- Clamp to map bounds
    if mapWidth and mapHeight then
        self.targetX = math.max(0, math.min(self.targetX, mapWidth - self.screenW))
        self.targetY = math.max(0, math.min(self.targetY, mapHeight - self.screenH))
    end
end

function Camera:update(dt)
    self.x = self.x + (self.targetX - self.x) * self.smoothing * dt
    self.y = self.y + (self.targetY - self.y) * self.smoothing * dt
end

function Camera:apply()
    love.graphics.push()
    love.graphics.translate(-math.floor(self.x), -math.floor(self.y))
end

function Camera:release()
    love.graphics.pop()
end

return Camera
