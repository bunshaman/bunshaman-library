local recipe_change = {}

-- When a player manually changes a recipe
local open_guis = {}
local close_guis = {}

--- Handles the `on_gui_opened` event to record the current recipe of an entity when the GUI is opened.
--- @param event EventData.on_gui_opened
local function recipe_open(event)
    local entity = event.entity
    if entity and (event.gui_type == defines.gui_type.entity) and (entity.type == "assembling-machine") then
        -- Defining the open recipe
        local recipe = {}
        local quality = {}
        recipe, quality = entity.get_recipe()
        open_guis[event.player_index] = {
            entity = entity,
            recipe = recipe and recipe.name or nil,
            quality = quality and quality.name or nil
        }
    end
end

--- Handles the `on_gui_closed` event to check if the recipe of an entity has changed.
--- If the recipe has changed, it raises the `on_recipe_change` custom event.
--- @param event EventData.on_gui_closed
---@return string old_recipe # The old recipe of an entity
---@return string new_recipe # The new recipe of an entity
local function recipe_close(event)
    local entity = event.entity
    if entity and (event.gui_type == defines.gui_type.entity) and (entity.type == "assembling-machine") then
        -- Defining the closing recipe
        local recipe = {}
        local quality = {}
        recipe, quality = entity.get_recipe()
        close_guis[event.player_index] = {
            entity = entity,
            recipe = recipe and recipe.name or nil,
            quality = quality and quality.name or nil
        }

        local old_recipe = open_guis[event.player_index] and open_guis[event.player_index].recipe or nil
        local old_recipe_quality = open_guis[event.player_index].quality
        local new_recipe = close_guis[event.player_index] and close_guis[event.player_index].recipe or nil
        local new_recipe_quality = close_guis[event.player_index].quality

        if old_recipe ~= new_recipe then
            script.raise_event("on_recipe_change", {
                player_index = event.player_index,
                entity = entity,
                old_recipe = {
                    name = old_recipe,
                    quality = old_recipe_quality
                },
                new_recipe = {
                    name = new_recipe,
                    quality = new_recipe_quality
                }
            })
        end

        open_guis[event.player_index] = nil
        close_guis[event.player_index] = nil
    end
end



-- When a player copies and pastes entity settings
local recipe_pre_paste = ""
local quality_pre_paste = ""
--- Handles the `on_pre_entity_settings_pasted` event to store the recipe of the destination entity
--- before pasting settings.
--- @param event EventData.on_pre_entity_settings_pasted
local function pre_paste_recipe(event)
    if (event.destination.type == "assembling-machine") and (event.source.type == event.destination.type) then
        local recipe_pre = {}
        local quality_pre = {}
        recipe_pre, quality_pre = event.destination.get_recipe()
        recipe_pre_paste = recipe_pre and recipe_pre.name or nil
        quality_pre_paste = quality_pre and quality_pre.name or nil
        return
    end
end

--- Handles the `on_entity_settings_pasted` event to store the recipe of the destination entity
--- after pasting settings.
--- @param event EventData.on_entity_settings_pasted
local function paste_recipe(event)
    if (event.destination.type == "assembling-machine") and (event.source.type == event.destination.type) then
        local recipe_post = {}
        local quality_post = {}
        recipe_post, quality_post = event.destination.get_recipe()
        local recipe_post_paste = recipe_post and recipe_post.name or nil
        local quality_post_paste = quality_post and quality_post.name or nil

        if recipe_pre_paste ~= recipe_post_paste then
            script.raise_event("on_recipe_change", {
                player_index = event.player_index,
                entity = event.destination,
                old_recipe = {
                    name = recipe_pre_paste,
                    quality = quality_pre_paste
                },
                new_recipe = {
                    name = recipe_post_paste,
                    quality = quality_post_paste
                }
            })
            recipe_pre_paste = ""
        end
    end
end

--- Handles the `pre_blueprint_pasted` event to detect the change of a recipe on an entity.
local function blueprint_pasted(event)
    for key, entity in pairs(event.entities) do
        if entity.type == "assembling-machine" then
            local recipe_pre_paste = nil
            local recipe_post_paste = event.blueprint_entities[key].recipe
            local found_entity = game.surfaces[event.surface.name].find_entities_filtered{position = event.pasted_positions[key]}
            local entity_recipe = {}
            local recipe_quality = {}
            if found_entity[1] then
                entity_recipe, recipe_quality = found_entity[1].get_recipe()        ------- Not all entities have a recipe.
                if entity_recipe then
                    recipe_pre_paste = entity_recipe.name
                end
                if recipe_quality == nil then
                    recipe_quality = {name = nil}
                end

                if not (recipe_pre_paste == recipe_post_paste) then
                    script.raise_event("on_recipe_change", {
                        player_index = event.player_index,
                        entity = found_entity[1],
                        old_recipe = {
                            name = recipe_pre_paste,
                            quality = recipe_quality.name
                        },
                        new_recipe = {
                            name = recipe_post_paste,
                            quality = event.blueprint_entities[key].recipe_quality
                        }
                    })
                end
            end
        end
    end
end


-- Register these functions to these events 
recipe_change.events = {
    [defines.events.on_gui_opened] = recipe_open,
    [defines.events.on_gui_closed] = recipe_close,
    [defines.events.on_pre_entity_settings_pasted] = pre_paste_recipe,
    [defines.events.on_entity_settings_pasted] = paste_recipe,
    ["pre_blueprint_pasted"] = blueprint_pasted
}

return recipe_change