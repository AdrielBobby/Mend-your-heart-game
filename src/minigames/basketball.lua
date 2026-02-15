-- Basketball minigame: timed shot challenge
local Timer = require("src.timer")

local Basketball = {}
Basketball.__index = Basketball

-- Background image (individual file)
local bgImage = nil

-- Game sprites (individual files)
local ballImg = nil
local hoopImg = nil

function Basketball.loadBackground()
    if bgImage then return end
    -- Load individual background
    local ok, img = pcall(love.graphics.newImage, "assets/sprites/minigame_bg/bg_basketball.png")
    if ok then
        bgImage = img
        bgImage:setFilter("nearest", "nearest")
    end

    -- Load game sprites
    local ok2, img2 = pcall(love.graphics.newImage, "assets/sprites/vehicles_individual/basketball1.png")
    if ok2 then
        ballImg = img2
        ballImg:setFilter("nearest", "nearest")
    end
    
    local ok3, img3 = pcall(love.graphics.newImage, "assets/sprites/vehicles_individual/hoop_front.png")
    if ok3 then
        hoopImg = img3
        hoopImg:setFilter("nearest", "nearest")
    end
end

function Basketball.new(onWin, onLose)
    Basketball.loadBackground()
    local self = setmetatable({}, Basketball)
    self.active = false
    self.timer = Timer.new(30, "Basketball")
    self.score = 0
    self.targetScore = 5
    self.onWin = onWin
    self.onLose = onLose

    -- Ball state
    self.ballX = 400
    self.ballY = 400
    self.ballVX = 0
    self.ballVY = 0
    self.ballRadius = 10
    self.shooting = false
    self.landed = false

    -- Hoop (aligned to bg_basketball.png)
    -- Detected hoop at 164, 174 in 320x320 image
    -- Scaled to 800x600: X=164*2.5=410, Y=174*1.875=326
    self.hoopX = 410
    self.hoopY = 326
    self.hoopW = 40

    -- Power meter
    self.power = 0
    self.powerDir = 1
    self.powerSpeed = 2.5
    self.charging = false

    -- Aim
    self.aimAngle = -math.pi / 2 -- straight up
    self.aimSpeed = 1.5

    -- Visual feedback
    self.scoreFlash = 0
    self.missFlash = 0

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

function Basketball:start()
    self.active = true
    self.score = 0
    self.timer:start()
    self:resetBall()
end

function Basketball:resetBall()
    self.ballX = 400
    self.ballY = 420
    self.ballVX = 0
    self.ballVY = 0
    self.shooting = false
    self.landed = false
    self.power = 0
    self.charging = false
    self.aimAngle = -math.pi / 4 * 3
end

function Basketball:update(dt)
    if not self.active then return end
    self.timer:update(dt)

    -- Aiming
    if not self.shooting and not self.charging then
        if love.keyboard.isDown("left") then
            self.aimAngle = self.aimAngle - self.aimSpeed * dt
        end
        if love.keyboard.isDown("right") then
            self.aimAngle = self.aimAngle + self.aimSpeed * dt
        end
        self.aimAngle = math.max(-math.pi, math.min(-0.1, self.aimAngle))
    end

    -- Power charging
    if self.charging then
        self.power = self.power + self.powerDir * self.powerSpeed * dt
        if self.power >= 1 then
            self.power = 1
            self.powerDir = -1
        elseif self.power <= 0 then
            self.power = 0
            self.powerDir = 1
        end
    end

    -- Ball physics
    if self.shooting then
        self.ballVY = self.ballVY + 500 * dt -- gravity
        self.ballX = self.ballX + self.ballVX * dt
        self.ballY = self.ballY + self.ballVY * dt

        -- Check if ball reaches hoop height
        if self.ballY < self.hoopY + 10 and self.ballY > self.hoopY - 10 then
            if math.abs(self.ballX - self.hoopX) < self.hoopW / 2 then
                -- SCORE!
                self.score = self.score + 1
                self.scoreFlash = 1
                self:resetBall()

                -- Check win condition
                if self.score >= self.targetScore then
                    self.timer:stop()
                    self.active = false
                    if self.onWin then self.onWin() end
                end
                return
            end
        end

        -- Ball went off screen or hit floor
        if self.ballY > 500 or self.ballX < 0 or self.ballX > 800 then
            self.missFlash = 0.5
            self:resetBall()
        end
    end

    -- Flash timers
    if self.scoreFlash > 0 then self.scoreFlash = self.scoreFlash - dt end
    if self.missFlash > 0 then self.missFlash = self.missFlash - dt end
end

