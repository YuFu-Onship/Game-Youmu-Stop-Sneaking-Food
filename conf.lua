function love.conf(t)
    t.identity = nil                      -- 存储目录的名称（字符串）
    t.appendidentity = false              -- 是否在存储目录之前搜索源目录中的文件（布尔值）
    t.version = "11.5"                    -- 游戏所使用的 LÖVE 版本（字符串）
    t.console = false                     -- 是否附加控制台（布尔值，仅限 Windows）
    t.accelerometerjoystick = false       -- 在 iOS 和 Android 上启用加速度计，并将其作为游戏手柄暴露（布尔值）
    t.externalstorage = false             -- 是否在 Android 上使用外部存储来保存文件（布尔值）
    t.gammacorrect = false                -- 如果系统支持，是否启用伽马校正渲染（布尔值）

    t.audio.mic = false                   -- 是否在 Android 上请求并使用麦克风功能（布尔值）
    t.audio.mixwithsystem = false         -- 在打开 LOVE 时，是否保留后台音乐播放（布尔值，仅限 iOS 和 Android）

    t.window.icon = nil                   -- 用于窗口图标图像的文件路径（字符串）
    t.identity = "Youmu"               -- 存档文件夹名
    t.window.title = "Youmu"           -- 窗口标题
    t.window.width = 800                 -- 窗口宽度（数字）
    t.window.height = 600                 -- 窗口高度（数字）
    t.window.borderless = false           -- 是否移除窗口的所有边框视觉效果（布尔值）
    t.window.resizable = true             -- 是否允许用户调整窗口大小（布尔值）
    t.window.minwidth = 400               -- 如果窗口可调整大小，则窗口的最小宽度（数字）
    t.window.minheight = 300              -- 如果窗口可调整大小，则窗口的最小高度（数字）

    t.window.fullscreen = false           -- 是否启用全屏模式（布尔值）
    t.window.fullscreentype = "exclusive" -- 选择“桌面(desktop)”全屏模式或“独占(exclusive)”全屏模式（字符串）

    t.window.vsync = 1                    -- 垂直同步模式（数字）
    t.window.msaa = 8                     -- 使用多采样抗锯齿时的采样数量（数字）
    t.window.depth = nil                  -- 深度缓冲区中每个样本的位数
    t.window.stencil = nil                -- 模板缓冲区中每个样本的位数
    t.window.display = 1                  -- 显示窗口的显示器索引（数字）
    t.window.highdpi = true               -- 是否在视网膜显示屏上启用高 DPI 模式（布尔值）
    t.window.usedpiscale = true           -- 如果启用了 highdpi，则是否启用自动 DPI 缩放（布尔值）
    t.window.x = nil                      -- 窗口在指定显示器中的 x 坐标（数字）
    t.window.y = nil                      -- 窗口在指定显示器中的 y 坐标（数字）

    t.modules.audio = true                -- 是否启用音频模块（布尔值）
    t.modules.data = true                 -- 是否启用数据模块（布尔值）
    t.modules.event = true                -- 是否启用事件模块（布尔值）
    t.modules.font = true                 -- 是否启用字体模块（布尔值）
    t.modules.graphics = true             -- 是否启用图形模块（布尔值）
    t.modules.image = true                -- 是否启用图像模块（布尔值）
    t.modules.joystick = true             -- 是否启用游戏手柄模块（布尔值）
    t.modules.keyboard = true             -- 是否启用键盘模块（布尔值）
    t.modules.math = true                 -- 是否启用数学模块（布尔值）
    t.modules.mouse = true                -- 是否启用鼠标模块（布尔值）
    t.modules.physics = true              -- 是否启用物理模块（布尔值）
    t.modules.sound = true                -- 是否启用声音模块（布尔值）
    t.modules.system = true               -- 是否启用系统模块（布尔值）
    t.modules.thread = true               -- 是否启用线程模块（布尔值）
    t.modules.timer = true                -- 是否启用计时器模块（布尔值），禁用后会导致 love.update 中的 delta 时间为 0
    t.modules.touch = true                -- 是否启用触摸模块（布尔值）
    t.modules.video = true                -- 是否启用视频模块（布尔值）
    t.modules.window = true               -- 是否启用窗口模块（布尔值）
end
