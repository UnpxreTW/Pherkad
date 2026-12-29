-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 插件命名空間：版本常數。

---@class PherkadPrivate 跨檔共用的命名空間，各檔把自己的模組掛在這張表上

---@type string, PherkadPrivate
local addonName, private = ...

---@type string
private.addonName = addonName
---@type string
---插件版本字串，顯示與除錯用。
private.VERSION = "0.0.1"
---@type integer
---對外 API 的版本序號。第一次發佈時定為 1，之後 API 每次有變動就加一；0 表示尚未發佈。
private.API_VERSION = 0
---@type integer
---目前仍相容的最舊 API 版本序號；只有不相容的變更才調高，改成當時的 API_VERSION。
private.API_COMPATIBLE_SINCE = 0
