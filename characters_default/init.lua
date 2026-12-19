-- characters_default/init.lua

local modpath = core.get_modpath("characters_default")

characters_default = {}

local supports_nla = min_version(5, 17, 0) ~= nil

characters_default.overrides = {}

characters_default.override_feature = function(feature, value)
    characters_default.overrides[feature] = value
end

characters_default.calculate_eye_offset = function(player)
    if supports_nla then
        return characters.api.model.eye_height -- TODO: reimplement eye offsets for NLA animation
    else
        local y_offset = 0
        local animation = characters.get_anim(player)
        if animation ~= nil and animation.eye_offset ~= nil and animation.eye_offset.y ~= nil and animation.eye_offset.y ~= 0 then
            y_offset = animation.eye_offset.y/10     -- TODO: a little broken, gonna have to make some visual diagnostics
        end
        return characters.api.model.eye_height+y_offset
    end
end

characters.register_eye_offset_callback(function(player, animation)
    local y_offset = 0
    if animation.eye_offset ~= nil and animation.eye_offset.y ~= nil and animation.eye_offset.y ~= 0 then
        y_offset = animation.eye_offset.y/10     -- TODO: a little broken, gonna have to make some visual diagnostics
    end
    local y_base = characters.api.model.eye_height
    local cb = {-0.25, 0, -0.25, 0.25, y_base+y_offset+0.25, 0.25}
    characters.api.update_model(player, {collisionbox = cb})
end)

characters.api.moving = function(player)
    local cont = player:get_player_control()
    local deadstick = 0.01 -- needed for keyboard users as well because the movement controls are leaky apparently
    return {
        x=math.abs(cont.movement_x) > deadstick,
        y=math.abs(cont.movement_y) > deadstick,
    }
end

characters_default.submerged = function(player)
    local eyes = core.get_node(vector.offset(player:get_pos(), 0, characters_default.calculate_eye_offset(player)-0.25, 0))
    return (core.registered_nodes[eyes.name].drawtype == "liquid" or core.registered_nodes[eyes.name].drawtype == "flowingliquid")
end

characters_default.wading = function(player)
    local feet = core.get_node(vector.offset(player:get_pos(), 0, 0, 0))
    return (core.registered_nodes[feet.name].drawtype == "liquid" or core.registered_nodes[feet.name].drawtype == "flowingliquid")
end

characters_default.crawlable = function(player)
    if (not core.settings:get_bool("characters_allow_crawl", true)) then return end
    local eyes = core.get_node(vector.offset(player:get_pos(), 0, 1.5, 0))
    local feet = core.get_node(player:get_pos())
    return core.registered_nodes[eyes.name].walkable and not core.registered_nodes[feet.name].walkable
end

characters.is_on_ground = function(player)
    if core.settings:get_bool("characters_velocity_ground_detection", false) == true then
        local vel = player:get_velocity()
        return math.abs(vel.y) < 0.1
    else
        local stand = core.get_node(vector.offset(player:get_pos(), 0, -0.5, 0))
        return core.registered_nodes[stand.name].walkable
    end
end

if supports_nla then
    --core.log("[CharactersAPI]: Version supports NLA, enabling.")
    dofile(modpath .. "/default.lua")
else
    core.log("[CharactersAPI] WARNING: Current server version does not support NLA, single track animations are deprecated, please update.")
    dofile(modpath .. "/deprecated.lua")
end