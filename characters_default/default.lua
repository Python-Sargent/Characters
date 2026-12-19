local base_properties = characters_default.overrides.base_properties or {
    mesh = "characters_default_player_NLA.glb",
    textures = {
        "characters_default_layer0.png",
        --"characters_default_layer1.png"
    },
    visual_size = { x = 7, y = 7 },
    eye_height = 1.6,
}
characters.api.set_base_properties(base_properties)

if characters_default.overrides.animation_death then
    core.register_on_dieplayer(function(player, reason)
        characters.animate(player, {name="death", next={name="lay"}})
        player:set_bone_override("Neck", {position = nil, rotation = nil})
    end)
end

local speed_threshold = characters_default.overrides.speed_threshold or 0.2
local function spd(speed)
    if speed > speed_threshold then return speed else return 0 end
end

local _anims_ = {"crawl", "death", "fly", "swim_idle", "swim", "fall", "idle", "mine", "strafe", "walk"}

local disable = {
    ["walk"] = {"swim", "swim_idle"}
}

characters.api.add_step(function(player, dtime)
    if player:get_hp() <= 0 and characters_default.overrides.skip_if_dead ~= false then return end

    local vel = player:get_velocity()
    local look = player:get_look_dir()
    local cont = player:get_player_control()
    local stand = core.get_node(player:get_pos())
    local eyes = core.get_node(vector.offset(player:get_pos(), 0, 1, 0))
    local moving = characters.api.moving(player)
    --local ph = player:get_physics_override()

    local speed = math.abs(vel.x) + math.abs(vel.z)

    if player:get_hp() > 0 and characters_default.overrides.rotate_neck ~= false then
        player:set_bone_override("Neck", { position = nil, rotation = {vec=vector.new((1-look.y+270)*1.6, 0, 0), interpolation=0.1}})
    end

    local crawlspeed = characters_default.overrides.crawlspeed or 25
    local swimspeed = characters_default.overrides.swimspeed or 5
    local swimspeed_strafe = characters_default.overrides.swimspeed_strafe or 10
    local walkspeed = characters_default.overrides.walkspeed or 9
    local strafespeed = characters_default.overrides.strafespeed or 13

    if moving.y and not (characters_default.submerged(player) or characters_default.crawlable(player)) then
        characters.animate(player, {name="walk", speed=spd(speed)*walkspeed, loop=true})
    else
        player:stop_animation("walk")
    end

    if moving.y and characters_default.submerged(player) and not characters_default.crawlable(player) then
        if cont.movement_y > 0.001 then
            characters.animate(player, {name="swim", speed=spd(speed)*swimspeed, loop=true})
        elseif cont.movement_y < -0.001 then
            characters.animate(player, {name="swim", speed=-spd(speed)*swimspeed, loop=true})
        end
    else
        player:stop_animation("swim")
    end

    if moving.x and not (characters_default.submerged(player) or characters_default.crawlable(player)) then
        characters.animate(player, {name="strafe", speed=spd(speed)*strafespeed, loop=true})
    else
        player:stop_animation("strafe")
    end

    if characters_default.crawlable(player) then
        if moving.x then
            if cont.movement_y > 0.001 then
                characters.animate(player, {name="crawl", speed=spd(speed)*crawlspeed, loop=true})
            elseif cont.movement_y < -0.001 then
                characters.animate(player, {name="crawl", speed=-spd(speed)*crawlspeed, loop=true})
            end
        else
            characters.animate(player, {name="crawl", speed=0})
        end
    else
        player:stop_animation("crawl")
    end

    if not (moving.x or moving.y) then
        if characters_default.submerged(player) then
            player:stop_animation("idle")
            characters.animate(player, {name="swim_idle", speed=5, loop=true})
        else
            player:stop_animation("swim_idle")
            characters.animate(player, {name="idle", speed=5, loop=true})
        end
    else
        player:stop_animation("idle")
    end

    if vel.y < -20 then
        characters.animate(player, {name="fall", speed=5, loop=true})
    else
        player:stop_animation("fall")
    end

    if speed > 19 then
        characters.animate(player, {name="fly", speed=5, loop=true})
    else
        player:stop_animation("fly")
    end

end, nil)