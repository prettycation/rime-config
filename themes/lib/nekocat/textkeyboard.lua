-- ========================================================================
-- 预设键盘布局 (TextKeyboard)
-- ========================================================================

---@type { [string]: TextKeyboard }
local tk = {
  default               = safe_require("nekocat.layouts.47keys"),
  calculator            = safe_require("nekocat.layouts.calculator"),
  editor                = safe_require("nekocat.layouts.editor"),
  number                = safe_require("nekocat.layouts.number"),
  settings              = safe_require("nekocat.layouts.settings"),
  wanxiang_pro          = safe_require("nekocat.layouts.47keys"),
  wanxiang_flypy        = safe_require("nekocat.layouts.47keys_hint_flypy"),
  wanxiang_flypy_26keys = safe_require("nekocat.layouts.35keys_nonum_hint_flypy"),
  wanxiang_flypy_18keys = safe_require("nekocat.layouts.37keys_hint_flypy"),
  wanxiang_flypy_14keys = safe_require("nekocat.layouts.35keys_hint_flypy"),
  wanxiang_tiger        = safe_require("nekocat.layouts.47keys_hint_tiger"),
  wanxiang_l17keys      = safe_require("nekocat.layouts.36keys_hint"),
  wanxiang_t9           = safe_require("nekocat.layouts.17keys"),
  triple_pinyin_lssp    = safe_require("nekocat.layouts.38keys3x5b1_hint"),
  wanxiang_yoemin       = safe_require("nekocat.layouts.38keys3x5b1_hint"),
  lssp_b1_dynamic       = safe_require("nekocat.layouts.38keys3x5b1_hint_dynamic_first"),
  t9_number             = merge(safe_require("nekocat.layouts.number"), keyboard { ascii_mode = true })
}

-- 苍竹功能面板按布局 ID 切换，与当前 Rime 方案名无关。
tk.qijian = tk.wanxiang_flypy_26keys
tk.xiaohe = tk.wanxiang_flypy

-- 省去数字行，Q 到 P 下滑输入 1 到 0。另建行表，避免深合并留下多余的行。
local nodigit = merge(tk.default, keyboard { name = "26 键（无数字行）" })
nodigit.rows = {}
for i = 2, #tk.default.rows do
  nodigit.rows[i - 1] = tk.default.rows[i]
end
local digits = {}
for i = 1, 10 do
  local digit = tostring(i % 10)
  digits[i] = key { swipe_down = digit, hint = { { text = digit } } }
end
nodigit.rows[1] = merge(nodigit.rows[1], row { keys = digits })
tk.wanxiang_26nodigit = nodigit

-- 未开启自动改写转写时也能输入双字母键的右侧字母。点按保留原生合键编码。
local function paired_layout(base)
  local rows = {}
  for i = 2, 4 do
    local keys = {}
    for j, k in ipairs(base.rows[i].keys) do
      local label = k.label and k.label[1] and k.label[1].text
      if type(label) == "string" and label:match("^%u %u$") then
        keys[j] = key { swipe_left = k.click, swipe_right = label:sub(3):lower() }
      end
    end
    rows[i] = row { keys = keys }
  end
  return merge(base, keyboard { rows = rows })
end
tk.wanxiang_18key = paired_layout(tk.wanxiang_flypy_18keys)
tk.wanxiang_14key = paired_layout(tk.wanxiang_flypy_14keys)

-- 功能面板和底栏都进入英文模式，单击中英键回到来源键盘，长按仍打开面板。
tk.wanxiang_english = merge(tk.default, keyboard {
  name = "万象英文", ascii_mode = true, reset_ascii_mode = true,
  rows = { [5] = { keys = { [6] = key { click = "KeyboardPrevious" } } } }
})
tk.english = tk.wanxiang_english

-- 编辑和计算器的普通键未单独配色。沿用主键键帽，保留功能键和透明底栏。
local main = safe_require("nekocat.colors._key_colors").mainkey
for _, layout in ipairs({ tk.editor, tk.calculator }) do
  for _, row in ipairs(layout.rows) do
    for _, k in ipairs(row.keys) do
      if not k.spacer and not k.key_back_color then
        k.key_back_color = main.key_back_color
        k.hilited_key_back_color = main.hilited_key_back_color
        k.key_symbol_color = main.key_symbol_color
      end
    end
  end
end

-- 李氏三拼 3x5b1 动态第二码: 15 个键盘由工厂模块数据驱动生成
local lssp_two_b1 = safe_require("nekocat.layouts.38keys3x5b1_hint_dynamic_second")
for k, v in pairs(lssp_two_b1) do
  tk[k] = v
end

-- 李氏三拼 3x5b1 动态第三码由工厂模块数据驱动生成
local third_b1 = safe_require("nekocat.layouts.38keys3x5b1_hint_dynamic_third")
for k, v in pairs(third_b1) do
  tk[k] = v
end

return tk
