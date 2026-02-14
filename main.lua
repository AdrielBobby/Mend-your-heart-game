-- Mend My Heart - Main Entry Point
-- A Valentine's Day pixel art game about healing a broken heart

-- Module requires
local Camera       = require("src.camera")
local Tilemap      = require("src.tilemap")
local Player       = require("src.player")
local NPC          = require("src.npc")
local Inventory    = require("src.inventory")
local HeartTracker = require("src.heart_tracker")
local Timer        = require("src.timer")
local Traffic      = require("src.traffic")
local DialogueState = require("src.states.dialogue")
local Menu         = require("src.states.menu")
local Ending       = require("src.states.ending")
local Basketball   = require("src.minigames.basketball")
local BalloonPop   = require("src.minigames.balloon_pop")
local Crossing     = require("src.minigames.crossing")
local Dialogues    = require("data.dialogues")
local VillageData  = require("data.maps.village")

-- Game state
local gameState = "menu" -- menu, intro, playing, dialogue, minigame, ending
local prevState = nil

-- Core objects
local camera, tilemap, player, inventory, heartTracker, dayTimer, traffic
local dialogue
local menu, ending
local npcs = {}

-- Minigames
local currentMinigame = nil
local currentNPCIndex = nil

-- Intro/breakup sequence
local introPlayed = false

-- Runner minigame state (simple - just keep pressing right!)
local runnerActive = false
local runnerProgress = 0
local runnerTarget = 100
local runnerTimer = nil

