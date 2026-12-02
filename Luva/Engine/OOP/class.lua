

---@diagnostic disable : lowercase-global


---@alias Luva.Lang.PropNames "prototype"|"default"|"constructor"|"destructor"|"static"|"const"|"template"|"extends"|"implements"|"static_assert"
---@alias Luva.Lang.PropFuncNames "AddConstant"|"AddField"|"AddMethod"|"AddAccessor"

do
    ---@generic TInstance : Luva.Object
    ---@class Luva.Lang.ClassBuilder : metatable
    ---@field public prototype Luva.Lang.PrototypeBuilder|nil
    ---@field public default fun(self: TInstance)|nil
    ---@field public constructor fun(setPrototype: fun(obj: TInstance), ...: any[])|nil
    ---@field public destructor nil|fun(self: TInstance)
    ---@field public static table<string, Luva.Dynamic>|nil
    ---@field public extends Luva.Type|nil
    -- ---@field public template fun(...: Luva.MixedType)|nil
    -- ---@field public implements Luva.Interface[]|nil
    local __classBuilder
end


local instanceSigns = { "prototype", "constructor", "destructor", "extends", "implements" }



--- Creates a class
---@param classBuilder Luva.Lang.ClassBuilder
---@return Luva.Type|Luva.StaticType
---@nodiscard
class = function (classBuilder)
    local resultClass

    if _LUVA.Utils.HasAnyOf(_LUVA.Utils.KeysOf(classBuilder), instanceSigns) then
        resultClass = _LUVA.OOP.CreateType("class", classBuilder)
    else
        resultClass = _LUVA.OOP.CreateStaticType(classBuilder)
    end

    return resultClass
end