
---@class Luva.Object : Luva.Lang.StrictKind
---@field private __Type Luva.Type
---@field private __FieldValues table<Luva.Lang.Identifier, any>
---@field public Equals fun(self: Luva.Object, v: any): boolean Check by value
---@field public ToString fun(self: Luva.Object): string
---@operator call(table): Luva.Object
Luva.Object = { }



--- Creates an instance from `_class`. No constructor yet
---@param _class Luva.Type
---@return Luva.Object rawInstance
---@nodiscard
function _LUVA.OOP.CreateInstance(_class)
    if _class == Luva.Type then
        error ("Tried to secure an instance with Luva.Type. Change the type or use 'SecureType' function!", 2)
    end

    ---@type Luva.Object
    local instance = {  ---@diagnostic disable-line : missing-fields
        __Kinds = { "instance" },
        __Type = _class,
        __FieldValues = { },
    }--[[@as Luva.Object]]

    setmetatable(instance, _class.__Prototype.__PrototypeMetatable) ---@diagnostic disable-line : invisible

    return instance
end

