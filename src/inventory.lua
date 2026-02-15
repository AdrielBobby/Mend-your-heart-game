-- Inventory module: simple item storage with pickup/use
local Inventory = {}
Inventory.__index = Inventory

-- Item definitions
Inventory.ITEMS = {
    flower = {name = "Red Rose", filename = "rose", icon = "R", color = {1, 0.3, 0.4}, desc = "A beautiful red rose"},
    umbrella = {name = "Umbrella", filename = "umbrella", icon = "U", color = {0.4, 0.5, 0.9}, desc = "Keeps you dry and stylish"},
    letter = {name = "Love Letter", filename = "letter", icon = "L", color = {1, 0.9, 0.7}, desc = "A heartfelt message"},
    basketball = {name = "Basketball", filename = "basketball", icon = "B", color = {0.9, 0.5, 0.2}, desc = "Bouncy and fun"},
    book = {name = "Journal", filename = "diary", icon = "J", color = {0.6, 0.4, 0.2}, desc = "Write your feelings"},
    paintbrush = {name = "Paintbrush", filename = "paintbrush", icon = "P", color = {0.7, 0.3, 0.6}, desc = "Express through art"},
}

function Inventory.new()
    local self = setmetatable({}, Inventory)
    self.items = {}  -- list of item keys
    self.maxItems = 8
    self.selectedIndex = 1
    self.visible = false
    
    -- Load item images
    self.images = {}
    self.scales = {}
    for k, def in pairs(Inventory.ITEMS) do
        if def.filename then
            local path = "assets/sprites/items_individual/" .. def.filename .. ".png"
            local ok, img = pcall(love.graphics.newImage, path)
            if ok then
                self.images[k] = img
                -- Fit into 32x32 area inside 40x40 slot
                self.scales[k] = 32 / math.max(img:getWidth(), img:getHeight())
            else
                print("Warning: Could not load item image: " .. path)
            end
        end
    end

    return self
end

function Inventory:addItem(itemKey)
    if #self.items >= self.maxItems then
        return false, "Inventory full!"
    end
    if not Inventory.ITEMS[itemKey] then
        return false, "Unknown item!"
    end
    table.insert(self.items, itemKey)
    return true
end

function Inventory:hasItem(itemKey)
    for _, item in ipairs(self.items) do
        if item == itemKey then return true end
    end
    return false
end

function Inventory:removeItem(itemKey)
    for i, item in ipairs(self.items) do
        if item == itemKey then
            table.remove(self.items, i)
            return true
        end
    end
    return false
end

function Inventory:getSelected()
    if #self.items == 0 then return nil end
    return self.items[self.selectedIndex]
end

function Inventory:draw()
    local screenW = love.graphics.getWidth()
    local slotSize = 40
    local padding = 4
    local totalW = self.maxItems * (slotSize + padding) - padding
    local startX = (screenW - totalW) / 2
    local startY = love.graphics.getHeight() - slotSize - 12

    -- Background bar
    love.graphics.setColor(0, 0, 0, 0.6)
    love.graphics.rectangle("fill", startX - 8, startY - 8, totalW + 16, slotSize + 16, 6, 6)

    for i = 1, self.maxItems do
        local x = startX + (i - 1) * (slotSize + padding)
        local y = startY

        -- Slot background
        if i == self.selectedIndex then
            love.graphics.setColor(1, 1, 1, 0.3)
        else
            love.graphics.setColor(1, 1, 1, 0.1)
        end
        love.graphics.rectangle("fill", x, y, slotSize, slotSize, 4, 4)

        -- Slot border
        if i == self.selectedIndex then
            love.graphics.setColor(1, 0.9, 0.3)
        else
            love.graphics.setColor(1, 1, 1, 0.3)
        end
        love.graphics.rectangle("line", x, y, slotSize, slotSize, 4, 4)

        -- Item icon
        if self.items[i] then
            local itemKey = self.items[i]
            local itemDef = Inventory.ITEMS[itemKey]
            
            if self.images[itemKey] then
                -- Draw sprite
                love.graphics.setColor(1, 1, 1)
                local img = self.images[itemKey]
                local scale = self.scales[itemKey] or 1
                local iw, ih = img:getDimensions()
                local ox = (slotSize - iw * scale) / 2
                local oy = (slotSize - ih * scale) / 2
                love.graphics.draw(img, x + ox, y + oy, 0, scale, scale)
            elseif itemDef then
                -- Fallback: circle + icon char
                love.graphics.setColor(itemDef.color)
                love.graphics.circle("fill", x + slotSize/2, y + slotSize/2, 12)
                love.graphics.setColor(1, 1, 1)
                local font = love.graphics.getFont()
                love.graphics.printf(itemDef.icon, x, y + slotSize/2 - 8, slotSize, "center")
            end
        end
    end

    -- Item name tooltip
    if #self.items > 0 and self.items[self.selectedIndex] then
        local itemDef = Inventory.ITEMS[self.items[self.selectedIndex]]
        if itemDef then
            love.graphics.setColor(1, 1, 1, 0.9)
            love.graphics.printf(itemDef.name, 0, startY - 22, screenW, "center")
        end
    end

    love.graphics.setColor(1, 1, 1)
end

function Inventory:keypressed(key)
    if key == "tab" then
        self.visible = not self.visible
    end
    if #self.items > 0 then
        if key == "q" then
            self.selectedIndex = ((self.selectedIndex - 2) % #self.items) + 1
        elseif key == "r" then
            self.selectedIndex = (self.selectedIndex % #self.items) + 1
        end
    end
end

return Inventory
