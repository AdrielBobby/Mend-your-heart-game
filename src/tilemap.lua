-- Tilemap module: loads a grid-based map, renders tiles, checks collision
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
    CROSSING    = 12,  -- Zebra crossing
    DOOR        = 13,
    ROOF        = 14,
    PARK_GRASS  = 15,
    BASKETBALL  = 16,  -- Court floor
}

-- Which tiles are solid (can't walk through)
local SOLID = {
    [Tilemap.TILES.WALL]     = true,
    [Tilemap.TILES.BUILDING] = true,
    [Tilemap.TILES.WATER]    = true,
    [Tilemap.TILES.TREE]     = true,
    [Tilemap.TILES.FENCE]    = true,
    [Tilemap.TILES.ROOF]     = true,
}

-- Colors for each tile type (pixel art palette)
local TILE_COLORS = {
    [Tilemap.TILES.GRASS]       = {0.30, 0.65, 0.25},
    [Tilemap.TILES.PATH]        = {0.76, 0.70, 0.55},
    [Tilemap.TILES.ROAD]        = {0.35, 0.35, 0.38},
    [Tilemap.TILES.ROAD_LINE]   = {0.90, 0.85, 0.30},
    [Tilemap.TILES.WALL]        = {0.55, 0.45, 0.35},
    [Tilemap.TILES.BUILDING]    = {0.72, 0.55, 0.40},
    [Tilemap.TILES.WATER]       = {0.20, 0.50, 0.80},
    [Tilemap.TILES.TREE]        = {0.15, 0.50, 0.15},
    [Tilemap.TILES.FLOWER_BED]  = {0.85, 0.45, 0.55},
    [Tilemap.TILES.BENCH]       = {0.50, 0.35, 0.20},
    [Tilemap.TILES.FENCE]       = {0.65, 0.55, 0.40},
    [Tilemap.TILES.CROSSING]    = {0.90, 0.90, 0.90},
    [Tilemap.TILES.DOOR]        = {0.45, 0.30, 0.18},
    [Tilemap.TILES.ROOF]        = {0.60, 0.25, 0.20},
    [Tilemap.TILES.PARK_GRASS]  = {0.35, 0.72, 0.30},
    [Tilemap.TILES.BASKETBALL]  = {0.75, 0.55, 0.30},
}

function Tilemap.new(mapData, tileSize)
    local self = setmetatable({}, Tilemap)
    self.data = mapData
    self.tileSize = tileSize or 32
    self.height = #mapData
    self.width = #mapData[1]
    self.pixelWidth = self.width * self.tileSize
    self.pixelHeight = self.height * self.tileSize
    return self
end

function Tilemap:getTile(col, row)
    if row < 1 or row > self.height or col < 1 or col > self.width then
        return Tilemap.TILES.WALL  -- Out of bounds = solid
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
    -- Check all four corners + midpoints of a rectangle
    local points = {
        {x, y},             -- top-left
        {x + w - 1, y},     -- top-right
        {x, y + h - 1},     -- bottom-left
        {x + w - 1, y + h - 1}, -- bottom-right
        {x + w/2, y},       -- top-mid
        {x + w/2, y + h - 1}, -- bottom-mid
        {x, y + h/2},       -- left-mid
        {x + w - 1, y + h/2}, -- right-mid
    }
    for _, p in ipairs(points) do
        if self:isSolidPixel(p[1], p[2]) then
            return true
        end
    end
    return false
end

function Tilemap:draw(camX, camY, screenW, screenH)
    -- Only draw visible tiles for performance
    local startCol = math.max(1, math.floor(camX / self.tileSize))
    local startRow = math.max(1, math.floor(camY / self.tileSize))
    local endCol = math.min(self.width, math.ceil((camX + screenW) / self.tileSize) + 1)
    local endRow = math.min(self.height, math.ceil((camY + screenH) / self.tileSize) + 1)

    for row = startRow, endRow do
        for col = startCol, endCol do
            local tile = self.data[row][col]
            local color = TILE_COLORS[tile] or {1, 0, 1}
            love.graphics.setColor(color[1], color[2], color[3])
            local px = (col - 1) * self.tileSize
            local py = (row - 1) * self.tileSize
            love.graphics.rectangle("fill", px, py, self.tileSize, self.tileSize)

            -- Draw subtle grid lines for pixel art feel
            love.graphics.setColor(0, 0, 0, 0.08)
            love.graphics.rectangle("line", px, py, self.tileSize, self.tileSize)

            -- Draw details on certain tiles
            self:drawTileDetail(tile, px, py)
        end
    end
    love.graphics.setColor(1, 1, 1)
end

function Tilemap:drawTileDetail(tile, px, py)
    local s = self.tileSize
    if tile == Tilemap.TILES.TREE then
        -- Tree trunk
        love.graphics.setColor(0.40, 0.28, 0.15)
        love.graphics.rectangle("fill", px + s*0.35, py + s*0.6, s*0.3, s*0.4)
        -- Canopy
        love.graphics.setColor(0.10, 0.55, 0.10)
        love.graphics.circle("fill", px + s/2, py + s*0.4, s*0.38)
    elseif tile == Tilemap.TILES.FLOWER_BED then
        -- Small flowers
        love.graphics.setColor(1, 0.3, 0.4)
        love.graphics.circle("fill", px + s*0.25, py + s*0.3, 3)
        love.graphics.setColor(1, 0.8, 0.2)
        love.graphics.circle("fill", px + s*0.7, py + s*0.6, 3)
        love.graphics.setColor(0.8, 0.3, 0.8)
        love.graphics.circle("fill", px + s*0.5, py + s*0.7, 3)
    elseif tile == Tilemap.TILES.ROAD_LINE then
        -- Dashed center line
        love.graphics.setColor(0.90, 0.85, 0.30)
        love.graphics.rectangle("fill", px + s*0.45, py + 2, s*0.1, s*0.35)
        love.graphics.rectangle("fill", px + s*0.45, py + s*0.6, s*0.1, s*0.35)
    elseif tile == Tilemap.TILES.CROSSING then
        -- Zebra stripes
        love.graphics.setColor(0.35, 0.35, 0.38)
        for i = 0, 3 do
            love.graphics.rectangle("fill", px, py + i * (s/4) + 2, s, s/8 - 1)
        end
    elseif tile == Tilemap.TILES.DOOR then
        -- Door handle
        love.graphics.setColor(0.80, 0.70, 0.20)
        love.graphics.circle("fill", px + s*0.7, py + s*0.55, 2)
    elseif tile == Tilemap.TILES.BENCH then
        -- Bench slats
        love.graphics.setColor(0.60, 0.42, 0.25)
        love.graphics.rectangle("fill", px + 2, py + s*0.3, s - 4, 3)
        love.graphics.rectangle("fill", px + 2, py + s*0.55, s - 4, 3)
    elseif tile == Tilemap.TILES.BASKETBALL then
        -- Court lines
        love.graphics.setColor(1, 1, 1, 0.5)
        love.graphics.rectangle("line", px + 2, py + 2, s - 4, s - 4)
    end
end

return Tilemap
