local blib = require("scripts.blib")

local pre_blueprint_pasted = {}

-- Fires on_pre_build
function on_pre_build(event)
    local player = game.players[event.player_index] -- Player who placed the blueprint
    local mouse_pos = event.position                -- Position of the MOUSE when placing the blueprint.
    local direction = event.direction               -- Rotation of the placed blueprint 

    if not player.is_cursor_blueprint() then
        return
    end
    local cursor_stack = player.cursor_stack
    if cursor_stack.valid_for_read == false then
        return
    end

    local left_top = {}
    local right_bottom = {}
    local blueprint_entities = cursor_stack.get_blueprint_entities() -- Blueprint entities has the format of {{entity_number = 1, name = 1, position = {1,1}}, {entity_number = 2, name = 2, position = {2,2}}}
    if blueprint_entities == nil then   -- TODO: check if blueprint book
        return
    end
    
    local blueprint_tiles = cursor_stack.get_blueprint_tiles()
    local blueprint = blib.concatenate_tables(blueprint_entities, blueprint_tiles)
    left_top, right_bottom = blib.get_blueprint_bounding_box(blueprint)

    -- Get the center_pos of the blueprint selection. This is from where the original entities are. Treat mouse_pos as the "new" center_pos
    local center_pos = {}
    if left_top and right_bottom then
        center_pos = blib.get_center_of_coordinates(left_top, right_bottom)
    else 
        return  -- Do nothing if nil (such as if the bluepint is only tiles)
    end
    --rendering.draw_line{color = {0,0,1}, width = 1, from = {center_pos.x - 0.25, center_pos.y - 0.25}, to = {center_pos.x + 0.25, center_pos.y + 0.25}, surface = player.surface, time_to_live = 300}
    --rendering.draw_line{color = {0,0,1}, width = 1, from = {center_pos.x + 0.25, center_pos.y - 0.25}, to = {center_pos.x - 0.25, center_pos.y + 0.25}, surface = player.surface, time_to_live = 300}

    -- Rotate the bounding box about the "center_pos" depending on the direction of the placement.
    while direction >= 4 do
        left_top, right_bottom = blib.rotate_box(left_top, right_bottom, center_pos, false)
        direction = direction - 4
    end

    -- Need to snap the mouse_pos to the center of a tile, or the edge              --- TILE WIDTHS AND TILE HEIGHTS!!!!!!!!!!!!!
    if (math.ceil(right_bottom.x - left_top.x) % 2) == 0 then -- Even
        mouse_pos.x = math.floor(mouse_pos.x + 0.5)     -- Snap to edge
    else
        mouse_pos.x = math.floor(mouse_pos.x)  + 0.5    -- Snap to center
    end
    if (math.ceil(right_bottom.y - left_top.y) % 2) == 0 then -- Even
        mouse_pos.y = math.floor(mouse_pos.y + 0.5)     -- Snap to edge
    else
        mouse_pos.y = math.floor(mouse_pos.y)  + 0.5    -- Snap to center
    end
    --rendering.draw_line{color = {1,0,1}, width = 1, from = {mouse_pos.x - 0.25, mouse_pos.y - 0.25}, to = {mouse_pos.x + 0.25, mouse_pos.y + 0.25}, surface = player.surface, time_to_live = 300}
    --rendering.draw_line{color = {1,0,1}, width = 1, from = {mouse_pos.x + 0.25, mouse_pos.y - 0.25}, to = {mouse_pos.x - 0.25, mouse_pos.y + 0.25}, surface = player.surface, time_to_live = 300}

    -- Find where each entity in the blueprint was pasted to.
    local pasted_pos = {}
    local entities = {}
    for entity_index, entity in pairs(blueprint_entities) do
        -- Skipping vehicles. Could be not hardcoded, but oh well.
        if  entity.name == "car"            or 
            entity.name == "tank"           or 
            entity.name == "spidertron"     or 
            entity.name == "locomotive"     or 
            entity.name == "cargo-wagon"    or 
            entity.name == "fluid-wagon"    or 
            entity.name == "artillery-wagon" then
            goto skipvehicle
        end
        entities[entity_index] = prototypes.entity[entity.name] ------------------------------------------------------------------------------ cache?
        pasted_pos[entity_index] = blib.get_pasted_position(mouse_pos, center_pos, entity, event.direction, event.flip_horizontal, event.flip_vertical)

        -- Render the pasted positions FOR DEBUGGING
        rendering.draw_line{color = {1,1,1}, width = 1, from = {pasted_pos[entity_index].x - 0.25, pasted_pos[entity_index].y}, to = {pasted_pos[entity_index].x + 0.25, pasted_pos[entity_index].y}, surface = "nauvis", time_to_live = 300}
        rendering.draw_line{color = {1,1,1}, width = 1, from = {pasted_pos[entity_index].x, pasted_pos[entity_index].y - 0.25}, to = {pasted_pos[entity_index].x, pasted_pos[entity_index].y + 0.25}, surface = "nauvis", time_to_live = 300}
        ::skipvehicle::
    end

    -- To allow for use with other events, such as on_built_entity to do stuff with the pasted entities. Otherwise, they still do not exist in the world.
    if storage.pre_blueprint_pasted == nil then
        storage.pre_blueprint_pasted = {}
    end
    storage.pre_blueprint_pasted = {
        player_index = event.player_index,
        entities = entities,
        blueprint_entities = blueprint_entities,
        surface = player.surface,
        pasted_positions = pasted_pos
    }

    script.raise_event("pre_blueprint_pasted", {
        player_index = event.player_index,
        entities = entities,
        blueprint_entities = blueprint_entities,
        surface = player.surface,
        pasted_positions = pasted_pos
    })
    return pasted_pos
end

pre_blueprint_pasted.events = {
    [defines.events.on_pre_build] = on_pre_build
}

return pre_blueprint_pasted