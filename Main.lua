#include "Luva/base.lua"

-- This file is for executing Luva. Set it as an entry point in your environment.
-- Write in file Main.lua your main code.
-- Create new files and import them in Main.lua
-- Luva will handle the rest!!!


import "Luva.Engine.OOP.Ingredients._Conversions"
import "Luva.Engine.OOP.Ingredients.accessor"
import "Luva.Engine.OOP.Ingredients.const"
import "Luva.Engine.OOP.Ingredients.constructor"
import "Luva.Engine.OOP.Ingredients.destructor"
import "Luva.Engine.OOP.Ingredients.field"
import "Luva.Engine.OOP.Ingredients.maybe"
import "Luva.Engine.OOP.Ingredients.prototype"
import "Luva.Engine.OOP.Ingredients.readonly"
import "Luva.Engine.OOP.Ingredients.template"

import "Luva.Engine.OOP._TypeBase"
import "Luva.Engine.OOP.class"
import "Luva.Engine.OOP.LuvaStaticType"
import "Luva.Engine.OOP.LuvaType"
import "Luva.Engine.OOP.LuvaTemplateType"
import "Luva.Engine.OOP.Object"

import "Luva.Engine._Kind"
import "Luva.Engine._Utils"
import "Luva.Engine.as"
import "Luva.Engine.default"
import "Luva.Engine.param"
import "Luva.Engine.switch_match"
import "Luva.Engine.typeof"


import "server"
import "client"