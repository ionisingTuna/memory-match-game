-----------------------------------------------------------------------------------------
--
-- main.lua
--
-- Memory Match
-- Tap the boxes to reveal what is hidden underneath. Find every object before
-- your chances run out. Double-tap to restart.
--
-----------------------------------------------------------------------------------------

local gridSide = 5              -- board is gridSide x gridSide boxes
local objCount = 9              -- objects hidden among the boxes
local startChances = 3          -- empty boxes you may reveal before losing

local chances = startChances
local streak = 0
local numObjTaps = objCount
local gameOver = false

-- Object sprites: squares, circles and triangles.
local spr = {}
spr[0] = "square.png"
spr[1] = "circle.png"
spr[2] = "triangle.png"

local boxSize = (display.contentWidth / gridSide) * 0.60
local spacing = (display.contentWidth / gridSide) * 0.8
local add = ((gridSide * gridSide) % 2 == 0) and 0 or (boxSize / 2) * 0.5

local mainGroup = display.newGroup()
local obj = {}

local youLost = display.newText("", display.contentCenterX, display.contentCenterY + 100, native.systemFont, 60)

local instructions = display.newText("Instructions", 50, 16, native.systemFont, 15)
instructions:addEventListener("tap", function()
    native.showAlert("Instructions", "Click on the boxes to reveal what is held within. Avoid empty boxes. Double tap to restart.", { "OK" })
end)

local streakText = display.newText("Streak: " .. streak, display.contentCenterX, display.contentHeight - 12, native.systemFont, 15)
local scoreText = display.newText("Objects left: " .. numObjTaps, display.contentCenterX, display.contentHeight - 30, native.systemFont, 12)
local livesText = display.newText("Chances left: " .. chances, display.contentCenterX, display.contentHeight - 50, native.systemFont, 12)

local function updateHud()
    scoreText.text = "Objects left: " .. numObjTaps
    livesText.text = "Chances left: " .. math.max(chances, 0)
    streakText.text = "Streak: " .. streak
end

-- Forward declarations: the spawner functions reference the tap handlers.
local objectTap
local onBoxTap

local function populateObj()
    for i = objCount, 1, -1 do
        obj[i] = display.newImageRect(spr[math.random(0, 2)], boxSize * 0.9, boxSize * 0.9)
        obj[i]:addEventListener("tap", objectTap)
        mainGroup:insert(obj[i])
        obj[i].x = (math.random(gridSide) * spacing) + add
        obj[i].y = (math.random(gridSide) * spacing) + add
    end
end

local function boxRow(row)
    for i = gridSide, 1, -1 do
        local box = display.newImageRect("box.png", boxSize + 10, boxSize + 10)
        mainGroup:insert(box)
        box.x = i * spacing
        box.y = row * spacing
        box:addEventListener("tap", onBoxTap)
    end
end

local function populateBoard()
    -- Rows cascade in one at a time, covering the objects: memorise them first.
    for row = gridSide, 1, -1 do
        timer.performWithDelay((gridSide - row + 1) * 120, function() boxRow(row) end)
    end
end

local function rebuildBoard()
    mainGroup:removeSelf()
    mainGroup = display.newGroup()
    obj = {}
    numObjTaps = objCount
    populateBoard()
    populateObj()
end

objectTap = function(event)
    if gameOver then return end
    local target = event.target
    if target.found then return end
    target.found = true
    target.isHitTestable = false
    target.alpha = 0.35
    numObjTaps = numObjTaps - 1
    chances = chances + 1
    if numObjTaps <= 0 then
        streak = streak + 1
        rebuildBoard()
    end
    updateHud()
end

onBoxTap = function(event)
    if gameOver then return end
    local target = event.target
    if target.revealed then return end
    target.revealed = true
    target.alpha = 0
    target.isHitTestable = false
    chances = chances - 1
    if chances <= 0 then
        gameOver = true
        streak = 0
        youLost.text = "YOU LOST"
    end
    updateHud()
end

local function restart()
    gameOver = false
    youLost.text = ""
    chances = startChances
    rebuildBoard()
    updateHud()
end

local function doubleTap(event)
    if event.numTaps == 2 then
        restart()
    end
end

Runtime:addEventListener("tap", doubleTap)
restart()
