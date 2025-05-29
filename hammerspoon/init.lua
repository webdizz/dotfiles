local log = hs.logger.new('custom','debug')
local hyperKey = {"cmd", "ctrl", "alt", "shift"}

-- move to left by 50
hs.hotkey.bind(hyperKey, "s", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.x = f.x - 50
    win:setFrame(f)
end)

-- move to right by 50
hs.hotkey.bind(hyperKey, "d", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.x = f.x + 50
    win:setFrame(f)
end)

-- resize to half and move to left
hs.hotkey.bind(hyperKey, "a", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()

    f.x = max.x
    f.y = max.y
    f.w = max.w / 2
    f.h = max.h
    win:setFrame(f)
end)

-- resize to 1/4 and stick to left top corner
hs.hotkey.bind(hyperKey, "r", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()

    f.y = 0
    f.x = 0
    f.h = max.h / 2
    f.w = max.w / 2
    win:setFrame(f)
end)

-- resize to 1/4 and stick to right top corner
hs.hotkey.bind(hyperKey, "t", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()

    f.x = max.x + (max.w / 2)
    f.y = max.y
    f.w = max.w / 2
    f.h = max.h / 2
    win:setFrame(f)
    local screenName = screen:name()
end)

-- resize to 1/4 and stick to left bottom corner
hs.hotkey.bind(hyperKey, "c", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()

    f.x = max.x
    f.y = max.y + (max.h / 2)
    f.w = max.w / 2
    f.h = max.h / 2
    win:setFrame(f)
end)

-- resize to 1/4 and stick to right bottom corner
hs.hotkey.bind(hyperKey, "v", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()

    f.x = max.x + (max.w / 2)
    f.y = max.y + (max.h / 2)
    f.w = max.w / 2
    f.h = max.h / 2
    win:setFrame(f)
end)

-- resize to half and move to left
hs.hotkey.bind(hyperKey, "d", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.x = f.x + 50
    win:setFrame(f)
end)

-- resize to half and move to right
hs.hotkey.bind(hyperKey, "g", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()

    f.x = max.x + max.w / 2
    f.y = max.y
    f.w = max.w / 2
    f.h = max.h
    win:setFrame(f)
end)

-- resize to fit into full screen size
hs.hotkey.bind(hyperKey, "f", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()

    f.x = max.x
    f.y = max.y
    f.w = max.w
    f.h = max.h
    win:setFrame(f)
end)

-- We use 0 to reload the configuration
hs.hotkey.bind(hyperKey, "0", function()
    hs.reload()
end)

-- Notify about the config reload
hs.notify.new({title="Hammerspoon", informativeText="Config reloaded"}):send()


function moveWindowToDisplay(d)
    return function()
        local displays = hs.screen.allScreens()
        local win = hs.window.focusedWindow()
        win:moveToScreen(displays[d], false, true)
    end
end
  
hs.hotkey.bind(hyperKey, "1", moveWindowToDisplay(1))
hs.hotkey.bind(hyperKey, "2", moveWindowToDisplay(3))
hs.hotkey.bind(hyperKey, "3", moveWindowToDisplay(2))

-- resize window horizontally by 10%
hs.hotkey.bind(hyperKey, "j", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.w = f.w * 0.9
    win:setFrame(f)
end)
-- resize window horizontally by 10%
hs.hotkey.bind(hyperKey, "h", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()

    f.w = f.w + f.w * 0.1
    win:setFrame(f)
end)

-- resize to 80% width and move to right
hs.hotkey.bind(hyperKey, "w", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()

    f.x = max.x + max.w * 0.2
    f.y = max.y
    f.w = max.w * 0.8
    f.h = max.h
    win:setFrame(f)
end)

-- resize to 80% width and move to left
hs.hotkey.bind(hyperKey, "q", function()
    local win = hs.window.focusedWindow()
    local f = win:frame()
    local screen = win:screen()
    local max = screen:frame()

    f.x = max.x
    f.y = max.y
    f.w = max.w * 0.8
    f.h = max.h
    win:setFrame(f)
end)