local Youmu={}
Youmu.__index=Youmu
function Youmu:new(main_game)
    local self=setmetatable({},Youmu)
    self.main_game=main_game

    self.images=self.main_game.images
    self.sounds=self.main_game.sounds
    self.katana_sounds=love.audio.newSource("asset/sound/katana.mp3","static")
    self.Animation=require("source/animation/animation"):new()
    self:instance_anim()

    self.status={"idle","cook","take","put","attack","failed"}
    self.cur_status_name="idle"
    self.last_status_name="idle"

    self.youmu_attack_x=600

    self.cur_status=self.cook:new(self)
    self.button_status=self.button:new(self)

    self.ling_status=self.ling:new(self)

    self.is_failed=false
    self.is_failed_finished=false

    self.joy_status=self.joy:new(self)
    
    self.attack_key="space"
    return self
end
function Youmu:update(dt)
    self.cur_status:update(dt)
    self.ling_status:update(dt)
    self.button_status:update(dt)
    self.joy_status:update(dt)
end
function Youmu:draw()
    self.button_status:draw()
    self.joy_status:draw()

    self.cur_status:draw()
    self.ling_status:draw()
end
function Youmu:keypressed(key)
    if self.cur_status.keypressed then
        self.cur_status:keypressed(key)
    end
    if self.button_status.keypressed then
        self.button_status:keypressed(key)
    end
end

Youmu.ling={}
Youmu.ling.__index=Youmu.ling
function Youmu.ling:new(parent)
    local self=setmetatable({},Youmu.ling)
    self.parent=parent
    self.anim_player=self.parent.Animation.Player:new(self.parent.ling_anim_table)
    return self
end
function Youmu.ling:update(dt)
    if self.parent.is_failed then
    else
        self.anim_player:update(dt)
    end
end
function Youmu.ling:draw()
    if self.parent.is_failed then
    else
        self.anim_player:draw()
        love.graphics.draw(self.parent.images.table,380,365,0,0.2)
    end
end

Youmu.idle={}
Youmu.idle.__index=Youmu.idle
function Youmu.idle:new(parent)
    local self=setmetatable({},Youmu.idle)
    self.parent=parent
    self.anim_player=self.parent.Animation.Player:new(self.parent.idle_anim_table)
    return self
end
function Youmu.idle:update(dt)
    self.anim_player:update(dt)
    if self.anim_player.is_finished then
        self.cur_status=self.parent.take:new(self.parent)
    end
end
function Youmu.idle:draw()
    self.anim_player:draw()
end


Youmu.cook={}
Youmu.cook.__index=Youmu.cook
function Youmu.cook:new(parent)
    local self=setmetatable({},Youmu.cook)
    self.parent=parent
    self.circle_count=0
    self.anim_player=self.parent.Animation.Player:new(self.parent.cook_anim_table)
    return self
end
function Youmu.cook:update(dt)
    self.anim_player:update(dt)
    if self.anim_player.circled_count>=2 then
        self.parent.cur_status=self.parent.put:new(self.parent)
    end
end
function Youmu.cook:draw()
    self.anim_player:draw()
end
function Youmu.cook:keypressed(key)
    if key==self.parent.attack_key then
        self.parent.cur_status=self.parent.attack:new(self.parent)
    end
end


Youmu.attack={}
Youmu.attack.__index=Youmu.attack
function Youmu.attack:new(parent)
    local self=setmetatable({},Youmu.attack)
    self.parent=parent
    self.anim_player=self.parent.Animation.Player:new(self.parent.attack_anim_table)
    self.is_play=false
    return self
end
function Youmu.attack:update(dt)
    self.anim_player:update(dt)
    if self.anim_player.is_finished then
        self.parent.cur_status=self.parent.take:new(self.parent)
    end

    if self.anim_player.index>=2 and self.anim_player.index<=4 then
        if self.is_play==false then
            self.is_play=true
            love.audio.play(self.parent.katana_sounds)
        end
        self.parent.youmu_attack_x=380
    else
        self.parent.youmu_attack_x=600
    end

end
function Youmu.attack:draw()
    self.anim_player:draw()
    -- love.graphics.circle("fill",self.parent.youmu_attack_x,200,10)
end


