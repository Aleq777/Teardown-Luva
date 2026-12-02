
---@diagnostic disable : lowercase-global


--- Lets you create a field that can be `nil`
---@param _type Luva.MixedType Cannot be empty nor a ready-value
---@return Luva.Lang.Field
---@nodiscard
---@overload fun<T>(_field: Luva.Lang.Field<T>): Luva.Lang.Field<T>
maybe = function (_type)

    if kindof (_type, "field") then
        ---@diagnostic disable-next-line : cast-type-mismatch
        ---@cast _type Luva.Lang.Field

        if _type.IsReadOnly then
            error ("Nilable cannot be read-only!")
        end

        _LUVA._ModifyProp(_type, { IsNilable = true })
        return _type
    elseif not _LUVA.Utils.IsType(_type) then
        error ("Should be type", 2)
    end

    local result = _LUVA._ParseGeneralProp(_type)
    _LUVA._ParseAsNilable(result)
    return result
end