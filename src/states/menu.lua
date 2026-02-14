-- Menu state: title screen
local Menu = {}
Menu.__index = Menu

function Menu.new()
    local self = setmetatable({}, Menu)
    self.heartBeat = 0
    self.titleAlpha = 0
    self.fadeIn = true
    self.particles = {}

    -- Generate floating heart particles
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

    -- Animate particles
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

    -- Dark gradient background
    for i = 0, screenH, 2 do
        local t = i / screenH
        love.graphics.setColor(0.08 + t * 0.05, 0.02 + t * 0.02, 0.12 + t * 0.06)
        love.graphics.line(0, i, screenW, i)
    end

    -- Floating heart particles
    for _, p in ipairs(self.particles) do
        love.graphics.setColor(1, 0.3, 0.5, p.alpha)
        self:drawSmallHeart(p.x, p.y, p.size)
    end

    -- Big pulsing heart
    local pulse = 1 + math.sin(self.heartBeat * 2) * 0.1
    local baseSize = 60 * pulse
    love.graphics.setColor(0.9, 0.15, 0.3, self.titleAlpha * 0.8)
    self:drawSmallHeart(screenW / 2, 180, baseSize)

    -- Crack lines on heart
    love.graphics.setColor(0, 0, 0, self.titleAlpha * 0.6)
    love.graphics.setLineWidth(2)
    local cx, cy = screenW / 2, 180
    love.graphics.line(cx, cy - 20, cx - 5, cy + 10)
    love.graphics.line(cx - 5, cy + 10, cx + 3, cy + 25)
    love.graphics.line(cx + 8, cy - 15, cx + 12, cy + 5)
    love.graphics.line(cx - 15, cy, cx - 20, cy + 15)
    love.graphics.setLineWidth(1)

    -- Title
    love.graphics.setColor(1, 0.85, 0.9, self.titleAlpha)
    love.graphics.printf("MEND MY HEART", 0, 270, screenW, "center")

    -- Subtitle
    love.graphics.setColor(0.9, 0.7, 0.8, self.titleAlpha * 0.8)
    love.graphics.printf("A Valentine's Day Journey", 0, 300, screenW, "center")

    -- Story teaser
    love.graphics.setColor(0.7, 0.6, 0.7, self.titleAlpha * 0.6)
    love.graphics.printf(
        "Your heart has shattered into 8 pieces.\nTravel through the village, meet people who've healed,\nand learn the true meaning of love.",
        100, 350, screenW - 200, "center"
    )

    -- Start prompt
    local blink = math.sin(self.heartBeat * 3) * 0.3 + 0.7
    love.graphics.setColor(1, 0.9, 0.5, blink * self.titleAlpha)
    love.graphics.printf("<3 Press ENTER to begin <3", 0, 470, screenW, "center")

    -- Controls info
    love.graphics.setColor(0.5, 0.5, 0.6, self.titleAlpha * 0.5)
    love.graphics.printf("WASD/Arrows: Move  |  E: Interact  |  Tab: Inventory", 0, 540, screenW, "center")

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
