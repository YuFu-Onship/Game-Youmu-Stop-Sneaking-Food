local GameMode={}
GameMode.__index=GameMode
function GameMode:new(game)
    local self=setmetatable({},GameMode)
    local Load=require("source/load/load"):new()
    self.game=game
    self.images=Load:load_image()
    self.sounds=Load:load_sound()
    self.bgm=self.sounds.music
    self.hp=3

    self.game_values={
        rest=15,
        left=3,
        rice_ball=0,
        yuyuko_failed_count=0,
        yuyuko_win_count=0,
        yuyuko_hit_count=0
    }
    self.mode={"start","title","main_game","win"}
    self.cur_mode_name=""
    self.cur_mode=self.start:new(self)
    -- self.cur_mode=self.win_mode:new(self)
    -- self.cur_mode=self.yuyuko_failed:new(self)

    return self
end
function GameMode:update(dt)
    self.cur_mode:update(dt)
end
function GameMode:draw()
    self.cur_mode:draw()
end
function GameMode:keypressed(key)
    if self.cur_mode.keypressed then
        self.cur_mode:keypressed(key)
    end
end


GameMode.start={}
GameMode.start.__index=GameMode.start
function GameMode.start:new(parent)
    local self=setmetatable({},GameMode.start)
    self.parent=parent
    self.hp=self.parent.game_values.left
    self.timer=0
    self.parent:__play_bgm("come")
    return self
end
function GameMode.start:update(dt)
    self.timer=self.timer+dt
    if self.timer>=2 then
        self.parent.cur_mode_name="title"
        self.parent.cur_mode=self.parent.title:new(self.parent)
    end
end
function GameMode.start:draw()
    love.graphics.setColor(0,103/255,0)
    love.graphics.rectangle("fill",0,0,800,600)
    love.graphics.setColor(1,1,1)
    love.graphics.draw(self.parent.images.youmu_title,180,170,0,.8,.8)
    self.parent:__outline_print("x "..self.hp,360,250,4,{1,1,1,1},.6)
    self.parent:__outline_print("x "..self.hp,360,250,2,{0,0,0,1},.6)
    love.graphics.print("x "..self.hp,360,250,0,.6,.6)
end


GameMode.title={}
GameMode.title.__index=GameMode.title
function GameMode.title:new(parent)
    local self=setmetatable({},GameMode.title)
    self.parent=parent
    self.scale=1
    self.timer=0
    self.static_timer=0
    self.alpha=0
    self.mode={"small","static","big"}
    self.cur_mode=self.mode[1]
    self.images=self.parent.images
    
    self.gauss_blur_shader=love.graphics.newShader("source/glsl/gauss_blur.glsl")
    self.gauss_sigma=0
    self.gauss_canvas_a=love.graphics.newCanvas(800,600)
    self.gauss_canvas_b=love.graphics.newCanvas(800,600)

    self.is_play=false
    return self
end 
function GameMode.title:update(dt)
    self.timer=self.timer+dt

    if self.cur_mode==self.mode[1] and self.scale<=0.5 then
        self.alpha=1
        self.cur_mode=self.mode[2]
        if self.is_play==false then
            self.parent:__play_bgm("hajimi")
            -- self.parent.bgm:stop()
            -- self.parent.bgm=self.parent.sounds.hajimi
            -- self.parent.bgm:play()
        end
    elseif self.cur_mode==self.mode[2] and self.static_timer>=0.4  then
        self.cur_mode=self.mode[3]
    elseif self.cur_mode==self.mode[3] and self.alpha<=0 and self.gauss_sigma<=0 then
        self.parent.cur_mode_name="main_game"
        self.parent.cur_mode=self.parent.main_game:new(self.parent)
    end

    if self.cur_mode==self.mode[1] then
        self:__mode_1_update(dt)
    elseif self.cur_mode==self.mode[2] then
        self:__mode_2_update(dt)
    elseif self.cur_mode==self.mode[3] then
        self:__mode_3_update(dt)
    end

    self:__mode_gauss_update(dt)
end

function GameMode.title:draw()
    love.graphics.draw(self.gauss_canvas_b)
    love.graphics.setColor(1,1,1,self.alpha)
    love.graphics.draw(self.parent.images.start_title,400,240,0,self.scale,self.scale,574,124)
    love.graphics.setColor(1,1,1,1)
end

