-- Tilemap module: loads a grid-based map, renders tiles with sprite tileset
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

-- Mapping tile types to sprite positions in tileset.png (640x640, 6 cols x 6 rows)
-- Each cell is ~106x106 pixels
-- Row 0: GRASS, dark grass, park grass, PATH, stone path, sand
-- Row 1: ROAD, ROAD_LINE, CROSSING, sidewalk, curb, road edge
-- Row 2: WALL, BUILDING(wood), DOOR(open), DOOR(closed), window, ROOF, chimney
-- Row 3: TREE(oak), TREE(pine), bush, WATER, WATER edge, lily pad
-- Row 4: BENCH, lamp, FENCE, FENCE corner, FLOWER_BED(roses), FLOWER_BED(tulips)
-- Row 5: BASKETBALL, running track, garden, bridge, fountain, special
local TILE_SPRITE_MAP = {
    [1]  = {0, 0},   -- GRASS -> row 0, col 0
    [2]  = {3, 0},   -- PATH -> row 0, col 3
    [3]  = {0, 1},   -- ROAD -> row 1, col 0
    [4]  = {1, 1},   -- ROAD_LINE -> row 1, col 1
    [5]  = {0, 2},   -- WALL -> row 2, col 0
    [6]  = {1, 2},   -- BUILDING -> row 2, col 1
    [7]  = {3, 3},   -- WATER -> row 3, col 3
    [8]  = {0, 3},   -- TREE -> row 3, col 0
    [9]  = {4, 4},   -- FLOWER_BED -> row 4, col 4
    [10] = {0, 4},   -- BENCH -> row 4, col 0
    [11] = {2, 4},   -- FENCE -> row 4, col 2
    [12] = {2, 1},   -- CROSSING -> row 1, col 2
    [13] = {2, 2},   -- DOOR -> row 2, col 2
    [14] = {5, 2},   -- ROOF -> row 2, col 5
    [15] = {2, 0},   -- PARK_GRASS -> row 0, col 2
    [16] = {0, 5},   -- BASKETBALL -> row 5, col 0
}

function Tilemap.new(mapData, tileSize)
    local self = setmetatable({}, Tilemap)
    self.data = mapData
    self.tileSize = tileSize or 32
    self.height = #mapData
    self.width = #mapData[1]
    self.pixelWidth = self.width * self.tileSize
    self.pixelHeight = self.height * self.tileSize

    -- Load tileset sprite
    self.tileset = love.graphics.newImage("assets/sprites/tileset.png")
    self.tileset:setFilter("nearest", "nearest")

    local imgW, imgH = self.tileset:getDimensions()
    self.cellW = imgW / 6  -- ~106 px
    self.cellH = imgH / 6  -- ~106 px
    self.spriteScale = self.tileSize / self.cellW

    -- Build quads for each tile type
    self.tileQuads = {}
    for tileType, pos in pairs(TILE_SPRITE_MAP) do
        local col, row = pos[1], pos[2]
        self.tileQuads[tileType] = love.graphics.newQuad(
            col * self.cellW, row * self.cellH,
            self.cellW, self.cellH,
            imgW, imgH
        )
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

            local quad = self.tileQuads[tile]
            if quad then
                love.graphics.setColor(1, 1, 1)
                love.graphics.draw(self.tileset, quad, px, py, 0,
                    self.spriteScale, self.spriteScale)
            else
                -- Fallback: solid color
                love.graphics.setColor(1, 0, 1)
                love.graphics.rectangle("fill", px, py, self.tileSize, self.tileSize)
            end
        end
    end
    love.graphics.setColor(1, 1, 1)
end

return Tilemap
