-- Menu state: title screen with sprite-based background
local Menu = {}
Menu.__index = Menu

function Menu.new()
    local self = setmetatable({}, Menu)
    self.heartBeat = 0
    self.titleAlpha = 0
    self.fadeIn = true
    self.particles = {}

    -- Load title screen image (top half of title_ending.png)
    self.bgImage = love.graphics.newImage("assets/sprites/title_ending.png")
    self.bgImage:setFilter("nearest", "nearest")

    local imgW, imgH = self.bgImage:getDimensions()
    -- Title screen is the top half
    self.titleQuad = love.graphics.newQuad(0, 0, imgW, imgH / 2, imgW, imgH)
    self.bgScale = love.graphics.getWidth() / imgW

    -- Floating heart particles
    for _ = 1, 30 do
        table.insert(self.particles, {
            x = math.random(0, 800),
            y = math.random(0, 600),
            size = math.random(3, 8),
            speed = math.random(10, 40),
            alpha = math.random() * 0.4 + 0.1,
            wobble = math.random() * math.pi * 2,
        })
    end

    return self
end

function Menu:update(dt)
    self.heartBeat = self.heartBeat + dt

    if self.fadeIn then
        self.titleAlpha = math.min(1, self.titleAlpha + dt * 0.8)
    end

    for _, p in ipairs(self.particles) do
        p.y = p.y - p.speed * dt
        p.wobble = p.wobble + dt
        p.x = p.x + math.sin(p.wobble) * 0.5
        if p.y < -20 then
            p.y = 620
            p.x = math.random(0, 800)
        end
    end
end

function Menu:draw()
    local screenW = love.graphics.getWidth()
    local screenH = love.graphics.getHeight()

    -- Draw title sprite as full-screen background
    love.graphics.setColor(1, 1, 1, self.titleAlpha)
    local scaleX = screenW / (love.graphics.getWidth())  -- already 1:1
    local imgW, imgH = self.bgImage:getDimensions()
    local bgScaleX = screenW / imgW
    local bgScaleY = screenH / (imgH / 2)
    love.graphics.draw(self.bgImage, self.titleQuad, 0, 0, 0, bgScaleX, bgScaleY)

    -- Overlay floating hearts on top
    for _, p in ipairs(self.particles) do
        love.graphics.setColor(1, 0.3, 0.5, p.alpha * self.titleAlpha)
        self:drawSmallHeart(p.x, p.y, p.size)
    end

    -- Pulsing overlay on the heart area
    local pulse = math.sin(self.heartBeat * 2) * 0.15
    love.graphics.setColor(1, 0.8, 0.3, pulse * self.titleAlpha)
    love.graphics.rectangle("fill", 0, 0, screenW, screenH)

    -- Start prompt (overlaid on top of sprite)
    local blink = math.sin(self.heartBeat * 3) * 0.3 + 0.7
    love.graphics.setColor(1, 0.9, 0.5, blink * self.titleAlpha)
    love.graphics.printf("<3 Press ENTER to begin <3", 0, screenH - 80, screenW, "center")

    -- Controls info
    love.graphics.setColor(0.7, 0.7, 0.8, self.titleAlpha * 0.7)
    love.graphics.printf("WASD/Arrows: Move  |  E: Interact  |  Tab: Inventory", 0, screenH - 40, screenW, "center")

    love.graphics.setColor(1, 1, 1)
end

function Menu:drawSmallHeart(cx, cy, size)
    local r = size * 0.45
    love.graphics.circle("fill", cx - r * 0.6, cy - r * 0.3, r)
    love.graphics.circle("fill", cx + r * 0.6, cy - r * 0.3, r)
    love.graphics.polygon("fill",
        cx - size * 0.7, cy,
        cx + size * 0.7, cy,
        cx, cy + size * 0.7
    )
end

return Menu