function GameMode.title:__mode_1_update(dt)
    self.scale=self.scale-dt*2
    self.alpha=self.alpha+dt*3
    self.gauss_sigma=self.gauss_sigma+dt*50
end

function GameMode.title:__mode_2_update(dt)
    self.static_timer=self.static_timer+dt
end

function GameMode.title:__mode_3_update(dt)
    self.scale=self.scale+dt*2
    self.alpha=self.alpha-dt*3
    self.gauss_sigma=self.gauss_sigma-dt*50
end

function GameMode.title:__mode_gauss_update(dt)
    love.graphics.setCanvas(self.gauss_canvas_a)
    love.graphics.clear()
    love.graphics.setShader(self.gauss_blur_shader)
    self.gauss_blur_shader:send("sigma",self.gauss_sigma)
    self.gauss_blur_shader:send("mode",false)
    self:scene_draw()
    love.graphics.setShader()
    love.graphics.setCanvas()

    love.graphics.setCanvas(self.gauss_canvas_b)
    love.graphics.clear()
    love.graphics.setShader(self.gauss_blur_shader)
    self.gauss_blur_shader:send("sigma",self.gauss_sigma)
    self.gauss_blur_shader:send("mode",true)
    love.graphics.draw(self.gauss_canvas_a)
    love.graphics.setShader()
    love.graphics.setCanvas()
end

function GameMode.title:scene_draw()
    love.graphics.draw(self.images.background)
    -- love.graphics.draw(self.images.youmu,400,235,0,.85)
    love.graphics.draw(self.images.left,50,50,0,.7)
    love.graphics.draw(self.images.rest,50,520,0,.7)
    love.graphics.draw(self.images.joy_mid,450,480,0,.6)
    love.graphics.draw(self.images.button,620,485,0,.65)
    -- for i=1,self.parent.left do
    --     love.graphics.draw(self.images.hp,120+(i*60),40,0,.7)
    -- end
    love.graphics.draw(self.images.table,380,365,0,0.2)
end

GameMode.main_game={}
GameMode.main_game.__index=GameMode.main_game
function GameMode.main_game:new(parent)
    local self=setmetatable({},GameMode.main_game)
    self.parent=parent
    self.images=self.parent.images
    self.youmu=require("source/role/youmu"):new(self)
    self.yuyuko=require("source/role/yuyuko"):new(self)
    self.rice_ball_num=0
    self.rice_ball_x=390

    self.is_failed=false
    self.is_failed_finished=false
    self.is_win=false
    self.parent:__play_bgm("music")

    self.rice_ball=require("source/role/rice_ball"):new(self)
    return self
end
function GameMode.main_game:update(dt)
    self:__update_change()
    self.yuyuko:update(dt)
    self.youmu:update(dt)
    
    self.rice_ball:update(dt)
    self:__youmu_yuyuko(dt)
    self:__yuyuko_rice_ball(dt)
end
function GameMode.main_game:draw()
    self:__background()
    if self.parent.game_values.left>=1 then
        for i=1,self.parent.game_values.left do
            love.graphics.draw(self.images.hp,120+(i*60),40,0,.7)
        end
    end
    self.youmu:draw()
    self.yuyuko:draw()
    self.rice_ball:draw()

    self.parent:__outline_print(self.parent.game_values.rest,200,520,2,{0,0,0,1},0.3)
    love.graphics.print(self.parent.game_values.rest,200,520,0,0.3)
end
function GameMode.main_game:keypressed(key)
    self.youmu:keypressed(key)
end
function GameMode.main_game:__background()
    love.graphics.draw(self.images.background)
    love.graphics.draw(self.images.left,50,50,0,.7)
    love.graphics.draw(self.images.rest,50,520,0,.7)
end
function GameMode.main_game:__yuyuko_rice_ball(dt)
    local yuuyko_x=self.yuyuko:api_yuyuko_x()
    local rice_ball_x=self.rice_ball_x
    -- 幽幽子吃到了饭团
    if yuuyko_x>=rice_ball_x and self.is_failed==false then
        self.yuyuko:api_change_eat()
        self.youmu:api_change_failed()
        self.parent.game_values.yuyuko_win_count=self.parent.game_values.yuyuko_win_count+1
        self.parent.game_values.yuyuko_failed_count=0
        self.parent.game_values.rest=self.parent.game_values.rest+2
        self.parent.game_values.rest=math.min(self.parent.game_values.rest,15)
        self.is_failed=true
        self.parent.game_values.left=self.parent.game_values.left-1
        -- 重置游戏
        if self.parent.game_values.left<=0 then
            self.parent.game_values={rest=15,left=3,rice_ball=0,yuyuko_failed_count=0,yuyuko_win_count=0,yuyuko_hit_count=0}
            self.parent.cur_mode=self.parent.start:new(self.parent)
        end
    end
