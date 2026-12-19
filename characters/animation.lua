
---- ANIMATION ----

characters.animate = function(_, __) end

characters.animate = function(player, animation)

    if animation ~= nil and animation.name ~= nil then
        local prefs = {}
        for k, v in pairs(animation) do
            prefs[k] = v -- not all these need to be applied, but it doesn't hurt to do it this way
        end
        if player:get_animations()[animation.name] ~= nil then
            player:update_animation(animation.name, prefs)
        else
            player:play_animation(animation.name, prefs)
        end
    end
end

characters.set_animation = function(player, anim)
    characters.animate(player, anim)
end