-- SPDX-License-Identifier: GPL-3.0-or-later
-- Host-side contract test for BambooIME v4.2.4's Lua theme API.
-- Mirrors the identity constructors, scheme and deep merge in lua_sandbox.cc.
-- This does not emulate Android rendering or Rime input.
package.path = "themes/lib/?.lua;themes/lib/?/init.lua"
safe_require = require
for _, name in ipairs({
  "style", "theme", "keyboard", "row", "key", "fallback", "preedit",
  "sync_input", "window", "toolbar", "btn", "bg", "fg", "liquid"
}) do
  _G[name] = function(t) assert(type(t) == "table"); return t end
end
function scheme(id, colors) return { id = id, colors = colors } end
function merge(a, b)
  local out = {}
  for k, v in pairs(a) do out[k] = v end
  for k, v in pairs(b) do
    out[k] = type(out[k]) == "table" and type(v) == "table" and merge(out[k], v) or v
  end
  return out
end

local function count(t)
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  return n
end

local function walk(value, check)
  if type(value) == "table" then
    for _, item in pairs(value) do walk(item, check) end
  elseif type(value) == "string" then
    check(value)
  end
end

local function validate(path, height)
  local t = assert(loadfile(path))()
  assert(t.style.keyboard_height == height)
  assert(t.style.key_shadow_radius == 0 and t.style.key_border == 0)
  assert(#t.style.fonts.font_list == 6)
  assert(t.style.fonts.candidate_label_size == 15)
  local schemes = t.preset_color_schemes
  assert(#schemes == 2)
  assert(schemes[1].id == "default" and schemes[2].id == "default_dark")
  assert(schemes[1].colors.name == "灰白" and schemes[2].colors.name == "灰黑")
  for _, sc in ipairs(schemes) do
    local colors = sc.colors
    local dir = sc.id == "default" and "nekocat/light/" or "nekocat/dark/"
    assert(colors.light_scheme == "default" and colors.dark_scheme == "default_dark")
    assert(colors.candidate_separator_color == "0x00")
    assert(colors.candidate_separator_color_unrolled == "0x00")
    local light = sc.id == "default"
    local comment = light and "#FF1900" or "#FF6666"
    assert(colors.hilited_text_color == comment and colors.comment_text_color == comment)
    assert(colors.hilited_key_back_color:upper() == (light and "#3266A0" or "#F38BA8"))
    assert(colors.clipboard_category_selected_back_color == (light and "#3266A0" or "#FF6666"))
    for _, field in ipairs({
      "hilited_candidate_text_color", "hilited_comment_text_color",
      "on_key_text_color", "on_key_symbol_color",
      "hilited_on_key_text_color", "hilited_on_key_symbol_color"
    }) do
      assert(colors[field] == (light and "#DC143C" or "#FF6666"), field)
    end
    for _, field in ipairs({ "back_color", "key_back_color", "hilited_key_back_color",
                             "key_text_color", "key_symbol_color" }) do
      assert(colors[field]:match("^#%x%x%x%x%x%x$"), "native panel needs a color: " .. field)
    end
    assert(colors.func_key_back_color == dir .. "gn.9.png")
    assert(colors.mainkey_key_back_color == dir .. "zj.9.png")
    local checked = {}
    for k, v in pairs(colors) do
      assert(type(v) == "string")
      if v:match("%.9%.png$") then
        assert(k == "candidate_background" or k:match("_key_back_color$"), k)
        assert(v:sub(1, #dir) == dir and v:sub(#dir + 1):match("^%a+%.9%.png$"), v)
        if not checked[v] then
          local f = assert(io.open("themes/backgrounds/" .. v, "rb"))
          assert(f:read("*a"):find("npTc", 1, true), "missing nine-patch chunk: " .. v)
          f:close()
          checked[v] = true
        end
      elseif k ~= "name" and k ~= "light_scheme" and k ~= "dark_scheme" then
        assert(v:match("^#[%da-fA-F]+$") or v:match("^0x[%da-fA-F]+$"), k .. "=" .. v)
      end
    end
    -- All per-key color references must converge to real scheme colors.
    for k in pairs(t.fallback_colors) do
      local cur, visited = k, {}
      while not colors[cur] do
        assert(not visited[cur], "fallback cycle: " .. cur)
        visited[cur] = true
        cur = assert(t.fallback_colors[cur], "missing color: " .. cur)
      end
    end
  end
  local ks = t.preset_keyboards
  assert(#ks.default.rows == 6 and #ks.default.rows[1].keys == 10)
  assert(ks.default.rows[2].keys[1].click == "q")
  assert(ks.default.rows[5].keys[4].click == "Space")
  local presets = t.preset_keys
  assert(presets.ModeSwitch.toggle == "ascii_mode" and presets.ModeSwitch.send == "SWITCH_CHARSET")
  assert(presets.Keyboard45Eng.select == "wanxiang_english")
  assert(presets.KeyboardPrevious.select == ".previous")
  local function check_mode_key(id, action)
    local rows = ks[id].rows
    local mode = rows[#rows - 1].keys[6]
    assert(mode.click == action and mode.long_click == "BambooKeyPanel", id .. ": mode key")
  end
  for _, id in ipairs({ "default", "wanxiang_26nodigit", "qijian", "xiaohe" }) do
    check_mode_key(id, "ModeSwitch")
  end
  local shortcuts = ks.settings.rows[3].keys
  for i, action in ipairs({ "BambooKeyPanel", "BambooHandwriting", "BambooOcr", "BambooEmoji", "BambooAiPanel" }) do
    assert(shortcuts[i + 1].click == action and presets[action], "settings: " .. action)
  end
  -- v4.2.4 may dispatch chained actions from a worker and crash when attaching the panel.
  assert(not presets.BambooKeyPanel.actions and ks.settings.rows[1].keys[6].popup[3] == "BambooKeyPanel")
  for r, size in ipairs({ 42, 42, 35 }) do
    for i = 2, 6 do
      assert(ks.settings.rows[r].keys[i].key_text_size == size, "settings: icon size")
    end
  end
  for _, button in ipairs(t.tool_bar.buttons) do
    assert(button.action ~= "BambooSymbol")
  end
  assert(ks.wanxiang_pro and ks.wanxiang_english and ks.wanxiang_flypy)
  local compact = ks.wanxiang_26nodigit
  assert(#compact.rows == 5)
  for i = 1, 10 do
    local k = compact.rows[1].keys[i]
    assert(k.click == ("qwertyuiop"):sub(i, i) and k.swipe_down == tostring(i % 10))
    assert(k.hint[1].text == k.swipe_down and k.swipe_up == ks.default.rows[2].keys[i].swipe_up)
    assert(not ks.default.rows[2].keys[i].swipe_down)
  end
  assert(ks.xiaohe.name == ks.wanxiang_flypy.name and ks.qijian.name == ks.wanxiang_flypy_26keys.name)
  assert(ks.xiaohe.rows[2].keys[1].hint[1].text)
  for i = 1, 4 do assert(#ks.qijian.rows[i].keys == 7) end
  for _, id in ipairs({ "english", "wanxiang_english" }) do
    local en = ks[id]
    assert(en.ascii_mode and en.reset_ascii_mode)
    check_mode_key(id, "KeyboardPrevious")
  end
  -- The order and the shared key codes must match Wanxiang's 18jian/14jian xlit.
  local xlit = {
    [18] = "qwwrryuiipassffhjjlzxxvbbm",
    [14] = "qqeettuuooaaddggjjlzzccbbm"
  }
  for id, size in pairs({ wanxiang_18key = 18, wanxiang_14key = 14 }) do
    local source, target, n = "", "", 0
    local layout = ks[id]
    for i = 2, 4 do
      for _, k in ipairs(layout.rows[i].keys) do
        if k.click and k.click:match("^%l$") then
          n = n + 1
          source = source .. k.click .. (k.swipe_right or "")
          target = target .. k.click:rep(k.swipe_right and 2 or 1)
          if k.swipe_right then
            assert(k.swipe_left == k.click and k.label[1].text == (k.click .. " " .. k.swipe_right):upper())
          end
        end
      end
    end
    assert(n == size and source == "qwertyuiopasdfghjklzxcvbnm", id .. ": " .. n .. " keys, " .. source)
    assert(target == xlit[size], id .. ": incorrect xlit " .. target)
    check_mode_key(id, "Keyboard45Eng")
  end
  assert(ks.wanxiang_yoemin and ks.triple_pinyin_lssp)
  assert(ks.lssp_b1_dynamic.dynamic_mode)
  local bottom_keys = { "IMESwitch", "AltLeft", "SlideCursor", "AltRight", "WindowClipboard" }
  assert(t.preset_keys.SlideCursor.slide_cursor)
  local second, third = 0, 0
  for id, layout in pairs(ks) do
    if id:match("^lssp_two_b1_") then second = second + 1 end
    if id:match("^lssp_three_b1_") then third = third + 1 end
    assert(type(layout.rows) == "table" and #layout.rows > 0, id)
    local bottom = layout.rows[#layout.rows]
    assert(bottom.height == 0.09 and #bottom.keys == #bottom_keys, id .. ": missing bottom row")
    for i, action in ipairs(bottom_keys) do
      assert(bottom.keys[i].click == action, id .. ": expected " .. action)
      assert(bottom.keys[i].key_back_color == "0x00", id .. ": opaque bottom row")
    end
    if layout.dynamic_mode then
      assert(layout.dynamic_original == "lssp_b1_dynamic", id)
      assert(ks[layout.dynamic_original], id)
    end
    for i, row in ipairs(layout.rows) do
      for _, key in ipairs(row.keys) do
        assert(i == #layout.rows or key.click ~= "SlideCursor", id .. ": duplicate bottom row")
        if not key.spacer then
          assert(key.key_back_color and key.hilited_key_back_color, id .. ": missing keycap " .. tostring(key.click))
        end
        if key.dynamic and key.dynamic ~= ".original" then
          assert(ks[key.dynamic], id .. " -> " .. key.dynamic)
        end
      end
    end
  end
  assert(second == 15 and third == 225, second .. "/" .. third)
  assert(t.preset_keys.OpenLogcat.option == "com.bambooime/com.osfans.trime.ui.main.LogActivity")
  assert(t.preset_keys.BambooSymbol.text == "BambooSymbol")
  assert(t.preset_keys.BambooHandwriting.text == "Handwriting")
  assert(t.preset_keys.BambooAiPanel.text == "BambooAiPanel")
  assert(t.preset_keys.BambooKeyPanel.text == "BambooKeyPanel")
  walk(t, function(s)
    assert(not s:find("思无邪/", 1, true), s)
    assert(not s:match("ic@[%w_]+%-"), "legacy icon: " .. s)
  end)
  print(path .. ": " .. count(ks) .. " layouts, " .. second .. " second-code, " .. third .. " third-code, 2 palettes")
end

validate("themes/NekoCatppuccin.lua", 270)
validate("themes/NekoCatppuccinPad.lua", 295)
