-- SPDX-License-Identifier: GPL-3.0-or-later
-- 所有文字键盘共用，独立于空格操作行。
local extra_style = key {
  key_text_size = 20,
  key_shadow_radius = 0,
  key_back_color = "0x00",
  hilited_key_back_color = "0x00",
  key_border_color = "0x00"
}

return row {
  height = 0.09,
  keys = {
    key(merge(extra_style, { click = "IMESwitch", width = 0.17 })),
    key(merge(extra_style, { click = "AltLeft", width = 0.1 })),
    key(merge(extra_style, { click = "SlideCursor" })),
    key(merge(extra_style, { click = "AltRight", width = 0.1 })),
    key(merge(extra_style, { click = "WindowClipboard", width = 0.17 }))
  }
}
