local Load={}
Load.__index=Load
function Load:new()
    local self=setmetatable({},Load)
    self.image_path="asset/image"
    self.sound_path="asset/sound"
    return self
end
function Load:load()
    local font_path="asset/font/Qilka-Bold.otf"
    self.font=love.graphics.setNewFont(font_path,200)
end

function Load:load_image()
    local imgs={}
    for i,n in ipairs(love.filesystem.getDirectoryItems(self.image_path))do
        local key=n:match("(.+)%.%w+$")
        local value=love.graphics.newImage(self.image_path.."/"..n)
        imgs[key]=value
    end
    return imgs
end
function Load:load_sound()
    local sounds={}
    for i,n in ipairs(love.filesystem.getDirectoryItems(self.sound_path))do
        local key=n:match("(.+)%.%w+$")
        local value=love.audio.newSource(self.sound_path.."/"..n,"static")
        sounds[key]=value
    end
    return sounds
end

return Load