-- Balloon Pop minigame: pop floating balloons before they escape
local Timer = require("src.timer")

local BalloonPop = {}
BalloonPop.__index = BalloonPop

-- Background image (individual file)
local bgImage = nil

-- Balloon sprites (individual)
local balloonImg = nil


-- Crosshair sprite
local crosshairImg = nil

function BalloonPop.loadBackground()
    if bgImage then return end
    -- Load individual background
    local ok, img = pcall(love.graphics.newImage, "assets/sprites/minigame_bg/bg_balloon_pop.png")
    if ok then
        bgImage = img
        bgImage:setFilter("nearest", "nearest")
    end

    -- Load balloon sprite (use orange one as base for tinting)
    local ok2, img2 = pcall(love.graphics.newImage, "assets/sprites/vehicles_individual/balloon_orange.png")
    if ok2 then
        balloonImg = img2
        balloonImg:setFilter("nearest", "nearest")
    end

    -- Load crosshair
    local ok3, img3 = pcall(love.graphics.newImage, "assets/sprites/minigame/crosshair.png")
    if ok3 then
        crosshairImg = img3
        crosshairImg:setFilter("nearest", "nearest")
    end
end

function BalloonPop.new(onWin, onLose)
    BalloonPop.loadBackground()
    local self = setmetatable({}, BalloonPop)
    self.active = false
    self.timer = Timer.new(25, "Pop!")
    self.score = 0
    self.targetScore = 15
    self.onWin = onWin
    self.onLose = onLose

    self.balloons = {}
    self.poppedEffects = {} -- visual pop effects
    self.spawnTimer = 0
    self.spawnInterval = 0.5

    -- Cursor
    self.cursorX = 400
    self.cursorY = 300
    self.cursorSpeed = 350

    self.timer.onFinish = function()
        if self.score >= self.targetScore then
            if self.onWin then self.onWin() end
        else
            if self.onLose then self.onLose() end
        end
        self.active = false
    end

    return self
end

function BalloonPop:start()
    self.active = true
    self.score = 0
    self.balloons = {}
    self.poppedEffects = {}
    self.timer:start()

    -- Initial balloons
    for _ = 1, 6 do
        self:spawnBalloon()
    end
end

