-- Ending state: heart mending animation + message
local Ending = {}
Ending.__index = Ending

function Ending.new()
    local self = setmetatable({}, Ending)
    self.timer = 0
    self.phase = 1  -- 1: pieces flying in, 2: heart glow, 3: message
    self.pieces = {}
    self.heartGlow = 0
    self.messageAlpha = 0
    self.particles = {}
    self.done = false

    -- Create 8 heart pieces scattered
    for i = 1, 8 do
        local angle = (i - 1) * (math.pi * 2 / 8)
        table.insert(self.pieces, {
            x = 400 + math.cos(angle) * 300,
            y = 300 + math.sin(angle) * 250,
            targetX = 400 + math.cos(angle) * 15,
            targetY = 300 + math.sin(angle) * 15,
            rotation = math.random() * math.pi * 2,
            arrived = false,
        })
    end

    return self
end

function Ending:update(dt)
    self.timer = self.timer + dt

    if self.phase == 1 then
        -- Pieces flying toward center
        local allArrived = true
        for _, p in ipairs(self.pieces) do
            if not p.arrived then
                p.x = p.x + (p.targetX - p.x) * 2 * dt
                p.y = p.y + (p.targetY - p.y) * 2 * dt
                p.rotation = p.rotation + dt * 3

                if math.abs(p.x - p.targetX) < 2 and math.abs(p.y - p.targetY) < 2 then
                    p.arrived = true
                    -- Spawn sparkles
                    for j = 1, 5 do
                        table.insert(self.particles, {
                            x = p.x, y = p.y,
                            vx = (math.random() - 0.5) * 100,
                            vy = (math.random() - 0.5) * 100,
                            life = 1,
                            size = math.random(2, 5),
                        })
                    end
                else
                    allArrived = false
                end
            end
        end
        if allArrived then
            self.phase = 2
            self.timer = 0
        end

    elseif self.phase == 2 then
        -- Heart glowing
        self.heartGlow = math.min(1, self.timer / 2)
        if self.timer > 3 then
            self.phase = 3
            self.timer = 0
        end

    elseif self.phase == 3 then
        -- Message fading in
        self.messageAlpha = math.min(1, self.timer / 2)
    end

    -- Update particles
    for i = #self.particles, 1, -1 do
        local p = self.particles[i]
        p.x = p.x + p.vx * dt
        p.y = p.y + p.vy * dt
        p.life = p.life - dt
        if p.life <= 0 then
            table.remove(self.particles, i)
        end
    end
end

function Ending:draw()
    local screenW = love.graphics.getWidth()
    local screenH = love.graphics.getHeight()

    -- Dark background with slight pink tint
    for i = 0, screenH, 2 do
        local t = i / screenH
        love.graphics.setColor(0.1 + t * 0.05, 0.02, 0.08 + t * 0.08)
        love.graphics.line(0, i, screenW, i)
    end

    -- Draw pieces (phase 1)
    if self.phase == 1 then
        for _, p in ipairs(self.pieces) do
            love.graphics.push()
            love.graphics.translate(p.x, p.y)
            love.graphics.rotate(p.rotation)
            love.graphics.setColor(1, 0.25, 0.4, 0.8)
            love.graphics.polygon("fill", -8, -5, 8, -5, 0, 8)
            love.graphics.pop()
        end
    end

    -- Draw mended heart (phase 2+)
    if self.phase >= 2 then
        local cx, cy = 400, 280
        local size = 80

        -- Glow
        if self.heartGlow > 0 then
            for r = 5, 1, -1 do
                love.graphics.setColor(1, 0.3, 0.5, self.heartGlow * 0.1 * r)
                local gs = size + r * 15
                self:drawHeart(cx, cy, gs)
            end
        end

        -- Main heart
        love.graphics.setColor(1, 0.2, 0.4, self.heartGlow)
        self:drawHeart(cx, cy, size)

        -- Golden shimmer
        local shimmer = math.sin(self.timer * 3) * 0.3 + 0.7
        love.graphics.setColor(1, 0.85, 0.5, self.heartGlow * shimmer * 0.4)
        self:drawHeart(cx, cy, size * 0.8)
    end

    -- Sparkle particles
    for _, p in ipairs(self.particles) do
        love.graphics.setColor(1, 0.8, 0.4, p.life)
        love.graphics.circle("fill", p.x, p.y, p.size * p.life)
    end

    -- Message (phase 3)
    if self.phase >= 3 then
        love.graphics.setColor(1, 0.9, 0.95, self.messageAlpha)
        love.graphics.printf("Your heart is whole again.", 0, 380, screenW, "center")

        love.graphics.setColor(0.9, 0.75, 0.85, self.messageAlpha * 0.8)
        love.graphics.printf(
            "Not because someone else completed it...\nbut because YOU chose to heal.\n\n" ..
            "Through basketball, art, gardens, and music,\nyou discovered the greatest love of all:\n\n",
            100, 420, screenW - 200, "center"
        )

        love.graphics.setColor(1, 0.85, 0.5, self.messageAlpha)
        love.graphics.printf("SELF LOVE", 0, 530, screenW, "center")

        local blink = math.sin(self.timer * 2) * 0.3 + 0.7
        love.graphics.setColor(1, 1, 1, self.messageAlpha * blink * 0.5)
        love.graphics.printf("Happy Valentine's Day <3", 0, 565, screenW, "center")
    end

    love.graphics.setColor(1, 1, 1)
end

function Ending:drawHeart(cx, cy, size)
    local r = size * 0.45
    love.graphics.circle("fill", cx - r * 0.6, cy - r * 0.3, r)
    love.graphics.circle("fill", cx + r * 0.6, cy - r * 0.3, r)
    love.graphics.polygon("fill",
        cx - size * 0.7, cy,
        cx + size * 0.7, cy,
        cx, cy + size * 0.7
    )
end

return Ending
