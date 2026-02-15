-- Traffic module: cars moving across the road with individual sprite rendering
local Traffic = {}
Traffic.__index = Traffic

-- Individual vehicle images: {left = image, right = image}
local VEHICLE_FILES = {
    {left = "sedan_red_left.png",   right = "sedan_red_right.png"},
    {left = "truck_blue_left.png",  right = "truck_blue_right.png"},
    {left = "taxi_left.png",        right = "taxi_right.png"},
    {left = "bus_left.png",         right = "bus_right.png"},
    {left = "police_left.png",      right = "police_right.png"},
}

function Traffic.new(roadTopY, roadBottomY, mapWidth)
    local self = setmetatable({}, Traffic)
    self.cars = {}
    self.roadTopY = roadTopY
    self.roadBottomY = roadBottomY
    self.mapWidth = mapWidth
    self.spawnTimer = 0
    self.spawnInterval = 1.2
    self.active = true

    -- Load individual vehicle images
    self.vehicleImages = {}
    self.vehicleScale = 1

    for i, files in ipairs(VEHICLE_FILES) do
        local entry = {}
        local lpath = "assets/sprites/vehicles_individual/" .. files.left
        local rpath = "assets/sprites/vehicles_individual/" .. files.right
        local ok1, img1 = pcall(love.graphics.newImage, lpath)
        if ok1 then
            img1:setFilter("nearest", "nearest")
            entry.left = img1
            self.vehicleScale = 28 / img1:getHeight()
        end
        local ok2, img2 = pcall(love.graphics.newImage, rpath)
        if ok2 then
            img2:setFilter("nearest", "nearest")
            entry.right = img2
        end
        self.vehicleImages[i] = entry
    end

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
    local vehicleType = math.random(#self.vehicleImages)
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

        -- Try individual sprite rendering
        local vImgs = self.vehicleImages[car.vehicleType]
        if vImgs then
            local img = car.dir == 1 and vImgs.right or vImgs.left
            if img then
                love.graphics.draw(img, car.x, car.y, 0, self.vehicleScale, self.vehicleScale)
            else
                self:drawFallbackCar(car)
            end
        else
            self:drawFallbackCar(car)
        end
    end
    love.graphics.setColor(1, 1, 1)
end

function Traffic:drawFallbackCar(car)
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

return Traffic
