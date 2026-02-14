-- Crossing minigame: Frogger-style traffic dodging
local Timer = require("src.timer")

local Crossing = {}
Crossing.__index = Crossing

-- Shared background
local bgImage = nil
local bgQuad = nil

function Crossing.loadBackground()
    if bgImage then return end
    local ok, img = pcall(love.graphics.newImage, "assets/sprites/minigames_bg.png")
    if ok then
        bgImage = img
        bgImage:setFilter("nearest", "nearest")
        local w, h = bgImage:getDimensions()
        bgQuad = love.graphics.newQuad(w/2, h/2, w/2, h/2, w, h) -- bottom-right quadrant
    end
end

function Crossing.new(onWin, onLose)
    Crossing.loadBackground()
    local self = setmetatable({}, Crossing)
    self.active = false
    self.timer = Timer.new(30, "Cross!")
    self.onWin = onWin
    self.onLose = onLose

    -- Player in minigame
    self.playerX = 400
    self.playerY = 520
    self.playerW = 16
    self.playerH = 20
    self.playerSpeed = 150

    -- Lanes of traffic
    self.lanes = {}
    self.numLanes = 6
    self.laneHeight = 50
    self.roadTop = 100

    -- Goal
    self.goalY = 60
    self.goalX = 400
    self.reached = false

    -- Hit effect
    self.hitTimer = 0
    self.hitFlash = false

    self.timer.onFinish = function()
        if not self.reached then
            if self.onLose then self.onLose() end
        end
        self.active = false
    end

    return self
end

function Crossing:start()
    self.active = true
    self.playerX = 400
    self.playerY = 520
    self.reached = false
    self.hitTimer = 0
    self.timer:start()

    -- Create lanes with cars
    self.lanes = {}
    for i = 1, self.numLanes do
        local lane = {
            y = self.roadTop + (i - 1) * self.laneHeight,
            dir = (i % 2 == 0) and 1 or -1,
            speed = 80 + i * 25 + math.random(0, 30),
            cars = {},
        }
        -- Spawn cars in lane
        local numCars = math.random(2, 4)
        for j = 1, numCars do
            table.insert(lane.cars, {
                x = math.random(0, 800),
                w = math.random(40, 65),
                h = 30,
                color = {
                    math.random() * 0.5 + 0.3,
                    math.random() * 0.3 + 0.1,
                    math.random() * 0.3 + 0.1,
                },
            })
        end
        table.insert(self.lanes, lane)
    end
end

function Crossing:update(dt)
    if not self.active then return end
    self.timer:update(dt)

    -- Hit recovery timer
    if self.hitTimer > 0 then
        self.hitTimer = self.hitTimer - dt
        if self.hitTimer <= 0 then
            self.hitFlash = false
        end
        return -- can't move while stunned
    end

    -- Player movement
    if love.keyboard.isDown("left") or love.keyboard.isDown("a") then
        self.playerX = self.playerX - self.playerSpeed * dt
    end
    if love.keyboard.isDown("right") or love.keyboard.isDown("d") then
        self.playerX = self.playerX + self.playerSpeed * dt
    end
    if love.keyboard.isDown("up") or love.keyboard.isDown("w") then
        self.playerY = self.playerY - self.playerSpeed * dt
    end
    if love.keyboard.isDown("down") or love.keyboard.isDown("s") then
        self.playerY = self.playerY + self.playerSpeed * dt
    end
    self.playerX = math.max(0, math.min(800 - self.playerW, self.playerX))
    self.playerY = math.max(0, math.min(560, self.playerY))

    -- Move cars
    for _, lane in ipairs(self.lanes) do
        for _, car in ipairs(lane.cars) do
            car.x = car.x + lane.speed * lane.dir * dt

            -- Wrap around
            if lane.dir == 1 and car.x > 850 then
                car.x = -car.w - math.random(20, 80)
            elseif lane.dir == -1 and car.x + car.w < -50 then
                car.x = 800 + math.random(20, 80)
            end

            -- Check collision with player
            if self.hitTimer <= 0 then
                if self.playerX < car.x + car.w and
                   self.playerX + self.playerW > car.x and
                   self.playerY < lane.y + car.h and
                   self.playerY + self.playerH > lane.y then
                    -- HIT! Push back
                    self.playerY = math.min(520, self.playerY + 80)
                    self.hitTimer = 0.8
                    self.hitFlash = true
                end
            end
        end
    end

    -- Check win
    if self.playerY <= self.goalY and not self.reached then
        self.reached = true
        self.timer:stop()
        self.active = false
        if self.onWin then self.onWin() end
    end
