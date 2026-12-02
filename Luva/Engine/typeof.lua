
---@diagnostic disable : lowercase-global



--- Returns the reference to the
--- type of `expr` or just string for scalar Lua types. <br />
---@param expr any
---@return Luva.MixedType type # In case of scalars, returns the string of type
---@see type
---@nodiscard
typeof = function (expr)
    local t = type (expr)

    if t ~= "table" then
        return t
    end

    if not expr.__Kinds or not _LUVA.Utils.Has(expr.__Kinds, "instance") then
        return "table"
    end

    return expr.__Type
end