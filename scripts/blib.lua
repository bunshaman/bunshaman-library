require("util")
local blib = {}



-------------------- Rounding Functions --------------------

--- Ceils a number around a certain power of 10
---@param number number The number to be ceiled
---@param place? number What power of 10 to ceil to. 10^0 by default
---@return number #The ceiled number. `blib.ceil(1324, 3)` returns 2000
function blib.ceil(number, place)
    place = place or 0
    place = 10^place
	return (math.ceil(number * place) / place)
end
--hi :)                 <--- This comment should never be deleted under any circumstances.

--- Floors a number around a certain power of 10
---@param number number The number to be floored
---@param place? number What power of 10 to floor to. 10^0 by default
---@return number #The floored number. `blib.floor(1324, 3)` returns 1000
function blib.floor(number, place)
    place = place or 0
    place = 10^place
	return (math.floor(number * place) / place)
end

--- Rounds a number around a certain power of 10
---@param number number The number to be rounded
---@param place? number What power of 10 to round to. 10^0 by default
---@return number #The rounded number. `blib.round(1324, 3)` returns 1000
function blib.round(number, place)
    place = place or 0
    place = 10^place
    if number >= 0 then
        return math.floor(number * place + 0.5) / place
    else
        return math.ceil(number * place - 0.5) / place
    end
end

--- Ceils a number around a certain power of 10 to the nearest multiple of something. 
--- A multiple of 0.5 ceils 2.4 to 2.5, or 2.8 to 3.0
---@param number number The number to be ceiled
---@param multiple? number What multiple to ceil to. Default of 1
---@param place? number What power of 10 to ceil to. 10^0 by default
---@return number #The ceiled number
function blib.ceil_to_nearest_multiple(number, multiple, place)
    multiple = multiple or 1
    number  = number / multiple

    number = blib.ceil(number, place) * multiple
    return number
end

--- Floors a number around a certain power of 10 to the nearest multiple of something. 
--- A multiple of 0.5 floors 2.4 to 2.0, or 2.8 to 2.5
---@param number number The number to be ceiled
---@param multiple? number What multiple to floor to. Default of 1
---@param place? number What power of 10 to ceil to. 10^0 by default
---@return number #The floored number
function blib.floor_to_nearest_multiple(number, multiple, place)
    multiple = multiple or 1
    number  = number / multiple

    number = blib.floor(number, place) * multiple
    return number
end

--- Rounds a number around a certain power of 10 to the nearest multiple of something. 
--- A multiple of 0.5 rounds 2.4 to 2.5, or 2.8 to 3.0
---@param number number The number to be ceiled
---@param multiple? number What multiple to round to. Default of 1
---@param place? number What power of 10 to ceil to. 10^0 by default
---@return number #The rounded number
function blib.round_to_nearest_multiple(number, multiple, place)
    multiple = multiple or 1
    number  = number / multiple

    number = blib.round(number, place) * multiple
    return number
end







-------------------- Tables --------------------

--- Finds the key in a table that corresponds to a given value.
---@generic K, V
---@param table table<K, V> # The table to search through, where K is the key type and V is the value type.
---@param input V # The value to find in the table.
---@return K|false # Returns the key associated with the given value, or false if the value is not found.
function blib.find_key(table, input)
    for key, value in pairs(table) do
        if value == input then
            return key
        end
    end
    return false  -- Return false if the string is not found
end

