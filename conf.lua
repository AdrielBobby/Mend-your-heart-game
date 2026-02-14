function love.conf(t)
    t.title = "Mend My Heart"
    t.version = "11.4"
    t.window.width = 800
    t.window.height = 600
    t.window.resizable = false
    t.window.vsync = 1

    -- Modules
    t.modules.joystick = false
    t.modules.physics = false
end
