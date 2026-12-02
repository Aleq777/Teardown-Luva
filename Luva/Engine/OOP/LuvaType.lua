


do
    ---@alias Luva.Lang.SafePseudoMetaNames # for user to use
    ---| "__add"
    ---| "__sub"
    ---| "__mul"
    ---| "__div"
    ---| "__unm"
    ---| "__mod"
    ---| "__pow"
    ---| "__eq"
    ---| "__lt"
    ---| "__le"
    ---| "__concat"
    ---| "__len"
    ---| "_index" user defined
    ---| "_newindex" user defined
    ---| "_call" user defined

    ---@class Luva.Lang.PseudoMetatable : metatable
    ---@field public _index nil|fun(self: table, index: any): any
    ---@field public _newindex nil|fun(self: table, index: any, value: any)
    ---@field public _call nil|fun(self: table, ...: any[]): any, ...
    local __pseudo
end


---@class Luva.Type : Luva.StaticType
---@field private __Prototype Luva.Lang.ClassPrototype
---@field private __Constructors Luva.Lang.ClassConstructors
---@field private __Destructor fun(self: Luva.Object)
---@field private __Conversions table<Luva.MixedType, fun(instance: Luva.Object): any>
---@field private __Extends Luva.Type
---@operator call(): Luva.Object
---@operator call(...): Luva.Object
-- ---@field private __GenericTypes table<Luva.Lang.Identifier, Luva.MixedType>|nil
-- ---@field private __TemplateClass Luva.Lang.TemplateClass|nil
-- ---@field private __Implements nil|Luva.Interface[]
Luva.Type = {
    --- Checks, if provided `_type` extends `fromType` at any level, excluding Luva.Object
    ---@param _type Luva.Type
    ---@param fromType Luva.Type
    ---@return boolean
    ---@nodiscard
    Extends = function (_type, fromType)
        if fromType == Luva.Object then
            return true
        end

        ---@type Luva.Type
        local temp = _type.__Extends  ---@diagnostic disable-line : invisible

        while temp ~= Luva.Object do
            if temp == fromType then -- found - the type is inheriting `t`
                return true
            end

            -- dig deeper
            temp = temp.__Extends   ---@diagnostic disable-line : invisible
        end

        -- At Luva.Object, there is nothing to dig deeper
        return false
    end,

    -- --- Checks, if provided `_type` implements all `_interfaces`
    -- ---@param _type Luva.Type
    -- ---@param _interfaces Luva.Interface[]
    -- ---@return boolean
    -- ---@nodiscard
    -- Implements = function (_type, _interfaces)
        
    -- end,
}



---@param obj Luva.Object
---@param index Luva.Dynamic
---@return any
---@nodiscard
local function _secureGetFromInstance(obj, index)
    ---@type Luva.Lang.ClassPrototype
    local proto = obj.__Type.__Prototype    ---@diagnostic disable-line : invisible

    ---@type Luva.Lang.Field
    local _field = proto.__Fields[index]
    if _field then
        local v = obj.__FieldValues[index]  ---@diagnostic disable-line : invisible

        _LUVA.OOP.CheckIsGetLegal(_field, v)

        return v
    end

    ---@type Luva.Lang.Accessor
    local _accessor = proto.__Accessors[index]
    if _accessor then
        return _LUVA.OOP.RunAccessorGeneral(_accessor, obj, "get")
    end

    -- operator []
    ---@type function
    local userDef = getmetatable (obj)._index
    if userDef then
        return userDef(obj, index)
    end

    _LUVA.OOP.UndefinedField(index)
end


---@param obj Luva.Object
---@param index Luva.Dynamic
---@param value any
local function _secureSetInInstance(obj, index, value)
    local isValueNil = value == nil
    local proto = obj.__Type.__Prototype    ---@diagnostic disable-line : invisible

    local _field = proto.__Fields[index]
    if _field then
        _LUVA.OOP.SecureFieldSet(isValueNil, _field, value, obj.__FieldValues[index])   ---@diagnostic disable-line : invisible

        obj.__FieldValues[index] = value    ---@diagnostic disable-line : invisible
        return
    end

    local _accessor = proto.__Accessors[index]
    if _accessor then
        _LUVA.OOP.RunAccessorGeneral(_accessor, obj, "set", value)
        return
    end

    ---@type function operator []
    local userDef = getmetatable (obj).__newindex
    if userDef then
        userDef(index, value)
        return
    end

    _LUVA.OOP.UndefinedField(index)
