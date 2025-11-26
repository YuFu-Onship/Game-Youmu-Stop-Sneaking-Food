local Yuyuko={}
Yuyuko.__index=Yuyuko
function Yuyuko:new(main_game)
    local self=setmetatable({},Yuyuko)
    self.main_game=main_game
    self.images=self.main_game.images
    
    self.status={"close","eat","leave"}
    -- self.cur_status=self.Close:new(self)
    self.cur_status=self.Idle:new(self)
    
    self.x=-105
    self.y=355
    self.yuyuko_x=0

    self.win_count=0
    self.failed_count=0

    self.close_image=self.main_game.images.yuyuko_close
    self.leave_image=self.images.yuyuko_leave
    self.eat_image=self.images.yuyuko_eat

    self.is_invincible=false
    self.invincible_timer=0
    return self
end
function Yuyuko:update(dt)
    self.win_count=self.main_game.parent.game_values.yuyuko_win_count
    self.failed_count=self.main_game.parent.game_values.yuyuko_failed_count
    self.cur_status:update(dt)

    self.yuyuko_x=self.x+145*0.7
    if self.is_invincible then
        self.invincible_timer=self.invincible_timer+dt
        if self.invincible_timer>=1 then
            self.is_invincible=false
        end
    end

end
function Yuyuko:draw()
    self.cur_status:draw()
end

function Yuyuko:api_yuyuko_x()
    return self.yuyuko_x
end

function Yuyuko:api_change_leave()
    self.cur_status=self.Leave:new(self)
end
function Yuyuko:api_change_eat()
    self.cur_status=self.Eat:new(self)
end

Yuyuko.Close={}
Yuyuko.Close.__index=Yuyuko.Close
function Yuyuko.Close:new(parent)
    local self=setmetatable({},Yuyuko.Close)
    self.parent=parent
    self.image=self.parent.close_image
    self.rotate=0
    self.is_rotated=false
    self.timer=0
    self.alpha=1
    self.ai="1"
    if self.parent.failed_count>=2 then
        self.ai="2"
    end
    return self
end
function Yuyuko.Close:update(dt)
    if self.ai=="1" then
        self:ai_1(dt)
    else
        self:ai_2(dt)
    end
end
function Yuyuko.Close:draw()
    love.graphics.setColor(1,1,1,self.alpha)
    love.graphics.draw(self.parent.close_image,self.parent.x,self.parent.y,self.rotate,.7,nil,145,168)
    -- love.graphics.setColor(0,0,0,1)
    -- love.graphics.circle("line",self.parent.x,self.parent.y,3)
    -- love.graphics.circle("line",self.parent.x+145*0.7,self.parent.y,3)
    love.graphics.setColor(1,1,1,1)
end
function Yuyuko.Close:__rotate_update(dt)
    if self.timer>=0.3 and self.is_rotated==false then
        self.rotate=0.1
        self.timer=0
        self.is_rotated=true
    elseif self.timer>=0.3 and self.is_rotated==true then
        self.rotate=0
        self.timer=0
        self.is_rotated=false
    end
end
function Yuyuko.Close:ai_1(dt)
    self.timer=self.timer+dt
    self:__rotate_update(dt)
    self.parent.x=self.parent.x+100*dt
    self.parent.yuyuko_x=self.parent.x+80
end
function Yuyuko.Close:ai_2(dt)
    self.timer=self.timer+dt
    self:__rotate_update(dt)
    self.parent.x=self.parent.x+100*dt

    if self.parent.x>=50 and self.parent.x<340 then
        self.alpha=self.alpha-dt
        self.alpha=math.max(0,self.alpha)
    elseif self.parent.x>=340 then
        self.alpha=self.alpha+dt
        self.alpha=math.min(1,self.alpha)
    end
end

Yuyuko.Eat={}
Yuyuko.Eat.__index=Yuyuko.Eat
function Yuyuko.Eat:new(parent)
    local self=setmetatable({},Yuyuko.Eat)
    self.parent=parent
    self.image=self.parent.eat_image
    return self
end
function Yuyuko.Eat:update(dt)
    
end
function Yuyuko.Eat:draw()
    love.graphics.draw(self.parent.eat_image,self.parent.x,self.parent.y,self.rotate,.7,nil,145,168)
end

Yuyuko.Leave={}
Yuyuko.Leave.__index=Yuyuko.Leave
function Yuyuko.Leave:new(parent)
    local self=setmetatable({},Yuyuko.Leave)
    self.parent=parent
    self.image=self.parent.leave_image
    return self
end
function Yuyuko.Leave:update(dt)
    self.parent.x=self.parent.x-400*dt
    if self.parent.x<=-100 then
        self.parent.cur_status=self.parent.Idle:new(self.parent)
    end
end
function Yuyuko.Leave:draw()
    love.graphics.draw(self.parent.leave_image,self.parent.x,self.parent.y,0,.7,nil,145,168)
end

Yuyuko.Idle={}
Yuyuko.Idle.__index=Yuyuko.Idle
function Yuyuko.Idle:new(parent)
    local self=setmetatable({},Yuyuko.Idle)
    self.parent=parent
    self.timer=0
    self.wait_time=math.random(3,5)
    return self
end

function Yuyuko.Idle:update(dt)
self.timer=self.timer+dt
    if self.timer>=self.wait_time then
        self.parent.cur_status=self.parent.Close:new(self.parent)
    end
end

function Yuyuko.Idle:draw()
end
return Yuyuko