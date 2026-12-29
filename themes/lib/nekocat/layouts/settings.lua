local settings = key {
  key_text_size = 42,
  symbol_text_size = 11,
  key_border_color = "0x00",
  key_shadow_radius = 0,
  key_back_color = "0x00",
  hilited_key_back_color = "key_back_color"
}

-- 灵韵第三排键盘字形的可见宽度约为前两排的 5/6，苍竹功能图标会占满字框。
local shortcuts = merge(settings, { key_text_size = 35 })

local keyboard = keyboard {
  name = "设置与导航",
  author = "Carlson24(鹤衔春雪)",
  ascii_mode = false,
  label_transform = "NONE",
  lock = false,
  navbar = true,
  rows = {
    row {
      height = 0.3,
      keys = {
        key { spacer = true, width = 0.1 },
        key(merge(settings, key { click = "SchemeList", hint = { { text = "方案" } } })),
        key(merge(settings, key { click = "ThemeList", hint = { { text = "主题" } } })),
        key(merge(settings, key { click = "ColorList", hint = { { text = "配色" } } })),
        key(merge(settings, key { click = "WindowMenu", popup = { "BambooSymbol", "BambooEmoji", "BambooHandwriting", "BambooOcr" }, hint = { { text = "开关" } } })),
        key(merge(settings, key { click = "Settings", popup = { "BambooAiPanel", "BambooVoiceAi", "BambooKeyPanel" }, hint = { { text = "设置" } } })),
        key { spacer = true, width = 0.1 }
      }
    },
    row {
      height = 0.3,
      keys = {
        key { spacer = true, width = 0.1 },
        key(merge(settings, key { click = "Deploy", hint = { { text = "部署" } } })),
        key(merge(settings, key { click = "Sync", hint = { { text = "同步" } } })),
        key(merge(settings, key { click = "ThemeReload", hint = { { text = "刷新" } } })),
        key(merge(settings, key { click = "Restart", hint = { { text = "重启" } } })),
        key(merge(settings, key { click = "OpenLogcat", hint = { { text = "日志" } } })),
        key { spacer = true, width = 0.1 }
      }
    },
    row {
      height = 0.3,
      keys = {
        key { spacer = true, width = 0.1 },
        key(merge(shortcuts, key { click = "BambooKeyPanel", label = { { text = "ic@keyboard" } }, hint = { { text = "布局" } } })),
        key(merge(shortcuts, key { click = "BambooHandwriting", label = { { text = "ic@draw" } }, hint = { { text = "手写" } } })),
        key(merge(shortcuts, key { click = "BambooOcr", label = { { text = "ic@camera" } }, hint = { { text = "识字" } } })),
        key(merge(shortcuts, key { click = "BambooEmoji", hint = { { text = "表情" } } })),
        key(merge(shortcuts, key { click = "BambooAiPanel", label = { { text = "ic@robot" } }, hint = { { text = "助手" } } })),
        key { spacer = true, width = 0.1 }
      }
    },
    safe_require("nekocat.layouts._extra_row")
  }
}

return keyboard
