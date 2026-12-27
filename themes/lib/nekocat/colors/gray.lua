-- SPDX-License-Identifier: GPL-3.0-or-later
-- 灰白 / 灰黑：保留原思无邪移植方案的文字、候选强调色及明暗关系。
-- 参照 BambooIME v4.2.4 NekoCatppuccin 的原生纯色绘制方式，
-- 不再依赖九宫格位图；背景、按键圆角与边框由主题引擎绘制。

local function make(palette, c)
  return merge(palette, {
    name = c.name,
    light_scheme = "default",
    dark_scheme = "default_dark",
    back_color = c.bar,
    root_background = c.bar,
    keyboard_back_color = c.keyboard,
    keyboard_background = c.keyboard,
    candidate_background = c.bar,
    candidate_text_color = c.text,
    text_color = c.text,
    text_back_color = c.bar,
    border_color = c.border,
    candidate_border_color = c.border,
    candidate_separator_color = c.keyboard,
    hilited_back_color = c.bar,
    hilited_candidate_back_color = "0x00",
    hilited_candidate_button_color = c.pressed,
    hilited_candidate_text_color = c.accent,
    hilited_text_color = c.comment,
    hilited_comment_text_color = c.accent,
    comment_text_color = c.comment,
    label_color = "#2E81FF",
    hilited_label_color = "#2E81FF",

    key_back_color = c.key,
    key_border_color = c.border,
    key_text_color = c.text,
    key_symbol_color = c.text,
    hilited_key_back_color = c.pressed,
    hilited_key_text_color = c.text,
    hilited_key_symbol_color = c.text,
    off_key_back_color = c.func,
    off_key_text_color = c.func_text,
    off_key_symbol_color = c.func_text,
    hilited_off_key_back_color = c.func_pressed,
    hilited_off_key_text_color = c.func_text,
    hilited_off_key_symbol_color = c.func_text,
    on_key_back_color = c.func,
    on_key_text_color = c.accent,
    on_key_symbol_color = c.accent,
    hilited_on_key_back_color = c.func_pressed,
    hilited_on_key_text_color = c.accent,
    hilited_on_key_symbol_color = c.accent,
    func_key_back_color = c.func,
    func_hilited_key_back_color = c.func_pressed,
    func_key_text_color = c.func_text,
    func_key_symbol_color = c.func_text,
    func_hilited_key_text_color = c.func_text,
    func_hilited_key_symbol_color = c.func_text,
    comma_key_back_color = c.key,
    comma_hilited_key_back_color = c.pressed,
    period_key_back_color = c.key,
    period_hilited_key_back_color = c.pressed,
    enter_key_back_color = c.enter,
    enter_hilited_key_back_color = c.enter_pressed,
    enter_key_text_color = c.enter_text,
    enter_key_symbol_color = c.enter_text,
    enter_hilited_key_text_color = c.enter_text,
    enter_hilited_key_symbol_color = c.enter_text,

    popup_back_color = c.bar,
    popup_text_color = c.text,
    hilited_popup_back_color = "#3266A0",
    hilited_popup_text_color = "#FDFDFD",
    shadow_color = "0x00",
    clipboard_entry_back_color = c.key,
    hilited_clipboard_entry_back_color = c.pressed,
    clipboard_category_back_color = c.key,
    clipboard_category_selected_back_color = c.pressed,
    clipboard_category_selected_text_color = c.text,
    clipboard_checkbox_color = c.text,
    sidebar_back_color = c.key,
    sidebar_hilited_back_color = c.pressed,
    sidebar_text_color = c.text,
    sidebar_border_color = c.border,
    sidebar_spacing_color = c.keyboard,
    liquid_keyboard_background = c.key,
    liquid_keyboard_divider_color = c.keyboard
  })
end

return {
  light = make(safe_require("nekocat.colors.latte"), {
    name = "灰白", bar = "#FDFDFD", keyboard = "#D0D3DC",
    key = "#FFFFFF", pressed = "#E0E2E8", border = "#B7BBC5",
    func = "#B9BEC9", func_pressed = "#A1A7B4", func_text = "#323232",
    text = "#535353", accent = "#DC143C", comment = "#FF1900",
    enter = "#DC143C", enter_pressed = "#B81032", enter_text = "#F9F9F9"
  }),
  dark = make(safe_require("nekocat.colors.mocha"), {
    name = "灰黑", bar = "#3A3A3A", keyboard = "#292929",
    key = "#454545", pressed = "#575757", border = "#555555",
    func = "#333333", func_pressed = "#505050", func_text = "#DDDDDD",
    text = "#DDDDDD", accent = "#FF6666", comment = "#FF6666",
    enter = "#333333", enter_pressed = "#505050", enter_text = "#DDDDDD"
  })
}
