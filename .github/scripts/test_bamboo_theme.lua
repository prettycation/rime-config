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
  assert(#t.style.fonts.font_list == 6)
  assert(t.style.fonts.candidate_label_size == 15)
  local schemes = t.preset_color_schemes
  assert(#schemes == 2)
  assert(schemes[1].id == "default" and schemes[2].id == "default_dark")
  assert(schemes[1].colors.name == "灰白" and schemes[2].colors.name == "灰黑")
  for _, sc in ipairs(schemes) do
    local colors = sc.colors
    assert(colors.light_scheme == "default" and colors.dark_scheme == "default_dark")
    for k, v in pairs(colors) do
      assert(type(v) == "string")
      if k ~= "name" and k ~= "light_scheme" and k ~= "dark_scheme" then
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
  assert(ks.default.rows[5].keys[6].long_click == "BambooKeyPanel")
  for _, button in ipairs(t.tool_bar.buttons) do
    assert(button.action ~= "BambooSymbol")
  end
  assert(ks.wanxiang_pro and ks.wanxiang_english and ks.wanxiang_flypy)
  assert(ks.wanxiang_yoemin and ks.triple_pinyin_lssp)
  assert(ks.lssp_b1_dynamic.dynamic_mode)
  local second, third = 0, 0
  for id, layout in pairs(ks) do
    if id:match("^lssp_two_b1_") then second = second + 1 end
    if id:match("^lssp_three_b1_") then third = third + 1 end
    assert(type(layout.rows) == "table" and #layout.rows > 0, id)
    if layout.dynamic_mode then
      assert(layout.dynamic_original == "lssp_b1_dynamic", id)
      assert(ks[layout.dynamic_original], id)
    end
    for _, row in ipairs(layout.rows) do
      for _, key in ipairs(row.keys) do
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
    assert(not s:match("%.9%.png$"), s)
  end)
  print(path .. ": " .. count(ks) .. " layouts, " .. second .. " second-code, " .. third .. " third-code, 2 palettes")
end

validate("themes/NekoCatppuccin.lua", 300)
validate("themes/NekoCatppuccinPad.lua", 295)
