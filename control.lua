local handler = require("event_handler")
local blib = require("scripts.blib")


local on_recipe_change = require("scripts.events.on_recipe_change")
local pre_blueprint_pasted = require("scripts.events.pre_blueprint_pasted")
local on_blueprint_pasted = require("scripts.events.on_blueprint_pasted")



local on_init = function(event)
    storage.cache_entity_prototypes = {}
end

-- Oughta remove cached prototypes if they were modded and then removed.
local on_configuration_changed = function(event)
    if storage.cache_entity_prototypes then
        for key, value in pairs(storage.cache_entity_prototypes) do
            if prototypes.entity[key] == nil then
                storage.cache_entity_prototypes[key] = nil
            end
        end
    else
        on_init(event)
    end
end


--- Handles the "on_recipe_change" custom event.
---@param event {player_index: uint, entity: LuaEntity, old_recipe: string, new_recipe: string}
--- The event data:
--- - `player_index` : The index of the player who triggered the event.
--- - `entity` : The LuaEntity whose recipe changed.
--- - `old_recipe` : The name and quality of the recipe before the change.
--- - `new_recipe` : The name and quality  of the recipe after the change.
local on_recipe_change_f = function(event)
    local old_recipe = event.old_recipe.name
    if old_recipe == nil then
        old_recipe = "nil"
    end
    local new_recipe = event.new_recipe.name
    if new_recipe == nil then
        new_recipe = "nil"
    end
    local old_quality = event.old_recipe.quality
    if old_quality == nil then
        old_quality = "nil"
    end
    local new_quality = event.new_recipe.quality
    if new_quality == nil then
        new_quality = "nil"
    end
    game.print("Old recipe: "..old_recipe..". New Recipe: "..new_recipe..". Affected Entity: "..event.entity.name)
    game.print("Old quality: "..old_quality..". New Quality: "..new_quality)
end

--- Handles the "on_blueprint_pasted" custom event.
---@param event {player_index: uint, entities: Entity[], pasted_positions: table<Entity, Position>}
--- The event data:
--- - `player_index` : The index of the player who triggered the event.
--- - `entities[]` : The list of entities in the blueprint.
--- - `surface` : The name of the surface which was pasted upon.
--- - `pasted_positions[]` : A table mapping entities to their pasted positions.
local pre_blueprint_pasted_f = function(event)
end







-- Registering handlers to the *custom events* defined by custom-event prototypes
handler.add_lib(on_recipe_change)           -- on_recipe_change event       = Fires when a player changes the recipe of crafting machine in any form
handler.add_lib(pre_blueprint_pasted)       -- pre_blueprint_pasted event   = Fires right before a player pastes a blueprint into the world
handler.add_lib(on_blueprint_pasted)        -- on_blueprint_pasted event    = Fires after a player pastes a blueprint into the world


-- Registering handlers to normal events via event_handler. Must do it this way, cause you cannot mix script.on_event and event_handler
handler.add_lib({
    on_init = function(event) on_init(event) end,
    on_configuration_changed = function(event) on_configuration_changed(event) end,
    events = {
        ["on_recipe_change"] = function(event) on_recipe_change_f(event) end,
        --["pre_blueprint_pasted"] = function(event) pre_blueprint_pasted_f(event) end
    }
})