end

---@param self Luva.Object
---@return string
---@nodiscard
local function _tostring(self)
    return self:ToString()
end




local ERR_TRIED_TO_CALL_OBJECT = "Tried to call object. Override the operator in it's type or ensure that you have used multi-setter correctly"

---@param self Luva.Object
---@param ... table|any[]
---@return Luva.Object|any ...
local function _multiSetter(self, ...)
    local userDefined = getmetatable (self)._call   ---@diagnostic disable-line : invisible
    ---@cast userDefined function|nil
    if userDefined then
        return userDefined(self, ...)
    end

    -- mutli-setter with self-return
    local argCount = select ("#", ...)
    local argFirst = select (1, ...)
    if argCount ~= 1 or type (argFirst) ~= "table" then
        error (ERR_TRIED_TO_CALL_OBJECT, 3)
    end

    local fields = self.__Type.__Prototype.__Fields   ---@diagnostic disable-line : invisible
    for fieldName, fieldContent in pairs(argFirst) do
        local f = fields[fieldName]
        if f then
            -- assure type only for fields, because accessors don't have auto-type-checks
            _LUVA.AssureType(fieldContent, f.Type, 3, fieldName)
        end

        self[fieldName] = fieldContent
    end

    return self
end


---@version >5.1 On version 5.1, it just won't work
---@param self Luva.Object
local function _gc(self)
    local destr = self.__Type.__Destructor  ---@diagnostic disable-line : invisible

    if destr then
        destr(self)
    end
end



_LUVA.OOP.Metatables.InstanceBase = {
    __index = _secureGetFromInstance,
    __newindex = _secureSetInInstance,
    __tostring = _tostring,
    __call = _multiSetter,
    __gc = _gc
}

local function _baseToString(self)
    return "Luva.Object"
end

local function _baseEquals(self, v)
    return _LUVA.Utils.IsSameByValue(self, v, false)
end

--- Creates an instance type
---@param kind "class"|"struct"|"record"|"interface"|"singleton"
---@param classBuilder Luva.Lang.ClassBuilder
---@return Luva.Type
---@nodiscard
function _LUVA.OOP.CreateType(kind, classBuilder)
    local resultClass = _LUVA.OOP.CreateTypeBase("InstanceClass", classBuilder)
    ---@cast resultClass Luva.Type
    table.insert(resultClass.__Kinds, kind) ---@diagnostic disable-line : invisible
    _LUVA.Utils.RawInjectProperties(resultClass, {
        __Prototype = {
            __PrototypeMetatable = _LUVA.Utils.Copy(_LUVA.OOP.Metatables.InstanceBase),
            __Fields = {
                ToString = {
                    Type = "function",
                    __Kinds = { "field" },
                    Value = _baseToString,
                } --[[@as Luva.Lang.Field]],

                Equals = {
                    Type = "function",
                    __Kinds = { "field" },
                    Value = _baseEquals,
                }--[[@as Luva.Lang.Field]]
            },
            __Accessors = { }
        }--[[@as Luva.Lang.ClassPrototype]],
        __Constructors = { },
        __Destructor = function (self) end,
        __Conversions = { },
        __Extends = Luva.Object
    })
    ---@cast resultClass Luva.Type
    
    _LUVA._SetupPrototype(resultClass.__Prototype, classBuilder.prototype)  ---@diagnostic disable-line : invisible


    _LUVA._SetupConstructorBase(resultClass)

    local constructors = resultClass.__Constructors ---@diagnostic disable-line : invisible

    _LUVA._SetupDefaultConstructorAndMaybeCaller(constructors, classBuilder.default)

    local customConstr = classBuilder.constructor
    if customConstr then
        _LUVA._SetupConstructor(constructors, customConstr)
    end

    _LUVA._SetupDestructor(resultClass, classBuilder.destructor)

    _LUVA._SetupConversions(resultClass, classBuilder)


    return resultClass
end