--- concatenates table2 onto the end of table1
function blib.concatenate_tables(table1, table2)
    table1 = table.deepcopy(table1) or {}
    table2 = table.deepcopy(table2) or {}
    for i = 1, #table2 do
        table1[#table1 + i] = table2[i]
    end
    return table1
end







-------------------- Stuff Regarding Positions --------------------

---@class Position
---@field x number # The X coordinate of the position (horizontal axis). Always a number.
---@field y number # The Y coordinate of the position (vertical axis). Always a number.
-- The Position class will always have the structure {"x" = `number`, "y" = `number`} or shorthand {`x`, `y`}.

--- Converts a position into a string
---@param position Position # The position to serialize
---@return string #The position serialized as "`x`,`y`".
function blib.serialize_position(position)
    local x = position.x or position[1]
    local y = position.y or position[2]
    return x .. "," .. y
end


--- Returns a box with the same size, but one corner at 0,0
---@param corner1 Position The first corner coordinates
---@param corner2 Position The second corner coordinates
---@return number width # The width of a box with the top left corner at {x = 0, y = 0}
---@return number height # The height of a box with the top left corner at {x = 0, y = 0}
function blib.normalize_box(corner1, corner2)
    width = corner2.x - corner1.x
    height = corner2.y - corner1.y
    return width, height
end


--- Rotate a point 90 degrees about an axis point
function blib.rotate_point(point, axis, clockwise)
    clockwise = clockwise or false
    point = {x = point[1] or point.x, y = point[2] or point.y}
    axis = {x = axis[1] or axis.x or 0, y = axis[2] or axis.y or 0}

    -- Translate the point so the axis is the origin
    local x = point.x - axis.x
    local y = point.y - axis.y

    local rotated_point = {}
    if clockwise == true then
        -- Apply 90-degree clockwise rotation
        local new_x = -y
        local new_y = x
        -- Translate back to the original axis
        rotated_point = {x = new_x + axis.x, y = new_y + axis.y}
    else
        -- Apply 90-degree counter-clockwise rotation
        local new_x = y
        local new_y = -x
        -- Translate back to the original axis
        rotated_point = {x = new_x + axis.x, y = new_y + axis.y}
    end
    return rotated_point
end


--- Rotate a box 90 degrees about an axis point.
---@param corner1 MapPosition The Top Left coordinates
---@param corner2 MapPosition The Bottom Right coordinates
---@param axis MapPosition|nil The point to rotate about. If left empty, it will be the center of the box.
---@param clockwise boolean If the rotation should be clockwise (true) or counterclockwise (false)
---@return MapPosition left_top # The top left coordinate of the rotated box
---@return MapPosition right_bottom # The right bottom coordinate of the rotated box
function blib.rotate_box(corner1, corner2, axis, clockwise)
    corner1 = {x = corner1[1] or corner1.x, y = corner1[2] or corner1.y}
    corner2 = {x = corner2[1] or corner2.x, y = corner2[2] or corner2.y}
    if axis == nil then
        axis = {x = (corner2.x + corner1.x)/2, y = (corner2.y + corner1.y)/2}
    else
        axis = {x = axis[1] or axis.x , y = axis[2] or axis.y}
    end
    clockwise = clockwise or false

    local left_top = {}
    local right_bottom = {}
    left_top = blib.rotate_point(corner1, axis, clockwise)
    right_bottom = blib.rotate_point(corner2, axis, clockwise)

    -- Rotating the box does technically mean the left_top and right_bottom aren't exactly in the right positions...
    if left_top.x > right_bottom.x then
        local temp = left_top.x
        left_top.x = right_bottom.x
        right_bottom.x = temp
    end
    if left_top.y > right_bottom.y then
        local temp = left_top.y
        left_top.y = right_bottom.y
        right_bottom.y = temp
    end
    return left_top, right_bottom
end

--- Returns the coordinates of the point between two corners
---@param corner1 MapPosition The Top Left coordinates
---@param corner2 MapPosition The Bottom Right coordinates
---@return MapPosition # The center position of the two corners.
function blib.get_center_of_coordinates(corner1, corner2)
    local corner1_x = corner1.x or corner1[1]
    local corner1_y = corner1.y or corner1[2]
    local corner2_x = corner2.x or corner2[1]
    local corner2_y = corner2.y or corner2[2]

    local x = corner1_x + (corner2_x - corner1_x) / 2
    local y = corner1_y + (corner2_y - corner1_y) / 2
    return { x = x, y = y }
end

--- Returns the top-left and bottom-right coordinates of the bounding box created by the selection boxes of all entities passed in a table.
---@param blueprint BlueprintEntity[] # A list of entities, each with an `entities.name` and `entities.position` field. Can be `nil` if only tiles are pasted.
---@return MapPosition left_top # The top-left coordinate of the bounding box.
---@return MapPosition right_bottom # The bottom-right coordinate of the bounding box.
function blib.get_blueprint_bounding_box(blueprint)
    local left_top_x = blueprint[1].position.x
    local left_top_y = blueprint[1].position.y
    local right_bottom_x = blueprint[1].position.x
    local right_bottom_y = blueprint[1].position.y

    for _, component in pairs(blueprint) do
        if component.entity_number then -- If entity
            local selection_box = prototypes.entity[component.name].selection_box ------------------------------------- cache here as well!

            -- If a pasted entity is rotated, it will have its own extra direction
            local entity_direction = component.direction
            if entity_direction and entity_direction % 4 == 0 then
                while entity_direction >= 4 do
                    selection_box.left_top, selection_box.right_bottom = blib.rotate_box(selection_box.left_top, selection_box.right_bottom, {0,0}, false)
                    
                    entity_direction = entity_direction - 4     -- Rotate 90 degrees counter-clockwise
                end
            end
            
            -- Expand the bounding box
            if component.position.x + selection_box.left_top.x < left_top_x then
                left_top_x = component.position.x + selection_box.left_top.x
            end
            if component.position.x + selection_box.right_bottom.x > right_bottom_x then
                right_bottom_x = component.position.x + selection_box.right_bottom.x
            end
            if component.position.y + selection_box.left_top.y < left_top_y then
                left_top_y = component.position.y + selection_box.left_top.y
            end
            if component.position.y + selection_box.right_bottom.y > right_bottom_y then
                right_bottom_y = component.position.y + selection_box.right_bottom.y
            end
            ::skipvehicle::
        else -- If tile
            -- Expand the bounding box
            if component.position.x < left_top_x then
                left_top_x = component.position.x
            end
            if component.position.x + 1 > right_bottom_x then
                right_bottom_x = component.position.x + 1
            end
            if component.position.y < left_top_y then
                left_top_y = component.position.y 
            end
            if component.position.y + 1 > right_bottom_y then
                right_bottom_y = component.position.y + 1
            end
        end
    end

    -- Draw a red box around the bounding box FOR DEGBUGGIN
    --rendering.draw_line{color = {1,0,0}, width = 1, from = {left_top_x, left_top_y}, to = {right_bottom_x, left_top_y}, surface = "nauvis", time_to_live = 300}
    --rendering.draw_line{color = {1,0,0}, width = 1, from = {left_top_x, right_bottom_y}, to = {right_bottom_x, right_bottom_y}, surface = "nauvis", time_to_live = 300}
    --rendering.draw_line{color = {1,0,0}, width = 1, from = {left_top_x, left_top_y}, to = {left_top_x, right_bottom_y}, surface = "nauvis", time_to_live = 300}
    --rendering.draw_line{color = {1,0,0}, width = 1, from = {right_bottom_x, left_top_y}, to = {right_bottom_x, right_bottom_y}, surface = "nauvis", time_to_live = 300}

    local left_top = {x = left_top_x, y = left_top_y}
    local right_bottom = {x = right_bottom_x, y = right_bottom_y}

    return left_top, right_bottom
end


--- Returns the center position of a pasted entity in a blueprint
---@param mouse_pos MapPosition # The position of the mouse click when the blueprint was pasted, e.g., {x = 10, y = 20}.
---@param center_pos MapPosition # The position of the center of the original blueprint, e.g., {x = 5, y = 15}.
---@param entity BlueprintEntity # A single entity provided by the on_pre_build event. entity.position will be the position of the original entity.
---@param direction number # The rotation of the entities placed. 0 = 0 degrees, 4 = 90 degrees, 8 = 180 degrees, and so on.
---@return MapPosition # The new position of the entity after being pasted, e.g., {x = 12, y = 22}.
function blib.get_pasted_position(mouse_pos, center_pos, entity, direction, flip_horizontal, flip_vertical)
    direction = direction or 0
    flip_horizontal = flip_horizontal or false
    flip_vertical   = flip_vertical   or false
    local relative_x = blib.ceil((entity.position.x - center_pos.x), 1)
    local relative_y = blib.ceil((entity.position.y - center_pos.y), 1)

    local rotated_point = {}
    -- If the blueprint was flipped in any direction, gotta handle it here.
    if flip_horizontal then
        relative_x = -relative_x
    end
    if flip_vertical then
        relative_y = -relative_y
    end
    while direction >= 4 do
        rotated_point = blib.rotate_point({x = relative_x, y = relative_y}, {0,0}, true)
        relative_x = rotated_point.x
        relative_y = rotated_point.y
        direction = direction - 4
    end

    local selection_box = prototypes.entity[entity.name].selection_box          ----------------------------- Check cache here

    -- Need to round positions depending on the entities selection box (so the centers are properly placed)
    local pasted_x = 0
    local pasted_y = 0

    if (math.ceil(selection_box.right_bottom.x - selection_box.left_top.x) % 2) == 0 then -- Even
        pasted_x = blib.round(mouse_pos.x + relative_x)
    else
        pasted_x = math.floor(mouse_pos.x + relative_x) + 0.5
    end
    if (math.ceil(selection_box.right_bottom.y - selection_box.left_top.y) % 2) == 0 then -- Even
        pasted_y = blib.round(mouse_pos.y + relative_y)
    else
        pasted_y = math.floor(mouse_pos.y + relative_y) + 0.5
    end


    return {x = pasted_x, y = pasted_y}
end




--- @class testClass
--- @field testVariable1 number 
--- @field testVariable2 string
--- @param yeah testClass
--- @return number 
function test(yeah)
    local returnVariable = 1
    returnVariable = yeah.testVariable1 + returnVariable
    return returnVariable
end

---@type testClass
local testVar = {
    testVariable1 = "yeaH",
    testVariable2 = "string"
}
test(testVar)

-------------------- Caching In Storage --------------------


function blib.check_cache()
end





































return blib