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

-- Game state: menu, intro, playing, dialogue, minigame, ending, death
local gameState = "menu"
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

-- Runner minigame state
local runnerActive = false
local runnerProgress = 0
local runnerTarget = 100
local runnerTimer = nil

-- Death state (car hit)
local deathTimer = 0
local deathSplash = nil
local deathParticles = {}

-- Easter egg state
local konamiCode = {"up", "up", "down", "down", "left", "right", "left", "right"}
local konamiProgress = 0
local easterEggActive = false
local easterEggTimer = 0
local easterEggMessage = ""

-- Item use notification
local itemUseMessage = ""
local itemUseTimer = 0

-- Runner background
local runnerBgImage = nil
local runnerBgQuad = nil

function love.load()
    -- Pixel-perfect rendering
    love.graphics.setDefaultFilter("nearest", "nearest")

    -- Set a nice font
    local success, font = pcall(love.graphics.newFont, 14)
    if success then
        love.graphics.setFont(font)
    end

    -- Load death splash screen
    local ok, img = pcall(love.graphics.newImage, "assets/sprites/death/splash.png")
    if ok then
        deathSplash = img
        deathSplash:setFilter("nearest", "nearest")
    end

    -- Load minigame backgrounds for runner
    local ok2, img2 = pcall(love.graphics.newImage, "assets/sprites/minigames_bg.png")
    if ok2 then
        runnerBgImage = img2
        runnerBgImage:setFilter("nearest", "nearest")
        -- Runner is bottom-left quadrant of 640x640 image
        local bgW, bgH = runnerBgImage:getDimensions()
        runnerBgQuad = love.graphics.newQuad(0, bgH/2, bgW/2, bgH/2, bgW, bgH)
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
            requiredHearts = npcData.requiredHearts or 0,
            skinColor = npcData.skinColor,
            hairColor = npcData.hairColor,
            shirtColor = npcData.shirtColor,
        })
        table.insert(npcs, npcObj)
    end

    -- Initialize inventory & heart tracker
    inventory = Inventory.new()
    heartTracker = HeartTracker.new()

    -- Day timer
    dayTimer = Timer.new(900, "Valentine's Day")

    -- Traffic system
    traffic = Traffic.new(
        17 * VillageData.tileSize,
        22 * VillageData.tileSize,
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

        -- Update camera (Pokemon-style)
        camera:follow(player:getCenterX(), player:getCenterY(), tilemap.pixelWidth, tilemap.pixelHeight)
        camera:update(dt)

        -- Update NPC visibility based on hearts collected
        local heartsCollected = heartTracker.collected
        for _, npc in ipairs(npcs) do
            if not npc.visible and heartsCollected >= npc.requiredHearts then
                npc.visible = true
                npc.appearing = true
                npc.appearTimer = 0
            end
            if npc.visible then
                npc:update(dt)
                if npc.appearing then
                    npc.appearTimer = npc.appearTimer + dt
                    if npc.appearTimer >= 1 then
                        npc.appearing = false
                    end
                end
            end
        end

        -- Update traffic
        traffic:update(dt)

        -- Check traffic collision (death!)
        if traffic:checkCollision(player.x, player.y, player.w, player.h) then
            gameState = "death"
            deathTimer = 0
            deathParticles = {}
            camera:shake(8, 0.5)
            -- Create impact particles
            for i = 1, 20 do
                table.insert(deathParticles, {
                    x = player:getCenterX(),
                    y = player:getCenterY(),
                    vx = (math.random() - 0.5) * 200,
                    vy = (math.random() - 0.5) * 200,
                    life = math.random() * 1.5 + 0.5,
                    size = math.random(3, 8),
                    color = math.random() < 0.5 and {1, 0.3, 0.4} or {0.9, 0.7, 0.2},
                })
            end
        end

        -- Update day timer
        dayTimer:update(dt)

        -- Update heart tracker
        heartTracker:update(dt)

        -- Item use notification timer
        if itemUseTimer > 0 then
            itemUseTimer = itemUseTimer - dt
        end

        -- Easter egg timer
        if easterEggActive then
            easterEggTimer = easterEggTimer - dt
            if easterEggTimer <= 0 then
                easterEggActive = false
            end
        end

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
        if runnerActive then
            updateRunner(dt)
        end

    elseif gameState == "death" then
        deathTimer = deathTimer + dt
        camera:update(dt) -- continue shake
        -- Update particles
        for i = #deathParticles, 1, -1 do
            local p = deathParticles[i]
            p.x = p.x + p.vx * dt
            p.y = p.y + p.vy * dt
            p.vy = p.vy + 100 * dt -- gravity
            p.life = p.life - dt
            if p.life <= 0 then
                table.remove(deathParticles, i)
            end
        end

    elseif gameState == "ending" then
        ending:update(dt)
    end
end

function love.draw()
    if gameState == "menu" then
        menu:draw()

    elseif gameState == "intro" then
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

    elseif gameState == "death" then
        drawDeathScreen()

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

    -- Draw NPCs (only visible ones)
    for i, npc in ipairs(npcs) do
        if npc.visible then
            if npc.appearing then
                local t = npc.appearTimer
                love.graphics.setColor(1, 1, 1, math.min(1, t))
            end
            npc:draw()
            if npc:isPlayerNear(player) then
                npc:drawInteractPrompt()
            end
        end
    end

    -- Draw player
    player:draw()

    -- Draw easter egg visual effects
    if easterEggActive then
        drawEasterEggEffects()
    end

    -- Release camera
    camera:release()

    -- HUD (screen-space)
    heartTracker:draw()
    dayTimer:draw()
    inventory:draw()

    -- Item use notification
    if itemUseTimer > 0 then
        local screenW = love.graphics.getWidth()
        love.graphics.setColor(0.1, 0.1, 0.15, 0.85 * math.min(1, itemUseTimer))
        love.graphics.rectangle("fill", screenW/2 - 150, 80, 300, 30, 8, 8)
        love.graphics.setColor(1, 0.9, 0.5, math.min(1, itemUseTimer))
        love.graphics.printf(itemUseMessage, screenW/2 - 150, 86, 300, "center")
    end

    -- Easter egg message
    if easterEggActive then
        local screenW = love.graphics.getWidth()
        love.graphics.setColor(1, 0.8, 0.2, math.min(1, easterEggTimer))
        love.graphics.printf(easterEggMessage, 0, 120, screenW, "center")
    end

    -- Controls hint
    love.graphics.setColor(1, 1, 1, 0.3)
    love.graphics.print("WASD: Move | E: Talk | F: Use Item | Tab: Inventory", 10, 580)
    love.graphics.setColor(1, 1, 1)
end

function drawDeathScreen()
    local screenW = love.graphics.getWidth()
    local screenH = love.graphics.getHeight()

    -- Phase 1: flash + particles over gameplay (0-1s)
    if deathTimer < 1 then
        -- Draw gameplay underneath
        camera:apply()
        tilemap:draw(camera.x, camera.y, screenW, screenH)
        traffic:draw()
        for _, npc in ipairs(npcs) do
            if npc.visible then npc:draw() end
        end
        camera:release()

        -- Red flash
        local flashAlpha = math.max(0, 1 - deathTimer * 2)
        love.graphics.setColor(1, 0, 0, flashAlpha * 0.5)
        love.graphics.rectangle("fill", 0, 0, screenW, screenH)

        -- Particles
        for _, p in ipairs(deathParticles) do
            love.graphics.setColor(p.color[1], p.color[2], p.color[3], p.life)
            love.graphics.circle("fill", p.x - camera.x, p.y - camera.y, p.size * p.life)
        end

    -- Phase 2: transition to splash screen (1s+)
    else
        local fadeIn = math.min(1, (deathTimer - 1) / 0.8)

        -- Splash screen image
        if deathSplash then
            love.graphics.setColor(1, 1, 1, fadeIn)
            local imgW, imgH = deathSplash:getDimensions()
            local scaleX = screenW / imgW
            local scaleY = screenH / imgH
            love.graphics.draw(deathSplash, 0, 0, 0, scaleX, scaleY)
        else
            -- Fallback if no splash image
            love.graphics.setColor(0.08, 0.03, 0.12, fadeIn)
            love.graphics.rectangle("fill", 0, 0, screenW, screenH)

            love.graphics.setColor(1, 0.8, 0.3, fadeIn)
            love.graphics.printf("Depression is NOT the answer", 0, 150, screenW, "center")

            love.graphics.setColor(1, 0.6, 0.7, fadeIn * 0.8)
            love.graphics.printf("Every setback is a setup for a comeback", 0, 300, screenW, "center")
        end

        -- Overlay text
        if deathTimer > 2.5 then
            local blink = math.sin(deathTimer * 3) * 0.3 + 0.7
            love.graphics.setColor(1, 1, 1, blink)
            love.graphics.printf("Press R to try again", 0, screenH - 60, screenW, "center")
        end
    end

    love.graphics.setColor(1, 1, 1)
end

function drawEasterEggEffects()
    -- Rainbow trail behind player when easter egg is active
    if easterEggActive then
        local colors = {
            {1, 0, 0}, {1, 0.5, 0}, {1, 1, 0},
            {0, 1, 0}, {0, 0.5, 1}, {0.5, 0, 1},
        }
        for i = 1, 6 do
            local c = colors[i]
            local offset = math.sin(love.timer.getTime() * 3 + i) * 10
            love.graphics.setColor(c[1], c[2], c[3], 0.3)
            love.graphics.circle("fill",
                player:getCenterX() + offset,
                player:getCenterY() + i * 3,
                5 - i * 0.5)
        end
    end
end

function love.keypressed(key)
    if gameState == "menu" then
        if key == "return" or key == "space" then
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

        -- Use selected inventory item
        if key == "f" then
            useSelectedItem()
        end

        inventory:keypressed(key)

        -- Konami code easter egg detection
        checkKonamiCode(key)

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

    elseif gameState == "death" then
        if key == "r" and deathTimer > 2 then
            -- Respawn player safely
            respawnPlayer()
        end

    elseif gameState == "ending" then
        -- Nothing special
    end
end

function respawnPlayer()
    -- Move player back to a safe spot (starting position)
    local startX = (VillageData.playerStart.col - 1) * VillageData.tileSize
    local startY = (VillageData.playerStart.row - 1) * VillageData.tileSize
    player.x = startX
    player.y = startY
    gameState = "playing"
end

function useSelectedItem()
    local itemKey = inventory:getSelected()
    if not itemKey then
        itemUseMessage = "No item selected!"
        itemUseTimer = 2
        return
    end

    local itemDef = Inventory.ITEMS[itemKey]
    if not itemDef then return end

    -- Item effects
    if itemKey == "flower" then
        -- Check if near Dev
        for _, npc in ipairs(npcs) do
            if npc.name == "Dev" and npc:isPlayerNear(player) then
                -- Handled by NPC interaction
                itemUseMessage = "Try talking to Dev!"
                itemUseTimer = 2
                return
            end
        end
        itemUseMessage = "The rose smells lovely... find who needs it"
        itemUseTimer = 2.5

    elseif itemKey == "umbrella" then
        itemUseMessage = "Opened umbrella! +5 speed for 10s"
        itemUseTimer = 2.5
        player.speed = player.speed + 5

    elseif itemKey == "letter" then
        itemUseMessage = "You read the letter... 'You are worthy of love.'"
        itemUseTimer = 3

    elseif itemKey == "basketball" then
        itemUseMessage = "Bounced the basketball! Feels good."
        itemUseTimer = 2

    elseif itemKey == "book" then
        itemUseMessage = "You write: 'Today, I choose to heal.'"
        itemUseTimer = 3

    elseif itemKey == "paintbrush" then
        itemUseMessage = "You paint a small heart on the ground. <3"
        itemUseTimer = 2.5
    else
        itemUseMessage = "Used " .. itemDef.name
        itemUseTimer = 2
    end
end

function checkKonamiCode(key)
    local expected = konamiCode[konamiProgress + 1]
    if key == expected then
        konamiProgress = konamiProgress + 1
        if konamiProgress >= #konamiCode then
            -- Konami code complete!
            triggerEasterEgg("konami")
            konamiProgress = 0
        end
    else
        konamiProgress = 0
    end

    -- Secret: type "love"
    if key == "l" then
        easterEggActive = true
        easterEggTimer = 3
        easterEggMessage = "<3 Love is all around <3"
    end

    -- Secret: press "h" near the fountain (center of map)
    if key == "h" then
        local centerX = tilemap.pixelWidth / 2
        local centerY = tilemap.pixelHeight / 2
        local dx = player:getCenterX() - centerX
        local dy = player:getCenterY() - centerY
        if dx * dx + dy * dy < 100 * 100 then
            triggerEasterEgg("fountain")
        end
    end
end

function triggerEasterEgg(eggType)
    easterEggActive = true
    easterEggTimer = 5

    if eggType == "konami" then
        easterEggMessage = "CHEAT ACTIVATED: Super Speed!"
        player.speed = player.speed + 60
        -- Give all items as a bonus
        for key, _ in pairs(Inventory.ITEMS) do
            if not inventory:hasItem(key) then
                inventory:addItem(key)
            end
        end

    elseif eggType == "fountain" then
        easterEggMessage = "The fountain whispers: 'Make a wish...'"
        -- Heal effect - reveal next hidden NPC
        for _, npc in ipairs(npcs) do
            if not npc.visible then
                npc.visible = true
                npc.appearing = true
                npc.appearTimer = 0
                break
            end
        end
    end
end

function tryInteractNPC()
    for i, npc in ipairs(npcs) do
        if npc.visible and npc:isPlayerNear(player) then
            currentNPCIndex = i

            local dialogueData = Dialogues[npc.dialogueId]
            if not dialogueData then return end

            -- Special case: Dev (crossing destination)
            if npc.name == "Dev" then
                if inventory:hasItem("flower") then
                    local successDialogue = Dialogues.npc_crossing.success
                    dialogue:start(successDialogue, function()
                        gameState = "playing"
                        inventory:removeItem("flower")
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

            -- Already done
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

            -- Dialogue-only NPC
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

-- === Runner Minigame ===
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

    -- Background from minigame sprite (bottom-left = running)
    if runnerBgImage and runnerBgQuad then
        love.graphics.setColor(1, 1, 1)
        local bgW, bgH = runnerBgImage:getDimensions()
        local quadW = bgW / 2
        local quadH = bgH / 2
        local scaleX = screenW / quadW
        local scaleY = screenH / quadH
        love.graphics.draw(runnerBgImage, runnerBgQuad, 0, 0, 0, scaleX, scaleY)
    else
        -- Fallback
        love.graphics.setColor(0.5, 0.3, 0.2)
        love.graphics.rectangle("fill", 0, 0, screenW, screenH)
        love.graphics.setColor(0.7, 0.4, 0.25)
        love.graphics.rectangle("fill", 0, 200, screenW, 200)
        love.graphics.setColor(1, 1, 1, 0.3)
        for i = 0, 4 do
            love.graphics.line(0, 200 + i * 50, screenW, 200 + i * 50)
        end
    end

    -- Runner character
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
    love.graphics.print("Mash -> or D to run!", 50, 470)
    love.graphics.print(math.floor(runnerProgress) .. " / " .. runnerTarget .. " meters", 50, 440)

    runnerTimer:draw()
end