Youmu.take={}
Youmu.take.__index=Youmu.take
function Youmu.take:new(parent)
    local self=setmetatable({},Youmu.take)
    self.parent=parent
    self.anim_player=self.parent.Animation.Player:new(self.parent.take_anim_table)
    return self
end
function Youmu.take:update(dt)
    self.anim_player:update(dt)
    if self.anim_player.is_finished then
        self.parent.cur_status=self.parent.cook:new(self.parent)
    end
end
function Youmu.take:draw()
    self.anim_player:draw()
end
function Youmu.take:keypressed(key)
    if key==self.parent.attack_key then
        self.parent.cur_status=self.parent.attack:new(self.parent)
    end
end


Youmu.put={}
Youmu.put.__index=Youmu.put
function Youmu.put:new(parent)
    local self=setmetatable({},Youmu.put)
    self.parent=parent
    self.anim_player=self.parent.Animation.Player:new(self.parent.put_anim_table)
    self.parent.main_game.parent.game_values.rest=self.parent.main_game.parent.game_values.rest-1
    return self
end
function Youmu.put:update(dt)
    self.anim_player:update(dt)
    if self.anim_player.is_finished then
        self.parent.cur_status=self.parent.take:new(self.parent)
    end
end
function Youmu.put:draw()
    self.anim_player:draw()
end
function Youmu.put:keypressed(key)
    if key==self.parent.attack_key then
        self.parent.cur_status=self.parent.attack:new(self.parent)
    end
end


Youmu.button={}
Youmu.button.__index=Youmu.button
function Youmu.button:new(parent)
    local self=setmetatable({},Youmu.button)
    self.parent=parent
    self.anim_player=self.parent.Animation.Player:new(self.parent.button_anim_table)
    return self
end
function Youmu.button:update(dt)
    self.anim_player:update(dt)
end
function Youmu.button:draw()
    self.anim_player:draw()
end
function Youmu.button:keypressed(key)
    if key==self.parent.attack_key then
        self.parent.button_status=self.parent.button_pressed:new(self.parent)
    end
end

Youmu.button_pressed={}
Youmu.button_pressed.__index=Youmu.button_pressed
function Youmu.button_pressed:new(parent)
    local self=setmetatable({},Youmu.button_pressed)
    self.parent=parent
    self.anim_player=self.parent.Animation.Player:new(self.parent.button_pressed_anim_table)
    return self
end
function Youmu.button_pressed:update(dt)
    self.anim_player:update(dt)
    if self.anim_player.is_finished then
        self.parent.button_status=self.parent.button:new(self.parent)        
    end
end
function Youmu.button_pressed:draw()
    self.anim_player:draw()
end

Youmu.joy={}
Youmu.joy.__index=Youmu.joy
function Youmu.joy:new(parent)
    local self=setmetatable({},Youmu.joy)
    self.parent=parent
    self.anim_player=self.parent.Animation.Player:new(self.parent.joy_anim_table)
    return self
end
function Youmu.joy:update(dt)
    self.anim_player:update(dt)
end
function Youmu.joy:draw()
    if self.parent.is_failed then
        love.graphics.draw(self.parent.images.joy_mid,450,480,0,.6)
    else
        self.anim_player:draw()
    end
end


Youmu.failed={}
Youmu.failed.__index=Youmu.failed
function Youmu.failed:new(parent)
    local self=setmetatable({},Youmu.failed)
    self.parent=parent
    self.image=self.parent.images.youmu_failed
    self.y=235
    self.end_y=-100
    self.t=0
    self.v=0
    self.duration=0.4
    self.phase = "up"
    self.parent.main_game.parent:__play_bgm("youmu_failed")
    self.timer=0
    return self
end

function Youmu.failed:update(dt)
    self.timer=self.timer+dt
    if self.phase == "up" then
        self.t=self.t+dt
        self.t=math.min(self.t,0.4)
        self.v=self.v+self.t*9
        self.y=self.y-self.v
        if self.y<=-100 then
            self.phase="down"
            self.v=10
        end
    else
        self.t=math.min(self.t+dt,.4)
        self.v=self.v+self.t*9
        self.v=math.min(self.v,9)
        self.y=self.y+self.v
    end
    if self.y>=520 and self.timer>=2 then
        self.parent.is_failed_finished=true
    end
