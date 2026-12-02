
---@diagnostic disable : lowercase-global


do
    ---@class Luva.Lang.ClassPrototype
    ---@field public __PrototypeMetatable Luva.Lang.PseudoMetatable
    ---@field public __Fields table<Luva.Lang.Identifier, Luva.Lang.Field<any>>
    ---@field public __Accessors table<Luva.Lang.Identifier, Luva.Lang.Accessor<Luva.Object>>
    local __prototype
end

-- local ERR_NO_FIELD_FOUND_PROTOTYPE = "Haven't found a field corresponding to GetByIdentifier's argument"



---@param classPrototype Luva.Lang.ClassPrototype
---@param prototypeBuilder table<Luva.Lang.Identifier, any>
function _LUVA._SetupPrototype(classPrototype, prototypeBuilder)
    _LUVA.OOP.FieldsFill(classPrototype, prototypeBuilder)
end