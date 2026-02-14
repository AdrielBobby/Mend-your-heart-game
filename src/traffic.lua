-- Traffic module: cars moving across the road with sprite rendering
local Traffic = {}
Traffic.__index = Traffic

function Traffic.new(roadTopY, roadBottomY, mapWidth)
    local self = setmetatable({}, Traffic)
    self.cars = {}
    self.roadTopY = roadTopY
    self.roadBottomY = roadBottomY
    self.mapWidth = mapWidth
    self.spawnTimer = 0
    self.spawnInterval = 1.2
    self.active = true

    -- Load vehicle spritesheet (640x640, 7 rows x 4 cols approx)
    self.spritesheet = love.graphics.newImage("assets/sprites/vehicles.png")
    self.spritesheet:setFilter("nearest", "nearest")

    local imgW, imgH = self.spritesheet:getDimensions()
    -- Vehicle rows: sedan, truck, taxi, bus, police, motorcycle (rows 0-2, 2 cols per vehicle)
    -- Each cell ~160x91 (4 cols x 7 rows)
    local cellW = imgW / 4
    local cellH = imgH / 7

    -- Build quads for vehicles (left-facing and right-facing)
    -- Row 0: Red sedan L, Red sedan R, Blue truck L, Blue truck R
    -- Row 1: Taxi L, Taxi R, Bus L, Bus R
    -- Row 2: Police L, Police R, Motorcycle L, Motorcycle R
    self.vehicleQuads = {
        {left = love.graphics.newQuad(0, 0, cellW, cellH, imgW, imgH),
         right = love.graphics.newQuad(cellW, 0, cellW, cellH, imgW, imgH)},    -- sedan
        {left = love.graphics.newQuad(cellW*2, 0, cellW, cellH, imgW, imgH),
         right = love.graphics.newQuad(cellW*3, 0, cellW, cellH, imgW, imgH)},   -- truck
        {left = love.graphics.newQuad(0, cellH, cellW, cellH, imgW, imgH),
         right = love.graphics.newQuad(cellW, cellH, cellW, cellH, imgW, imgH)}, -- taxi
        {left = love.graphics.newQuad(cellW*2, cellH, cellW, cellH, imgW, imgH),
         right = love.graphics.newQuad(cellW*3, cellH, cellW, cellH, imgW, imgH)}, -- bus
        {left = love.graphics.newQuad(0, cellH*2, cellW, cellH, imgW, imgH),
         right = love.graphics.newQuad(cellW, cellH*2, cellW, cellH, imgW, imgH)}, -- police
    }

    self.vehicleScale = 28 / cellH  -- scale vehicles to ~28px height

    -- Define lanes
    self.lanes = {
        {y = roadTopY + 8,  dir = 1,  speed = 120},
        {y = roadTopY + 40, dir = 1,  speed = 160},
        {y = roadTopY + 72, dir = -1, speed = 140},
        {y = roadTopY + 104, dir = -1, speed = 100},
    }

    -- Initial cars
    for _ = 1, 8 do
        self:spawnCar()
    end

    return self
end

function Traffic:spawnCar()
    local lane = self.lanes[math.random(#self.lanes)]
    local vehicleType = math.random(#self.vehicleQuads)
    local car = {
        x = lane.dir == 1 and -60 or self.mapWidth + 10,
        y = lane.y,
        w = 48,
        h = 24,
        speed = lane.speed + math.random(-20, 20),
        dir = lane.dir,
        vehicleType = vehicleType,
        color = {
            math.random() * 0.5 + 0.3,
            math.random() * 0.5 + 0.2,
            math.random() * 0.5 + 0.2,
        },
    }
    table.insert(self.cars, car)
end

function Traffic:update(dt)
    if not self.active then return end

    for i = #self.cars, 1, -1 do
        local car = self.cars[i]
        car.x = car.x + car.speed * car.dir * dt
        if car.dir == 1 and car.x > self.mapWidth + 60 then
            table.remove(self.cars, i)
        elseif car.dir == -1 and car.x < -100 then
            table.remove(self.cars, i)
        end
    end

    self.spawnTimer = self.spawnTimer + dt
    if self.spawnTimer >= self.spawnInterval then
        self.spawnTimer = 0
        self:spawnCar()
    end
end

function Traffic:checkCollision(px, py, pw, ph)
    for _, car in ipairs(self.cars) do
        if px < car.x + car.w and px + pw > car.x and
           py < car.y + car.h and py + ph > car.y then
            return true
        end
    end
    return false
end

function Traffic:draw()
    for _, car in ipairs(self.cars) do
        love.graphics.setColor(1, 1, 1)

        -- Try sprite rendering
        local vQuads = self.vehicleQuads[car.vehicleType]
        if vQuads then
            local quad = car.dir == 1 and vQuads.right or vQuads.left
            love.graphics.draw(self.spritesheet, quad,
                car.x, car.y, 0, self.vehicleScale, self.vehicleScale)
        else
            -- Fallback: rectangle
            love.graphics.setColor(car.color)
            love.graphics.rectangle("fill", car.x, car.y, car.w, car.h, 4, 4)

            -- Windshield
            love.graphics.setColor(0.5, 0.7, 0.9, 0.8)
            if car.dir == 1 then
                love.graphics.rectangle("fill", car.x + car.w - 12, car.y + 3, 8, car.h - 6, 2, 2)
            else
                love.graphics.rectangle("fill", car.x + 4, car.y + 3, 8, car.h - 6, 2, 2)
            end

            -- Wheels
            love.graphics.setColor(0.15, 0.15, 0.15)
            love.graphics.rectangle("fill", car.x + 6, car.y - 2, 10, 4, 2, 2)
            love.graphics.rectangle("fill", car.x + car.w - 16, car.y - 2, 10, 4, 2, 2)
            love.graphics.rectangle("fill", car.x + 6, car.y + car.h - 2, 10, 4, 2, 2)
            love.graphics.rectangle("fill", car.x + car.w - 16, car.y + car.h - 2, 10, 4, 2, 2)
        end
    end
    love.graphics.setColor(1, 1, 1)
end

return Traffic
