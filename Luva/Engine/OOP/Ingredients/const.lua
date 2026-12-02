
---@diagnostic disable : lowercase-global



--- Create a constant field
---@generic T : Luva.Dynamic
---@param value T cannot be nil
---@return Luva.Lang.Field<T>
---@nodiscard
const = function (value)

    if kindof (value, "field") then
        error ("Constants can be only defined with a type!")
    end

    local result = _LUVA._ParseField(value)
    _LUVA._ParseAsReadOnly(result)
    return result
end