function love.load()
    -- Pixel-perfect rendering
    love.graphics.setDefaultFilter("nearest", "nearest")

    -- Set a nice font
    local success, font = pcall(love.graphics.newFont, 14)
    if success then
        love.graphics.setFont(font)
    end

    -- Initialize menu
    menu = Menu.new()

    -- Initialize core systems
    dialogue = DialogueState.new()

    -- Initialize tilemap from data
    tilemap = Tilemap.new(VillageData.map, VillageData.tileSize)

    -- Initialize player at starting position
    local startX = (VillageData.playerStart.col - 1) * VillageData.tileSize
    local startY = (VillageData.playerStart.row - 1) * VillageData.tileSize
    player = Player.new(startX, startY)

    -- Initialize camera
    camera = Camera.new(0, 0)

    -- Initialize NPCs from data
    for _, npcData in ipairs(VillageData.npcs) do
        local npcObj = NPC.new({
            x = (npcData.col - 1) * VillageData.tileSize,
            y = (npcData.row - 1) * VillageData.tileSize,
            name = npcData.name,
            dialogueId = npcData.dialogueId,
            minigameId = npcData.minigameId,
            heartPiece = npcData.heartPiece,
            skinColor = npcData.skinColor,
            hairColor = npcData.hairColor,
            shirtColor = npcData.shirtColor,
        })
        table.insert(npcs, npcObj)
    end

    -- Initialize inventory & heart tracker
    inventory = Inventory.new()
    heartTracker = HeartTracker.new()

    -- Day timer (Valentine's Day - 15 minutes of real time = 1 game day)
    dayTimer = Timer.new(900, "Valentine's Day")

    -- Traffic system (road is at rows 18-22, tileSize 32)
    traffic = Traffic.new(
        17 * VillageData.tileSize,  -- road top Y
        22 * VillageData.tileSize,  -- road bottom Y
        tilemap.pixelWidth
    )
end

function love.update(dt)
    if gameState == "menu" then
        menu:update(dt)

    elseif gameState == "intro" then
        dialogue:update(dt)

    elseif gameState == "playing" then
        -- Update player
        player:update(dt, tilemap)

        -- Update camera
        camera:follow(player:getCenterX(), player:getCenterY(), tilemap.pixelWidth, tilemap.pixelHeight)
        camera:update(dt)

        -- Update NPCs
        for _, npc in ipairs(npcs) do
            npc:update(dt)
        end

        -- Update traffic
        traffic:update(dt)

        -- Check traffic collision with player
        if traffic:checkCollision(player.x, player.y, player.w, player.h) then
            -- Push player back up (away from road)
            player.y = player.y - 40
        end

        -- Update day timer
        dayTimer:update(dt)

        -- Update heart tracker
        heartTracker:update(dt)

        -- Check for ending
        if heartTracker:isComplete() and not dialogue.active then
            gameState = "ending"
            ending = Ending.new()
        end

    elseif gameState == "dialogue" then
        dialogue:update(dt)

    elseif gameState == "minigame" then
        if currentMinigame then
            currentMinigame:update(dt)
        end
        -- Runner minigame (special: simple mash right arrow)
        if runnerActive then
            updateRunner(dt)
        end

    elseif gameState == "ending" then
        ending:update(dt)
    end
end

function love.draw()
    if gameState == "menu" then
        menu:draw()

    elseif gameState == "intro" then
        -- Dark background
        love.graphics.setColor(0.05, 0.03, 0.08)
        love.graphics.rectangle("fill", 0, 0, 800, 600)
        love.graphics.setColor(1, 1, 1)
        dialogue:draw()

    elseif gameState == "playing" then
        drawGameplay()

    elseif gameState == "dialogue" then
        drawGameplay()
        dialogue:draw()

    elseif gameState == "minigame" then
        if currentMinigame then
            currentMinigame:draw()
        end
        if runnerActive then
            drawRunner()
        end

    elseif gameState == "ending" then
        ending:draw()
    end
end

function drawGameplay()
    -- Camera transform
    camera:apply()

    -- Draw tilemap
    tilemap:draw(camera.x, camera.y, love.graphics.getWidth(), love.graphics.getHeight())

    -- Draw traffic
    traffic:draw()

    -- Draw NPCs
    for i, npc in ipairs(npcs) do
        npc:draw()
        if npc:isPlayerNear(player) then
            npc:drawInteractPrompt()
        end
    end

    -- Draw player
    player:draw()

    -- Release camera
    camera:release()

    -- HUD (screen-space)
    heartTracker:draw()
    dayTimer:draw()
    inventory:draw()

    -- Game controls hint (bottom-left)
    love.graphics.setColor(1, 1, 1, 0.3)
    love.graphics.print("WASD: Move | E: Talk | Tab: Inventory", 10, 580)
    love.graphics.setColor(1, 1, 1)
end

function love.keypressed(key)
    if gameState == "menu" then
        if key == "return" or key == "space" then
            -- Start intro
            gameState = "intro"
            dialogue:start(Dialogues.intro_breakup, function()
                gameState = "playing"
                introPlayed = true
                dayTimer:start()
            end)
        end

    elseif gameState == "intro" then
        if key == "e" or key == "space" or key == "return" then
            dialogue:advance()
        end

    elseif gameState == "playing" then
        if key == "e" then
            tryInteractNPC()
        end
        inventory:keypressed(key)

    elseif gameState == "dialogue" then
        if key == "e" or key == "space" or key == "return" then
            dialogue:advance()
        end

    elseif gameState == "minigame" then
        if currentMinigame and currentMinigame.keypressed then
            currentMinigame:keypressed(key)
        end
        if runnerActive then
            keypressedRunner(key)
        end

    elseif gameState == "ending" then
        -- Nothing special
    end
end

function tryInteractNPC()
    for i, npc in ipairs(npcs) do
        if npc:isPlayerNear(player) then
            currentNPCIndex = i

            -- Determine which dialogue to show
            local dialogueData = Dialogues[npc.dialogueId]
            if not dialogueData then return end

            -- Special case: Dev (crossing destination) - check if we have the flower
            if npc.name == "Dev" then
                if inventory:hasItem("flower") then
                    local successDialogue = Dialogues.npc_crossing.success
                    dialogue:start(successDialogue, function()
                        gameState = "playing"
                        inventory:removeItem("flower")
                        -- Find Meera's NPC and mark heart collected
                        for _, n in ipairs(npcs) do
                            if n.name == "Meera" and n.heartPiece then
                                n.heartCollected = true
                                heartTracker:collect(n.heartPiece)
                                break
                            end
                        end
                    end)
                    gameState = "dialogue"
                else
                    dialogue:start({
                        {speaker = "Dev", text = "Hmm? Do I know you? I'm waiting for someone..."},
                    }, function()
                        gameState = "playing"
                    end)
                    gameState = "dialogue"
                end
                return
            end

            -- Check if NPC's quest is already done
            if npc.heartPiece and npc.heartCollected then
                dialogue:start({
                    {speaker = npc.name, text = "Keep going, friend! You're doing great!"},
                }, function()
                    gameState = "playing"
                end)
                gameState = "dialogue"
                return
            end

            -- NPC with a minigame
            if npc.minigameId and not npc.heartCollected then
                local introLines = dialogueData.intro
                if introLines then
                    dialogue:start(introLines, function()
                        startMinigame(npc.minigameId, i)
                    end)
                    gameState = "dialogue"
                end
                return
            end

            -- Dialogue-only NPC (gives heart piece through dialogue)
            if dialogueData.intro and not npc.heartCollected then
                dialogue:start(dialogueData.intro, function()
                    gameState = "playing"
                    if npc.heartPiece then
                        npc.heartCollected = true
                        heartTracker:collect(npc.heartPiece)
                    end
                end)
                gameState = "dialogue"
                return
            end

            -- Already interacted
            if npc.heartCollected then
                dialogue:start({
                    {speaker = npc.name, text = "Take care of yourself! <3"},
                }, function()
                    gameState = "playing"
                end)
                gameState = "dialogue"
            end

            return
        end
    end
end

function startMinigame(minigameId, npcIndex)
    gameState = "minigame"
    local npc = npcs[npcIndex]
    local dialogueData = Dialogues[npc.dialogueId]

    local function onWin()
        currentMinigame = nil
        runnerActive = false
        gameState = "dialogue"
        local successDialogue = dialogueData.success or {
            {speaker = npc.name, text = "Amazing! You did it!"},
        }
        dialogue:start(successDialogue, function()
            gameState = "playing"
            if npc.heartPiece and not npc.heartCollected then
                npc.heartCollected = true
                heartTracker:collect(npc.heartPiece)
            end
            -- Special: Meera gives flower for crossing quest
            if npc.name == "Meera" then
                inventory:addItem("flower")
            end
        end)
    end

    local function onLose()
        currentMinigame = nil
        runnerActive = false
        gameState = "dialogue"
        local failDialogue = dialogueData.failure or {
            {speaker = npc.name, text = "Don't give up! Try again!"},
        }
        dialogue:start(failDialogue, function()
            gameState = "playing"
        end)
    end

    if minigameId == "basketball" then
        currentMinigame = Basketball.new(onWin, onLose)
        currentMinigame:start()
    elseif minigameId == "balloon" then
        currentMinigame = BalloonPop.new(onWin, onLose)
        currentMinigame:start()
    elseif minigameId == "crossing" then
        currentMinigame = Crossing.new(onWin, onLose)
        currentMinigame:start()
    elseif minigameId == "runner" then
        startRunner(onWin, onLose)
    end
end

-- === Runner Minigame (Simple built-in) ===
local runnerOnWin, runnerOnLose

function startRunner(onWin, onLose)
    runnerActive = true
    runnerProgress = 0
    runnerTarget = 100
    runnerTimer = Timer.new(20, "Run!")
    runnerTimer.onFinish = function()
        if runnerProgress < runnerTarget then
            runnerActive = false
            if onLose then onLose() end
        end
    end
    runnerTimer:start()
    runnerOnWin = onWin
    runnerOnLose = onLose
end

function updateRunner(dt)
    if not runnerActive then return end
    runnerTimer:update(dt)
    -- Progress decays slightly
    runnerProgress = math.max(0, runnerProgress - 5 * dt)

    if runnerProgress >= runnerTarget then
        runnerActive = false
        runnerTimer:stop()
        if runnerOnWin then runnerOnWin() end
    end
end

function keypressedRunner(key)
    if not runnerActive then return end
    if key == "right" or key == "d" then
        runnerProgress = runnerProgress + 3
    end
end

function drawRunner()
    if not runnerActive then return end

    local screenW = love.graphics.getWidth()
    local screenH = love.graphics.getHeight()

    -- Background - track
    love.graphics.setColor(0.5, 0.3, 0.2)
    love.graphics.rectangle("fill", 0, 0, screenW, screenH)

    -- Track lanes
    love.graphics.setColor(0.7, 0.4, 0.25)
    love.graphics.rectangle("fill", 0, 200, screenW, 200)
    love.graphics.setColor(1, 1, 1, 0.3)
    for i = 0, 4 do
        love.graphics.line(0, 200 + i * 50, screenW, 200 + i * 50)
    end

    -- Runner
    local runnerX = 50 + (runnerProgress / runnerTarget) * (screenW - 150)
    love.graphics.setColor(0.3, 0.55, 0.85)
    love.graphics.rectangle("fill", runnerX, 280, 16, 24, 3, 3)

    -- Finish line
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("fill", screenW - 80, 200, 5, 200)
    love.graphics.print("FINISH", screenW - 85, 180)

    -- Progress bar
    love.graphics.setColor(0, 0, 0, 0.5)
    love.graphics.rectangle("fill", 50, 500, screenW - 100, 30, 4, 4)
    love.graphics.setColor(0.3, 0.8, 0.4)
    love.graphics.rectangle("fill", 50, 500, (screenW - 100) * (runnerProgress / runnerTarget), 30, 4, 4)

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Mash → or D to run!", 50, 470)
    love.graphics.print(math.floor(runnerProgress) .. " / " .. runnerTarget .. " meters", 50, 440)

    runnerTimer:draw()
end
