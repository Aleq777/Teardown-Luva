

do
    
    ---@class Luva.StaticType : Luva.Lang.StrictKind
    ---@field protected __Fields table<Luva.Lang.Identifier, Luva.Lang.Field<any>>
    ---@field protected __Accessors table<Luva.Lang.Identifier, Luva.Lang.Accessor<any>>
    local __staticClass
end



do
    ---@class Luva.Lang.Generic
    ---@field private __Requirement fun(T: Luva.MixedType): boolean
    local __generic

    ---@alias Luva.Lang.Template table<Luva.Lang.Identifier, Luva.Lang.Generic>

    ---@class Luva.Lang.TemplateClass : Luva.Lang.StrictKind
    ---@field private __GeneratedClasses table<Luva.MixedType[], Luva.Type>
    ---@field private __Template Luva.Lang.Template
    ---@field private __Class Luva.Type
    local __templateClass
end








---@type table<string, metatable>
_LUVA.OOP.Metatables = { }


_LUVA.OOP.Metatables.TemplateClass = {
        --[[
        ---@param self Luva.TemplateClass
        ---@param index Luva.Type|Luva.Type[]
        ---@return Luva.Type
        ---@nodiscard
        __index = function (self, index)
            local templ = self.__Template   ---@diagnostic disable-line : invisible
            ---@type Luva.Type[]
            local filledTemplate = { }

            if #templ == 1 then -- only 1 generic type, accept template[T] and template[{T}]
                -- if array
                if kindof (index) == "lua" then
                    index = index[1]
                end

                ---@cast index -Luva.Type[]
                table.insert(filledTemplate, index)
            else -- many generic types, accept only template[{...}]
                -- array
                if kindof (index) == "lua" then
                    for _, v in ipairs(index) do
                        table.insert(filledTemplate, v)
                    end
                else -- single type - error
                    error (ERR_TEMPLATE_NOT_ENOUGH_TYPES)
                end
            end

            -- search for existing
            local generatedClasses = self.__GeneratedClasses    ---@diagnostic disable-line : invisible
            for existingTemplate, existingType in pairs(generatedClasses) do
                if _LUVA.Utils.IsSameByValue(existingTemplate, filledTemplate) then
                    return existingType
                end
            end

            -- generate a new type
            local generatedClass = _LUVA._GenerateFromTemplate(self, "class", filledTemplate)
            generatedClasses[filledTemplate] = generatedClass

            return generatedClass
        end
        ]]
}



---@param _type Luva.Type
---@param index Luva.Dynamic
---@return any
---@nodiscard
local function _secureGetFromType(_type, index)
    local _field = _type.__Fields[index]  ---@diagnostic disable-line : invisible
    if _field then
        ---@cast _field Luva.Lang.Field
        local v = _field.Value

        _LUVA.OOP.CheckIsGetLegal(_field, v)

        return v
    end

    ---@type Luva.Lang.Accessor
    local _accessor = _type.__Accessors[index]   ---@diagnostic disable-line : invisible
    if _accessor then
        return _LUVA.OOP.RunAccessorGeneral(_accessor, _type, "get")
    end

    _LUVA.OOP.UndefinedField(index)
end


---@param _type Luva.Type
---@param index Luva.Dynamic
---@param value any
local function _secureSetInType(_type, index, value)

    local isValueNil = value == nil

    ---@type Luva.Lang.Field
    local _field = _type.__Fields[index]   ---@diagnostic disable-line : invisible

    if _field then
        _LUVA.OOP.SecureFieldSet(isValueNil, _field, value)

        _field.Value = value
        return
    end

    local _accessor = _type.__Accessors[index]   ---@diagnostic disable-line : invisible
    if _accessor then
        _LUVA.OOP.RunAccessorGeneral(_accessor, _type, "set", value)
        return
    end

    _LUVA.OOP.UndefinedField(index)
end


_LUVA.OOP.Metatables.StaticClass = {
    ---@param self Luva.Type
    ---@param index Luva.Dynamic
    ---@return any
    __index = function (self, index)
        return _secureGetFromType(self, index)
    end,

    ---@param self Luva.Type
    ---@param index Luva.Dynamic
    ---@param value any
    __newindex = function (self, index, value)
        _secureSetInType(self, index, value)
    end
}

_LUVA.OOP.Metatables.InstanceClass = {
    __index = _LUVA.OOP.Metatables.StaticClass.__index,
    __newindex = _LUVA.OOP.Metatables.StaticClass.__newindex,

    ---@param self Luva.Type
    ---@param ... any[]
    ---@return Luva.Object
    __call = function (self, ...)
        local argsCount = select ("#", ...)
        local instance = nil

        if argsCount == 0 then
            instance = self.__Constructors.DefaultConstructor(self) ---@diagnostic disable-line : invisible
        else
            instance = self.__Constructors.CustomConstructor(self, ...)  ---@diagnostic disable-line : invisible
        end

        return instance
    end,
}


--- Creates a static type
---@param builder Luva.Lang.ClassBuilder
---@return Luva.StaticType
---@nodiscard
function _LUVA.OOP.CreateStaticType(builder)
    local resultType = _LUVA.OOP.CreateTypeBase("StaticClass", builder)
    ---@cast resultType Luva.StaticType
    table.insert(resultType.__Kinds, "static_class")    ---@diagnostic disable-line : invisible

    return resultType
end





-- Searching for fields
-- 1. Fields
-- 2. Accessors
-- 3. User-defined (__Metatable._index / __Metatable._newindex)


local ERR_TRIED_MODIFY_METHOD = "Tried to modify a method (which is read-only)"
local ERR_TEMPLATE_NOT_ENOUGH_TYPES = "Provided types count didn't match the required by the template/generic"



---@param _type Luva.Type
---@param identifier Luva.Lang.Identifier
local function _checkIfExistsInType(_type, identifier)
    if _type.__Fields[identifier] ~= nil or _type.__Accessors[identifier] ~= nil then    ---@diagnostic disable-line : invisible
        error ("Identifier \"" .. identifier .. "\" already exists in this Type")
    end
end

---@param obj Luva.Object
---@param identifier Luva.Lang.Identifier
local function _checkIfExistsInInstance(obj, identifier)
    for k, v in pairs(obj.__FieldValues) do  ---@diagnostic disable-line : invisible
        if k == identifier then
            error ("Identifier \"" .. identifier .. "\" already exists in this instance")
        end
    end

    for k, v in pairs(obj.__Type.__Prototype.__Accessors) do  ---@diagnostic disable-line : invisible
        if k == identifier then
            error ("Identifier \"" .. identifier .. "\" already exists in this instance")
        end
    end
end


---@alias Luva.Lang.TypesMetatableNames "TemplateClass"|"StaticClass"|"InstanceClass"














