-- Camera module: Pokemon / Stardew Valley style smooth grid-aligned scrolling
-- Camera follows the player with lerp, snaps to pixel boundaries, clamped to map bounds
local Camera = {}
Camera.__index = Camera

function Camera.new(x, y)
    local self = setmetatable({}, Camera)
    self.x = x or 0
    self.y = y or 0
    self.targetX = self.x
    self.targetY = self.y
    self.smoothing = 4  -- lower = smoother/slower pan like Pokemon
    self.screenW = love.graphics.getWidth()
    self.screenH = love.graphics.getHeight()

    -- Deadzone - camera doesn't move until player leaves this center area
    -- This mimics Pokemon's "snap to zone" feel
    self.deadzoneW = 60  -- pixels from center before camera starts following
    self.deadzoneH = 40

    -- Shake effect
    self.shakeTimer = 0
    self.shakeIntensity = 0
    self.shakeOffsetX = 0
    self.shakeOffsetY = 0

    return self
end

function Camera:follow(targetX, targetY, mapWidth, mapHeight)
    -- Center position the camera wants to be at
    local desiredX = targetX - self.screenW / 2
    local desiredY = targetY - self.screenH / 2

    -- Current center of view
    local currentCenterX = self.targetX + self.screenW / 2
    local currentCenterY = self.targetY + self.screenH / 2

    -- Only update target if player moves outside deadzone
    local diffX = targetX - currentCenterX
    local diffY = targetY - currentCenterY

    if math.abs(diffX) > self.deadzoneW then
        self.targetX = desiredX + (diffX > 0 and -self.deadzoneW or self.deadzoneW)
    end
    if math.abs(diffY) > self.deadzoneH then
        self.targetY = desiredY + (diffY > 0 and -self.deadzoneH or self.deadzoneH)
    end

    -- Clamp to map bounds
    if mapWidth and mapHeight then
        self.targetX = math.max(0, math.min(self.targetX, mapWidth - self.screenW))
        self.targetY = math.max(0, math.min(self.targetY, mapHeight - self.screenH))
    end
end

function Camera:update(dt)
    -- Smooth lerp towards target (slower = more cinematic)
    self.x = self.x + (self.targetX - self.x) * self.smoothing * dt
    self.y = self.y + (self.targetY - self.y) * self.smoothing * dt

    -- Screen shake
    if self.shakeTimer > 0 then
        self.shakeTimer = self.shakeTimer - dt
        self.shakeOffsetX = (math.random() - 0.5) * self.shakeIntensity * 2
        self.shakeOffsetY = (math.random() - 0.5) * self.shakeIntensity * 2
        self.shakeIntensity = self.shakeIntensity * 0.92  -- decay
    else
        self.shakeOffsetX = 0
        self.shakeOffsetY = 0
    end
end

function Camera:shake(intensity, duration)
    self.shakeIntensity = intensity or 5
    self.shakeTimer = duration or 0.3
end

function Camera:apply()
    love.graphics.push()
    love.graphics.translate(
        -math.floor(self.x + self.shakeOffsetX),
        -math.floor(self.y + self.shakeOffsetY)
    )
end

function Camera:release()
    love.graphics.pop()
end

return Camera
