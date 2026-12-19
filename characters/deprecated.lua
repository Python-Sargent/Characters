-- characters/deprecated.lua

---- ANIMATION ----

characters.registered_animations = {}

characters.register_animation = function(animation)
    if characters.registered_animations[animation.name] == nil and animation.name ~= nil then
        characters.registered_animations[animation.name] = {}
    end
    characters.registered_animations[animation.name] = animation
end

local player_anims = {}

local update_animation_for_player = function(player, animation_name)
    player_anims[player:get_player_name()] = animation_name
end

characters.get_anim = function(player)
    return player_anims[player:get_player_name()] or nil -- shouldn't need the 'or nil' part but it is easier to understand
end

characters.animate = function(_, __) end

characters.animate = function(player, animation)

    local a = {}

    if animation ~= nil then
        if animation.name ~= nil then
            if characters.registered_animations[animation.name] ~= nil then
                -- if: is formatted to ask for registerred anim
                local anim = characters.registered_animations[animation.name]
                anim.speed = animation.speed or anim.speed -- allow you to override the registered values
                anim.blend = animation.blend or anim.blend
                anim.loop = animation.loop or anim.loop
                a = anim
                if not anim.loop then
                    core.after((anim.range.y - anim.range.x) / anim.speed, characters.animate, player, animation.next) -- see below
                elseif anim.loop and anim.length then
                    core.after(anim.length, characters.animate, player, animation.next) -- animate next (or reset) after anim finished
                end
            else
                core.after(0, characters.animate, player, nil)
            end
        else
            a = animation
            if animation.next ~= nil then
                core.after(0, characters.animate, player, animation.next)
            end
        end
    else -- if no anim defined then reset the anim to default
        --characters.sequences[player:get_player_name()] = nil
        if characters.registered_animations["idle"] ~= nil then
            --local anim = characters.registered_animations["idle"] -- idle animations should be looped otherwise thread recursion will occur
            core.after(0, characters.animate, player, {name="idle"})
        else
            a = {range={x=0,y=0}, speed=0, blend=nil, loop=false}
        end
    end

    if a.range ~= nil then
        characters.update_eyes(player, a)
        if animation ~= nil and animation.name ~= nil then
            update_animation_for_player(player, animation.name)
        end
        player:set_animation(a.range, a.speed, a.blend, a.loop)
    end
end

characters.set_animation = function(player, anim)
    --if characters.sequences[player:get_player_name()] == nil then
        if anim.name == nil then
            characters.animate(player, anim)
        elseif characters.get_anim(player) == nil or characters.get_anim(player) ~= anim.name then
            characters.animate(player, anim)
        end
    --end
end

--[[
characters.animate_sequence = function(player, seq)
    for i = 1, #seq - 1 do
        if seq[i + 1].loop and seq[i + 1].length == nil then -- looped untimed animations cannot be sequenced, as they do not end
            break
        end
        seq[i].next = seq[i + 1]
    end
    if seq[#seq] ~= nil then
        seq[#seq].next = nil
    end
    local anim = seq[1]
    characters.sequences[player:get_player_name()] = seq

    core.log("Sequence: "..dump(seq))

    characters.animate(player, anim)
end
]]