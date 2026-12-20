-- Test the real tap handlers in main.lua without starting Solar2D.
local function equal(actual, expected, description)
    assert(actual == expected, description .. ': expected ' .. tostring(expected)
        .. ', got ' .. tostring(actual))
end

local function startGame()
    local game = { groups = {}, labels = {}, pending = {} }
    local function displayObject(properties)
        function properties:addEventListener(name, handler)
            self[name] = handler
        end
        return properties
    end
    local solar = {
        display = {
            contentWidth = 320, contentHeight = 480,
            contentCenterX = 160, contentCenterY = 240,
            newGroup = function()
                local group = { children = {} }
                function group:insert(child)
                    self.children[#self.children + 1] = child
                end
                function group:removeSelf()
                    self.removed = true
                end
                game.groups[#game.groups + 1] = group
                return group
            end,
            newImageRect = function(file)
                return displayObject({ file = file })
            end,
            newText = function(text)
                local label = displayObject({ text = text })
                game.labels[text] = label
                return label
            end,
        },
        native = { systemFont = 'mock-font' },
        Runtime = displayObject({}),
        timer = {
            performWithDelay = function(delay, callback)
                game.pending[#game.pending + 1] = { delay = delay, callback = callback }
            end,
        },
        -- Pick the first value in each range, without changing Lua's global RNG.
        math = setmetatable({ random = function(min, max)
            return max and min or 1
        end }, { __index = math }),
    }
    setfenv(assert(loadfile('main.lua')), solar)()
    function game:advanceRows()
        local pending = self.pending
        self.pending = {}
        table.sort(pending, function(a, b) return a.delay < b.delay end)
        for _, item in ipairs(pending) do item.callback() end
    end
    function game:board()
        return self.groups[#self.groups]
    end
    function game:tapRuntime(count)
        solar.Runtime.tap({ numTaps = count })
    end
    return game
end

local function tap(object)
    object.tap({ target = object })
end

local function layout()
    local game = startGame()
    equal(#game.pending, 5, 'scheduled rows')
    equal(#game:board().children, 9, 'objects visible before boxes')
    game:advanceRows()
    local children = game:board().children
    equal(#children, 34, 'nine objects and twenty-five covers')
    local cells = {}
    for i = 10, #children do
        local tile = children[i]
        equal(tile.file, 'box.png', 'cover sprite')
        local cell = tile.x .. ',' .. tile.y
        equal(cells[cell], nil, 'one cover per cell')
        cells[cell] = true
    end
end

local function scoring()
    local game = startGame()
    game:advanceRows()
    local children = game:board().children
    tap(children[1])
    tap(children[1])
    equal(game.labels['Objects left: 9'].text, 'Objects left: 8', 'object scores once')
    equal(game.labels['Chances left: 3'].text, 'Chances left: 4', 'object adds one chance')
    tap(children[10])
    tap(children[10])
    equal(children[10].alpha, 0, 'cover removed after reveal')
    equal(game.labels['Chances left: 3'].text, 'Chances left: 3', 'cover costs only one chance')
end

local function win()
    local game = startGame()
    game:advanceRows()
    local old = game:board()
    for i = 1, 9 do tap(old.children[i]) end
    equal(game.labels['Streak: 0'].text, 'Streak: 1', 'win increases streak')
    equal(game.labels['Objects left: 9'].text, 'Objects left: 9', 'win resets object count')
    equal(old.removed, true, 'win removes old board')
    game:advanceRows()
    equal(#game:board().children, 34, 'win builds a full next board')
end

local function lossAndRestart()
    local game = startGame()
    game:advanceRows()
    local old = game:board()
    for i = 10, 12 do tap(old.children[i]) end
    equal(game.labels['Chances left: 3'].text, 'Chances left: 0', 'third miss loses')
    equal(game.labels[''].text, 'YOU LOST', 'loss message')
    tap(old.children[1])
    tap(old.children[13])
    equal(old.children[1].found, nil, 'objects cannot score after loss')
    equal(old.children[13].revealed, nil, 'covers cannot be revealed after loss')
    game:tapRuntime(1)
    equal(game:board(), old, 'single tap does not reset')
    game:tapRuntime(2)
    equal(old.removed, true, 'double tap removes the lost board')
    equal(game.labels[''].text, '', 'restart clears loss message')
    equal(game.labels['Chances left: 3'].text, 'Chances left: 3', 'restart restores chances')
    game:advanceRows()
    tap(game:board().children[1])
    equal(game.labels['Objects left: 9'].text, 'Objects left: 8', 'restarted board responds')
end

local cases = {
    { 'initial board and cascade', layout },
    { 'scoring and duplicate taps', scoring },
    { 'win and next board', win },
    { 'loss and double-tap restart', lossAndRestart },
}
for _, case in ipairs(cases) do
    case[2]()
    print('PASS: ' .. case[1])
end
