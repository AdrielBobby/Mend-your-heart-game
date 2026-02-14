-- Ending state: sprite-based ending screen + heart mending animation + credits
local Ending = {}
Ending.__index = Ending

function Ending.new()
    local self = setmetatable({}, Ending)
    self.timer = 0
    self.phase = 1  -- 1: pieces flying in, 2: heart glow, 3: sprite reveal, 4: credits
    self.pieces = {}
    self.heartGlow = 0
    self.messageAlpha = 0
    self.creditsAlpha = 0
    self.particles = {}
    self.scrollY = 0

    -- Load ending screen sprite (bottom half of title_ending.png)
    self.bgImage = love.graphics.newImage("assets/sprites/title_ending.png")
    self.bgImage:setFilter("nearest", "nearest")

    local imgW, imgH = self.bgImage:getDimensions()
    self.endingQuad = love.graphics.newQuad(0, imgH / 2, imgW, imgH / 2, imgW, imgH)
    self.imgW = imgW
    self.imgH = imgH

    -- Create 8 heart pieces scattered
    for i = 1, 8 do
        local angle = (i - 1) * (math.pi * 2 / 8)
        table.insert(self.pieces, {
            x = 400 + math.cos(angle) * 300,
            y = 300 + math.sin(angle) * 250,
            targetX = 400 + math.cos(angle) * 15,
            targetY = 200 + math.sin(angle) * 15,
            rotation = math.random() * math.pi * 2,
            arrived = false,
        })
    end

    -- NPC lesson recap
    self.npcNames = {
        "Coach Raj taught you to channel pain into passion.",
        "Lily showed you joy lives in small moments.",
        "Arun proved that moving forward is a choice.",
        "Meera & Dev reminded you to listen with your heart.",
        "Priya painted hope out of sadness.",
        "Uncle Mohan grew healing from the ground up.",
        "Sam turned heartbreak into a melody.",
        "Dr. Asha revealed the truth: self-love heals all.",
    }

    return self
end

function Ending:update(dt)
    self.timer = self.timer + dt

    if self.phase == 1 then
        local allArrived = true
        for _, p in ipairs(self.pieces) do
            if not p.arrived then
                p.x = p.x + (p.targetX - p.x) * 2 * dt
                p.y = p.y + (p.targetY - p.y) * 2 * dt
                p.rotation = p.rotation + dt * 3
                if math.abs(p.x - p.targetX) < 2 and math.abs(p.y - p.targetY) < 2 then
                    p.arrived = true
                    for _ = 1, 5 do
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
        self.heartGlow = math.min(1, self.timer / 2)
        if self.timer > 3 then
            self.phase = 3
            self.timer = 0
        end
    elseif self.phase == 3 then
        self.messageAlpha = math.min(1, self.timer / 2)
        if self.timer > 8 then
            self.phase = 4
            self.timer = 0
        end
    elseif self.phase == 4 then
        self.creditsAlpha = math.min(1, self.timer / 2)
        self.scrollY = self.scrollY + dt * 15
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

    -- Phase 1-2: Dark background with animated pieces
    if self.phase <= 2 then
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

        -- Mended heart with glow (phase 2)
        if self.phase >= 2 then
            local cx, cy = 400, 200
            local size = 60

            for r = 5, 1, -1 do
                love.graphics.setColor(1, 0.3, 0.5, self.heartGlow * 0.1 * r)
                local gs = size + r * 15
                self:drawHeart(cx, cy, gs)
            end

            love.graphics.setColor(1, 0.2, 0.4, self.heartGlow)
            self:drawHeart(cx, cy, size)

            local shimmer = math.sin(self.timer * 3) * 0.3 + 0.7
            love.graphics.setColor(1, 0.85, 0.5, self.heartGlow * shimmer * 0.4)
            self:drawHeart(cx, cy, size * 0.8)
        end
    end

    -- Phase 3-4: Transition to the sprite ending screen
    if self.phase >= 3 then
        -- Draw ending sprite as background
        love.graphics.setColor(1, 1, 1, self.messageAlpha)
        local bgScaleX = screenW / self.imgW
        local bgScaleY = screenH / (self.imgH / 2)
        love.graphics.draw(self.bgImage, self.endingQuad, 0, 0, 0, bgScaleX, bgScaleY)

        -- NPC recap overlay
        local startY = 320
        for i, line in ipairs(self.npcNames) do
            local lineAlpha = math.max(0, math.min(1, (self.messageAlpha * 8 - i + 1)))
            love.graphics.setColor(1, 1, 1, lineAlpha * 0.85)
            love.graphics.printf(line, 80, startY + (i-1) * 22, screenW - 160, "center")
        end
    end

    -- Phase 4: Credits
    if self.phase >= 4 then
        local credY = screenH - 60 - self.scrollY

        love.graphics.setColor(1, 0.9, 0.5, self.creditsAlpha)
        love.graphics.printf("- - - Happy Valentine's Day - - -", 0, credY, screenW, "center")

        love.graphics.setColor(1, 1, 1, self.creditsAlpha * 0.9)
        love.graphics.printf("Thank you for playing!", 0, credY + 30, screenW, "center")

        love.graphics.setColor(0.8, 0.8, 0.9, self.creditsAlpha * 0.7)
        love.graphics.printf("MEND MY HEART", 0, credY + 60, screenW, "center")

        love.graphics.setColor(0.7, 0.7, 0.8, self.creditsAlpha * 0.6)
        love.graphics.printf("A game made with love", 0, credY + 85, screenW, "center")

        love.graphics.setColor(1, 0.8, 0.9, self.creditsAlpha * 0.8)
        love.graphics.printf("If you enjoyed this game, please:", 0, credY + 120, screenW, "center")

        love.graphics.setColor(0.9, 0.9, 1, self.creditsAlpha * 0.7)
        love.graphics.printf(
            "* Share it with someone who needs it\n" ..
            "* Rate us on the jam page\n" ..
            "* Follow us for more heartfelt games\n" ..
            "* Remember: you are loved <3",
            150, credY + 145, screenW - 300, "center"
        )

        love.graphics.setColor(1, 0.7, 0.8, self.creditsAlpha * 0.9)
        love.graphics.printf(
            "Dedicated to everyone healing from heartbreak.\nYou are stronger than you know.",
            100, credY + 240, screenW - 200, "center"
        )

        if self.timer > 3 then
            local blink = math.sin(self.timer * 2) * 0.3 + 0.7
            love.graphics.setColor(1, 1, 1, self.creditsAlpha * blink * 0.5)
            love.graphics.printf("Press ESCAPE to close", 0, screenH - 30, screenW, "center")
        end
    end

    -- Sparkle particles (all phases)
    for _, p in ipairs(self.particles) do
        love.graphics.setColor(1, 0.8, 0.4, p.life)
        love.graphics.circle("fill", p.x, p.y, p.size * p.life)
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
