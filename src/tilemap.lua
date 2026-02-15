-- Tilemap module: loads individual tile images, renders grid-based map
local Tilemap = {}
Tilemap.__index = Tilemap

-- Tile types
Tilemap.TILES = {
    GRASS       = 1,
    PATH        = 2,
    ROAD        = 3,
    ROAD_LINE   = 4,
    WALL        = 5,
    BUILDING    = 6,
    WATER       = 7,
    TREE        = 8,
    FLOWER_BED  = 9,
    BENCH       = 10,
    FENCE       = 11,
    CROSSING    = 12,
    DOOR        = 13,
    ROOF        = 14,
    PARK_GRASS  = 15,
    BASKETBALL  = 16,
}

-- Which tiles are solid
local SOLID = {
    [Tilemap.TILES.WALL]     = true,
    [Tilemap.TILES.BUILDING] = true,
    [Tilemap.TILES.WATER]    = true,
    [Tilemap.TILES.TREE]     = true,
    [Tilemap.TILES.FENCE]    = true,
    [Tilemap.TILES.ROOF]     = true,
}

-- Map tile type IDs to individual image filenames in assets/sprites/tiles/
local TILE_IMAGE_MAP = {
    [1]  = "grass",
    [2]  = "path",
    [3]  = "road",
    [4]  = "road_line",
    [5]  = "wall",
    [6]  = "building",
    [7]  = "water",
    [8]  = "tree_oak",
    [9]  = "flower_bed_roses",
    [10] = "bench",
    [11] = "fence",
    [12] = "crossing",
    [13] = "door_open",
    [14] = "roof",
    [15] = "park_grass",
    [16] = "basketball_court",
}

function Tilemap.new(mapData, tileSize)
    local self = setmetatable({}, Tilemap)
    self.data = mapData
    self.tileSize = tileSize or 32
    self.height = #mapData
    self.width = #mapData[1]
    self.pixelWidth = self.width * self.tileSize
    self.pixelHeight = self.height * self.tileSize

    -- Load individual tile images
    self.tileImages = {}
    self.tileScales = {}

    for tileType, name in pairs(TILE_IMAGE_MAP) do
        local path = "assets/sprites/tiles/" .. name .. ".png"
        local ok, img = pcall(love.graphics.newImage, path)
        if ok then
            img:setFilter("nearest", "nearest")
            self.tileImages[tileType] = img
            local imgW = img:getWidth()
            self.tileScales[tileType] = self.tileSize / imgW
        else
            print("Warning: could not load tile image: " .. path)
        end
    end

    return self
end

function Tilemap:getTile(col, row)
    if row < 1 or row > self.height or col < 1 or col > self.width then
        return Tilemap.TILES.WALL
    end
    return self.data[row][col]
end

function Tilemap:isSolid(col, row)
    local tile = self:getTile(col, row)
    return SOLID[tile] or false
end

function Tilemap:isSolidPixel(px, py)
    local col = math.floor(px / self.tileSize) + 1
    local row = math.floor(py / self.tileSize) + 1
    return self:isSolid(col, row)
end

function Tilemap:checkCollision(x, y, w, h)
    local points = {
        {x, y},
        {x + w - 1, y},
        {x, y + h - 1},
        {x + w - 1, y + h - 1},
        {x + w/2, y},
        {x + w/2, y + h - 1},
        {x, y + h/2},
        {x + w - 1, y + h/2},
    }
    for _, p in ipairs(points) do
        if self:isSolidPixel(p[1], p[2]) then
            return true
        end
    end
    return false
end

function Tilemap:draw(camX, camY, screenW, screenH)
    local startCol = math.max(1, math.floor(camX / self.tileSize))
    local startRow = math.max(1, math.floor(camY / self.tileSize))
    local endCol = math.min(self.width, math.ceil((camX + screenW) / self.tileSize) + 1)
    local endRow = math.min(self.height, math.ceil((camY + screenH) / self.tileSize) + 1)

    for row = startRow, endRow do
        for col = startCol, endCol do
            local tile = self.data[row][col]
            local px = (col - 1) * self.tileSize
            local py = (row - 1) * self.tileSize

            local img = self.tileImages[tile]
            if img then
                love.graphics.setColor(1, 1, 1)
                local scale = self.tileScales[tile]
                love.graphics.draw(img, px, py, 0, scale, scale)
            else
                -- Fallback: solid magenta
                love.graphics.setColor(1, 0, 1)
                love.graphics.rectangle("fill", px, py, self.tileSize, self.tileSize)
            end
        end
    end
    love.graphics.setColor(1, 1, 1)
end

return Tilemap