end

function Crossing:draw()
    if not self.active then return end

    local screenW = love.graphics.getWidth()
    local screenH = love.graphics.getHeight()

    -- Background from sprite
    if bgImage and bgQuad then
        love.graphics.setColor(1, 1, 1)
        local bw, bh = bgImage:getDimensions()
        local qw, qh = bw/2, bh/2
        love.graphics.draw(bgImage, bgQuad, 0, 0, 0, screenW/qw, screenH/qh)
    else
        -- Fallback
        love.graphics.setColor(0.3, 0.65, 0.3)
        love.graphics.rectangle("fill", 0, 0, screenW, screenH)
    end

    -- Safe zone (top - destination, semi-transparent overlay)
    love.graphics.setColor(0.35, 0.7, 0.35, 0.4)
    love.graphics.rectangle("fill", 0, 0, screenW, self.roadTop)

    -- Goal indicator
    love.graphics.setColor(1, 0.4, 0.5, 0.5 + math.sin(love.timer.getTime() * 3) * 0.3)
    love.graphics.rectangle("fill", self.goalX - 30, 20, 60, 30, 4, 4)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("DEV", self.goalX - 30, 28, 60, "center")

    -- Safe zone (bottom - start)
    love.graphics.setColor(0.35, 0.7, 0.35)
    love.graphics.rectangle("fill", 0, self.roadTop + self.numLanes * self.laneHeight, screenW, screenH)

    -- Draw lanes
    for _, lane in ipairs(self.lanes) do
        -- Road surface
        love.graphics.setColor(0.30, 0.30, 0.35)
        love.graphics.rectangle("fill", 0, lane.y, screenW, self.laneHeight)

        -- Lane divider
        love.graphics.setColor(0.6, 0.6, 0.2, 0.5)
        for dash = 0, screenW, 40 do
            love.graphics.rectangle("fill", dash, lane.y + self.laneHeight - 2, 20, 2)
        end

        -- Cars
        for _, car in ipairs(lane.cars) do
            love.graphics.setColor(car.color)
            love.graphics.rectangle("fill", car.x, lane.y + 8, car.w, car.h, 4, 4)

            -- Windshield
            love.graphics.setColor(0.5, 0.7, 0.9, 0.7)
            if lane.dir == 1 then
                love.graphics.rectangle("fill", car.x + car.w - 10, lane.y + 12, 6, car.h - 8, 2, 2)
            else
                love.graphics.rectangle("fill", car.x + 4, lane.y + 12, 6, car.h - 8, 2, 2)
            end
        end
    end

    -- Player
    if self.hitFlash and math.floor(love.timer.getTime() * 10) % 2 == 0 then
        love.graphics.setColor(1, 0.3, 0.3)
    else
        love.graphics.setColor(0.3, 0.55, 0.85)
    end
    love.graphics.rectangle("fill", self.playerX, self.playerY, self.playerW, self.playerH, 3, 3)

    -- Player carrying flower
    love.graphics.setColor(1, 0.3, 0.4)
    love.graphics.circle("fill", self.playerX + self.playerW/2, self.playerY - 5, 4)

    -- HUD
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", 10, screenH - 40, 300, 30, 4, 4)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Deliver the flower to Dev! Dodge traffic!", 20, screenH - 34)

    -- Timer
    self.timer:draw()

    -- Hit warning
    if self.hitTimer > 0 then
        love.graphics.setColor(1, 0, 0, 0.3)
        love.graphics.rectangle("fill", 0, 0, screenW, screenH)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("OUCH! Pushed back!", 0, screenH / 2, screenW, "center")
    end

    love.graphics.setColor(1, 1, 1)
end

function Crossing:keypressed(key)
    -- No special key handling needed, movement is in update
end

return Crossing