end
function GameMode.main_game:__update_change()
    if self.is_failed==true then
        self.is_failed_finished=self.youmu.is_failed_finished
        if self.is_failed_finished then
            self.parent.cur_mode=self.parent.start:new(self.parent)
        end
    end

    if self.parent.game_values.rest<=0 then self.is_win=true end
    if self.is_win then
        self.parent.cur_mode=self.parent.win_mode:new(self.parent)
    end
end

function GameMode.main_game:__youmu_yuyuko(dt)
    local youmu_attack_x=self.youmu.youmu_attack_x
    local yuuyko_x=self.yuyuko:api_yuyuko_x()
    -- print(self.parent.game_values.yuyuko_hit_count)
    -- 幽幽子没吃到饭团
    if yuuyko_x>=youmu_attack_x and self.yuyuko.is_invincible==false then
        self.yuyuko.is_invincible=true

        self.parent.game_values.yuyuko_failed_count=self.parent.game_values.yuyuko_failed_count+1
        self.parent.game_values.yuyuko_win_count=0

        if self.parent.game_values.yuyuko_hit_count then
            self.parent.game_values.yuyuko_hit_count=self.parent.game_values.yuyuko_hit_count+1
        else
            self.parent.game_values.yuyuko_hit_count=1
        end

        if self.parent.game_values.yuyuko_hit_count>=3 then
            self.parent.game_values.yuyuko_hit_count=0
            self.parent.cur_mode=self.parent.yuyuko_failed:new(self.parent)
        end
        self.yuyuko:api_change_leave()
    end
end

GameMode.win_mode={}
GameMode.win_mode.__index=GameMode.win_mode
function GameMode.win_mode:new(parent)
    local self=setmetatable({},GameMode.win_mode)
    self.parent=parent
    self.gauss_blur_shader=love.graphics.newShader("source/glsl/gauss_blur.glsl")
    self.images=self.parent.images
    self.image_1=self.images.youmu_win
    self.image_2=self.images.win_end
    self.image_2_scale=1.2
    self.image_2_alpha=0.8
    self.alpha=0.7
    self.gauss_sigma=0
    self.timer=0
    self.gauss_canvas_a=love.graphics.newCanvas(800,600)
    self.gauss_canvas_b=love.graphics.newCanvas(800,600)
    self.background_canvas=self:return_background_canvas()
    self.image="1"
    self.parent:__play_bgm("win_end")
    return self
end
function GameMode.win_mode:update(dt)
    self.timer=self.timer+dt
    if self.timer>=5 then
        self.image="2"
    end
    if self.image=="1"then
        self.alpha=self.alpha+dt
        self.alpha=math.min(self.alpha,1)
        self.gauss_sigma=self.gauss_sigma+dt*50
        self.gauss_sigma=math.min(self.gauss_sigma,5)
        self:__mode_gauss_update(dt)
    else
        self.image_2_alpha=self.image_2_alpha+dt*.2
        self.image_2_scale=self.image_2_scale-dt*.2
        self.image_2_scale=math.max(self.image_2_scale,1)
        self.image_2_alpha=math.min(self.image_2_alpha,1)
    end


end
function GameMode.win_mode:draw()
    if self.image=="1" then
        love.graphics.draw(self.gauss_canvas_b)
        love.graphics.setColor(1,1,1,self.alpha)
        love.graphics.draw(self.image_1)
        love.graphics.setColor(1,1,1,1)
    else
        love.graphics.draw(self.image_2,400,300,0,self.image_2_scale,nil,400,300)
        if self.image_2_scale==1 then
            love.graphics.setColor(0,0,0,1)
            love.graphics.print("press SPACE to reset",202,400,0,.2)
            love.graphics.print("press SPACE to reset",200,402,0,.2)
            love.graphics.print("press SPACE to reset",202,402,0,.2)
            love.graphics.setColor(1,1,1,1)
            love.graphics.print("press SPACE to reset",200,400,0,.2)
        end
    end
end

