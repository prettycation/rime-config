-- SPDX-License-Identifier: GPL-3.0-or-later
-- 灰白 / 灰黑保留灵韵的候选、注释和按键强调色。
-- 文字键盘使用九宫格。原生面板调用 getColor，两个全局键面色需保留纯色。

local function make(palette, c)
  local img = "nekocat/" .. c.folder .. "/"
  local main, pressed = img .. "zj.9.png", img .. "zjh.9.png"
  local func, func_pressed = img .. "gn.9.png", img .. "gnh.9.png"
  return merge(palette, {
    name = c.name,
    light_scheme = "default",
    dark_scheme = "default_dark",
    back_color = c.keyboard,
    root_background = c.bar,
    keyboard_back_color = c.keyboard,
    keyboard_background = c.keyboard,
    candidate_background = img .. "ztl.9.png",
    candidate_text_color = c.text,
    text_color = c.text,
    text_back_color = c.bar,
    border_color = c.border,
    candidate_border_color = c.border,
    candidate_separator_color = "0x00",
    candidate_separator_color_unrolled = "0x00",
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
    key_border_color = c.key,
    key_shadow_color = "0x00",
    key_text_color = c.text,
    -- 功能面板的未启用方案标签会被再减半透明度，单独提高对比度。
    key_symbol_color = c.panel_label,
    -- 原生功能面板用此色标示当前布局。「收起」另由客户端绘制。
    hilited_key_back_color = c.panel_selected or c.selected,
    hilited_key_text_color = c.text,
    hilited_key_symbol_color = c.text,
    off_key_back_color = func,
    off_key_text_color = c.func_text,
    off_key_symbol_color = c.func_text,
    hilited_off_key_back_color = func_pressed,
    hilited_off_key_text_color = c.func_text,
    hilited_off_key_symbol_color = c.func_text,
    on_key_back_color = func,
    on_key_text_color = c.accent,
    on_key_symbol_color = c.accent,
    hilited_on_key_back_color = func_pressed,
    hilited_on_key_text_color = c.accent,
    hilited_on_key_symbol_color = c.accent,
    mainkey_key_back_color = main,
    mainkey_key_symbol_color = c.text,
    mainkey_hilited_key_back_color = pressed,
    func_key_back_color = func,
    func_key_border_color = c.func,
    func_hilited_key_back_color = func_pressed,
    func_key_text_color = c.func_text,
    func_key_symbol_color = c.func_text,
    func_hilited_key_text_color = c.func_text,
    func_hilited_key_symbol_color = c.func_text,
    space_key_back_color = main,
    space_key_symbol_color = c.text,
    space_hilited_key_back_color = pressed,
    comma_key_back_color = main,
    comma_hilited_key_back_color = pressed,
    period_key_back_color = main,
    period_hilited_key_back_color = pressed,
    enter_key_back_color = c.enter and img .. "hc.9.png" or func,
    enter_key_border_color = c.enter or c.func,
    enter_hilited_key_back_color = c.enter and img .. "hch.9.png" or func_pressed,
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
    clipboard_category_selected_back_color = c.selected,
    clipboard_category_selected_text_color = c.keyboard,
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

local mocha = safe_require("nekocat.colors.mocha")
return {
  light = make(safe_require("nekocat.colors.latte"), {
    name = "灰白", folder = "light", bar = "#FDFDFD", keyboard = "#D0D3DC",
    key = "#FDFDFD", pressed = "#B4B8C1", border = "#B4B8C1", selected = "#3266A0",
    func = "#B4B8C1", func_text = "#323232",
    text = "#535353", panel_label = "#101010", accent = "#DC143C", comment = "#FF1900",
    enter = "#3266A0", enter_text = "#F9F9F9"
  }),
  dark = make(mocha, {
    name = "灰黑", folder = "dark", bar = "#3A3A3A", keyboard = "#292929",
    key = "#545454", pressed = "#3A3A3A", border = "#4C4E4E", selected = "#FF6666",
    func = "#3A3A3A", func_text = "#DDDDDD",
    text = "#DDDDDD", panel_label = "#FFFFFF", panel_selected = mocha.red,
    accent = "#FF6666", comment = "#FF6666",
    enter_text = "#DDDDDD"
  })
}
