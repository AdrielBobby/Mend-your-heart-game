-- Dialogue state: typewriter text display with speaker portraits
local DialogueState = {}
DialogueState.__index = DialogueState

-- UTF-8 safe substring: returns first n UTF-8 characters
local function utf8sub(s, n)
    if n <= 0 then return "" end
    local bytePos = 1
    local charCount = 0
    while bytePos <= #s and charCount < n do
        local byte = string.byte(s, bytePos)
        local charLen = 1
        if byte >= 0xF0 then charLen = 4
        elseif byte >= 0xE0 then charLen = 3
        elseif byte >= 0xC0 then charLen = 2
        end
        bytePos = bytePos + charLen
        charCount = charCount + 1
    end
    return string.sub(s, 1, bytePos - 1)
end

-- UTF-8 safe length: returns number of UTF-8 characters
local function utf8len(s)
    local count = 0
    local i = 1
    while i <= #s do
        local byte = string.byte(s, i)
        if byte >= 0xF0 then i = i + 4
        elseif byte >= 0xE0 then i = i + 3
        elseif byte >= 0xC0 then i = i + 2
        else i = i + 1
        end
        count = count + 1
    end
    return count
end

function DialogueState.new()
    local self = setmetatable({}, DialogueState)
    self.active = false
    self.lines = {}
    self.currentLine = 1
    self.displayedText = ""
    self.charIndex = 0
    self.totalChars = 0
    self.typeSpeed = 0.03 -- seconds per character
    self.typeTimer = 0
    self.finished = false -- all lines done
    self.lineComplete = false -- current line fully shown
    self.onComplete = nil -- callback when all dialogue is done
    self.boxPadding = 20
    self.boxHeight = 120
    return self
end

function DialogueState:start(lines, onComplete)
    self.active = true
    self.lines = lines
    self.currentLine = 1
    self.charIndex = 0
    self.totalChars = utf8len(lines[1] and lines[1].text or "")
    self.displayedText = ""
    self.typeTimer = 0
    self.finished = false
    self.lineComplete = false
    self.onComplete = onComplete
end

function DialogueState:update(dt)
    if not self.active then return end

    local line = self.lines[self.currentLine]
    if not line then return end

    if not self.lineComplete then
        self.typeTimer = self.typeTimer + dt
        if self.typeTimer >= self.typeSpeed then
            self.typeTimer = 0
            self.charIndex = self.charIndex + 1
            if self.charIndex >= self.totalChars then
                self.charIndex = self.totalChars
                self.lineComplete = true
            end
            self.displayedText = utf8sub(line.text, self.charIndex)
        end
    end
end

function DialogueState:advance()
    if not self.active then return end

    if not self.lineComplete then
        -- Skip to end of current line
        local line = self.lines[self.currentLine]
        self.displayedText = line.text
        self.charIndex = self.totalChars
        self.lineComplete = true
        return
    end

    -- Move to next line
    self.currentLine = self.currentLine + 1
    if self.currentLine > #self.lines then
        self:close()
        return
    end

    -- Reset for new line
    self.charIndex = 0
    self.totalChars = utf8len(self.lines[self.currentLine].text)
    self.displayedText = ""
    self.typeTimer = 0
    self.lineComplete = false
end

function DialogueState:close()
    self.active = false
    self.finished = true
    if self.onComplete then
        self.onComplete()
    end
end

function DialogueState:draw()
    if not self.active then return end

    local screenW = love.graphics.getWidth()
    local screenH = love.graphics.getHeight()
    local boxX = self.boxPadding
    local boxY = screenH - self.boxHeight - self.boxPadding
    local boxW = screenW - self.boxPadding * 2

    -- Dim background
    love.graphics.setColor(0, 0, 0, 0.3)
    love.graphics.rectangle("fill", 0, 0, screenW, screenH)

    -- Dialogue box background
    love.graphics.setColor(0.08, 0.06, 0.15, 0.92)
    love.graphics.rectangle("fill", boxX, boxY, boxW, self.boxHeight, 8, 8)

    -- Box border
    love.graphics.setColor(0.6, 0.3, 0.5, 0.8)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", boxX, boxY, boxW, self.boxHeight, 8, 8)
    love.graphics.setLineWidth(1)

    -- Speaker name
    local line = self.lines[self.currentLine]
    if line and line.speaker and line.speaker ~= "" then
        -- Name tag background
        love.graphics.setColor(0.5, 0.2, 0.4, 0.9)
        local nameW = love.graphics.getFont():getWidth(line.speaker) + 20
        love.graphics.rectangle("fill", boxX + 10, boxY - 14, nameW, 24, 4, 4)
        love.graphics.setColor(1, 0.9, 0.95)
        love.graphics.print(line.speaker, boxX + 20, boxY - 10)
    end

    -- Dialogue text
    love.graphics.setColor(1, 1, 1, 0.95)
    love.graphics.printf(self.displayedText, boxX + 18, boxY + 20, boxW - 36, "left")

    -- Continue indicator
    if self.lineComplete then
        local alpha = 0.5 + math.sin(love.timer.getTime() * 4) * 0.4
        love.graphics.setColor(1, 1, 1, alpha)
        love.graphics.print(">> Press E / Space", boxX + boxW - 150, boxY + self.boxHeight - 24)
    end

    -- Line counter
    love.graphics.setColor(0.6, 0.6, 0.6, 0.6)
    love.graphics.print(self.currentLine .. "/" .. #self.lines, boxX + 18, boxY + self.boxHeight - 24)

    love.graphics.setColor(1, 1, 1)
end

return DialogueState
