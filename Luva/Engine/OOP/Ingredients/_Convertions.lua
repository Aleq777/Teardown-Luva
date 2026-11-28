


---@param resultClass Luva.Type
---@param classBuilder Luva.Lang.ClassBuilder
function _LUVA._SetupConversions(resultClass, classBuilder)
    rawset(resultClass, "__Conversions", { })

    local conversions = resultClass.__Conversions   ---@diagnostic disable-line : invisible
    for key, content in pairs(classBuilder) do
        ---@cast content fun(self: Luva.Object): Luva.Object
        -- maybe scalar?
        if type (key) == "string" then
            if key ~= "default" then
                switch (key, {
                    ["string"] = function ()
                        conversions["string"] = content
                    end,
    
                    ["number"] = function ()
                        conversions["number"] = content
                    end,
    
                    ["function"] = function ()
                        conversions["function"] = content
                    end,
    
                    ["table"] = function ()
                        conversions["table"] = content
                    end,
    
                    ["boolean"] = function ()
                        conversions["boolean"] = content
                    end,
    
                    default = function () end
                })
            end
        -- maybe Luva.Object?
        elseif type (key) == "table" then
            conversions[key] = content
        end
    end
end