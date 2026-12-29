-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 對外的全域表 Pherkad：只放 API 與版本常數，內部模組掛在命名空間上、不公開。
--
-- Important: 本檔在 toc 中必須排最後。全域表存在表示前面的檔都已輪到執行，不代表都沒有出錯。

---@type string, PherkadPrivate
local _, private = ...

---@class PherkadGlobal
---@field API table 所有對外函式
---@field VERSION string 插件版本字串
---@field API_VERSION integer 對外 API 的版本序號
---@field API_COMPATIBLE_SINCE integer 目前仍相容的最舊序號
Pherkad = {}
Pherkad.VERSION = private.VERSION
Pherkad.API_VERSION = private.API_VERSION
Pherkad.API_COMPATIBLE_SINCE = private.API_COMPATIBLE_SINCE
Pherkad.API = {}
