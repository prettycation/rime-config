-- ========================================================================
-- 工具栏 (ToolBar)
-- ========================================================================

local function fg(style)
  local f = { font_size = 18, padding = 2, normal = "text_color" }
  if type(style) == "table" then
    f.option_styles = style
  else
    f.style = style
  end
  return f
end

local function make_button(action, style)
  return { action = action, foreground = fg(style) }
end

local tb = toolbar {
  back_style = "ic@chevron_triple_left",
  primary_button = {
    action = "KeyboardSettings",
    background = {
      type = "circle",
      corner_radius = 10,
      highlight = "hilited_candidate_button_color",
      normal = "none",
      vertical_inset = 4,
      horizontal_inset = 0
    },
    foreground = fg("ic@cogs")
  },
  buttons = {
    make_button("HideKeyboard", "ic@keyboard_close"),
    make_button("VoiceSwitch", { "ic@microphone", "ic@stop_circle" }),
    make_button("BambooSymbol", "ic@symbol"),
    make_button("OneHandSwitch", "ic@keyboard_variant"),
    make_button("WindowClipboard", "ic@clipboard_list_outline"),
    make_button("FloatingSwitch", { "ic@dock_window", "ic@keyboard_outline" }),
    make_button("Redo", "ic@rotate_right"),
    make_button("KeyboardEditor", "ic@cursor_move"),
    make_button("Undo", "ic@rotate_left")
  }
}

return tb
