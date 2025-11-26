local Animation={}
Animation.__index=Animation
function Animation:new(images,interval,is_circle)
    local self=setmetatable({},Animation)
    self.is_circle=is_circle or true
    return self
end
function Animation.update(dt)
    
end
function Animation:draw()
    
end

Animation.Maker={}
Animation.Maker.__index=Animation.Maker
function Animation.Maker:new()
    local self=setmetatable({},Animation.Maker)
    return self
end


--[[
    anim=
    {
        x=x,
        y=y,
        loop=true,
        images={
            {
                img=(table),
                time=0.1,
            },
            ...
        }
    }

]]

Animation.Player={}
Animation.Player.__index=Animation.Player
function Animation.Player:new(anim)
    local self=setmetatable({},Animation.Player)
    self.anim=anim
    self.source=self.anim.images
    self.timer=0
    self.is_finished=false
    self.is_circled=false
    self.circled_count=0
    self.is_pause=false
    self.loop=self.anim.loop
    self.index=1
    self.frame_num=#self.source
    return self
end
function Animation.Player:update(dt)
    if self.is_pause==false then
        self.timer=self.timer+dt
        -- local cur_frame=self.source[i].img
        local cur_duration=self.source[self.index].time
        if self.timer>cur_duration then
            self.index=self.index+1
            if self.index>self.frame_num and self.loop==false then
                self.index=self.frame_num
                self.is_finished=true
                self.is_pause=true
            elseif self.index>self.frame_num and self.loop==true then
                self.index=1
                self.circled_count=self.circled_count+1
                self.is_circled=true
            end
            self.timer=0
        end
    else
        self.timer=self.timer
    end
end
function Animation.Player:draw()
    local draw_img=self.source[self.index].img
    for i,n in ipairs(draw_img)do
        love.graphics.draw(unpack(n))
    end
end

return Animation