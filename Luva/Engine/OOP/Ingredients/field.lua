
---@diagnostic disable : lowercase-global

do
    ---@generic T
    ---@class Luva.Lang.Field : Luva.Lang.StrictKind
    ---@field public Type Luva.MixedType
    ---@field public Value T|nil Default or current value (depends on context). Nil value depends on: is initialised, .IsNilable
    ---@field public IsNilable Luva.Tag Can Value be nil?
    ---@field public IsByRef Luva.Tag Should Luva copy and access this as an reference? (defaultly, Luva uses values)
    ---@field public IsReadOnly Luva.Tag Is read-only? Read-only lets you change value from `nil` to any (not nil). It is by then immutable
    local __field
end



--- Create a field without default value.
--- It needs to have provided type. <br />
---@param _type Luva.MixedType
---@return Luva.Lang.Field<Luva.Dynamic>
---@nodiscard
field = function (_type)
    if kindof (_type, "field") then
        error ("Tried to redefine a field with field (???)")
    end

    return _LUVA._ParseGeneralProp(_type)
end

---@alias Luva.Lang.FieldOneSetter table<"IsByRef"|"IsNilable"|"IsReadonly", true>

--- Makes a modification possible
---@param _field Luva.Lang.Field
---@param setter Luva.Lang.FieldOneSetter
_LUVA._ModifyProp = function (_field, setter)
    _LUVA.Utils.SafeInjectRef(_field, setter)
end

--- Generates a general prop
---@param _type Luva.MixedType
---@return Luva.Lang.Field<any>
---@nodiscard
_LUVA._ParseGeneralProp = function (_type)
    return {
        __Kinds = { "field" },
        Type = _type,
        Value = nil,
        IsByRef = nil,
        IsNilable = nil,
        IsReadOnly = nil
    } --[[@as Luva.Lang.Field]]
end

--- Parses the provided default value to become a field
---@param defaultValue Luva.Dynamic
---@return Luva.Lang.Field<Luva.Dynamic>
_LUVA._ParseField = function (defaultValue)
    local result = _LUVA._ParseGeneralProp(typeof (defaultValue))
    result.Value = defaultValue

    return result
end

--- Parses a provided function to become a method
---@generic T : Luva.Object
---@param method Luva.Lang.Method<T>
---@return Luva.Lang.Field<Luva.Lang.Method<T>>
---@nodiscard
_LUVA._ParseMethod = function (method)
    local result = _LUVA._ParseField(method)
    result.IsReadOnly = true

    return result
end


--- Changes the field to become nilable
---@param _field Luva.Lang.Field<any>
_LUVA._ParseAsNilable = function (_field)
    if _field.IsReadOnly then
        error ("Field cannot be nilable and read-only at once!")
    end

    table.insert(_field.__Kinds, "nilable_expr")    ---@diagnostic disable-line : invisible
    _field.IsNilable = true
end

--- Changes the field to become read-only
---@param _field Luva.Lang.Field<any>
_LUVA._ParseAsReadOnly = function (_field)
    if _field.IsNilable then
        error ("Field cannot be nilable and read-only at once!")
    end

    table.insert(_field.__Kinds, "readonly_expr")   ---@diagnostic disable-line : invisible
    _field.IsReadOnly = true
end

--- Changes the field to become reference
---@param _field Luva.Lang.Field<any>
_LUVA._ParseAsRef = function (_field)
    table.insert(_field.__Kinds, "ref_expr")    ---@diagnostic disable-line : invisible
    _field.IsByRef = true
end