function Basketball:keypressed(key)
    if not self.active then return end

    if key == "space" then
        if not self.shooting and not self.charging then
            -- Start charging
            self.charging = true
            self.power = 0
            self.powerDir = 1
        elseif self.charging then
            -- Release shot
            self.charging = false
            self.shooting = true
            local speed = 300 + self.power * 400
            self.ballVX = math.cos(self.aimAngle) * speed
            self.ballVY = math.sin(self.aimAngle) * speed
        end
    end
end

function Basketball:draw()
    if not self.active then return end

    local screenW = love.graphics.getWidth()
    local screenH = love.graphics.getHeight()

    -- Background
    if bgImage then
        love.graphics.setColor(1, 1, 1)
        local bw, bh = bgImage:getDimensions()
        love.graphics.draw(bgImage, 0, 0, 0, screenW/bw, screenH/bh)
    else
        love.graphics.setColor(0.15, 0.2, 0.15)
        love.graphics.rectangle("fill", 0, 0, screenW, screenH)
    end

    -- Court floor (overlay)
    love.graphics.setColor(0.75, 0.55, 0.30, 0.3)
    love.graphics.rectangle("fill", 0, 430, screenW, screenH - 430)

    -- Court lines
    love.graphics.setColor(1, 1, 1, 0.5)
    love.graphics.line(0, 430, screenW, 430)

    -- Hoop (procedural)
    -- Hoop (sprite or debug rect)
    if hoopImg then
        love.graphics.setColor(1, 1, 1)
        local hw, hh = hoopImg:getDimensions()
        -- Center sprite at hoop coords
        love.graphics.draw(hoopImg, self.hoopX - hw/2, self.hoopY - 10) 
    else
        -- Backboard
        love.graphics.setColor(0.9, 0.9, 0.9)
        love.graphics.rectangle("fill", self.hoopX - 5, self.hoopY - 40, 10, 50)
        -- Hoop rim
        love.graphics.setColor(0.9, 0.3, 0.1)
        love.graphics.setLineWidth(3)
        love.graphics.line(self.hoopX - self.hoopW/2, self.hoopY, self.hoopX + self.hoopW/2, self.hoopY)
        love.graphics.setLineWidth(1)
    end

    -- Aim line (if not shooting)
    if not self.shooting then
        love.graphics.setColor(1, 1, 0.3, 0.6)
        local aimLen = 60
        love.graphics.line(
            self.ballX, self.ballY,
            self.ballX + math.cos(self.aimAngle) * aimLen,
            self.ballY + math.sin(self.aimAngle) * aimLen
        )
    end

    -- Ball with sprite or procedural fallback
    if ballImg then
        love.graphics.setColor(1, 1, 1)
        local bw = ballImg:getWidth()
        local ballScale = (self.ballRadius * 2) / bw
        love.graphics.draw(ballImg,
            self.ballX - self.ballRadius, self.ballY - self.ballRadius,
            0, ballScale, ballScale)
    else
        love.graphics.setColor(0.9, 0.5, 0.15)
        love.graphics.circle("fill", self.ballX, self.ballY, self.ballRadius)
        love.graphics.setColor(0.7, 0.35, 0.1)
        love.graphics.circle("line", self.ballX, self.ballY, self.ballRadius)
        love.graphics.line(self.ballX - self.ballRadius, self.ballY, self.ballX + self.ballRadius, self.ballY)
        love.graphics.arc("line", "open", self.ballX, self.ballY, self.ballRadius, -0.5, 0.5)
    end

    -- Power meter
    if self.charging or (not self.shooting) then
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle("fill", 20, screenH - 60, 200, 20, 4, 4)
        local r = self.power
        love.graphics.setColor(1 - r * 0.5, r, 0.2)
        love.graphics.rectangle("fill", 20, screenH - 60, 200 * self.power, 20, 4, 4)
        love.graphics.setColor(1, 1, 1)
        love.graphics.print("POWER (hold Space)", 20, screenH - 80)
    end

    -- Score display
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Score: " .. self.score .. " / " .. self.targetScore, 20, 20)

    -- Score flash
    if self.scoreFlash > 0 then
        love.graphics.setColor(0.2, 1, 0.3, self.scoreFlash)
        love.graphics.printf("NICE SHOT!", 0, 200, screenW, "center")
    end

    -- Miss flash
    if self.missFlash > 0 then
        love.graphics.setColor(1, 0.3, 0.3, self.missFlash)
        love.graphics.printf("MISS!", 0, 200, screenW, "center")
    end

    -- Timer
    self.timer:draw()

    -- Instructions
    love.graphics.setColor(1, 1, 1, 0.5)
    love.graphics.print("← → to aim | Space to charge & shoot", 20, screenH - 30)

    love.graphics.setColor(1, 1, 1)
end

return Basketball
