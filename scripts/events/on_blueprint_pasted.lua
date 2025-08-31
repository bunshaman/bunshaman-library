local blib = require("scripts.blib")

local on_blueprint_pasted = {}

--- on_built_entity fires for every entity built, whereas pre_blueprint_pasted will fire once and return ALL entities pasted.

function on_built_entity(event)
    if #storage.pre_blueprint_pasted.pasted_positions > 0 then -- Don't care about anything if there wasn't a blueprint pasted.
        for key, position in storage.pre_blueprint_pasted.pasted_positions do
            if position == event.entity.position and storage.pre_blueprint_pasted.entities[key].name == event.entity.name then
                --game.print("Matching entity found!")

                storage.pre_blueprint_pasted.entities[key] = nil
                storage.pre_blueprint_pasted.pasted_positions[key] = nil
            end
        end
    end
end

--on_blueprint_pasted.events = {
--    [defines.events.on_built_entity] = on_built_entity
--}

return on_blueprint_pasted