end
function Youmu.failed:draw()
    if self.phase=="up" then
        love.graphics.draw(self.image,390,self.y,0,.7)
        love.graphics.draw(self.parent.images.table,380,365,0,0.2)
    else
        love.graphics.draw(self.parent.images.table,380,365,0,0.2)
        love.graphics.draw(self.image,390,self.y,0,.7)
    end
end
function Youmu.failed:easeOutQuad(t)
    return 1 - (1 - t)*(1 - t)
end


function Youmu:api_change_failed()
    self.cur_status=self.failed:new(self)
    self.is_failed=true
end

function Youmu:instance_anim()
    local ling=self.images.ling
    local ling_0=love.graphics.newQuad(0,0,64,142,192,142)
    local ling_1=love.graphics.newQuad(64,0,64,142,192,142)
    local ling_2=love.graphics.newQuad(128,0,64,142,192,142)
    self.ling_anim_table={
        loop=true;
        images={
            {img={{self.images.ling,ling_0,580,280}},time=.1},
            {img={{self.images.ling,ling_1,580,280}},time=.1},
            {img={{self.images.ling,ling_2,580,280}},time=.1},
            {img={{self.images.ling,ling_1,580,280}},time=.1},
        }
    }
    self.cook_anim_table={
        loop=true,
        images={
            {img={{self.images.youmu_cook_left,380,235,0,.85}},time=.2},
            {img={{self.images.youmu_cook_mid,380,235,0,.85}},time=.2},
            {img={{self.images.youmu_cook_right,380,235,0,.85}},time=.2},
            {img={{self.images.youmu_cook_mid,380,235,0,.85}},time=.2},
        }
    }
    self.take_anim_table={
        loop=false;
        images={
            {img={{self.images.youmu_take_dress,410,235,0,.85},
                  {self.images.youmu_take_body,490,480,0.0,.85,.85,94,277},},time=0.2},
            {img={{self.images.youmu_take_dress,410,235,0,.85},
                  {self.images.youmu_take_body,490,480,0.05,.85,.85,94,277},},time=0.2},
            {img={{self.images.youmu_take_dress,410,235,0,.85},
                  {self.images.youmu_take_body,490,480,0.0,.85,.85,94,277},},time=0.2},
        }
    }
    self.put_anim_table={
        loop=false;
        images={
            {img={{self.images.youmu_put_dress,370,235,0,.85},
                  {self.images.youmu_put_body,450,480,0.0,.85,.85,94,277},},time=0.2},
            {img={{self.images.youmu_put_dress,370,235,0,.85},
                  {self.images.youmu_put_body,450,480,-0.05,.85,.85,94,277},},time=0.2},
            {img={{self.images.youmu_put_dress,370,235,0,.85},
                  {self.images.youmu_put_body,450,480,0.0,.85,.85,94,277},},time=0.2},
        }
    }
    self.attack_anim_table={
        loop=false,
        images={
            {img={{self.images.youmu_attack_0,300,180,0,.85}},time=0.1},
            {img={{self.images.youmu_attack_1,300,180,0,.85}},time=0.1},
            {img={{self.images.youmu_attack_2,300,180,0,.85}},time=0.1},
            {img={{self.images.youmu_attack_3,300,180,0,.85}},time=0.1},
            {img={{self.images.youmu_attack_4,300,180,0,.85}},time=0.1},
            {img={{self.images.youmu,380,235,0,.85}},time=0.15},
        }
    }
    self.idle_anim_table={
        loop=false,
        images={
            {img={{self.images.youmu,380,235,0,.85}},time=0.15}
        }
    }
    self.joy_anim_table={
        loop=true,
        images={
            {img={{self.images.joy_mid,450,480,0,.6}},time=0.2},
            {img={{self.images.joy_right,450,480,0,.6}},time=0.2},
            {img={{self.images.joy_mid,450,480,0,.6}},time=0.2},
            {img={{self.images.joy_left,450,480,0,.6}},time=0.2},
        }
    }
    self.button_pressed_anim_table={
        loop=false,
        images={
            {img={{self.images.button_pressed,620,480,0,.65}},time=0.2}
        }
    }
    self.button_anim_table={
        loop=true,
        images={
            {img={{self.images.button,620,480,0,.65}},time=100}
        }
    }
end
return Youmu