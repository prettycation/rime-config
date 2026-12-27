-- SPDX-License-Identifier: GPL-3.0-or-later
-- 保留配色 ID，兼容已有明暗模式设置。
local gray = safe_require("nekocat.colors.gray")
return {
  scheme("default", gray.light),
  scheme("default_dark", gray.dark)
}
