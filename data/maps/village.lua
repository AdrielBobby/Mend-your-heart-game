-- Village map data
-- Each number corresponds to a tile type from Tilemap.TILES
-- Map is 50 columns x 40 rows (1600x1280 pixels at 32px tiles)
local T = {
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

local G = T.GRASS
local P = T.PATH
local R = T.ROAD
local L = T.ROAD_LINE
local W = T.WALL
local B = T.BUILDING
local A = T.WATER
local E = T.TREE
local F = T.FLOWER_BED
local N = T.BENCH
local C = T.FENCE
local X = T.CROSSING
local D = T.DOOR
local O = T.ROOF
local K = T.PARK_GRASS
local Q = T.BASKETBALL

local map = {
-- Row 1-5: Top border with trees and player's house area
{E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E},
{E,G,G,G,G,G,F,G,G,G,E,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E,G,G,G,G,G,G,G,G,E},
{E,G,O,O,O,G,G,G,G,G,E,G,G,G,G,G,F,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,F,G,G,G,G,G,E,G,G,O,O,O,G,G,G,E},
{E,G,B,B,B,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E,G,G,G,G,G,G,G,G,E,G,G,G,G,G,G,G,G,G,G,G,G,G,B,B,B,G,G,G,E},
{E,G,B,D,B,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,B,D,B,G,G,G,E},
-- Row 6-8: Houses + top paths
{E,G,G,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,O,O,O,O,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,G,G,E},
{E,G,G,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,B,B,B,B,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,G,G,E},
{E,G,G,P,P,P,P,P,P,P,P,P,P,P,P,P,P,G,G,G,G,G,B,B,D,B,G,G,G,G,G,G,G,P,P,P,P,P,P,P,P,P,P,P,P,G,G,G,G,E},
-- Row 9-11: Path network top section
{E,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E},
{E,G,G,F,G,G,G,E,G,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,G,P,G,G,G,G,G,E,G,G,G,G,G,F,G,G,G,E},
{E,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E},
-- Row 12-13: Park area with basketball court
{E,G,G,G,G,G,K,K,K,K,K,K,K,G,G,G,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,Q,Q,Q,Q,Q,G,G,G,G,G,G,G,G,E},
{E,G,G,G,G,G,K,K,N,K,K,K,K,G,G,G,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,Q,Q,Q,Q,Q,G,G,G,G,G,G,G,G,E},
-- Row 14-15: Park + path to road
{E,G,G,G,G,G,K,K,K,K,F,K,K,G,G,G,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,Q,Q,Q,Q,Q,G,G,G,G,G,G,G,G,E},
{E,G,G,G,G,G,K,K,K,K,K,K,K,G,G,G,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E},
-- Row 16-17: Above main road
{E,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,X,X,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E},
{E,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,X,X,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,E},
-- Row 18-21: MAIN ROAD (4 lanes with traffic)
{E,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,X,X,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,E},
{E,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,X,X,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,E},
{E,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,X,X,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,L,E},
{E,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,X,X,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,E},
{E,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,X,X,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,R,E},
-- Row 23-24: Below main road
{E,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,X,X,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,C,E},
{E,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,X,X,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E},
-- Row 25-28: Lower village area
{E,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,P,P,P,P,P,P,P,P,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E},
{E,G,G,O,O,O,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,G,O,O,O,G,G,G,G,G,G,G,G,E},
{E,G,G,B,B,B,G,G,G,G,G,G,F,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,G,B,B,B,G,G,E,G,G,F,G,G,E},
{E,G,G,B,D,B,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,G,B,D,B,G,G,G,G,G,G,G,G,E},
-- Row 29-31: Lower paths and features
{E,G,G,G,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,G,G,N,G,G,G,P,G,G,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,G,G,E},
{E,G,G,G,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,G,G,G,G,G,G,G,G,P,P,P,P,P,P,P,P,P,P,P,G,G,G,G,G,G,G,G,G,E},
{E,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,F,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E},
-- Row 32-35: Water feature and south area
{E,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,A,A,A,A,A,A,A,A,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E},
{E,G,G,G,G,G,E,G,G,G,G,G,G,G,G,G,G,G,G,G,G,A,A,A,A,A,A,A,A,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E,G,G,G,G,E},
{E,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,P,P,P,P,P,P,G,A,A,A,G,P,P,P,P,P,P,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E},
{E,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,E},
-- Row 36-38: More buildings + bottom area
{E,G,G,G,G,G,G,G,O,O,O,G,G,G,G,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,G,G,G,O,O,O,G,G,G,G,G,G,G,E},
{E,G,G,G,G,G,G,G,B,B,B,G,G,G,G,P,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,P,G,G,G,G,G,B,B,B,G,G,G,G,G,G,G,E},
{E,G,G,G,G,G,G,G,B,D,B,G,G,G,G,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,P,G,G,G,G,G,B,D,B,G,G,G,G,G,G,G,E},
{E,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,F,G,G,G,E},
{E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E,E},
}

-- NPC spawn positions (in tile coordinates, converted to pixels)
local npcs = {
    {name = "Coach Raj",    col = 38, row = 13, dialogueId = "npc_basketball", minigameId = "basketball", heartPiece = 1, requiredHearts = 0,
     skinColor = {0.70, 0.50, 0.35}, hairColor = {0.1, 0.1, 0.1}, shirtColor = {0.9, 0.5, 0.1}},

    {name = "Lily",         col = 25, row = 11, dialogueId = "npc_balloon",    minigameId = "balloon",    heartPiece = 2, requiredHearts = 1,
     skinColor = {0.90, 0.75, 0.60}, hairColor = {0.8, 0.5, 0.2}, shirtColor = {1.0, 0.6, 0.7}},

    {name = "Arun",         col = 8,  row = 12, dialogueId = "npc_runner",     minigameId = "runner",     heartPiece = 3, requiredHearts = 2,
     skinColor = {0.65, 0.45, 0.30}, hairColor = {0.15, 0.1, 0.05}, shirtColor = {0.3, 0.7, 0.4}},

    {name = "Meera",        col = 24, row = 16, dialogueId = "npc_crossing",   minigameId = "crossing",   heartPiece = 4, requiredHearts = 3,
     skinColor = {0.85, 0.65, 0.45}, hairColor = {0.2, 0.1, 0.05}, shirtColor = {0.9, 0.3, 0.5}},

    {name = "Dev",          col = 24, row = 25, dialogueId = "npc_crossing",   minigameId = nil,          heartPiece = false, requiredHearts = 3,
     skinColor = {0.75, 0.55, 0.38}, hairColor = {0.1, 0.08, 0.05}, shirtColor = {0.3, 0.4, 0.7}},

    {name = "Priya",        col = 4,  row = 28, dialogueId = "npc_artist",     minigameId = nil,          heartPiece = 5, requiredHearts = 4,
     skinColor = {0.88, 0.72, 0.55}, hairColor = {0.5, 0.2, 0.1}, shirtColor = {0.6, 0.3, 0.8}},

    {name = "Uncle Mohan",  col = 10, row = 14, dialogueId = "npc_gardener",   minigameId = nil,          heartPiece = 6, requiredHearts = 5,
     skinColor = {0.60, 0.42, 0.28}, hairColor = {0.6, 0.6, 0.6}, shirtColor = {0.4, 0.6, 0.3}},

    {name = "Sam",          col = 42, row = 28, dialogueId = "npc_musician",   minigameId = nil,          heartPiece = 7, requiredHearts = 6,
     skinColor = {0.92, 0.78, 0.62}, hairColor = {0.3, 0.2, 0.5}, shirtColor = {0.2, 0.2, 0.3}},

    {name = "Dr. Asha",     col = 25, row = 35, dialogueId = "npc_selfcare",   minigameId = nil,          heartPiece = 8, requiredHearts = 7,
     skinColor = {0.82, 0.62, 0.42}, hairColor = {0.15, 0.1, 0.08}, shirtColor = {1.0, 1.0, 1.0}},
}

-- Player start position
local playerStart = {col = 3, row = 6}

return {
    map = map,
    npcs = npcs,
    playerStart = playerStart,
    tileSize = 32,
}
