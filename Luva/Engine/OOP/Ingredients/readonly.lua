
---@diagnostic disable : lowercase-global

--- Assign field in a custom type as a read-only. <br />
---@param _type Luva.MixedType Cannot be empty nor a ready-value
---@return Luva.Lang.Field
---@nodiscard
---@overload fun<T>(_field: Luva.Lang.Field<T>): Luva.Lang.Field<T>
readonly = function (_type)
    if kindof (_type, "field") then
        ---@diagnostic disable-next-line : cast-type-mismatch
        ---@cast _type Luva.Lang.Field

        if _type.IsNilable then
            error ("Read-only cannot be nilable!")
        end

        _LUVA._ModifyProp(_type, { IsReadOnly = true })
        return _type
    elseif not _LUVA.Utils.IsType(_type) then
        error ("Readonlys can have only types as an argument, not nil nor value!", 2)
    end

    local result = _LUVA._ParseGeneralProp(_type)
    _LUVA._ParseAsReadOnly(result)
    return result
end