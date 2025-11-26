local StartMode={}
StartMode.__index=StartMode
function StartMode:new(game)
    local self=setmetatable({},StartMode)
    self.game=game
    self.font=love.graphics.getFont()
    self:__load_background()
    self:__load_title()
    return self
end
function StartMode:update(dt)
    self:__update_background(dt)
    -- self:__update_title(dt)
end
function StartMode:draw()
    self:__draw_background()
    -- self:__draw_title()
    self:__outline_print("Tips: Press SPACE To Attack",100,400,3,nil,.2)
    love.graphics.print("Tips: Press SPACE To Attack",100,400,0,.2)
    self:__outline_print("Press SPACE To Play",100,460,3,nil,.2)
    love.graphics.print("Press SPACE To Play",100,460,0,.2)

end
function StartMode:keypressed(key)
    if key=="space" then
        local game_mode=require("source/modes/game_mode")
        self.game.cur_mode=game_mode:new(self.game)
    end
end


function StartMode:__load_title()
    self.text="PRESSES SPACE TO START"
    self.text_width,self.text_height=self.font:getWidth(self.text)*0.2,self.font:getHeight(self.text)*0.2
    self.text_y=400
    self.chars={}
    self.chars_height_offset={}
    local delta=0
    for i=1,#self.text do
        delta=delta+0.2     -- 更改波长
        local height_offset
        table.insert(self.chars_height_offset,delta)
    end
end
function StartMode:__update_title(dt)
    self.chars={}
    self.char_y=self.text_y
    self.char_x=(800-self.text_width)*0.5
    for i=1,#self.text do
        self.chars_height_offset[i]=self.chars_height_offset[i]+.04
        local char_x=self.char_x
        local char_y=self.char_y+math.sin(self.chars_height_offset[i])*10
        local char=string.sub(self.text,i,i)
        local width=self.font:getWidth(char)*.2
        table.insert(self.chars,{char,char_x,char_y,0,.2,.2})
        self.char_x=self.char_x+width
    end
end
function StartMode:__draw_title()
    local shade_width=4

    love.graphics.setShader(self.blur_shader)

    local function draw()
        love.graphics.setColor(1,1,1,1)
        for i=1,#self.chars do
            love.graphics.print(unpack(self.chars[i]))
        end
    end
    self:__apply_stroke(draw,2)
end

function StartMode:__outline_print(text,x,y,w,c,scale)
    local w=w or 2
    local c=c or {0,0,0,1}
    local scale=scale or 1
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


function StartMode:__load_background()
    self.box_blur_shader=love.graphics.newShader[[
    extern number size;
    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){
        if (size<=0){ return Texel(tex,sc/vec2(800,600));}
        vec4 sum=vec4(0.0);
        float count=0.0;
        vec2 pixel_step=1/vec2 (love_ScreenSize.x,love_ScreenSize.y);;

        for (float x=-size; x<=size; ++x){
            for (float y=-size; y<=size; ++y){
                vec2 offset=vec2(x,y)*pixel_step;
                vec2 c_tc=tc+offset;
                vec4 c=Texel(tex,c_tc);
                sum+=c;
                count+=1.0;
            }
        }
        return sum/count;
    }]]
    
    local background=love.graphics.newImage("asset/image/background.png")
    self.gauss_background=self:__apply_gauss_blur(background,5)
end
function StartMode:__update_background(dt)
    
end
function StartMode:__draw_background()
    love.graphics.draw(self.gauss_background,0,0,0,1,1)
end

function StartMode:__apply_gauss_blur(image,sigma)
    local gauss_blur_shade=love.graphics.newShader[[
    extern float sigma;
    extern bool mode;
    vec4 effect(vec4 color,Image tex,vec2 tc,vec2 sc){
        if (sigma<=0){ return Texel(tex,tc); }
        
        vec2 direction;
        if (mode){
            direction=vec2(1.0/love_ScreenSize.x,0.0);
        }else{
            direction=vec2(0.0,1.0/love_ScreenSize.y);
        }
            
        vec4 sum=vec4(0.0);
        float total_weight=0.0;
        int sample=int(ceil(sigma*3));  // 正态分布, 95%落在 正负 2*sigma, 99.7% 落在 正负 3*sigma
        for (int i=-sample; i<=sample; i++){
            float offset=float(i);
            float weight=exp(-(offset*offset)/(2.0*sigma*sigma));
            sum+=Texel(tex,tc+direction*offset)*weight;
            total_weight+=weight;       
        }
        return (sum/total_weight)*color;    // 归一化处理, 让模糊后的图片亮度正常
    }]]
    local canvas_X=love.graphics.newCanvas(800,600)
    love.graphics.setCanvas(canvas_X)
    love.graphics.setShader(gauss_blur_shade)
    gauss_blur_shade:send("sigma",sigma)
    gauss_blur_shade:send("mode",true)
    love.graphics.draw(image,0,0)
    love.graphics.setShader()
    love.graphics.setCanvas()

    local canvas_Y=love.graphics.newCanvas(800,600)
    love.graphics.setCanvas(canvas_Y)
    love.graphics.setShader(gauss_blur_shade)
    gauss_blur_shade:send("sigma",sigma)
    gauss_blur_shade:send("mode",false)
    love.graphics.draw(canvas_X,0,0)
    love.graphics.setShader()
    love.graphics.setCanvas()
    return canvas_Y
end

function StartMode:__apply_stroke(func,w)
    local width=w or 2
    local stroke_shader=love.graphics.newShader[[
        extern vec4 outlineColor;
        extern float radius;
        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc)
        {
            vec4 c = Texel(tex, tc);

            // if (c.a > 0.5) { return c; }
            
            number px=radius/love_ScreenSize.x;
            number py=radius/love_ScreenSize.y;

            vec2 offsets[8] = vec2[8](
                vec2(px, 0), vec2(-px, 0),
                vec2(0, py), vec2(0, -py),
                vec2(px, py), vec2(px, -py),
                vec2(-px, py), vec2(-px, -py)
            );

            float sum=0.0;

            for (int i = 0; i < 8; i++) {
                vec4 n = Texel(tex, tc + offsets[i]);
                if (n.a>0.5 && c.a>0.5 ) {
                    sum+=1.0;
                }
            }
            if (sum==8.0){
                return c;
            }else if (sum>2.0){
                return outlineColor;
            }

            return vec4(0.0);
        }
    ]]
    
    love.graphics.setShader(stroke_shader)
    stroke_shader:send("outlineColor",{0,0,0,1})
    stroke_shader:send("radius",3)
    func()
    love.graphics.setShader()
end

return StartMode