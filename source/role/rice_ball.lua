local RiceBall={}
RiceBall.__index=RiceBall
function RiceBall:new(main_game)
    local self=setmetatable({},RiceBall)
    self.main_game=main_game
    self.image=self.main_game.images.rice_ball
    self.show_num=0
    self.max_show=6
    self.positions={{397,353}, {412,353}, {427,353},{405,340}, {420,340}, {412,327}}
    return self
end
function RiceBall:update(dt)
    local cur_num=15-self.main_game.parent.game_values.rest
    if cur_num>=1 then
        self.show_num=math.floor(cur_num/15*6+0.5)
        self.show_num=math.min(6,math.max(0,self.show_num))
    end
end
function RiceBall:draw()
    for i=1,self.show_num do
        love.graphics.draw(self.image,self.positions[i][1],self.positions[i][2])
    end
end
function RiceBall:__compute_num(all_num, cur_num)

end
return RiceBall