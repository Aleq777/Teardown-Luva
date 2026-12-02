

local ERR_INJECTION_FAILED_DUPLICATE = "Failed to inject: duplicate fields (SafeInject)"



---@param obj table
---@param components table
---@param action fun(k: any, v: any)
local function _injectRef(obj, components, action)
    for k, v in pairs(components) do
        if obj[k] ~= nil then
            action(k, v)
        else
            obj[k] = v
        end
    end
end


_LUVA.Utils = {
    --- Deep copy of the object
    ---@param obj any
    ---@return any obj Copy
    ---@nodiscard
    Copy = function (obj)
        if type (obj) ~= "table" then
            return obj
        end

        local result = { }

        for k, v in pairs(obj) do
            result[k] = _LUVA.Utils.Copy(v)
        end

        return result
    end,


    --- Injects `components` into `obj` (by reference!)
    --- When same identifiers occur:
    --- throws an error
    ---@param obj table Base object to inject to (reference)
    ---@param components table Components to inject (reference)
    SafeInjectRef = function (obj, components)
        _injectRef(obj, components, function (k, v)
            error(ERR_INJECTION_FAILED_DUPLICATE, 4)
        end)
    end,

    --- Injects `components` into `obj` (by reference!)
    --- When same identifiers occur:
    --- skips the `components`'s one
    ---@param obj table Base object to inject to (reference)
    ---@param components table Components to inject (reference)
    SoftInjectRef = function (obj, components)
        _injectRef(obj, components, function (k, v) end)
    end,

    --- Injects `components` into `obj` (by reference!)
    --- When same identifiers occur:
    --- overrides `obj`'s field by `components` field
    ---@param obj table Base object to inject to (reference)
    ---@param components table Components to inject (reference)
    InjectOverrideRef = function (obj, components)
        _injectRef(obj, components, function (k, v)
            obj[k] = v
        end)
    end,

    --- Injects all properties from `properties` table by `rawset`
    ---@param obj table
    ---@param properties table
    RawInjectProperties = function (obj, properties)
        for k, v in pairs(properties) do
            rawset(obj, k, v)
        end
    end,

    --- Does table `tab` have `value` (value)?
    ---@param tab table
    ---@param value any
    ---@return boolean
    ---@nodiscard
    Has = function (tab, value)
        for _, v in pairs(tab) do
            if v == value then
                return true
            end
        end

        return false
    end,

    --- Does table `tab` have any value of `values` table?
    ---@param tab table
    ---@param values table
    ---@return boolean
    ---@nodiscard
    HasAnyOf = function (tab, values)
        for _, tabItem in pairs(tab) do
            if _LUVA.Utils.Has(values, tabItem) then
                return true
            end
        end

        return false
    end,

    --- Returns the keys in the `tab` table
    ---@generic T
    ---@param tab table<T, Luva.Dynamic>
    ---@return T[]
    ---@nodiscard
    KeysOf = function (tab)
        local result = { }

        for key, _ in pairs(tab) do
            table.insert(result, key)
        end

        return result
    end,

    ---Compares `objA` and `objB` by values
    ---@param objA any
    ---@param objB any
    ---@param ignoreFunctions boolean|nil `Default: false` It won't check functions (they may have different reference)
    ---@return boolean
    ---@nodiscard
    IsSameByValue = function (objA, objB, ignoreFunctions)
        local t = type (objA)

        if t ~= type (objB) then
            return false
        end

        if ignoreFunctions and t == "function" then
            return true
        end

        if t ~= "table" then
            return objA == objB
        end

        local checkedIndexes = { }

        for k, v in pairs(objA) do
            local same = _LUVA.Utils.IsSameByValue(v, objB[k], ignoreFunctions)

            if not same then
                return false
            end

            table.insert(checkedIndexes, k)
        end

        for k, _ in pairs(objB) do
            if not _LUVA.Utils.Has(checkedIndexes, k) then
                return false
            end
        end

        return true
    end,

    --- Iterates through Luva.Object
    ---@param obj Luva.Object
    ---@param func fun(index: string, value: any)
    Entries = function (obj, func)
        for identifier, _accessor in pairs(obj.__Type.__Prototype.__Accessors) do  ---@diagnostic disable-line : invisible
            func(identifier, _accessor.get(obj))
        end

        for identifier, _field in pairs(obj.__FieldValues) do    ---@diagnostic disable-line : invisible
            func(identifier, _field)
        end
    end,

    --- Checks if `expr` is Lua scalar type <br />
    ---@param expr any
    ---@return boolean
    ---@nodiscard
    ---@see type
    IsScalar = function (expr)
        return type (typeof (expr)) == "string"
        -- return not _LUVA.Utils.IsLuvaObject(expr)
    end,

    --- Checks if `expr` is Luva.Object
    ---@param expr any
    ---@return boolean
    ---@nodiscard
    ---@see Luva.Object
    IsLuvaObject = function (expr)
        return not _LUVA.Utils.IsScalar(expr)
        -- local t = type (expr)

        -- if type (t) == "table" and expr.__Type then
        --     return true
        -- end

        -- return false
    end,

    --- Checks, if `expr` is a scalar type
    ---@param expr any
    ---@return boolean isType
    ---@nodiscard
    IsScalarType = function (expr)
        return type (expr) == "string" and _LUVA.Utils.Has(_LUVA.Utils.ScalarLuaTypes, expr)
    end,

    --- Checks, if `expr` is a Luva.Type
    ---@param expr any
    ---@return boolean isType
    ---@nodiscard
    IsLuvaType = function (expr)
        return type (expr) == "table" and expr.__Type == Luva.Type
    end,

    --- Checks, if the provided `expr` is Luva.Type or type. <br />
    ---@param expr any
    ---@return boolean isType
    ---@nodiscard
    ---@see _LUVA.Utils.IsInstance Inverse of this function
    IsType = function (expr)
        return _LUVA.Utils.IsLuvaType(expr) or _LUVA.Utils.IsScalarType(expr)
    end,

    --- Checkes, if the provided `expr` is a clean value and not a type-representative. <br />
    ---@param expr any
    ---@return boolean isInstance
    ---@nodiscard
    ---@see _LUVA.Utils.IsType Inverse of this function
    IsInstance = function (expr)
        return kindof (expr, "instance")
    end,

    --[[
    --- Returns type (any-style) as a strict type (Luva.Type or type-string)
    ---@param _type any
    ---@return Luva.Type|type
    ---@nodiscard
    ParseType = function (_type)
        --- type of type
        local t = type (_type)

        -- more like "type"
        if t == "string" then
            return _type
        end
        -- its table

        return match (_type, {
            [table] = "table",
            [string] = "string",
            default = (function ()
                local k = kindof (kindof (_type))

                if k == "luva_type" then
                    ---@cast _type Luva.Type
                    return _type
                end

                return "table"
            end)()
        } --]]--[[@as Luva.Lang.MatchingBaseBuilder)
    end,
    ]]
    MetamethodsNames = {
        "__add",
        "__sub",
        "__mul",
        "__div",
        "__unm",
        "__mod",
        "__pow",
        "__eq",
        "__lt",
        "__le",
        "__concat",
        "__len",
        "__index",
        "__newindex",
        "__call",
    },

    --- Index names, that cannot be used (they are a part of Luva). Use rawset, rawget and raweq instead.
    ProhibitedIndexes = {
        "__Constants",
        "__Fields",
        "__Methods",
        "__Accessors",
        "__Generics",
        "__Metatable",
        "__AddConstant",
        "__AddField",
        "__AddMethod",
        "__AddAccessor",
        "__SetConstants",
        "__SetFields",
        "__SetMethods",
        "__SetAccessors",
        "__SetGenerics",
        "__Type"
    },

    --- Scalars used in Luva
    ---@type type[]
    ScalarLuaTypes = {
        "nil",
        "number",
        "string",
        "boolean",
        "table",
        "function"
    }
}