function BalloonPop:spawnBalloon()
    local colors = {
        {1, 0.3, 0.4},   -- Red/pink
        {0.3, 0.6, 1},   -- Blue
        {0.4, 0.9, 0.4},  -- Green
        {1, 0.8, 0.2},   -- Yellow
        {0.8, 0.4, 0.9},  -- Purple
        {1, 0.5, 0.2},   -- Orange
    }
    local balloon = {
        x = math.random(40, 760),
        y = 620,
        radius = math.random(15, 25),
        speed = math.random(40, 100),
        wobble = math.random() * math.pi * 2,
        wobbleSpeed = math.random() * 2 + 1,
        color = colors[math.random(#colors)],
        colorIndex = math.random(1, 5),  -- 1-5 for regular, 6 for golden
        isGolden = math.random() < 0.1,
    }
    if balloon.isGolden then
        balloon.color = {1, 0.85, 0.2}
        balloon.colorIndex = 6  -- golden balloon is 6th in sheet
    end
    table.insert(self.balloons, balloon)
end

function BalloonPop:update(dt)
    if not self.active then return end
    self.timer:update(dt)

    -- Move cursor
    if love.keyboard.isDown("left") or love.keyboard.isDown("a") then
        self.cursorX = self.cursorX - self.cursorSpeed * dt
    end
    if love.keyboard.isDown("right") or love.keyboard.isDown("d") then
        self.cursorX = self.cursorX + self.cursorSpeed * dt
    end
    if love.keyboard.isDown("up") or love.keyboard.isDown("w") then
        self.cursorY = self.cursorY - self.cursorSpeed * dt
    end
    if love.keyboard.isDown("down") or love.keyboard.isDown("s") then
        self.cursorY = self.cursorY + self.cursorSpeed * dt
    end
    self.cursorX = math.max(0, math.min(800, self.cursorX))
    self.cursorY = math.max(0, math.min(600, self.cursorY))

    -- Move balloons upward
    for i = #self.balloons, 1, -1 do
        local b = self.balloons[i]
        b.y = b.y - b.speed * dt
        b.wobble = b.wobble + b.wobbleSpeed * dt
        b.x = b.x + math.sin(b.wobble) * 0.5

        -- Remove if escaped
        if b.y < -40 then
            table.remove(self.balloons, i)
        end
    end

    -- Spawn new balloons
    self.spawnTimer = self.spawnTimer + dt
    if self.spawnTimer >= self.spawnInterval then
        self.spawnTimer = 0
        self:spawnBalloon()
    end

    -- Update pop effects
    for i = #self.poppedEffects, 1, -1 do
        local e = self.poppedEffects[i]
        e.timer = e.timer - dt
        if e.timer <= 0 then
            table.remove(self.poppedEffects, i)
        end
    end
end

function BalloonPop:keypressed(key)
    if not self.active then return end

    if key == "space" then
        self:tryPop()
    end
end

function BalloonPop:tryPop()
    for i = #self.balloons, 1, -1 do
        local b = self.balloons[i]
        local dist = math.sqrt((self.cursorX - b.x)^2 + (self.cursorY - b.y)^2)
        if dist < b.radius + 10 then
            -- POP!
            local points = b.isGolden and 3 or 1
            self.score = self.score + points

            -- Pop effect
            table.insert(self.poppedEffects, {
                x = b.x, y = b.y,
                color = b.color,
                timer = 0.4,
                text = b.isGolden and "+3!" or "+1",
            })

            table.remove(self.balloons, i)

            -- Check win
            if self.score >= self.targetScore then
                self.timer:stop()
                self.active = false
                if self.onWin then self.onWin() end
            end
            return
        end
    end
end

function BalloonPop:draw()
    if not self.active then return end

    local screenW = love.graphics.getWidth()
    local screenH = love.graphics.getHeight()

    -- Background from individual image
    if bgImage then
        love.graphics.setColor(1, 1, 1)
        local bw, bh = bgImage:getDimensions()
        love.graphics.draw(bgImage, 0, 0, 0, screenW/bw, screenH/bh)
    else
        -- Fallback sky
        love.graphics.setColor(0.3, 0.5, 0.8)
        love.graphics.rectangle("fill", 0, 0, screenW, screenH)
        love.graphics.setColor(1, 1, 1, 0.4)
        love.graphics.ellipse("fill", 200, 80, 60, 25)
        love.graphics.ellipse("fill", 500, 120, 80, 30)
        love.graphics.setColor(0.3, 0.7, 0.3)
        love.graphics.rectangle("fill", 0, screenH - 40, screenW, 40)
    end

    -- Balloons
    for _, b in ipairs(self.balloons) do
        -- String
        love.graphics.setColor(0.6, 0.6, 0.6)
        love.graphics.line(b.x, b.y + b.radius, b.x + math.sin(b.wobble) * 3, b.y + b.radius + 20)

        -- Draw balloon from sprite or fallback
        -- Draw balloon from sprite or fallback
        if balloonImg then
            -- Tint the sprite
            love.graphics.setColor(b.color)
            if b.isGolden then love.graphics.setColor(1, 0.9, 0.4) end
            
            local bw = balloonImg:getWidth()
            local bScale = (b.radius * 2.5) / bw -- slightly larger than hitbox for visuals
            love.graphics.draw(balloonImg,
                b.x, b.y,
                b.wobble * 0.1, bScale, bScale,
                bw/2, balloonImg:getHeight()/2) -- draw from center
        else
            love.graphics.setColor(b.color)
            love.graphics.ellipse("fill", b.x, b.y, b.radius * 0.85, b.radius)
            love.graphics.setColor(1, 1, 1, 0.3)
            love.graphics.ellipse("fill", b.x - b.radius * 0.25, b.y - b.radius * 0.3, b.radius * 0.25, b.radius * 0.35)
            love.graphics.setColor(b.color[1] * 0.7, b.color[2] * 0.7, b.color[3] * 0.7)
            love.graphics.polygon("fill", b.x - 3, b.y + b.radius, b.x + 3, b.y + b.radius, b.x, b.y + b.radius + 5)
        end

        -- Golden sparkle
        if b.isGolden then
            local sparkle = math.sin(love.timer.getTime() * 5 + b.wobble) * 0.5 + 0.5
            love.graphics.setColor(1, 1, 0.5, sparkle)
            love.graphics.circle("fill", b.x + b.radius * 0.4, b.y - b.radius * 0.4, 3)
        end
    end

    -- Pop effects
    for _, e in ipairs(self.poppedEffects) do
        local progress = e.timer / 0.4
        love.graphics.setColor(e.color[1], e.color[2], e.color[3], progress)
        love.graphics.circle("line", e.x, e.y, 30 * (1 - progress))
        love.graphics.setColor(1, 1, 0.3, progress)
        love.graphics.print(e.text, e.x - 8, e.y - 20 * (1 - progress))
    end

    -- Cursor (crosshair) with sprite or fallback
    if crosshairImg then
        love.graphics.setColor(1, 1, 1, 0.9)
        local cw, ch = crosshairImg:getDimensions()
        local cScale = 40 / cw
        love.graphics.draw(crosshairImg,
            self.cursorX - 20, self.cursorY - 20,
            0, cScale, cScale)
    else
        love.graphics.setColor(1, 1, 1, 0.9)
        love.graphics.setLineWidth(2)
        love.graphics.circle("line", self.cursorX, self.cursorY, 15)
        love.graphics.line(self.cursorX - 20, self.cursorY, self.cursorX - 8, self.cursorY)
        love.graphics.line(self.cursorX + 8, self.cursorY, self.cursorX + 20, self.cursorY)
        love.graphics.line(self.cursorX, self.cursorY - 20, self.cursorX, self.cursorY - 8)
        love.graphics.line(self.cursorX, self.cursorY + 8, self.cursorX, self.cursorY + 20)
        love.graphics.setLineWidth(1)
    end

    -- HUD
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", 10, 10, 200, 35, 4, 4)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Popped: " .. self.score .. " / " .. self.targetScore, 20, 20)

    -- Timer
    self.timer:draw()

    -- Instructions
    love.graphics.setColor(1, 1, 1, 0.5)
    love.graphics.print("WASD/Arrows to move cursor | Space to pop", 20, screenH - 25)

    love.graphics.setColor(1, 1, 1)
end

return BalloonPop
