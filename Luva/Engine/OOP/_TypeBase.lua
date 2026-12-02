
_LUVA.OOP = { }

--- Fills the class/prototype with fields and accessors
---@overload fun(prototype: Luva.Lang.ClassPrototype, builder: table<Luva.Lang.Identifier, any>)
---@param _type Luva.StaticType
---@param builder table<Luva.Lang.Identifier, any>
function _LUVA.OOP.FieldsFill(_type, builder)
    local fields, accessors = _type.__Fields, _type.__Accessors ---@diagnostic disable-line : invisible

    for identifier, content in pairs(builder) do

        if kindof (content, "accessor") then
            accessors[identifier] = content
        elseif kindof (content, "field") then
            fields[identifier] = content
        elseif type (content) == "function" then
            fields[identifier] = _LUVA._ParseMethod(content)
        else
            fields[identifier] = _LUVA._ParseField(content)
        end

    end
end


---@param _field Luva.Lang.Field
---@param value any
function _LUVA.OOP.CheckIsGetLegal(_field, value)
    if value == nil and (_field.IsReadOnly or not _field.IsNilable) then
        error ("Tried refering to an not-initialised non-nilable field", 3)
    end
end


local ERR_UNDEFINED_FIELD = "Tried to access undefined field"
---@param index any
function _LUVA.OOP.UndefinedField(index)
    error (ERR_UNDEFINED_FIELD .. ": " .. tostring(index), 3)
end




local ERR_ASSIGNED_NIL = "Tried to assign nil (remove property). Use \"maybe(-type-)\" instead. If the error persists, ensure that you have imported \"maybe\" correctly."
local ERR_TRIED_MODIFY_CONSTANT= "Tried to modify a constant or read-only value"
---@param isValueNil boolean
---@param _field Luva.Lang.Field
---@param value any
---@param currentValue any
function _LUVA.OOP.SecureFieldSet(isValueNil, _field, value, currentValue)
    if isValueNil and not _field.IsNilable then
        error (ERR_ASSIGNED_NIL)
    elseif _field.IsReadOnly and (currentValue or _field.Value) ~= nil then
        error (ERR_TRIED_MODIFY_CONSTANT)
    end

    _LUVA.AssureType(value, _field.Type, 4, _field.IsNilable)
end


local ERR_NO_GET_OR_SET = "This accessor doesn't have a defined get or set method (it's read-only or write only)"
---@param _accessor Luva.Lang.Accessor
---@param obj table
---@param accName "get"|"set"
---@param value any
function _LUVA.OOP.RunAccessorGeneral(_accessor, obj, accName, value)
    if not _accessor[accName] then
        error (ERR_NO_GET_OR_SET)
    end

    return _accessor[accName](obj, value)
end


---@param metatableName "StaticClass"|"InstanceClass"
---@param builder Luva.Lang.ClassBuilder
function _LUVA.OOP.CreateTypeBase(metatableName, builder)

    local resultType = {
        __Kinds = { "luva_type" },
        __Fields = { },
        __Accessors = { }
    }

    local static = builder.static
    if static then
        _LUVA.OOP.FieldsFill(resultType, static)
    end

    setmetatable(resultType, _LUVA.OOP.Metatables[metatableName])

    return resultType
end