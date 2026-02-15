-- Crossing minigame: Frogger-style traffic dodging
local Timer = require("src.timer")

local Crossing = {}
Crossing.__index = Crossing

-- Background image (individual file)
local bgImage = nil

-- Flower sprite
local flowerImg = nil

-- Player sprites
local playerImages = {}

function Crossing.loadBackground()
    if bgImage then return end
    -- Load individual background
    local ok, img = pcall(love.graphics.newImage, "assets/sprites/minigame_bg/bg_crossing.png")
    if ok then
        bgImage = img
        bgImage:setFilter("nearest", "nearest")
    end

    -- Load vehicle sprites (all colors/types)
    local vehicleTypes = {
        "sedan_red", "truck_blue", "taxi", "bus", "police", "motorcycle"
    }
    Crossing.vehicleImages = {}
    for _, vType in ipairs(vehicleTypes) do
        local leftPath = "assets/sprites/vehicles_individual/" .. vType .. "_left.png"
        local rightPath = "assets/sprites/vehicles_individual/" .. vType .. "_right.png"
        
        local okL, imgL = pcall(love.graphics.newImage, leftPath)
        local okR, imgR = pcall(love.graphics.newImage, rightPath)
        
        if okL and okR then
            imgL:setFilter("nearest", "nearest")
            imgR:setFilter("nearest", "nearest")
            Crossing.vehicleImages[vType] = {left = imgL, right = imgR}
        end
    end

    -- Load player sprites (directional)
    Crossing.playerImages = {}
    local dirs = {"up", "down", "left", "right"}
    for _, d in ipairs(dirs) do
        local path = "assets/sprites/player/" .. d .. ".png"
        local ok, img = pcall(love.graphics.newImage, path)
        if ok then
            img:setFilter("nearest", "nearest")
            Crossing.playerImages[d] = img
        end
    end

    -- Load flower sprite
    local okF, imgF = pcall(love.graphics.newImage, "assets/sprites/minigame/flower.png")
    if okF then
        flowerImg = imgF
        flowerImg:setFilter("nearest", "nearest")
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
    self.playerW = 16 -- smaller hitbox for easier dodging
    self.playerH = 20
    self.playerSpeed = 160 -- slightly faster
    self.facing = "up"
    
    -- Lanes of traffic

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
        -- Spawn cars in lane
        local numCars = math.random(2, 4)
        for j = 1, numCars do
            -- Choose a random vehicle type
            local vehicleTypes = {"sedan_red", "truck_blue", "taxi", "bus", "police", "motorcycle"}
            local vType = vehicleTypes[math.random(#vehicleTypes)]
            local vImgs = Crossing.vehicleImages[vType]
            
            local w, h = 40, 30 -- default hitbox size
            local scale = 1
            if vImgs and vImgs.left then 
                -- Scale vehicle to fit within lane height (approx 40px height)
                local origW, origH = vImgs.left:getDimensions()
                scale = 40 / origH
                w = origW * scale
                h = origH * scale
            end
            
            -- Adjust width if it gets too long (e.g. bus)
            if w > 100 then
                 scale = 100 / (w/scale)
                 w = 100
                 h = (h/scale) * scale -- roughly
            end

            table.insert(lane.cars, {
                x = math.random(0, 800),
                w = w,
                h = h,
                scale = scale,
                type = vType,
                color = {1, 1, 1}, -- not used for sprites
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
        self.facing = "left"
    end
    if love.keyboard.isDown("right") or love.keyboard.isDown("d") then
        self.playerX = self.playerX + self.playerSpeed * dt
        self.facing = "right"
    end
    if love.keyboard.isDown("up") or love.keyboard.isDown("w") then
        self.playerY = self.playerY - self.playerSpeed * dt
        self.facing = "up"
    end
    if love.keyboard.isDown("down") or love.keyboard.isDown("s") then
        self.playerY = self.playerY + self.playerSpeed * dt
        self.facing = "down"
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

            -- Check collision with player (with grace buffer)
            if self.hitTimer <= 0 then
                local grace = 6 -- pixels of forgiveness
                if self.playerX < car.x + car.w - grace and
                   self.playerX + self.playerW > car.x + grace and
                   self.playerY < lane.y + car.h - grace and
                   self.playerY + self.playerH > lane.y + grace then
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

    -- Background from individual image
    if bgImage then
        love.graphics.setColor(1, 1, 1)
        local bw, bh = bgImage:getDimensions()
        love.graphics.draw(bgImage, 0, 0, 0, screenW/bw, screenH/bh)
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
            local vImgs = Crossing.vehicleImages[car.type]
            local img = nil
            if vImgs then
                if lane.dir == 1 then img = vImgs.right
                else img = vImgs.left end
            end

            if img then
                 love.graphics.setColor(1, 1, 1)
                 love.graphics.draw(img, car.x, lane.y + (self.laneHeight - car.h)/2, 0, car.scale, car.scale)
            else
                -- Fallback rectangle
                love.graphics.setColor(car.color)
                love.graphics.rectangle("fill", car.x, lane.y + 8, car.w, car.h, 4, 4)
            end
        end
    end

    -- Player
    -- Player
    if self.hitFlash and math.floor(love.timer.getTime() * 10) % 2 == 0 then
        love.graphics.setColor(1, 0.3, 0.3)
    else
        love.graphics.setColor(1, 1, 1)
    end
    
    local pImg = Crossing.playerImages[self.facing]
    if pImg then
        local pScaleW = 18 / pImg:getWidth() -- reduced visual size (was 24)
        local pScaleH = 26 / pImg:getHeight() -- reduced visual size (was 32)
        local pScale = math.min(pScaleW, pScaleH) 
        
        local visualW = pImg:getWidth() * pScale
        local visualH = pImg:getHeight() * pScale
        local ox = (self.playerW - visualW) / 2
        local oy = (self.playerH - visualH) / 2
        love.graphics.draw(pImg, self.playerX + ox, self.playerY + oy, 0, pScale, pScale)
    else
        love.graphics.setColor(0.3, 0.55, 0.85)
        love.graphics.rectangle("fill", self.playerX, self.playerY, self.playerW, self.playerH, 3, 3)
    end

    -- Player carrying flower
    if flowerImg then
        love.graphics.setColor(1, 1, 1)
        local fw, fh = flowerImg:getDimensions()
        local fScale = 12 / fw -- reduced from 16
        love.graphics.draw(flowerImg,
            self.playerX + self.playerW/2 - 6, self.playerY - 10,
            0, fScale, fScale)
    else
        love.graphics.setColor(1, 0.3, 0.4)
        love.graphics.circle("fill", self.playerX + self.playerW/2, self.playerY - 5, 4)
    end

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
