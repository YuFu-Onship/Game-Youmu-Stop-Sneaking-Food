setmetatable(_G,{
    __newindex=function (_,name)
        error("Global Variable: "..name,2)
    end
})

local Load=require("source/load/load"):new()

local StartMode,GameMode,EndMode
local offset_x,offset_y,offset_scale
local main_canvas
local images,sounds
local mode={"start","game","end"}
local CurMode
local game
local draw_scene

local Game={}
Game.__index=Game
function Game:new()
    local self=setmetatable({},Game)
    self.start_mode=require("source/modes/start_mode")
    self.game_mode=require("source/modes/game_mode")
    self.cur_mode=self.start_mode:new(self)
    return self
end
function Game:update(dt)
    self.cur_mode:update(dt)
end
function Game:draw()
    self.cur_mode:draw()
end
function Game:keypressed(key)
    if self.cur_mode.keypressed then
        self.cur_mode:keypressed(key)
    end
end

local game
function love.load()
    main_canvas=love.graphics.newCanvas(800,600)
    Load:load()
    images=Load:load_image()
    
    game=Game:new()
end
function love.update(dt)
    game:update(dt)
end

function love.draw()
    love.graphics.setCanvas(main_canvas)
    love.graphics.clear(1,1,1,0)
    game:draw()

    love.graphics.setCanvas()
    love.graphics.draw(main_canvas,offset_x,offset_y,0,offset_scale)
end
function love.keypressed(key)
    game:keypressed(key)
end
function love.resize()
    local win_w,win_h=love.graphics.getDimensions()
    offset_scale=math.min(win_w/800,win_h/600)
    offset_x=math.floor((win_w-800*offset_scale)*0.5)
    offset_y=math.floor((win_h-600*offset_scale)*0.5)
end
