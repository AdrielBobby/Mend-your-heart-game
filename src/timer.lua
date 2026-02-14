-- Timer module: countdown with display
local Timer = {}
Timer.__index = Timer

function Timer.new(seconds, label)
    local self = setmetatable({}, Timer)
    self.maxTime = seconds
    self.timeLeft = seconds
    self.label = label or "Time"
    self.running = false
    self.finished = false
    self.onFinish = nil -- callback
    self.flashWarning = false
    return self
end

function Timer:start()
    self.running = true
    self.finished = false
    self.timeLeft = self.maxTime
end

function Timer:stop()
    self.running = false
end

function Timer:reset(seconds)
    self.maxTime = seconds or self.maxTime
    self.timeLeft = self.maxTime
    self.running = false
    self.finished = false
end

function Timer:update(dt)
    if not self.running or self.finished then return end

    self.timeLeft = self.timeLeft - dt

    -- Warning flash when low
    self.flashWarning = self.timeLeft <= 10

    if self.timeLeft <= 0 then
        self.timeLeft = 0
        self.finished = true
        self.running = false
        if self.onFinish then
            self.onFinish()
        end
    end
end

function Timer:getFormatted()
    local mins = math.floor(self.timeLeft / 60)
    local secs = math.floor(self.timeLeft % 60)
    return string.format("%d:%02d", mins, secs)
end

function Timer:getProgress()
    return self.timeLeft / self.maxTime
end

function Timer:draw(x, y)
    x = x or love.graphics.getWidth() - 120
    y = y or 10

    -- Background
    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", x, y, 110, 40, 6, 6)

    -- Label
    love.graphics.setColor(0.8, 0.8, 0.8)
    love.graphics.print(self.label, x + 8, y + 4)

    -- Time display
    if self.flashWarning and math.floor(love.timer.getTime() * 4) % 2 == 0 then
        love.graphics.setColor(1, 0.2, 0.2)
    else
        love.graphics.setColor(1, 1, 1)
    end
    love.graphics.print(self:getFormatted(), x + 8, y + 18)

    -- Progress bar
    local barX = x + 60
    local barY = y + 22
    local barW = 42
    local barH = 8
    love.graphics.setColor(0.3, 0.3, 0.3)
    love.graphics.rectangle("fill", barX, barY, barW, barH, 2, 2)

    local progress = self:getProgress()
    if progress > 0.5 then
        love.graphics.setColor(0.3, 0.8, 0.3)
    elseif progress > 0.25 then
        love.graphics.setColor(0.9, 0.7, 0.2)
    else
        love.graphics.setColor(0.9, 0.2, 0.2)
    end
    love.graphics.rectangle("fill", barX, barY, barW * progress, barH, 2, 2)

    love.graphics.setColor(1, 1, 1)
end

return Timer
