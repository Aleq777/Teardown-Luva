
---@diagnostic disable : lowercase-global

---@enum Luva.Kinds
Luva.KindsEnum = {
    LuvaType = "luva_type", -- general description of class, struct etc
    Class = "class",
    Struct = "struct",
    Record = "record",
    Interface = "interface",
    Singleton = "singleton",

    StaticClass = "static_class", -- class without a prototype, constructor, destructor, operators and conversions

    Instance = "instance", -- instance of a class
    Field = "field", -- Field prop
    Accessor = "accessor", -- Accessor prop

    Expression = "expr", -- Any expression that generates something
    ReadOnlyExpr = "readonly_expr", -- readonly() function outcome (becomes field)
    RefExpr = "ref_expr", -- ref() function outcome (becomes field)
    NilableExpr = "nilable_expr", -- maybe() function outcome (becomes field)

    ConstExpr = "const_expr",

    ScalarLua = "scalar_lua" -- type()
}

do
    ---@class Luva.Lang.StrictKind
    ---@field private __Kinds Luva.Kinds[]
    local __strictKind
end


--- Checks, if expression `expr` is kind of `kind`
---@param expr any
---@param kind Luva.Kinds
---@return boolean
---@nodiscard
kindof = function (expr, kind)
    local t = type (expr)

    ---@cast expr Luva.Lang.StrictKind
    if t == "table" and expr.__Kinds then   ---@diagnostic disable-line : invisible
        local kinds = expr.__Kinds   ---@diagnostic disable-line : invisible
        return _LUVA.Utils.Has(kinds, kind)
    end

    return kind == "scalar_lua"
end

-- local _luva_type, _field = "luva_type", "field"

--[[
-- ---@type Luva.Kinds
---@enum Luva.KindsEnum
Luva.KindsEnum = {
    -- subKind -> kind
    ["class"] = _luva_type,
    ["struct"] = _luva_type,
    ["record"] = _luva_type,
    ["interface"] = _luva_type,
    ["singleton"] = _luva_type,

    ["readonly"] = _field,
    ["const"] = _field,
    ["ref"] = _field,
    ["accessor"] = _field,
    ["maybe"] = _field,

    ["instance"] = "instance",
    ["scalar_lua"] = "scalar_lua"
}
]]

--[[
---@type Luva.Kinds[]
local _luvaTypeKinds = { "class", "struct", "record", "interface", "singleton" }
---@type Luva.Kinds[]
local _luvaExprKinds = { "readonly_expr", "ref_expr", "nilable_expr" }

--- Returns the general kind of an expression
---@param expr any
---@return Luva.Kinds
---@nodiscard
kindof = function (expr)
    local t = type (expr)

    -- it's luva's something    
    if t == "table" and expr.__Kind then
        ---@cast expr Luva.Lang.StrictKind
        
        local kinds = expr.__Kind   ---@diagnostic disable-line : invisible

        if kinds["luva_type"] then
            return "luva_type"
        elseif kinds["instance"] then
            return "instance"
        elseif kinds["field"] then
            return "field"
        elseif kinds["expr"] then
            return "expr"
        elseif kinds[""]
        end
        
        if _LUVA.Utils.HasAnyOf(kinds, _luvaTypeKinds) then
            return "luva_type"
        elseif _LUVA.Utils.HasAnyOf(kinds, _luvaExprKinds) then
            return "expr"
        end
    end

    return "scalar_lua"

    -- if t == "string" and _LUVA.Utils.Has(_LUVA.Utils.KeysOf(Luva.KindsEnum), expr) then
    --     return Luva.KindsEnum[expr]
    -- elseif t ~= "table" or expr.__Kind == nil then
    --     return Luva.KindsEnum["scalar_lua"]
    -- end

    -- local subKind = subkindof (expr)
    -- return Luva.KindsEnum[subKind]
end

--- Returns the subkind of an expression
---@param expr any
---@return Luva.KindsEnum
---@nodiscard
subkindof = function (expr)
    local t = type (expr)

    -- scalar
    if t ~= "table" or expr.__Kind == nil then
        return Luva.KindsEnum["scalar_lua"]
    end

    -- Luva's
    return expr.__Kind
end]]