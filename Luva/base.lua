
---@diagnostic disable : lowercase-global
---@diagnostic disable : exp-in-action

---@alias Luva.Path string Path to the file in Simple Notation: `FolderA.FolderB.LuaFile` (instead of slash `/`, use dot `.`, do not include `.lua` file extension)
---@alias Luva.Lang.Identifier string Name for fields etc

---@alias Luva.Dynamic boolean|string|number|integer|table|function|metatable Not nil
---@alias Luva.MixedType Luva.Type|type scalar or Luva type

---@generic T : Luva.Object
---@alias Luva.Lang.Method fun(self: T, ...: any[]): any

---@alias Luva.Tag true|nil

---@alias Luva.Lang.Config.ImportingEnum
---| "luva" # Uses `dofile` with simple module saving
---| "teardown" # Similar to luva, but it searches for mod location

---@alias Luva.Lang.Config.Teardown.FetchMethodEnum
---| "distinct_file" # Filename that exists only in your mod (in case you don't know nor don't want to use mod ID)
---| "mod_id" # Steam workshop mod's ID


if setmetatable == nil or getmetatable == nil or dofile == nil then
    error ("Luva framework environmental requirements haven't met: metatables, dofile")
end

if _VERSION ~= "Lua 5.1" then
    error ("Invalid Lua version - for Teardown API required is Lua 5.1. Change it in your editor/IDE!")
end

--- Luva's usable module
Luva = { }

--- Luva engine ingredients
_LUVA = {
    ---@type table<Luva.Lang.Identifier, string>
    ---@package
    Modules = { },

    ---@type string[]
    Modes = { },
}





---@diagnostic disable : undefined-global
---@param teardown table
---@param prefix string
local function _TD_searchForModId(teardown, prefix)
    for _, v in pairs(ListKeys(prefix)) do
        if HasFile("RAW:" .. GetString(prefix .. '.' .. v .. ".path") .. teardown.DistinctFileName) then
            teardown.ModID = v
            return
        end
    end

    error ("Mod has not been found!", 3)
end
---@diagnostic enable : undefined-global






import "Luva.Config"


local teardown = LuvaConfig.Environments.Teardown
local fetchMethod = teardown.FetchMethod
local prefix = "mods.available"

if fetchMethod == "distinct_file" then
    _TD_searchForModId(teardown, prefix)
elseif fetchMethod == "mod_id" then
    teardown.ModID = "steam-" .. teardown.ModID
end

---@diagnostic disable-next-line : undefined-global
local _importPrefix = GetString(prefix .. teardown.ModID .. ".path")


--- Imports the file with module saving.
--- It won't re-import already imported file.
--- Only imports globals, no locals (nor `return`).
--- If you want to re-import or import locals, use `dofile`.
---@param path Luva.Path Full path in `FolderA.folderB.luaFile` format, without `.lua` extension
import = function (path)
    local newPath = _importPrefix .. path

    if _LUVA.Modules[newPath] then
        return
    end

    _LUVA.Modules[newPath] = true

    newPath = newPath:gsub("%.", "/") .. ".lua"

    local success = pcall(dofile, newPath)

    if not success then
        local debugPath = teardown.LocalFilePath .. '/'
        local finalPath = debugPath .. path:gsub("%.", "/") .. ".lua"
        if _LUVA.Modules[finalPath] then
            return
        end

        _LUVA.Modules[finalPath] = true
        dofile (finalPath)
    end
end