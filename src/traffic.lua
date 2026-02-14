-- Traffic module: cars moving across the road
local Traffic = {}
Traffic.__index = Traffic

function Traffic.new(roadTopY, roadBottomY, mapWidth)
    local self = setmetatable({}, Traffic)
    self.cars = {}
    self.roadTopY = roadTopY      -- pixel Y of road top
    self.roadBottomY = roadBottomY -- pixel Y of road bottom
    self.mapWidth = mapWidth
    self.spawnTimer = 0
    self.spawnInterval = 1.2
    self.active = true

    -- Define lanes (y positions + directions)
    self.lanes = {
        {y = roadTopY + 8,  dir = 1,  speed = 120}, -- right
        {y = roadTopY + 40, dir = 1,  speed = 160}, -- right
        {y = roadTopY + 72, dir = -1, speed = 140}, -- left
        {y = roadTopY + 104, dir = -1, speed = 100}, -- left
    }

    -- Initial cars
    for _ = 1, 8 do
        self:spawnCar()
    end

    return self
end

function Traffic:spawnCar()
    local lane = self.lanes[math.random(#self.lanes)]
    local car = {
        x = lane.dir == 1 and -60 or self.mapWidth + 10,
        y = lane.y,
        w = 48,
        h = 24,
        speed = lane.speed + math.random(-20, 20),
        dir = lane.dir,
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

    -- Move cars
    for i = #self.cars, 1, -1 do
        local car = self.cars[i]
        car.x = car.x + car.speed * car.dir * dt

        -- Remove off-screen cars
        if car.dir == 1 and car.x > self.mapWidth + 60 then
            table.remove(self.cars, i)
        elseif car.dir == -1 and car.x < -100 then
            table.remove(self.cars, i)
        end
    end

    -- Spawn new cars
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
        -- Car body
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

        -- Headlights
        love.graphics.setColor(1, 1, 0.7, 0.9)
        if car.dir == 1 then
            love.graphics.circle("fill", car.x + car.w, car.y + 5, 3)
            love.graphics.circle("fill", car.x + car.w, car.y + car.h - 5, 3)
        else
            love.graphics.circle("fill", car.x, car.y + 5, 3)
            love.graphics.circle("fill", car.x, car.y + car.h - 5, 3)
        end
    end
    love.graphics.setColor(1, 1, 1)
end

return Traffic
