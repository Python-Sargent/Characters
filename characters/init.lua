-- characters/init.lua

characters = {}

characters.mod_storage = core.get_mod_storage()
local modpath = core.get_modpath("characters")

---- VERSION HELPER ----

min_version = function(maj, min, patch)
    if (maj == nil or min == nil or patch == nil) then return nil end

    local version = minetest.get_version().string
    local v = version:split(".")

    if #v == 3 and (v[1] and v[2] and v[3]) then -- unknown version format
        local vp = v[3]:split("-")

        local vmaj = tonumber(v[1])
        local vmin = tonumber(v[2])
        local vpat = tonumber((tostring(vp[1]):gsub("%D", ""))) -- make sure there are no alpha characters to mess up the tonumber()
        if vp[2] == "dev" then
            if vpat <= 0 then
                if vmin <= 0 then
                    vmaj = math.max(vmaj - 1, 0)
                end
                vmin = math.max(vmin - 1, 0)
            end
            vpat = math.max(vpat - 1, 0) -- discredit development versions as they may not have the same feature sets as full releases
        end
        --core.log(tostring(vmaj) .. "." .. tostring(vmin) .. "." .. tostring(vpat))
        if (vmaj == nil or vmin == nil or vpat == nil) then return nil end
        if vmaj >= maj and vmin >= min and vpat >= patch then return v end
    end
    return nil
end

characters.lerp = function(x, y, a) return x * (1 - a) + y * a end

local lanimations = {}

characters.lanimate = function(x, y, delta, length, setter, name)
    if lanimations[name] ~= nil then
        lanimations[name].time = lanimations[name].time + delta
    else
        lanimations[name] = {}
        lanimations[name].time = delta
    end

    local d = characters.lerp(x, y, lanimations[name].time/length)
    if d == y then
        lanimations[name] = nil -- remove finished lanimation
    end

    return d
end

characters.set_physics = function(player, physics)
    local phy = player:get_physics_override()

    if physics then
        for k, v in pairs(physics) do
            phy[k] = v
        end
    end

    player:set_physics_override(phy)
end

characters.reset_physics = function(player)
    player:set_physics_override(nil)
end

characters.set_bone = function(player, name, override)
    player:set_bone_override(name or "", override or nil)
end

local eye_offset_callbacks = {}

characters.register_eye_offset_callback = function(callback)
    table.insert(eye_offset_callbacks, callback)
end

characters.update_eyes = function(player, animation)
    -- TODO: eventually eye offset should be lerped

    for _, v in pairs(eye_offset_callbacks) do
        v(player, animation)
    end

    -- animation.eye_offset is either offset vector or table of offset vectors for each pov, must include all three (nillable)
    if animation.eye_offset ~= nil then
        player:set_eye_offset(animation.eye_offset.first or animation.eye_offset, animation.eye_offset.back or animation.eye_offset, animation.eye_offset.front or animation.eye_offset)
    else
        player:set_eye_offset(vector.new(0, 0, 0), vector.new(0, 0, 0), vector.new(0, 0, 0)) -- set back to regular eye height
    end

    -- should also update collisionbox
end

if min_version(5, 17, 0) ~= nil then
    dofile(modpath.."/animation.lua")
else
    dofile(modpath.."/deprecated.lua")
end

dofile(modpath.."/attachments.lua")