function GameMode.win_mode:keypressed(key)
    if key=="space" then
        -- self.parent.game.cur_mode=self.parent.game.start_mode:new(self)
        self.parent.cur_mode=self.parent.start:new(self.parent)
        self.parent.game_values={
            rest=15,
            left=3,
            rice_ball=0,
            yuyuko_failed_count=0,
            yuyuko_win_count=0,
            yuyuko_hit_count=0
        }
    end
end

function GameMode.win_mode:__mode_gauss_update(dt)
    love.graphics.setCanvas(self.gauss_canvas_a)
    love.graphics.clear()
    love.graphics.setShader(self.gauss_blur_shader)
    self.gauss_blur_shader:send("sigma",self.gauss_sigma)
    self.gauss_blur_shader:send("mode",false)
    love.graphics.draw(self.background_canvas)
    love.graphics.setShader()
    love.graphics.setCanvas()

    love.graphics.setCanvas(self.gauss_canvas_b)
    love.graphics.clear()
    love.graphics.setShader(self.gauss_blur_shader)
    self.gauss_blur_shader:send("sigma",self.gauss_sigma)
    self.gauss_blur_shader:send("mode",true)
    love.graphics.draw(self.gauss_canvas_a)
    love.graphics.setShader()
    love.graphics.setCanvas()
end
function GameMode.win_mode:return_background_canvas()
    local canvas=love.graphics.newCanvas(800,600)
    love.graphics.setCanvas(canvas)
    love.graphics.draw(self.images.background)
    love.graphics.draw(self.images.left,50,50,0,.7)
    for i=1,self.parent.game_values.left do
        love.graphics.draw(self.images.hp,120+(i*60),40,0,.7)
    end
    love.graphics.draw(self.images.rest,50,520,0,.7)
    love.graphics.draw(self.images.joy_mid,450,480,0,.6)
    love.graphics.draw(self.images.button,620,485,0,.65)
    love.graphics.setCanvas()
    return canvas
end

GameMode.yuyuko_failed={}
GameMode.yuyuko_failed.__index=GameMode.yuyuko_failed
function GameMode.yuyuko_failed:new(parent)
    local self=setmetatable({},GameMode.yuyuko_failed)
    self.parent=parent
    self.image_1=self.parent.images.yuyuko_run
    self.image_1_x=800
    self.image_2=self.parent.images.youmu_mad
    self.image_2_x=800
    self.image_3=self.parent.images.yuyuko_failed
    self.image_3_scale=1.2
    self.timer=0
    self.mode=1
    self.parent:__play_bgm("yuyuko_failed")
    -- self.parent.game_values.yuyuko_hit_count=0
    return self
end
function GameMode.yuyuko_failed:update(dt)
    self.timer=self.timer+dt
    if self.mode==1 then
        self.image_1_x=self.image_1_x-dt*600
        self.image_1_x=math.max(0,self.image_1_x)
        if self.image_1_x==0 then
            self.image_2_x=self.image_2_x-dt*600
            self.image_2_x=math.max(self.image_2_x,180)
            if self.timer>=4 then
                self.mode=2
            end
        end
    elseif self.mode==2 then
        self.image_3_scale=self.image_3_scale-dt*0.6
        self.image_3_scale=math.max(1,self.image_3_scale)
        if self.timer>=7 then
            self.parent.cur_mode=self.parent.start:new(self.parent)
        end
    end
end
function GameMode.yuyuko_failed:draw()
    if self.mode==1 then
        love.graphics.setColor(1,1,1,1)
        love.graphics.rectangle("fill",0,0,800,600)
        love.graphics.draw(self.image_1,self.image_1_x,100)
        love.graphics.draw(self.image_2,self.image_2_x,250)
    elseif self.mode==2 then
        love.graphics.draw(self.image_3,400,300,0,self.image_3_scale,nil,400,300)
    end
end

function GameMode:__outline_print(text,x,y,w,c,scale)
    local offset={
        {x-w,y-w},{x  ,y-w},{x+w,y-w},
        {x-w,y  },          {x+w,y  },
        {x-w,y+w},{x  ,y+w},{x+w,y+w}
    }
    love.graphics.setColor(unpack(c))
    for i=1,8 do
        love.graphics.print(text,offset[i][1],offset[i][2],0,scale)
    end
    love.graphics.setColor(1,1,1,1)
end
function GameMode:__play_bgm(name)
    self.bgm:stop()
    self.bgm=self.sounds[name]
    self.bgm:play()
end

return GameMode