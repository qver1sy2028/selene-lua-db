local bit_band = bit.band
local bit_lshift = bit.lshift
local math_abs = math.abs
local math_atan2 = math.atan2
local math_cos = math.cos
local math_floor = math.floor
local math_log = math.log
local math_max = math.max
local math_min = math.min
local math_rad = math.rad
local math_random = math.random
local math_sin = math.sin
local math_sqrt = math.sqrt
local string_format = string.format
local string_rep = string.rep
local table_concat = table.concat
local table_remove = table.remove
local table_sort = table.sort

local ui_new_checkbox = ui.new_checkbox
local ui_new_combobox = ui.new_combobox
local ui_new_hotkey = ui.new_hotkey
local ui_new_multiselect = ui.new_multiselect
local ui_new_slider = ui.new_slider
local ui_new_label = ui.new_label
local ui_new_button = ui.new_button
local ui_reference = ui.reference
local ui_is_menu_open = ui.is_menu_open
local ui_menu_position = ui.menu_position
local ui_menu_size = ui.menu_size
local ui_mouse_position = ui.mouse_position
local ui_get = ui.get
local ui_set = ui.set
local ui_set_visible = ui.set_visible
local ui_set_callback = ui.set_callback

local entity_get_local_player = entity.get_local_player
local entity_get_players = entity.get_players
local entity_get_prop = entity.get_prop
local entity_set_prop = entity.set_prop
local entity_get_origin = entity.get_origin
local entity_hitbox_position = entity.hitbox_position
local entity_is_alive = entity.is_alive
local entity_is_dormant = entity.is_dormant
local entity_is_enemy = entity.is_enemy
local entity_get_player_name = entity.get_player_name
local entity_get_player_weapon = entity.get_player_weapon
local entity_get_classname = entity.get_classname
local entity_get_esp_data = entity.get_esp_data

local client_eye_position = client.eye_position
local client_trace_bullet = client.trace_bullet
local client_trace_line = client.trace_line
local client_current_threat = client.current_threat
local client_latency = client.latency
local client_screen_size = client.screen_size
local client_userid_to_entindex = client.userid_to_entindex
local client_key_state = client.key_state
local client_color_log = client.color_log
local client_exec = client.exec

local globals_curtime = globals.curtime
local globals_realtime = globals.realtime
local globals_frametime = globals.frametime
local globals_tickcount = globals.tickcount
local globals_tickinterval = globals.tickinterval
local globals_maxplayers = globals.maxplayers

local renderer_rectangle = renderer.rectangle
local renderer_gradient = renderer.gradient
local renderer_circle = renderer.circle
local renderer_circle_outline = renderer.circle_outline
local renderer_line = renderer.line
local renderer_text = renderer.text
local renderer_measure_text = renderer.measure_text
local renderer_blur = renderer.blur
local renderer_world_to_screen = renderer.world_to_screen

local plist_set = plist.set
local plist_get = plist.get

-- Optional AnimState / AnimLayer telemetry via gamesense/entity (graceful fallback if missing)
local has_c_entity, c_entity = pcall(require, "gamesense/entity")
if not has_c_entity or type(c_entity) ~= "table" or type(c_entity.new) ~= "function" then
    c_entity = nil
end

--------------------------------------------------------------------------
--                              SCRIPT INFO                             --
--------------------------------------------------------------------------

local SCRIPT_BUILD = "release"
local DB_KEY = "seleneresolverxoxoxoxo"
local GUI_DB_KEY = "seleneresolverguixoxoxoxo"

local function resolve_username()
    if type(_G.loader) == "table" and type(_G.loader.user) == "string" and #_G.loader.user > 0 then
        return _G.loader.user
    end
    if type(_G._USER_NAME) == "string" and #_G._USER_NAME > 0 then
        return _G._USER_NAME
    end
    if type(_USER_NAME) == "string" and #_USER_NAME > 0 then
        return _USER_NAME
    end
    local ok, name = pcall(function()
        return panorama.open().MyPersonaAPI.GetName()
    end)
    if ok and type(name) == "string" and #name > 0 then
        return name:sub(1, 18)
    end
    return "user"
end

local SCRIPT_USER = resolve_username()

--------------------------------------------------------------------------
--                        GAMESENSE UI REFERENCES                       --
--------------------------------------------------------------------------

local function safe_ref(tab, grp, name)
    local ok, a, b = pcall(ui_reference, tab, grp, name)
    if ok then return a, b end
    return nil, nil
end

local menu_color_ref = safe_ref("MISC", "Settings", "Menu color")
local ref_mp_scale   = safe_ref("RAGE", "Aimbot", "Multi-point scale")
local ref_acc_boost  = safe_ref("RAGE", "Other", "Accuracy boost")
local ref_delay_shot = safe_ref("RAGE", "Other", "Delay shot")
local ref_slow_1, ref_slow_2 = safe_ref("AA", "Other", "Slow motion")
local ref_peek_1, ref_peek_2 = safe_ref("RAGE", "Other", "Quick peek assist")

--------------------------------------------------------------------------
--                         MATH & ANGLE UTILS                           --
--------------------------------------------------------------------------

local DEG2RAD = 0.017453292519943295
local RAD2DEG = 57.29577951308232

local function clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function lerp(a, b, t)
    return a + (b - a) * t
end

local function map_range(v, in_min, in_max, out_min, out_max)
    local t = clamp((v - in_min) / math_max(1e-6, in_max - in_min), 0, 1)
    return out_min + (out_max - out_min) * t
end

local function normalize_angle(a)
    if a == nil or a ~= a then return 0 end
    if a >= -180 and a <= 180 then return a end
    return ((a + 180) % 360) - 180
end

local function angle_diff(a, b)
    return normalize_angle((a or 0) - (b or 0))
end

-- Wrap-safe circular midpoint of two angles in degrees
local function angle_midpoint(a, b)
    local ra, rb = a * DEG2RAD, b * DEG2RAD
    return normalize_angle(math_atan2(math_sin(ra) + math_sin(rb), math_cos(ra) + math_cos(rb)) * RAD2DEG)
end

local function round_int(v)
    return math_floor(v + 0.5)
end

-- Exact CS:GO CCSGOPlayerAnimState max-body-yaw scaling (weapon & scope aware)
local WEP_MAX_SPEED = {
    CWeaponAWP = { 200, 100 },
    CWeaponSCAR20 = { 215, 120 },
    CWeaponG3SG1 = { 215, 120 },
    CWeaponSSG08 = { 230, 230 },
    CAK47 = { 215, 215 },
    CWeaponM4A1 = { 225, 225 },
    CWeaponAug = { 220, 150 },
    CWeaponSG556 = { 210, 150 },
    CDEagle = { 230, 230 },
    CWeaponElite = { 240, 240 },
    CWeaponFiveSeven = { 240, 240 },
    CWeaponGlock = { 240, 240 },
    CWeaponHKP2000 = { 240, 240 },
    CWeaponP250 = { 240, 240 },
    CWeaponTec9 = { 240, 240 },
    CKnife = { 250, 250 },
}

local function get_enemy_max_speed(wep_cls, is_scoped)
    local row = wep_cls and WEP_MAX_SPEED[wep_cls]
    if row then
        return is_scoped and row[2] or row[1]
    end
    return is_scoped and 130 or 230
end

local function get_max_desync(speed_2d, duck_amount, on_ground, max_speed, walk_to_run_anim)
    if not on_ground then
        return clamp(34 - clamp(speed_2d / 320, 0, 1) * 6, 26, 34)
    end
    local run_spd = (type(max_speed) == "number" and max_speed > 20) and max_speed or 230
    local speed_frac = clamp(speed_2d / run_spd, 0, 1)
    local walk_to_run = type(walk_to_run_anim) == "number"
        and clamp(walk_to_run_anim, 0, 1)
        or clamp((speed_2d - run_spd * 0.42) / math_max(1, run_spd * 0.45), 0, 1)
    local modifier = ((walk_to_run * -0.3) - 0.2) * speed_frac + 1.0
    local duck_frac = clamp(duck_amount or 0, 0, 1)
    if duck_frac > 0 then
        local duck_speed = clamp(speed_2d / math_max(1, run_spd * 0.34), 0, 1)
        modifier = modifier + (duck_frac * duck_speed * (0.5 - modifier))
    end
    return clamp(58.0 * modifier, 28, 58)
end

local function safe_plist_set(ent, prop, val)
    pcall(plist_set, ent, prop, val)
end

local function safe_plist_get(ent, prop)
    if type(plist_get) ~= "function" then return nil end
    local ok, val = pcall(plist_get, ent, prop)
    if ok then return val end
    return nil
end

local function sample_normal()
    local u1 = math_max(1e-7, math_random())
    local u2 = math_random()
    return math_sqrt(-2.0 * math_log(u1)) * math_cos(6.283185307179586 * u2)
end

-- Exact Marsaglia-Tsang Gamma -> Beta sampler (bounded loop) for true Thompson Sampling
local function sample_gamma(shape)
    if shape < 1.0 then
        local u = math_max(1e-7, math_random())
        return sample_gamma(shape + 1.0) * (u ^ (1.0 / shape))
    end
    local d = shape - 1.0 / 3.0
    local c = 1.0 / math_sqrt(9.0 * d)
    for _ = 1, 16 do
        local x = sample_normal()
        local v = 1.0 + c * x
        if v > 0 then
            v = v * v * v
            local u = math_max(1e-7, math_random())
            local x2 = x * x
            if u < 1.0 - 0.0331 * (x2 * x2) then return d * v end
            if math_log(u) < 0.5 * x2 + d * (1.0 - v + math_log(v)) then return d * v end
        end
    end
    return d
end

local function sample_beta(a, b)
    local ga = sample_gamma(math_max(0.1, a))
    local gb = sample_gamma(math_max(0.1, b))
    local s = ga + gb
    if s <= 1e-9 then return a / (a + b) end
    return ga / s
end

local HITGROUP_NAMES = {
    [0] = "generic", [1] = "head", [2] = "chest", [3] = "stomach",
    [4] = "l-arm",   [5] = "r-arm", [6] = "l-leg", [7] = "r-leg", [10] = "gear",
}

--------------------------------------------------------------------------
--                            SHARED STATE                              --
--------------------------------------------------------------------------

local session_stats = {
    hits = 0,
    misses = 0,
    pred_errors = 0,
    ai_hits = 0,
    def_hits = 0,
    jitter_hits = 0,
    flick_hits = 0,
    onshot_hits = 0,
    recent_shots = {}, -- ring of last 12 outcomes: "H" | "M" | "P" | "S"
}

local function push_shot_outcome(code)
    local t = session_stats.recent_shots
    t[#t + 1] = code
    if #t > 12 then table_remove(t, 1) end
end

local cfg = {
    enabled = false,
    section = "home",
    preset = "ai hybrid",
    resolver_mode = "ai hybrid",

    -- Core resolver modules
    jitter = true,
    defensive = true,
    flick = true,
    air = true,
    low_delta = true,
    roll = true,
    anti_freestand = true,
    onshot_boost = true,
    adaptive_sp = false,
    smart_baim = false,
    smart_baim_hp = 42,

    -- Resolver tweaks
    jitter_mode = "phase + ai",
    jitter_antiswitch = true,
    jitter_force_sp = false,
    def_mode = "tickbase + pitch",
    def_pitch_fix = false,
    def_force_sp = false,
    flick_lby = true,
    roll_mode = "auto",
    roll_angle = 45,

    -- Synapse-style Aimtools
    at_enabled = false,
    at_weapon = "G3SG1 / SCAR-20",
    at_peek_helper = false,
    at_peek_vis = "crosshair",
    at_peek_y = 40,
    at_air_stop = false,
    at_air_stop_mode = "on hotkey",
    at_delay_shot = false,
    at_auto_tp = false,

    -- AI Engine v8
    ai_enabled = true,
    ai_persist = true,
    ai_thompson = true,
    ai_transfer = true,
    ai_rate = "balanced",
    ai_explore = 28,
    ai_min_conf = 44,

    -- Prediction Engine v5
    pred_enabled = true,
    pred_auto_ticks = true,
    pred_ticks = 5,
    pred_physics = true,
    pred_wall_clip = true,
    pred_air_curve = true,
    pred_multipoint = true,
    pred_priority = true,
    pred_world_vis = true,
    pred_netcode = "off",

    -- Visuals / GUI
    hud_enabled = true,
    hud_always = false,
    hud_blur = true,
    hud_gauge = true,
    screen_logs = true,
    esp_flags = true,
    trash_talk = false,
    debug_logs = false,
}

local function debug_log(text)
    if not cfg.debug_logs then return end
    client_color_log(178, 154, 236, "[selene] \0")
    client_color_log(222, 224, 234, text)
end

--------------------------------------------------------------------------
--        AI ENGINE v8: HIERARCHICAL BAYES + KERNEL SMOOTHING           --
--------------------------------------------------------------------------

local YAW_ARMS = {
    0.00,   -- 1: Center / overlap
    0.58,   -- 2: Ref-side mid-high
    -0.58,  -- 3: Opp mid-high
    0.85,   -- 4: Ref-side high
    -0.85,  -- 5: Opp high
    1.00,   -- 6: Ref-side full max
    -1.00,  -- 7: Opp full max
    0.34,   -- 8: Ref-side low-delta
    -0.34,  -- 9: Opp low-delta
    0.45,   -- 10: Ref-side jitter/def overlap
    -0.45,  -- 11: Opp jitter/def overlap
}

local ROLL_ARMS = { 1.0, -1.0, 0.65, -0.65, 0.0 }

local function nearest_yaw_arm(signed_yaw, ref_side, max_desync)
    if type(signed_yaw) ~= "number" or math_abs(signed_yaw) <= 7 then
        return 1
    end
    local denom = (ref_side or 1) * math_max(18, max_desync or 58)
    local norm = signed_yaw / denom
    local best_idx, best_dist = 1, 1e9
    for i = 1, #YAW_ARMS do
        local d = math_abs(norm - YAW_ARMS[i])
        if d < best_dist then
            best_dist = d
            best_idx = i
        end
    end
    return best_idx
end

local MODE_PRIORS = {
    JITTER = { 1.75, 1.50, 1.15, 0.95, 0.85, 0.70, 0.70, 1.10, 1.00, 1.60, 1.25 },
    SPIN   = { 1.95, 1.15, 1.15, 0.85, 0.85, 0.65, 0.65, 1.40, 1.40, 1.55, 1.55 },
    DEF    = { 1.85, 1.25, 1.20, 1.00, 0.95, 0.75, 0.75, 1.10, 1.05, 1.60, 1.50 },
    FLICK  = { 1.05, 1.45, 1.75, 1.15, 1.35, 0.95, 1.15, 0.95, 1.05, 1.15, 1.35 },
    AIR    = { 1.70, 1.32, 1.22, 1.38, 1.30, 1.05, 1.00, 1.10, 1.05, 1.30, 1.20 },
    LOW    = { 1.25, 1.00, 0.98, 0.60, 0.58, 0.45, 0.45, 1.95, 1.68, 1.38, 1.25 },
    STATIC = { 1.15, 1.70, 1.35, 1.50, 1.15, 1.12, 0.95, 1.15, 1.00, 1.25, 1.10 },
}

local ai_engine = {} do
    local MAX_PROFILES = 80
    local data = {
        version = 9,
        total_hits = 0,
        total_misses = 0,
        total_updates = 0,
        profiles = {},
        mode_priors = {},
    }
    local dirty = false
    local ai_epoch = 1
    local last_save_time = 0
    local last_confidence = 0
    local last_state_label = "ready"
    local top_arms_pool = {
        { idx = 1, yaw = 0, rate = 0, pulls = 0 },
        { idx = 1, yaw = 0, rate = 0, pulls = 0 },
        { idx = 1, yaw = 0, rate = 0, pulls = 0 },
    }

    local function new_profile(now_stamp)
        local arms, roll = {}, {}
        for i = 1, #YAW_ARMS do arms[i] = { h = 0, m = 0 } end
        for i = 1, #ROLL_ARMS do roll[i] = { h = 0, m = 0 } end
        return { arms = arms, roll = roll, n = 0, ts = now_stamp or 0 }
    end

    local function sanitize_profile(raw)
        if type(raw) ~= "table" or type(raw.arms) ~= "table" then return nil end
        local p = new_profile(type(raw.ts) == "number" and raw.ts or 0)
        p.n = type(raw.n) == "number" and math_max(0, raw.n) or 0
        for i = 1, #YAW_ARMS do
            local a = raw.arms[i]
            if type(a) == "table" then
                p.arms[i].h = clamp(tonumber(a.h) or 0, 0, 200)
                p.arms[i].m = clamp(tonumber(a.m) or 0, 0, 200)
            end
        end
        if type(raw.roll) == "table" then
            for i = 1, #ROLL_ARMS do
                local r = raw.roll[i]
                if type(r) == "table" then
                    p.roll[i].h = clamp(tonumber(r.h) or 0, 0, 200)
                    p.roll[i].m = clamp(tonumber(r.m) or 0, 0, 200)
                end
            end
        end
        return p
    end

    local function prune_if_needed()
        local count = 0
        local oldest_key, oldest_score = nil, 1e18
        for k, p in pairs(data.profiles) do
            count = count + 1
            local score = (p.n or 0) * 10 + (p.ts or 0) * 0.001
            if score < oldest_score then
                oldest_score = score
                oldest_key = k
            end
        end
        if count > MAX_PROFILES and oldest_key then
            data.profiles[oldest_key] = nil
        end
    end

    local function get_profile(key)
        local p = data.profiles[key]
        if not p then
            p = new_profile(globals_realtime())
            data.profiles[key] = p
            prune_if_needed()
        end
        return p
    end

    local function get_mode_profile(mode)
        local mp = data.mode_priors[mode]
        if not mp then
            mp = new_profile(globals_realtime())
            data.mode_priors[mode] = mp
        end
        return mp
    end

    local function learning_params()
        if cfg.ai_rate == "conservative" then
            return 0.78, 0.80, 0.990, 56
        elseif cfg.ai_rate == "aggressive" then
            return 1.35, 1.45, 0.955, 24
        end
        return 1.00, 1.12, 0.975, 38
    end

    function ai_engine.load()
        if type(database) ~= "table" or type(database.read) ~= "function" then
            last_state_label = "ram"
            return
        end
        local ok, saved = pcall(database.read, DB_KEY)
        if not ok or type(saved) ~= "table" or (saved.version ~= 8 and saved.version ~= 9) then
            last_state_label = "fresh"
            return
        end
        data.version = 9
        data.total_hits = math_max(0, tonumber(saved.total_hits) or 0)
        data.total_misses = math_max(0, tonumber(saved.total_misses) or 0)
        data.total_updates = math_max(0, tonumber(saved.total_updates) or 0)
        data.profiles = {}
        data.mode_priors = {}
        if type(saved.profiles) == "table" then
            local loaded = 0
            for k, raw in pairs(saved.profiles) do
                if type(k) == "string" and #k <= 56 and loaded < MAX_PROFILES then
                    local clean = sanitize_profile(raw)
                    if clean then
                        data.profiles[k] = clean
                        loaded = loaded + 1
                    end
                end
            end
        end
        if type(saved.mode_priors) == "table" then
            for m, raw in pairs(saved.mode_priors) do
                if type(m) == "string" and #m <= 16 then
                    local clean = sanitize_profile(raw)
                    if clean then data.mode_priors[m] = clean end
                end
            end
        end
        dirty = false
        ai_epoch = ai_epoch + 1
        last_state_label = data.total_updates > 0 and "loaded" or "fresh"
    end

    function ai_engine.save(force)
        if not cfg.ai_persist then return false end
        if not dirty and not force then return false end
        if type(database) ~= "table" or type(database.write) ~= "function" then return false end
        local now = globals_realtime()
        if not force and (now - last_save_time) < 25.0 then return false end
        local ok = pcall(database.write, DB_KEY, data)
        if ok then
            dirty = false
            last_save_time = now
            return true
        end
        return false
    end

    function ai_engine.reset()
        data = {
            version = 9,
            total_hits = 0,
            total_misses = 0,
            total_updates = 0,
            profiles = {},
            mode_priors = {},
        }
        dirty = true
        ai_epoch = ai_epoch + 1
        last_confidence = 0
        last_state_label = "cleared"
        if cfg.ai_persist and type(database) == "table" and type(database.write) == "function" then
            pcall(database.write, DB_KEY, data)
            dirty = false
        end
    end

    function ai_engine.build_key(mode, speed_2d, on_ground, duck_amount, sub_class)
        local move_cls
        if not on_ground then
            move_cls = duck_amount > 0.55 and "airc" or "air"
            if mode == "AIR" then
                return "AIR:" .. move_cls
            end
            return mode .. ":" .. move_cls .. ":" .. (sub_class or "std")
        elseif speed_2d < 10 then
            move_cls = "stand"
        elseif speed_2d < 85 then
            move_cls = "slow"
        else
            move_cls = "move"
        end
        local duck_cls = duck_amount > 0.55 and "duck" or "up"
        return mode .. ":" .. move_cls .. ":" .. (sub_class or "std") .. ":" .. duck_cls
    end

    local function apply_arm_update(profile, arm_idx, roll_idx, delta_h, delta_m, decay, cap_n)
        local gentle_decay = 1.0 - (1.0 - decay) * 0.35
        for i = 1, #YAW_ARMS do
            local a = profile.arms[i]
            local d = (i == arm_idx) and decay or gentle_decay
            a.h = a.h * d
            a.m = a.m * d
        end

        if arm_idx and profile.arms[arm_idx] then
            local target_val = YAW_ARMS[arm_idx]
            local a = profile.arms[arm_idx]
            a.h = a.h + delta_h
            a.m = a.m + delta_m
            if (a.h + a.m) > cap_n then
                local s = cap_n / (a.h + a.m)
                a.h = a.h * s
                a.m = a.m * s
            end

            -- Smooth neighbor kernel credit assignment (with cap enforcement)
            local radius = delta_h > 0 and 0.19 or 0.16
            for i = 1, #YAW_ARMS do
                if i ~= arm_idx then
                    local dist = math_abs(YAW_ARMS[i] - target_val)
                    if dist <= radius then
                        local k = (1.0 - dist / (radius + 0.05)) * (delta_h > 0 and 0.30 or 0.24)
                        local nb = profile.arms[i]
                        nb.h = nb.h + delta_h * k
                        nb.m = nb.m + delta_m * k
                        if (nb.h + nb.m) > cap_n then
                            local s = cap_n / (nb.h + nb.m)
                            nb.h = nb.h * s
                            nb.m = nb.m * s
                        end
                    end
                end
            end
        end

        if roll_idx and profile.roll[roll_idx] then
            local r = profile.roll[roll_idx]
            r.h = r.h * decay + delta_h
            r.m = r.m * decay + delta_m
            if (r.h + r.m) > cap_n then
                local s = cap_n / (r.h + r.m)
                r.h = r.h * s
                r.m = r.m * s
            end
        end

        local eff_n = 0
        for i = 1, #YAW_ARMS do
            eff_n = eff_n + profile.arms[i].h + profile.arms[i].m
        end
        profile.n = eff_n
    end

    function ai_engine.select_yaw_arm(key, mode, rec, ref_side, max_desync)
        local p = data.profiles[key]
        local mp = cfg.ai_transfer and data.mode_priors[mode] or nil
        local priors = MODE_PRIORS[mode] or MODE_PRIORS.STATIC

        local explore_frac = (cfg.ai_explore or 28) / 100.0
        local total_n = (p and p.n or 0) + (mp and mp.n * 0.35 or 0)
        local log_total = math_log(math_max(1, total_n) + 1.0)
        local side = ref_side or 1
        local max_d = max_desync or 58

        local tried = rec.ai_failed_arms
        local missed_yaws = rec.missed_yaws
        local cur_t = globals_curtime()

        local block_radius = clamp(max_d * 0.24, 7, 14)

        local function is_yaw_blocked(arm_idx)
            if tried[arm_idx] and rec.ai_failed_mode == mode then return true end
            if missed_yaws and #missed_yaws > 0 then
                local cand = clamp(round_int(side * max_d * YAW_ARMS[arm_idx]), -60, 60)
                for j = 1, #missed_yaws do
                    local entry = missed_yaws[j]
                    if type(entry) == "table" and entry.mode == mode and (cur_t - entry.at) <= 12.0 then
                        if math_abs(cand - entry.yaw) <= block_radius then
                            return true
                        end
                    end
                end
            end
            return false
        end

        local all_blocked = true
        for i = 1, #YAW_ARMS do
            if not is_yaw_blocked(i) then
                all_blocked = false
                break
            end
        end
        if all_blocked then
            rec.ai_failed_arms = {}
            rec.missed_yaws = {}
            tried = rec.ai_failed_arms
            missed_yaws = rec.missed_yaws
        end

        local fine_n = p and p.n or 0
        local transfer_w = (mp and mp.n > 0) and (4.0 / (fine_n + 4.0)) * 0.55 or 0

        local use_cached_ts = cfg.ai_thompson
            and rec.ai_ts_epoch == ai_epoch
            and rec.ai_ts_key == key
            and rec.ai_ts_side == side
            and rec.ai_ts_ver == data.total_updates
            and rec.ai_ts_misses == rec.misses
            and rec.ai_ts_arm ~= nil
            and (globals_realtime() < (rec.ai_ts_until or 0))
            and not is_yaw_blocked(rec.ai_ts_arm)

        local live_tbl = rec.live_arm_bias and rec.live_arm_bias[mode] or nil
        local match_tbl = rec.match_arm_bias and rec.match_arm_bias[mode] or nil
        local best_idx, best_score, best_mean, best_pulls, best_enemy_bias = 1, -1e9, 0.5, 0, 0

        if use_cached_ts then
            best_idx = rec.ai_ts_arm
            local fh = p and p.arms[best_idx].h or 0
            local fm = p and p.arms[best_idx].m or 0
            local mh = (mp and mp.arms[best_idx].h or 0) * transfer_w
            local mm = (mp and mp.arms[best_idx].m or 0) * transfer_w
            local eff_h, eff_m = fh + mh, fm + mm
            best_pulls = eff_h + eff_m
            local alpha = eff_h + (priors[best_idx] or 1.0)
            best_mean = alpha / (alpha + eff_m + 1.25)
            local lb = live_tbl and live_tbl[best_idx] or 0
            local mb = match_tbl and match_tbl[best_idx] or 0
            best_enemy_bias = lb + mb * 0.78
        else
            for i = 1, #YAW_ARMS do
                local fh = p and p.arms[i].h or 0
                local fm = p and p.arms[i].m or 0
                local mh = (mp and mp.arms[i].h or 0) * transfer_w
                local mm = (mp and mp.arms[i].m or 0) * transfer_w
                local eff_h, eff_m = fh + mh, fm + mm
                local pulls = eff_h + eff_m

                local alpha = eff_h + (priors[i] or 1.0)
                local beta = eff_m + 1.25
                local denom = alpha + beta
                local mean = alpha / denom

                local score
                if cfg.ai_thompson then
                    local exploit_damp = (rec.misses == 0 and eff_h >= 2.0 and eff_m < 0.5) and 0.40 or 1.0
                    local temp = clamp(0.35 + explore_frac * 0.85, 0.25, 1.0) * exploit_damp
                    score = lerp(mean, sample_beta(alpha, beta), temp)
                else
                    local ucb = (explore_frac * 0.62) * math_sqrt(log_total / (pulls + 1.0))
                    score = mean + ucb
                end

                -- Mode-isolated per-enemy in-match memory (strongly outweighs stale cross-match DB priors)
                local live_bias = live_tbl and live_tbl[i] or 0
                local match_bias = match_tbl and match_tbl[i] or 0
                local enemy_bias = live_bias + match_bias * 0.78
                score = score + enemy_bias

                if is_yaw_blocked(i) then
                    score = score - 2.00
                end

                if score > best_score then
                    best_score = score
                    best_idx = i
                    best_mean = mean
                    best_pulls = pulls
                    best_enemy_bias = enemy_bias
                end
            end

            if cfg.ai_thompson then
                rec.ai_ts_epoch = ai_epoch
                rec.ai_ts_key = key
                rec.ai_ts_side = side
                rec.ai_ts_ver = data.total_updates
                rec.ai_ts_misses = rec.misses
                rec.ai_ts_arm = best_idx
                rec.ai_ts_until = globals_realtime() + 1.6
            end
        end

        local eff_pulls = best_pulls + math_max(0, best_enemy_bias * 3.5)
        local sample_weight = eff_pulls / (eff_pulls + 2.6)
        local enemy_boost = clamp(best_enemy_bias * 0.22, -0.25, 0.28)
        local conf = clamp(sample_weight * best_mean + enemy_boost, 0, 1)
        last_confidence = conf
        if best_pulls >= 2.5 and conf >= (cfg.ai_min_conf / 100.0) then
            last_state_label = string_format("locked %d%%", round_int(conf * 100))
        elseif data.total_updates > 0 then
            last_state_label = string_format("learning (%d)", data.total_updates)
        else
            last_state_label = "exploring"
        end

        return best_idx, YAW_ARMS[best_idx], conf
    end

    function ai_engine.select_roll_arm(key, rec)
        local p = data.profiles[key]
        local tried = rec.ai_failed_roll
        local all_tried = true
        for i = 1, #ROLL_ARMS do
            if not tried[i] then all_tried = false break end
        end
        if all_tried then
            rec.ai_failed_roll = {}
            tried = rec.ai_failed_roll
        end

        local best_idx, best_score = 1, -1e9
        for i = 1, #ROLL_ARMS do
            local h = p and p.roll[i].h or 0
            local m = p and p.roll[i].m or 0
            local score = (h + 1.0) / (h + m + 2.0) + (tried[i] and -1.5 or 0)
            if score > best_score then
                best_score = score
                best_idx = i
            end
        end
        return best_idx, ROLL_ARMS[best_idx]
    end

    function ai_engine.record_hit(key, mode, arm_idx, roll_idx, hitgroup, bt_ticks)
        if not cfg.ai_enabled or type(key) ~= "string" then return end
        local hit_w, _, decay, cap_n = learning_params()
        local hg_mult = (hitgroup == 1) and 1.40 or 0.55
        local bt_mult = (type(bt_ticks) == "number" and bt_ticks > 6) and 0.35 or 1.0
        local w = hit_w * hg_mult * bt_mult

        local p = get_profile(key)
        p.ts = globals_realtime()
        apply_arm_update(p, arm_idx, roll_idx, w, 0, decay, cap_n)

        if mode then
            local mp = get_mode_profile(mode)
            mp.ts = globals_realtime()
            apply_arm_update(mp, arm_idx, roll_idx, w * 0.72, 0, decay, cap_n)
        end

        data.total_hits = data.total_hits + 1
        data.total_updates = data.total_updates + 1
        dirty = true
    end

    function ai_engine.record_miss(key, mode, arm_idx, roll_idx)
        if not cfg.ai_enabled or type(key) ~= "string" then return end
        local _, miss_w, decay, cap_n = learning_params()

        local p = get_profile(key)
        p.ts = globals_realtime()
        apply_arm_update(p, arm_idx, roll_idx, 0, miss_w, decay, cap_n)

        if mode then
            local mp = get_mode_profile(mode)
            mp.ts = globals_realtime()
            apply_arm_update(mp, arm_idx, roll_idx, 0, miss_w * 0.68, decay, cap_n)
        end

        data.total_misses = data.total_misses + 1
        data.total_updates = data.total_updates + 1
        dirty = true
    end

    function ai_engine.stats()
        local prof_count = 0
        for _ in pairs(data.profiles) do prof_count = prof_count + 1 end
        local tot = data.total_hits + data.total_misses
        local pct = tot > 0 and (data.total_hits / tot) * 100 or 100.0
        return prof_count, data.total_updates, pct, last_confidence, last_state_label
    end

    -- Zero-allocation O(N) top-3 arms scan with live per-enemy bias for accurate AI GUI display
    function ai_engine.top_arms(key, mode, ref_side, max_desync, rec)
        local eff_mode = mode or "STATIC"
        local p = key and data.profiles[key] or nil
        local mp = (cfg.ai_transfer and mode) and data.mode_priors[mode] or nil
        local priors = MODE_PRIORS[eff_mode] or MODE_PRIORS.STATIC
        local fine_n = p and p.n or 0
        local tw = (mp and mp.n > 0) and (4.0 / (fine_n + 4.0)) * 0.55 or 0
        local side = ref_side or 1
        local max_d = max_desync or 58
        local live_tbl = rec and rec.live_arm_bias and rec.live_arm_bias[eff_mode] or nil
        local match_tbl = rec and rec.match_arm_bias and rec.match_arm_bias[eff_mode] or nil

        local b1_s, b2_s, b3_s = -1e9, -1e9, -1e9
        local b1_i, b2_i, b3_i = 1, 2, 3
        local b1_r, b2_r, b3_r = 0.5, 0.5, 0.5
        local b1_p, b2_p, b3_p = 0, 0, 0

        for i = 1, #YAW_ARMS do
            local eh = (p and p.arms[i].h or 0) + (mp and mp.arms[i].h or 0) * tw
            local em = (p and p.arms[i].m or 0) + (mp and mp.arms[i].m or 0) * tw
            local a = eh + (priors[i] or 1.0)
            local b = em + 1.25
            local mean = a / (a + b)
            local bias = (live_tbl and live_tbl[i] or 0) + (match_tbl and match_tbl[i] or 0) * 0.78
            local rank_score = mean + bias * 0.35
            local disp_rate = clamp(mean + bias * 0.20, 0, 1)
            local pulls = eh + em

            if rank_score > b1_s then
                b3_s, b3_i, b3_r, b3_p = b2_s, b2_i, b2_r, b2_p
                b2_s, b2_i, b2_r, b2_p = b1_s, b1_i, b1_r, b1_p
                b1_s, b1_i, b1_r, b1_p = rank_score, i, disp_rate, pulls
            elseif rank_score > b2_s then
                b3_s, b3_i, b3_r, b3_p = b2_s, b2_i, b2_r, b2_p
                b2_s, b2_i, b2_r, b2_p = rank_score, i, disp_rate, pulls
            elseif rank_score > b3_s then
                b3_s, b3_i, b3_r, b3_p = rank_score, i, disp_rate, pulls
            end
        end

        local t1, t2, t3 = top_arms_pool[1], top_arms_pool[2], top_arms_pool[3]
        t1.idx, t1.yaw, t1.rate, t1.pulls = b1_i, clamp(round_int(side * max_d * YAW_ARMS[b1_i]), -60, 60), b1_r, b1_p
        t2.idx, t2.yaw, t2.rate, t2.pulls = b2_i, clamp(round_int(side * max_d * YAW_ARMS[b2_i]), -60, 60), b2_r, b2_p
        t3.idx, t3.yaw, t3.rate, t3.pulls = b3_i, clamp(round_int(side * max_d * YAW_ARMS[b3_i]), -60, 60), b3_r, b3_p
        return t1, t2, t3
    end
end

ai_engine.load()

--------------------------------------------------------------------------
--                  SYNAPSE AIMTOOLS WEAPON DEFINITIONS                 --
--------------------------------------------------------------------------

local AT_WEAPONS = {
    "G3SG1 / SCAR-20",
    "SSG 08",
    "AWP",
    "R8 Revolver",
    "Desert Eagle",
    "Pistol",
    "Zeus",
}

local AT_WEAPON_IDS = {
    ["G3SG1 / SCAR-20"] = { 11, 38 },
    ["SSG 08"]          = { 40 },
    ["AWP"]             = { 9 },
    ["R8 Revolver"]     = { 64 },
    ["Desert Eagle"]    = { 1 },
    ["Pistol"]          = { 2, 3, 4, 30, 32, 36, 61, 63 },
    ["Zeus"]            = { 31 },
}

local AT_ID_TO_INDEX = {}
for idx = 1, #AT_WEAPONS do
    local ids = AT_WEAPON_IDS[AT_WEAPONS[idx]]
    for j = 1, #ids do
        AT_ID_TO_INDEX[ids[j]] = idx
    end
end

--------------------------------------------------------------------------
--                     RECODED SELENE.WS MENU (v5)                      --
--------------------------------------------------------------------------

local TAB, CONTAINER = "RAGE", "Other"

local reset_gui_position = function() end
local restore_aimtools_overrides = function() end

local menu = {
    wings   = ui_new_label(TAB, CONTAINER, "        ¨˜”*°• selene.resolver •°*”˜¨"),
    welcome = ui_new_label(TAB, CONTAINER, "\a78788AFF  welcome ~ " .. SCRIPT_USER:lower()),
    enabled = ui_new_checkbox(TAB, CONTAINER, "\aC4A8F0FFenable selene resolver"),
    section = ui_new_combobox(TAB, CONTAINER, "\nSelene Tab", {
        "home",
        "resolver",
        "aimtools",
        "ai",
        "prediction",
        "visuals",
    }),

    -- [home]
    preset = ui_new_combobox(TAB, CONTAINER, "  ~  preset", {
        "ai hybrid",
        "predictive",
        "adaptive",
        "safe",
        "custom",
    }),
    resolver_mode = ui_new_combobox(TAB, CONTAINER, "  ~  resolver mode", {
        "ai hybrid",
        "predictive",
        "adaptive",
        "safe",
    }),
    modules = ui_new_multiselect(TAB, CONTAINER, "  ~  active modules", {
        "jitter",
        "defensive",
        "flick",
        "air",
        "low delta",
        "roll",
    }),
    anti_freestand     = ui_new_checkbox(TAB, CONTAINER, "6-ray anti-freestand"),
    onshot_boost       = ui_new_checkbox(TAB, CONTAINER, "on-shot backtrack boost"),
    adaptive_safepoint = ui_new_checkbox(TAB, CONTAINER, "adaptive safepoint"),
    smart_baim         = ui_new_checkbox(TAB, CONTAINER, "armor-aware lethal body aim"),
    smart_baim_hp      = ui_new_slider(TAB, CONTAINER, "  ~  lethal hp", 10, 92, 42, true, "hp"),
    override_key       = ui_new_hotkey(TAB, CONTAINER, "  ~  manual side flip / override"),

    -- [resolver]
    jitter_mode       = ui_new_combobox(TAB, CONTAINER, "  ~  jitter logic", {
        "phase + ai",
        "phase lock",
        "center",
        "on miss",
    }),
    jitter_antiswitch = ui_new_checkbox(TAB, CONTAINER, "  ~  anti-switch & 3-way clamp"),
    jitter_force_sp   = ui_new_checkbox(TAB, CONTAINER, "  ~  jitter safepoint"),
    def_mode          = ui_new_combobox(TAB, CONTAINER, "  ~  defensive logic", {
        "tickbase + pitch",
        "center safe",
        "aggressive",
    }),
    def_pitch_fix     = ui_new_checkbox(TAB, CONTAINER, "  ~  defensive pitch fix"),
    def_force_sp      = ui_new_checkbox(TAB, CONTAINER, "  ~  defensive safepoint"),
    flick_lby         = ui_new_checkbox(TAB, CONTAINER, "lby & periodic fake-flick sync"),
    roll_mode         = ui_new_combobox(TAB, CONTAINER, "  ~  roll mode", {
        "auto",
        "on key",
        "slow / crouch",
    }),
    roll_key          = ui_new_hotkey(TAB, CONTAINER, "  ~  force roll"),
    roll_angle        = ui_new_slider(TAB, CONTAINER, "  ~  roll angle", -90, 90, 45, true, "°"),

    -- [aimtools] (Synapse-style per-weapon Aimtools + Rage helpers)
    at_enabled        = ui_new_checkbox(TAB, CONTAINER, "\aC4A8F0FFenable aimtools"),
    at_weapon         = ui_new_combobox(TAB, CONTAINER, "  ~  weapon group", AT_WEAPONS),
    at_weapons_cfg    = {},

    at_peek_helper    = ui_new_checkbox(TAB, CONTAINER, "peek helper"),
    at_peek_vis       = ui_new_combobox(TAB, CONTAINER, "  ~  peek visual", { "crosshair", "world lines" }),
    at_peek_y         = ui_new_slider(TAB, CONTAINER, "  ~  crosshair y offset", -200, 200, 38, true, "px"),
    at_air_stop       = ui_new_checkbox(TAB, CONTAINER, "air stop"),
    at_air_stop_mode  = ui_new_combobox(TAB, CONTAINER, "  ~  air stop mode", { "on hotkey", "cycle", "high priority" }),
    at_air_stop_key   = ui_new_hotkey(TAB, CONTAINER, "  ~  air stop hotkey"),
    at_delay_shot     = ui_new_checkbox(TAB, CONTAINER, "delay shot on key"),
    at_delay_key      = ui_new_hotkey(TAB, CONTAINER, "  ~  delay shot hotkey", true),
    at_auto_tp        = ui_new_checkbox(TAB, CONTAINER, "automatic air teleport"),
    at_auto_tp_key    = ui_new_hotkey(TAB, CONTAINER, "  ~  auto teleport hotkey", true),

    -- [ai]
    ai_enabled  = ui_new_checkbox(TAB, CONTAINER, "hierarchical ai engine v1"),
    ai_persist  = ui_new_checkbox(TAB, CONTAINER, "  ~  persistent memory"),
    ai_thompson = ui_new_checkbox(TAB, CONTAINER, "  ~  thompson sampling"),
    ai_transfer = ui_new_checkbox(TAB, CONTAINER, "  ~  cross-mode transfer"),
    ai_rate     = ui_new_combobox(TAB, CONTAINER, "  ~  learning speed", { "conservative", "balanced", "aggressive" }),
    ai_explore  = ui_new_slider(TAB, CONTAINER, "  ~  exploration", 5, 80, 28, true, "%"),
    ai_min_conf = ui_new_slider(TAB, CONTAINER, "  ~  lock confidence", 20, 80, 44, true, "%"),
    ai_mem_info = ui_new_label(TAB, CONTAINER, "\a7E7E90FF  ~  0 profiles  •  0 shots"),

    -- [prediction]
    pred_enabled    = ui_new_checkbox(TAB, CONTAINER, "kinematic peek prediction v1"),
    pred_auto_ticks = ui_new_checkbox(TAB, CONTAINER, "  ~  auto latency & choke ticks"),
    pred_ticks      = ui_new_slider(TAB, CONTAINER, "  ~  lookahead ticks", 2, 12, 5, true, "t"),
    pred_physics    = ui_new_checkbox(TAB, CONTAINER, "  ~  accel & counter-strafe physics"),
    pred_wall_clip  = ui_new_checkbox(TAB, CONTAINER, "  ~  wall-collision trace clip"),
    pred_air_curve  = ui_new_checkbox(TAB, CONTAINER, "  ~  curved air-strafe sim"),
    pred_multipoint = ui_new_checkbox(TAB, CONTAINER, "  ~  head + chest + pelvis scan"),
    pred_priority   = ui_new_checkbox(TAB, CONTAINER, "  ~  highest-threat priority"),
    pred_world_vis  = ui_new_checkbox(TAB, CONTAINER, "  ~  3d world peek marker"),
    pred_netcode    = ui_new_combobox(TAB, CONTAINER, "  ~  interp preset", {
        "off",
        "auto",
        "low ping",
        "mid ping",
        "high ping",
    }),

    -- [visuals]
    accent_mode  = ui_new_combobox(TAB, CONTAINER, "accent color", { "GameSense", "Custom", "Xmas" }),
    accent_color = ui.new_color_picker(TAB, CONTAINER, "accent custom color", 110, 195, 255, 255),
    hud_enabled = ui_new_checkbox(TAB, CONTAINER, "floating selene gui"),
    hud_always  = ui_new_checkbox(TAB, CONTAINER, "  ~  show in-game"),
    hud_blur    = ui_new_checkbox(TAB, CONTAINER, "  ~  frosted glass blur"),
    hud_gauge   = ui_new_checkbox(TAB, CONTAINER, "  ~  desync angle bar"),
    screen_logs = ui_new_checkbox(TAB, CONTAINER, "screen hit / miss logs"),
    esp_flags   = ui_new_checkbox(TAB, CONTAINER, "esp flags"),
    trash_talk  = ui_new_checkbox(TAB, CONTAINER, "trash talk"),
    debug_logs  = ui_new_checkbox(TAB, CONTAINER, "debug console"),
}

-- Create per-weapon Synapse Aimtools controls (unique names per weapon group)
for i = 1, #AT_WEAPONS do
    local wname = AT_WEAPONS[i]
    local tag = "[" .. wname .. "] "
    menu.at_weapons_cfg[i] = {
        force_baim  = ui_new_checkbox(TAB, CONTAINER, tag .. "override prefer body aim"),
        baim_select = ui_new_multiselect(TAB, CONTAINER, tag .. "baim on", { "Enemy health < X", "Enemy higher than you" }),
        baim_hp     = ui_new_slider(TAB, CONTAINER, tag .. "baim hp", 20, 100, 92, true, "hp"),

        force_sp    = ui_new_checkbox(TAB, CONTAINER, tag .. "override prefer safe point"),
        sp_select   = ui_new_multiselect(TAB, CONTAINER, tag .. "safepoint on", { "Enemy health < X", "Enemy higher than you" }),
        sp_hp       = ui_new_slider(TAB, CONTAINER, tag .. "safepoint hp", 20, 100, 92, true, "hp"),

        multipoints = ui_new_checkbox(TAB, CONTAINER, tag .. "override multi-point scale"),
        m_stand     = ui_new_slider(TAB, CONTAINER, tag .. "mp standing", 25, 100, 62, true, "%"),
        m_move      = ui_new_slider(TAB, CONTAINER, tag .. "mp moving", 25, 100, 56, true, "%"),
        m_slow      = ui_new_slider(TAB, CONTAINER, tag .. "mp slow", 25, 100, 60, true, "%"),
        m_duck      = ui_new_slider(TAB, CONTAINER, tag .. "mp duck", 25, 100, 66, true, "%"),
        m_duck_move = ui_new_slider(TAB, CONTAINER, tag .. "mp duck move", 25, 100, 58, true, "%"),

        accuracy    = ui_new_checkbox(TAB, CONTAINER, tag .. "override accuracy boost"),
        ab_mode     = ui_new_combobox(TAB, CONTAINER, tag .. "accuracy boost", { "Low", "Medium", "High", "Maximum" }),
    }
end

local function is_xmas_theme()
    return menu.accent_mode ~= nil and ui_get(menu.accent_mode) == "Xmas"
end

local function get_accent_rgb()
    local mode = menu.accent_mode and ui_get(menu.accent_mode) or "GameSense"
    if mode == "Xmas" then
        return 110, 195, 255
    elseif mode == "Custom" and menu.accent_color then
        local r, g, b = ui_get(menu.accent_color)
        return r or 110, g or 195, b or 255
    end
    local r, g, b = ui_get(menu_color_ref)
    return r or 178, g or 154, b or 236
end

local function update_menu_telemetry()
    if not ui_is_menu_open() then return end
    local r, g, b = get_accent_rgb()
    local hex = string_format("%.2x%.2x%.2xFF", r or 178, g or 154, b or 236)

    if menu.ai_mem_info then
        local profs, updates, ai_pct = ai_engine.stats()
        ui_set(menu.ai_mem_info, string_format(
            "\a%s  ~  \a88889AFF%d profiles  •  %d shots  \a%s(%.0f%%)",
            hex, profs, updates, hex, ai_pct
        ))
    end
    if menu.footer_stats then
        local total = session_stats.hits + session_stats.misses
        local pct = total > 0 and (session_stats.hits / total) * 100 or 100.0
        local sym = is_xmas_theme() and "❄" or "~"
        ui_set(menu.footer_stats, string_format(
            "\a%s%s \a848496FFhits \a6CE07AFF%d  \a484858FF•  \a848496FFmiss \aF05860FF%d  \a%s%.1f%%",
            hex, sym, session_stats.hits, session_stats.misses, hex, pct
        ))
    end
end

menu.ai_save_btn = ui_new_button(TAB, CONTAINER, "save ai memory", function()
    local saved = ai_engine.save(true)
    debug_log(saved and "saved ai v1 memory" or "save skipped")
    update_menu_telemetry()
end)

menu.ai_reset_btn = ui_new_button(TAB, CONTAINER, "clear ai memory", function()
    ai_engine.reset()
    debug_log("cleared ai v1 memory")
    update_menu_telemetry()
end)

menu.reset_gui_btn = ui_new_button(TAB, CONTAINER, "dock gui to menu", function()
    reset_gui_position()
end)

menu.reset_stats_btn = ui_new_button(TAB, CONTAINER, "reset session stats", function()
    session_stats.hits = 0
    session_stats.misses = 0
    session_stats.pred_errors = 0
    session_stats.ai_hits = 0
    session_stats.def_hits = 0
    session_stats.jitter_hits = 0
    session_stats.flick_hits = 0
    session_stats.onshot_hits = 0
    session_stats.recent_shots = {}
    update_menu_telemetry()
end)

menu.at_load_hvh_btn = ui_new_button(TAB, CONTAINER, "load hvh aimtools preset", function()
    -- Auto / SCAR-20 (baim only on low lethal HP, no forced safe point choking shots)
    ui_set(menu.at_weapons_cfg[1].force_baim, true)
    ui_set(menu.at_weapons_cfg[1].baim_select, { "Enemy health < X" })
    ui_set(menu.at_weapons_cfg[1].baim_hp, 48)
    ui_set(menu.at_weapons_cfg[1].force_sp, false)
    ui_set(menu.at_weapons_cfg[1].sp_select, {})
    ui_set(menu.at_weapons_cfg[1].sp_hp, 45)
    ui_set(menu.at_weapons_cfg[1].multipoints, true)
    ui_set(menu.at_weapons_cfg[1].m_stand, 72)
    ui_set(menu.at_weapons_cfg[1].m_move, 66)
    ui_set(menu.at_weapons_cfg[1].m_slow, 68)
    ui_set(menu.at_weapons_cfg[1].m_duck, 76)
    ui_set(menu.at_weapons_cfg[1].m_duck_move, 68)
    ui_set(menu.at_weapons_cfg[1].accuracy, true)
    ui_set(menu.at_weapons_cfg[1].ab_mode, "High")
    -- SSG 08
    ui_set(menu.at_weapons_cfg[2].force_baim, true)
    ui_set(menu.at_weapons_cfg[2].baim_select, { "Enemy health < X" })
    ui_set(menu.at_weapons_cfg[2].baim_hp, 62)
    ui_set(menu.at_weapons_cfg[2].force_sp, false)
    ui_set(menu.at_weapons_cfg[2].sp_select, {})
    ui_set(menu.at_weapons_cfg[2].multipoints, true)
    ui_set(menu.at_weapons_cfg[2].m_stand, 76)
    ui_set(menu.at_weapons_cfg[2].m_move, 70)
    ui_set(menu.at_weapons_cfg[2].m_slow, 72)
    ui_set(menu.at_weapons_cfg[2].m_duck, 78)
    ui_set(menu.at_weapons_cfg[2].m_duck_move, 70)
    ui_set(menu.at_weapons_cfg[2].accuracy, true)
    ui_set(menu.at_weapons_cfg[2].ab_mode, "High")
    -- AWP
    ui_set(menu.at_weapons_cfg[3].force_baim, true)
    ui_set(menu.at_weapons_cfg[3].baim_select, { "Enemy health < X" })
    ui_set(menu.at_weapons_cfg[3].baim_hp, 85)
    ui_set(menu.at_weapons_cfg[3].force_sp, false)
    ui_set(menu.at_weapons_cfg[3].sp_select, {})
    ui_set(menu.at_weapons_cfg[3].sp_hp, 70)
    ui_set(menu.at_weapons_cfg[3].accuracy, true)
    ui_set(menu.at_weapons_cfg[3].ab_mode, "High")
    debug_log("loaded hvh aimtools preset")
end)

menu.footer_stats = ui_new_label(TAB, CONTAINER, "\a707082FF~ hits \a6CE07AFF0  \a484858FF•  \a707082FFmiss \aF05860FF0  \aB29AECFF100.0%")

-- Defaults
ui_set(menu.section, "home")
ui_set(menu.preset, "ai hybrid")
ui_set(menu.resolver_mode, "ai hybrid")
ui_set(menu.modules, { "jitter", "defensive", "flick", "air", "low delta", "roll" })
ui_set(menu.anti_freestand, true)
ui_set(menu.onshot_boost, true)
ui_set(menu.adaptive_safepoint, false)
ui_set(menu.smart_baim, false)
ui_set(menu.smart_baim_hp, 42)

ui_set(menu.jitter_mode, "phase + ai")
ui_set(menu.jitter_antiswitch, true)
ui_set(menu.jitter_force_sp, false)
ui_set(menu.def_mode, "tickbase + pitch")
ui_set(menu.def_pitch_fix, true)
ui_set(menu.def_force_sp, false)
ui_set(menu.flick_lby, true)
ui_set(menu.roll_mode, "auto")

ui_set(menu.at_enabled, true)
ui_set(menu.at_weapon, "G3SG1 / SCAR-20")
ui_set(menu.at_peek_helper, false)
ui_set(menu.at_peek_vis, "crosshair")
ui_set(menu.at_air_stop, false)
ui_set(menu.at_air_stop_mode, "on hotkey")
ui_set(menu.at_delay_shot, false)
ui_set(menu.at_auto_tp, false)

-- Sane HvH defaults for Aimtools per weapon (baim/sp stay opt-in so ragebot never holds shots)
ui_set(menu.at_weapons_cfg[1].force_baim, false)
ui_set(menu.at_weapons_cfg[1].baim_select, { "Enemy health < X" })
ui_set(menu.at_weapons_cfg[1].baim_hp, 55)
ui_set(menu.at_weapons_cfg[1].ab_mode, "High")

ui_set(menu.at_weapons_cfg[2].force_baim, false)
ui_set(menu.at_weapons_cfg[2].baim_select, { "Enemy health < X" })
ui_set(menu.at_weapons_cfg[2].baim_hp, 70)
ui_set(menu.at_weapons_cfg[2].ab_mode, "Maximum")

ui_set(menu.at_weapons_cfg[3].force_baim, false)
ui_set(menu.at_weapons_cfg[3].baim_select, { "Enemy health < X", "Enemy higher than you" })
ui_set(menu.at_weapons_cfg[3].baim_hp, 92)
ui_set(menu.at_weapons_cfg[3].ab_mode, "High")

for i = 4, #AT_WEAPONS do
    ui_set(menu.at_weapons_cfg[i].ab_mode, "High")
end

ui_set(menu.ai_enabled, true)
ui_set(menu.ai_persist, true)
ui_set(menu.ai_thompson, true)
ui_set(menu.ai_transfer, true)
ui_set(menu.ai_rate, "balanced")
ui_set(menu.ai_explore, 28)
ui_set(menu.ai_min_conf, 44)

ui_set(menu.pred_enabled, true)
ui_set(menu.pred_auto_ticks, true)
ui_set(menu.pred_physics, true)
ui_set(menu.pred_wall_clip, true)
ui_set(menu.pred_air_curve, true)
ui_set(menu.pred_multipoint, true)
ui_set(menu.pred_priority, true)
ui_set(menu.pred_world_vis, true)
ui_set(menu.pred_netcode, "off")

ui_set(menu.hud_enabled, true)
ui_set(menu.hud_always, false)
ui_set(menu.hud_blur, true)
ui_set(menu.hud_gauge, true)
ui_set(menu.screen_logs, true)
ui_set(menu.esp_flags, true)
ui_set(menu.trash_talk, false)
ui_set(menu.debug_logs, false)

local function contains(tbl, val)
    if type(tbl) ~= "table" then return false end
    for i = 1, #tbl do
        if tbl[i] == val then return true end
    end
    return false
end

local applying_preset = false

local function apply_preset_if_selected()
    if applying_preset then return end
    local pr = ui_get(menu.preset)
    if pr == "custom" then return end
    applying_preset = true
    if pr == "ai hybrid" then
        ui_set(menu.resolver_mode, "ai hybrid")
        ui_set(menu.modules, { "jitter", "defensive", "flick", "air", "low delta", "roll" })
        ui_set(menu.jitter_mode, "phase + ai")
        ui_set(menu.jitter_antiswitch, true)
        ui_set(menu.jitter_force_sp, false)
        ui_set(menu.def_mode, "tickbase + pitch")
        ui_set(menu.def_pitch_fix, true)
        ui_set(menu.def_force_sp, false)
        ui_set(menu.ai_enabled, true)
        ui_set(menu.ai_thompson, true)
        ui_set(menu.ai_transfer, true)
        ui_set(menu.ai_rate, "balanced")
        ui_set(menu.ai_explore, 28)
        ui_set(menu.anti_freestand, true)
        ui_set(menu.onshot_boost, true)
        ui_set(menu.adaptive_safepoint, false)
        ui_set(menu.smart_baim, false)
        ui_set(menu.pred_enabled, true)
    elseif pr == "predictive" then
        ui_set(menu.resolver_mode, "predictive")
        ui_set(menu.modules, { "jitter", "defensive", "flick", "air", "low delta", "roll" })
        ui_set(menu.jitter_mode, "phase lock")
        ui_set(menu.jitter_antiswitch, true)
        ui_set(menu.jitter_force_sp, false)
        ui_set(menu.def_mode, "aggressive")
        ui_set(menu.def_pitch_fix, true)
        ui_set(menu.def_force_sp, false)
        ui_set(menu.ai_enabled, true)
        ui_set(menu.ai_thompson, true)
        ui_set(menu.ai_rate, "aggressive")
        ui_set(menu.ai_explore, 40)
        ui_set(menu.anti_freestand, true)
        ui_set(menu.onshot_boost, true)
        ui_set(menu.adaptive_safepoint, false)
        ui_set(menu.smart_baim, false)
        ui_set(menu.pred_enabled, true)
    elseif pr == "adaptive" then
        ui_set(menu.resolver_mode, "adaptive")
        ui_set(menu.modules, { "jitter", "defensive", "flick", "air", "low delta", "roll" })
        ui_set(menu.jitter_mode, "phase + ai")
        ui_set(menu.jitter_antiswitch, true)
        ui_set(menu.jitter_force_sp, false)
        ui_set(menu.def_mode, "tickbase + pitch")
        ui_set(menu.def_pitch_fix, true)
        ui_set(menu.def_force_sp, false)
        ui_set(menu.ai_enabled, true)
        ui_set(menu.ai_rate, "balanced")
        ui_set(menu.ai_explore, 26)
        ui_set(menu.anti_freestand, true)
        ui_set(menu.onshot_boost, true)
        ui_set(menu.adaptive_safepoint, false)
        ui_set(menu.smart_baim, false)
    elseif pr == "safe" then
        ui_set(menu.resolver_mode, "safe")
        ui_set(menu.modules, { "jitter", "defensive", "flick", "low delta" })
        ui_set(menu.jitter_mode, "center")
        ui_set(menu.jitter_antiswitch, true)
        ui_set(menu.jitter_force_sp, true)
        ui_set(menu.def_mode, "center safe")
        ui_set(menu.def_pitch_fix, true)
        ui_set(menu.def_force_sp, true)
        ui_set(menu.ai_enabled, true)
        ui_set(menu.ai_thompson, false)
        ui_set(menu.ai_rate, "conservative")
        ui_set(menu.ai_explore, 18)
        ui_set(menu.anti_freestand, true)
        ui_set(menu.onshot_boost, true)
        ui_set(menu.adaptive_safepoint, true)
    end
    applying_preset = false
end

local function refresh_menu()
    local en = ui_get(menu.enabled) == true
    local sec = ui_get(menu.section) or "home"
    local mods = ui_get(menu.modules)

    cfg.enabled = en
    cfg.section = sec
    cfg.preset = ui_get(menu.preset) or "custom"
    cfg.resolver_mode = ui_get(menu.resolver_mode) or "ai hybrid"
    cfg.jitter = contains(mods, "jitter")
    cfg.defensive = contains(mods, "defensive")
    cfg.flick = contains(mods, "flick")
    cfg.air = contains(mods, "air")
    cfg.low_delta = contains(mods, "low delta")
    cfg.roll = contains(mods, "roll")
    cfg.anti_freestand = ui_get(menu.anti_freestand) == true
    cfg.onshot_boost = ui_get(menu.onshot_boost) == true
    cfg.adaptive_sp = ui_get(menu.adaptive_safepoint) == true
    cfg.smart_baim = ui_get(menu.smart_baim) == true
    cfg.smart_baim_hp = ui_get(menu.smart_baim_hp) or 42

    cfg.jitter_mode = ui_get(menu.jitter_mode) or "phase + ai"
    cfg.jitter_antiswitch = ui_get(menu.jitter_antiswitch) == true
    cfg.jitter_force_sp = ui_get(menu.jitter_force_sp) == true
    cfg.def_mode = ui_get(menu.def_mode) or "tickbase + pitch"
    cfg.def_pitch_fix = ui_get(menu.def_pitch_fix) == true
    cfg.def_force_sp = ui_get(menu.def_force_sp) == true
    cfg.flick_lby = ui_get(menu.flick_lby) == true
    cfg.roll_mode = ui_get(menu.roll_mode) or "auto"
    cfg.roll_angle = ui_get(menu.roll_angle) or 45

    cfg.at_enabled = ui_get(menu.at_enabled) == true
    cfg.at_weapon = ui_get(menu.at_weapon) or AT_WEAPONS[1]
    cfg.at_peek_helper = ui_get(menu.at_peek_helper) == true
    cfg.at_peek_vis = ui_get(menu.at_peek_vis) or "crosshair"
    cfg.at_peek_y = ui_get(menu.at_peek_y) or 38
    cfg.at_air_stop = ui_get(menu.at_air_stop) == true
    cfg.at_air_stop_mode = ui_get(menu.at_air_stop_mode) or "on hotkey"
    cfg.at_delay_shot = ui_get(menu.at_delay_shot) == true
    cfg.at_auto_tp = ui_get(menu.at_auto_tp) == true

    if not en or not cfg.at_enabled then
        restore_aimtools_overrides()
    end

    cfg.ai_enabled = ui_get(menu.ai_enabled) == true
    cfg.ai_persist = ui_get(menu.ai_persist) == true
    cfg.ai_thompson = ui_get(menu.ai_thompson) == true
    cfg.ai_transfer = ui_get(menu.ai_transfer) == true
    cfg.ai_rate = ui_get(menu.ai_rate) or "balanced"
    cfg.ai_explore = ui_get(menu.ai_explore) or 28
    cfg.ai_min_conf = ui_get(menu.ai_min_conf) or 44

    cfg.pred_enabled = ui_get(menu.pred_enabled) == true
    cfg.pred_auto_ticks = ui_get(menu.pred_auto_ticks) == true
    cfg.pred_ticks = ui_get(menu.pred_ticks) or 5
    cfg.pred_physics = ui_get(menu.pred_physics) == true
    cfg.pred_wall_clip = ui_get(menu.pred_wall_clip) == true
    cfg.pred_air_curve = ui_get(menu.pred_air_curve) == true
    cfg.pred_multipoint = ui_get(menu.pred_multipoint) == true
    cfg.pred_priority = ui_get(menu.pred_priority) == true
    cfg.pred_world_vis = ui_get(menu.pred_world_vis) == true
    cfg.pred_netcode = ui_get(menu.pred_netcode) or "off"

    cfg.accent_mode = ui_get(menu.accent_mode) or "GameSense"
    cfg.hud_enabled = ui_get(menu.hud_enabled) == true
    cfg.hud_always = ui_get(menu.hud_always) == true
    cfg.hud_blur = ui_get(menu.hud_blur) == true
    cfg.hud_gauge = ui_get(menu.hud_gauge) == true
    cfg.screen_logs = ui_get(menu.screen_logs) == true
    cfg.esp_flags = ui_get(menu.esp_flags) == true
    cfg.trash_talk = ui_get(menu.trash_talk) == true
    cfg.debug_logs = ui_get(menu.debug_logs) == true

    local in_home = en and sec == "home"
    local in_res  = en and sec == "resolver"
    local in_at   = en and sec == "aimtools"
    local in_ai   = en and sec == "ai"
    local in_pred = en and sec == "prediction"
    local in_vis  = en and sec == "visuals"

    ui_set_visible(menu.section, en)

    ui_set_visible(menu.preset, in_home)
    ui_set_visible(menu.resolver_mode, in_home)
    ui_set_visible(menu.modules, in_home)
    ui_set_visible(menu.anti_freestand, in_home)
    ui_set_visible(menu.onshot_boost, in_home)
    ui_set_visible(menu.adaptive_safepoint, in_home)
    ui_set_visible(menu.smart_baim, in_home)
    ui_set_visible(menu.smart_baim_hp, in_home and cfg.smart_baim)
    ui_set_visible(menu.override_key, in_home)

    ui_set_visible(menu.jitter_mode, in_res and cfg.jitter)
    ui_set_visible(menu.jitter_antiswitch, in_res and cfg.jitter)
    ui_set_visible(menu.jitter_force_sp, in_res and cfg.jitter)
    ui_set_visible(menu.def_mode, in_res and cfg.defensive)
    ui_set_visible(menu.def_pitch_fix, in_res and cfg.defensive)
    ui_set_visible(menu.def_force_sp, in_res and cfg.defensive)
    ui_set_visible(menu.flick_lby, in_res and cfg.flick)
    ui_set_visible(menu.roll_mode, in_res and cfg.roll)
    ui_set_visible(menu.roll_key, in_res and cfg.roll)
    ui_set_visible(menu.roll_angle, in_res and cfg.roll)

    -- Aimtools visibility
    ui_set_visible(menu.at_enabled, in_at)
    ui_set_visible(menu.at_weapon, in_at and cfg.at_enabled)
    for i = 1, #AT_WEAPONS do
        local wc = menu.at_weapons_cfg[i]
        local show_w = in_at and cfg.at_enabled and (cfg.at_weapon == AT_WEAPONS[i])
        local fb = ui_get(wc.force_baim) == true
        local fb_hp = contains(ui_get(wc.baim_select), "Enemy health < X")
        local fsp = ui_get(wc.force_sp) == true
        local fsp_hp = contains(ui_get(wc.sp_select), "Enemy health < X")
        local fmp = ui_get(wc.multipoints) == true
        local facc = ui_get(wc.accuracy) == true

        ui_set_visible(wc.force_baim, show_w)
        ui_set_visible(wc.baim_select, show_w and fb)
        ui_set_visible(wc.baim_hp, show_w and fb and fb_hp)
        ui_set_visible(wc.force_sp, show_w)
        ui_set_visible(wc.sp_select, show_w and fsp)
        ui_set_visible(wc.sp_hp, show_w and fsp and fsp_hp)
        ui_set_visible(wc.multipoints, show_w)
        ui_set_visible(wc.m_stand, show_w and fmp)
        ui_set_visible(wc.m_move, show_w and fmp)
        ui_set_visible(wc.m_slow, show_w and fmp)
        ui_set_visible(wc.m_duck, show_w and fmp)
        ui_set_visible(wc.m_duck_move, show_w and fmp)
        ui_set_visible(wc.accuracy, show_w)
        ui_set_visible(wc.ab_mode, show_w and facc)
    end

    ui_set_visible(menu.at_peek_helper, in_at and cfg.at_enabled)
    ui_set_visible(menu.at_peek_vis, in_at and cfg.at_enabled and cfg.at_peek_helper)
    ui_set_visible(menu.at_peek_y, in_at and cfg.at_enabled and cfg.at_peek_helper and cfg.at_peek_vis == "crosshair")
    ui_set_visible(menu.at_air_stop, in_at and cfg.at_enabled)
    ui_set_visible(menu.at_air_stop_mode, in_at and cfg.at_enabled and cfg.at_air_stop)
    ui_set_visible(menu.at_air_stop_key, in_at and cfg.at_enabled and cfg.at_air_stop and cfg.at_air_stop_mode == "on hotkey")
    ui_set_visible(menu.at_delay_shot, in_at and cfg.at_enabled)
    ui_set_visible(menu.at_delay_key, in_at and cfg.at_enabled and cfg.at_delay_shot)
    ui_set_visible(menu.at_auto_tp, in_at and cfg.at_enabled)
    ui_set_visible(menu.at_auto_tp_key, in_at and cfg.at_enabled and cfg.at_auto_tp)
    ui_set_visible(menu.at_load_hvh_btn, in_at and cfg.at_enabled)

    ui_set_visible(menu.ai_enabled, in_ai)
    ui_set_visible(menu.ai_persist, in_ai and cfg.ai_enabled)
    ui_set_visible(menu.ai_thompson, in_ai and cfg.ai_enabled)
    ui_set_visible(menu.ai_transfer, in_ai and cfg.ai_enabled)
    ui_set_visible(menu.ai_rate, in_ai and cfg.ai_enabled)
    ui_set_visible(menu.ai_explore, in_ai and cfg.ai_enabled)
    ui_set_visible(menu.ai_min_conf, in_ai and cfg.ai_enabled)
    ui_set_visible(menu.ai_mem_info, in_ai)
    ui_set_visible(menu.ai_save_btn, in_ai and cfg.ai_enabled)
    ui_set_visible(menu.ai_reset_btn, in_ai)

    ui_set_visible(menu.pred_enabled, in_pred)
    ui_set_visible(menu.pred_auto_ticks, in_pred and cfg.pred_enabled)
    ui_set_visible(menu.pred_ticks, in_pred and cfg.pred_enabled and not cfg.pred_auto_ticks)
    ui_set_visible(menu.pred_physics, in_pred and cfg.pred_enabled)
    ui_set_visible(menu.pred_wall_clip, in_pred and cfg.pred_enabled)
    ui_set_visible(menu.pred_air_curve, in_pred and cfg.pred_enabled)
    ui_set_visible(menu.pred_multipoint, in_pred and cfg.pred_enabled)
    ui_set_visible(menu.pred_priority, in_pred and cfg.pred_enabled)
    ui_set_visible(menu.pred_world_vis, in_pred and cfg.pred_enabled)
    ui_set_visible(menu.pred_netcode, in_pred)

    ui_set_visible(menu.accent_mode, in_vis)
    ui_set_visible(menu.accent_color, in_vis and cfg.accent_mode == "Custom")
    ui_set_visible(menu.hud_enabled, in_vis)
    ui_set_visible(menu.hud_always, in_vis and cfg.hud_enabled)
    ui_set_visible(menu.hud_blur, in_vis and cfg.hud_enabled)
    ui_set_visible(menu.hud_gauge, in_vis and cfg.hud_enabled)
    ui_set_visible(menu.screen_logs, in_vis)
    ui_set_visible(menu.esp_flags, in_vis)
    ui_set_visible(menu.trash_talk, in_vis)
    ui_set_visible(menu.debug_logs, in_vis)
    ui_set_visible(menu.reset_gui_btn, in_vis and cfg.hud_enabled)
    ui_set_visible(menu.reset_stats_btn, in_vis)

    ui_set_visible(menu.footer_stats, en)

    if en then update_menu_telemetry() end
end

ui_set_callback(menu.preset, function()
    apply_preset_if_selected()
    refresh_menu()
end)

local menu_cb_list = {
    menu.enabled, menu.section, menu.resolver_mode, menu.modules,
    menu.anti_freestand, menu.onshot_boost, menu.adaptive_safepoint, menu.smart_baim, menu.smart_baim_hp,
    menu.jitter_mode, menu.jitter_antiswitch, menu.jitter_force_sp,
    menu.def_mode, menu.def_pitch_fix, menu.def_force_sp,
    menu.flick_lby, menu.roll_mode, menu.roll_angle,
    menu.at_enabled, menu.at_weapon, menu.at_peek_helper, menu.at_peek_vis, menu.at_peek_y,
    menu.at_air_stop, menu.at_air_stop_mode, menu.at_delay_shot, menu.at_auto_tp,
    menu.ai_enabled, menu.ai_persist, menu.ai_thompson, menu.ai_transfer,
    menu.ai_rate, menu.ai_explore, menu.ai_min_conf,
    menu.pred_enabled, menu.pred_auto_ticks, menu.pred_ticks,
    menu.pred_physics, menu.pred_wall_clip, menu.pred_air_curve,
    menu.pred_multipoint, menu.pred_priority, menu.pred_world_vis, menu.pred_netcode,
    menu.accent_mode, menu.accent_color,
    menu.hud_enabled, menu.hud_always, menu.hud_blur, menu.hud_gauge,
    menu.screen_logs, menu.esp_flags, menu.trash_talk, menu.debug_logs,
}
for i = 1, #AT_WEAPONS do
    local wc = menu.at_weapons_cfg[i]
    menu_cb_list[#menu_cb_list + 1] = wc.force_baim
    menu_cb_list[#menu_cb_list + 1] = wc.baim_select
    menu_cb_list[#menu_cb_list + 1] = wc.force_sp
    menu_cb_list[#menu_cb_list + 1] = wc.sp_select
    menu_cb_list[#menu_cb_list + 1] = wc.multipoints
    menu_cb_list[#menu_cb_list + 1] = wc.accuracy
end
for i = 1, #menu_cb_list do
    ui_set_callback(menu_cb_list[i], refresh_menu)
end
refresh_menu()

-- Authentic selene.ws animated menu wings (15 Hz, only when menu open)
local menu_anim = {} do
    local next_update = 0
    local buf = {}

    local function wave_str(text, r1, g1, b1, r2, g2, b2, phase)
        local len = #text
        local inv = len > 1 and (2.6 / (len - 1)) or 0
        for i = 1, len do
            local w = 0.5 + 0.5 * math_cos((i - 1) * inv - phase)
            local cr = math_floor(r1 + (r2 - r1) * w + 0.5)
            local cg = math_floor(g1 + (g2 - g1) * w + 0.5)
            local cb = math_floor(b1 + (b2 - b1) * w + 0.5)
            buf[i] = string_format("\a%.2x%.2x%.2xFF%s", cr, cg, cb, text:sub(i, i))
        end
        return table_concat(buf, "", 1, len)
    end

    function menu_anim.step()
        if not ui_is_menu_open() then return end
        local now = globals_realtime()
        if now < next_update then return end
        next_update = now + 0.066

        local ar, ag, ab = get_accent_rgb()
        local a_hex = string_format("%.2x%.2x%.2xFF", ar, ag, ab)

        local mw = ui_menu_size() or 660
        local pad_n = round_int(map_range(mw, 620, 780, 4, 11))
        local pad = string_rep(" ", pad_n)

        local title_grad = wave_str("selene", 90, 90, 108, ar, ag, ab, -now * 2.4)
        if is_xmas_theme() then
            ui_set(menu.wings, string_format(
                "%s\a%s❄ •°* %s\aD8F0FFFF.resolver \a%s*°• ❄",
                pad, a_hex, title_grad, a_hex
            ))
        else
            ui_set(menu.wings, string_format(
                "%s\a%s¨˜”*°• %s\aD8D8E6FF.resolver \a%s•°*”˜¨",
                pad, a_hex, title_grad, a_hex
            ))
        end

        local profs, updates, ai_pct = ai_engine.stats()
        local state_dot = cfg.enabled and (is_xmas_theme() and ("\a" .. a_hex .. "❄") or "\a6CE07AFF●") or "\a666676FF○"
        if is_xmas_theme() then
            ui_set(menu.welcome, string_format(
                "%s  \a%s❄ \aC8E8FFFFwelcome ~ \aF0FAFFFF%s  %s  \a%s%s [xmas]",
                string_rep(" ", math_max(1, pad_n - 2)), a_hex, SCRIPT_USER:lower(), state_dot, a_hex, SCRIPT_BUILD
            ))
        else
            ui_set(menu.welcome, string_format(
                "%s  \a78788AFFwelcome ~ \aE8E8F4FF%s  %s  \a707082FF%s",
                string_rep(" ", math_max(1, pad_n - 2)), SCRIPT_USER:lower(), state_dot, SCRIPT_BUILD
            ))
        end

        if not cfg.enabled then return end

        if cfg.section == "ai" then
            ui_set(menu.ai_mem_info, string_format(
                "\a%s  ~  \a88889AFF%d profiles  •  %d shots  \a%s(%.0f%%)",
                a_hex, profs, updates, a_hex, ai_pct
            ))
        end

        local total = session_stats.hits + session_stats.misses
        local pct = total > 0 and (session_stats.hits / total) * 100 or 100.0
        ui_set(menu.footer_stats, string_format(
            "\a%s~ \a848496FFhits \a6CE07AFF%d  \a484858FF•  \a848496FFmiss \aF05860FF%d  \a%s%.1f%%",
            a_hex, session_stats.hits, session_stats.misses, a_hex, pct
        ))
    end
end

--------------------------------------------------------------------------
--                     NETCODE INTERP PREDICTION                        --
--------------------------------------------------------------------------

local netcode_pred = {} do
    local saved_orig, last_profile = nil, nil
    local next_ping_check = 0
    local active_label = "off"

    local function capture_orig()
        if saved_orig then return end
        local ok, interp, ratio, interp_en = pcall(function()
            return cvar.cl_interp:get_float(), cvar.cl_interp_ratio:get_int(), cvar.cl_interpolate:get_int()
        end)
        if ok then saved_orig = { interp = interp, ratio = ratio, interpolate = interp_en } end
    end

    local function apply_profile(key, interp, ratio, interpolate, label)
        if last_profile == key then return end
        capture_orig()
        local ok = pcall(function()
            cvar.cl_interp:set_float(interp)
            cvar.cl_interp_ratio:set_int(ratio)
            cvar.cl_interpolate:set_int(interpolate)
        end)
        if ok then last_profile = key; active_label = label end
    end

    function netcode_pred.restore()
        if saved_orig then
            pcall(function()
                cvar.cl_interp:set_float(saved_orig.interp)
                cvar.cl_interp_ratio:set_int(saved_orig.ratio)
                cvar.cl_interpolate:set_int(saved_orig.interpolate)
            end)
            saved_orig = nil
        end
        last_profile = nil
        active_label = "off"
    end

    function netcode_pred.step(now)
        if not cfg.enabled or cfg.pred_netcode == "off" then
            if last_profile ~= nil then netcode_pred.restore() end
            return
        end
        local mode = cfg.pred_netcode
        if mode == "auto" then
            if now < next_ping_check then return end
            next_ping_check = now + 2.0
            local ping_ms = math_floor((client_latency() or 0) * 1000 + 0.5)
            if ping_ms < 45 then
                apply_profile("auto_low", 0.015625, 1, 1, string_format("auto %dms", ping_ms))
            elseif ping_ms <= 75 then
                apply_profile("auto_med", 0.020, 1, 1, string_format("auto %dms", ping_ms))
            else
                apply_profile("auto_high", 0.031, 2, 1, string_format("auto %dms", ping_ms))
            end
        elseif mode == "low ping" then
            apply_profile("low", 0.015625, 1, 1, "low")
        elseif mode == "mid ping" then
            apply_profile("med", 0.020, 1, 1, "mid")
        elseif mode == "high ping" then
            apply_profile("high", 0.031, 2, 1, "high")
        end
    end

    function netcode_pred.label() return active_label end
end

--------------------------------------------------------------------------
--                      SCREEN HIT / MISS LOGGER                        --
--------------------------------------------------------------------------

local screen_logger = {} do
    local logs = {}
    local MAX_LOGS = 5

    function screen_logger.push(tag, text, r, g, b)
        if not cfg.screen_logs then return end
        logs[#logs + 1] = {
            tag = tag,
            text = text,
            r = r, g = g, b = b,
            born = globals_realtime(),
            ttl = 4.5,
            y_anim = 0,
        }
        if #logs > MAX_LOGS then
            table_remove(logs, 1)
        end
    end

    function screen_logger.clear()
        logs = {}
    end

    function screen_logger.render()
        if not cfg.enabled or not cfg.screen_logs or #logs == 0 then return end
        local now = globals_realtime()
        local ft = clamp(globals_frametime(), 0.001, 0.05)
        local sw, sh = client_screen_size()
        if not sw then return end

        local i = 1
        while i <= #logs do
            local item = logs[i]
            local age = now - item.born
            if age >= item.ttl then
                table_remove(logs, i)
            else
                local fade_in = clamp(age / 0.18, 0, 1)
                local fade_out = clamp((item.ttl - age) / 0.45, 0, 1)
                local a = fade_in * fade_out
                local target_y = (i - 1) * 18
                item.y_anim = lerp(item.y_anim, target_y, math_min(1, ft * 14))

                local full = item.tag .. "  " .. item.text
                local tw = renderer_measure_text("b", full)
                local x = math_floor((sw - tw) * 0.5)
                local y = math_floor(sh * 0.78 + item.y_anim)

                renderer_rectangle(x - 7, y - 2, tw + 14, 15, 11, 11, 16, math_floor(165 * a))
                renderer_rectangle(x - 7, y - 2, 2, 15, item.r, item.g, item.b, math_floor(235 * a))
                local tag_w = renderer_measure_text("b", item.tag)
                renderer_text(x, y, item.r, item.g, item.b, math_floor(245 * a), "b", 0, item.tag)
                renderer_text(x + tag_w + 6, y, 226, 228, 238, math_floor(235 * a), "", 0, item.text)
                i = i + 1
            end
        end
    end
end

--------------------------------------------------------------------------
--                       TABLES & STATE TRACKING                        --
--------------------------------------------------------------------------

-- Headshot-first HvH miss progression: full desync -> opposite full -> low-delta -> center
local STEPS = {
    jitter_wide  = { 0.90, -0.90, 0.56, -0.56, 0.00, 0.34, -0.34 },
    jitter_tight = { 0.52, -0.52, 0.00, 0.80, -0.80, 0.28, -0.28 },
    jitter_3way  = { 0.45, -0.45, 0.00, 0.78, -0.78, 0.28, -0.28 },
    defensive    = { 0.00, 0.55, -0.55, 0.88, -0.88 },
    flick        = { -0.78, 0.78, 0.00, -0.96, 0.96 },
    air          = { 0.88, -0.88, 0.00, 0.48, -0.48 },
    low_delta    = { 0.40, -0.40, 0.00, 0.58, -0.58 },
    brute        = { 0.92, -0.92, 0.52, -0.52, 0.00, 1.00, -1.00 },
}

local DELTA_CAP = 16
local YAW_CAP   = 12

local records = {}
local shot_records = {}

-- Manual override state (0 = off, 1 = flip side, 2 = force center)
local manual_override_state = 0
local prev_override_key = false

local gui_state = {
    status_text = "analyzing",
    status_r = 108, status_g = 224, status_b = 122,
    pred_text = "ready",
    pred_r = 108, pred_g = 224, pred_b = 122,
    status_hold_until = 0,
    pred_hold_until = 0,
    any_peeking = false,
    best_peeker_ent = nil,
    best_peeker_name = nil,
    best_peek_score = 0,
    best_peek_ticks = 0,
    best_peek_dmg = 0,
    best_peek_class = "ready",
    last_lookahead = 5,
    pred_backoff_until = 0,
    at_active_weapon = "—",
    at_active_mp = "—",
    at_active_mp_num = 0,
    at_active_ab = "—",
    at_active_baim = false,
    at_active_sp = false,
    at_peek_left_dmg = 0,
    at_peek_right_dmg = 0,
}

local function set_gui_status(text, r, g, b, hold)
    gui_state.status_text = text
    gui_state.status_r, gui_state.status_g, gui_state.status_b = r, g, b
    gui_state.status_hold_until = globals_realtime() + (hold or 1.5)
end

local function set_gui_pred(text, r, g, b, hold)
    gui_state.pred_text = text
    gui_state.pred_r, gui_state.pred_g, gui_state.pred_b = r, g, b
    gui_state.pred_hold_until = globals_realtime() + (hold or 1.5)
end

local function create_record()
    return {
        player_id = nil,
        delta_hist = {},
        delta_count = 0,
        yaw_hist = {},
        yaw_count = 0,
        rel_yaw_hist = {},
        rel_yaw_count = 0,
        last_yaw = nil,
        last_pitch = nil,
        last_down_pitch = 89,
        last_down_pitch_time = -10,
        last_lby = nil,
        last_simtime = nil,
        max_simtime = 0,
        last_ox = nil,
        last_oy = nil,
        last_vx = 0,
        last_vy = 0,
        last_vz = 0,
        last_speed_2d = 0,
        last_move_yaw = nil,
        move_ang_vel = 0,
        accel_x = 0,
        accel_y = 0,
        vel_reversals = 0,
        is_decelerating = false,
        is_jiggle_peeking = false,
        last_shot_time = -10,
        stable_yaw = nil,
        flat_ticks = 0,
        choked_ticks = 0,
        choke_avg = 1.0,
        is_max_fakelag = false,
        last_duck = 0,
        duck_osc_count = 0,
        is_fakeducking = false,
        avoid_center_until = 0,

        -- Jitter & Spin
        jitter_active = false,
        jitter_class = "none",
        jitter_wide = true,
        jitter_delayed = false,
        jitter_3way = false,
        jitter_spin = false,
        jitter_trend_side = 1,
        jitter_last_delta = 0,
        jitter_phase_side = 1,
        jitter_phase_conf = false,
        jitter_phase_invert = false,
        jitter_asym_side = 1,
        jitter_asym_deg = 0,
        jitter_asym_conf = false,
        jitter_amplitude = 38,
        jitter_clusters = 0,
        jitter_centroid_off = 0,
        jitter_hold_ticks = 0,
        jitter_avg_hold = 3.0,
        jitter_hold_var = 0.0,
        jitter_pole_a = nil,
        jitter_pole_b = nil,
        jitter_step = 0,

        -- AnimState / AnimLayer telemetry
        anim_delta = nil,
        anim_walk_to_run = nil,
        anim_goal_feet_prev = nil,
        anim_feet_vel = 0,
        anim_l6_flip = false,
        anim_layer3_weight = nil,
        anim_layer3_cycle = nil,
        anim_layer6_weight = nil,
        anim_layer6_rate = nil,
        anim_layer6_prev = nil,
        anim_layer12_weight = nil,
        anim_micro_move = false,
        anim_low_delta = false,
        anim_extended = false,
        anim_balance_adjust = false,
        pose_body_deg = nil,
        pose_body_flip = false,
        sim_feet_yaw = nil,
        sim_feet_delta = 0,
        sim_feet_clamped = false,
        l6_hit_rate = nil,
        l6_hit_side = nil,
        l6_miss_rate = nil,
        l6_miss_side = nil,
        lby_polarity = 1,
        lby_last_side = nil,

        -- Defensive
        defensive_active = false,
        defensive_until = 0,
        defensive_shift_until = 0,
        defensive_ticks = 0,
        defensive_clean_updates = 0,
        def_shift_streak = 0,
        def_last_safe_side = nil,
        defensive_type = "NONE",
        defensive_pitch_flipped = false,
        def_last_safe_yaw = nil,
        def_yaw_flipped = false,
        def_pitch_backoff_until = 0,
        defensive_step = 0,
        pitch_forced = false,

        -- Flick
        flick_active = false,
        flick_until = 0,
        flick_dir = 1,
        flick_on_spike = false,
        flick_step = 0,
        flick_spike_tick = -100,
        flick_spike_delta = 0,
        flick_last_cycle_tick = -200,
        flick_cycle_ticks = 0,

        -- Low-delta & Air
        low_delta_active = false,
        est_low_delta_deg = 24,
        low_delta_step = 0,
        air_active = false,
        air_phase = "GROUND",
        air_side = 1,
        air_step = 0,

        -- Roll
        roll_active = false,
        roll_step = 0,
        roll_arm = 1,
        roll_side = 1,
        roll_deg = 0,
        roll_suspected_until = 0,
        roll_applied = false,
        roll_misses = 0,
        roll_locked_deg = nil,

        -- Prediction v5
        pred_peek = false,
        pred_peek_until = 0,
        pred_peek_eta = 0,
        pred_peek_dmg = 0,
        pred_peek_score = 0,
        pred_move_class = "idle",
        pred_next_check = 0,
        pred_error_until = 0,
        pred_hx = nil, pred_hy = nil, pred_hz = nil,
        pred_ex = nil, pred_ey = nil, pred_ez = nil,
        vis_px = nil, vis_py = nil, vis_pz = nil,
        fs_side = 1,
        fs_polarity = 1,
        fs_confident = false,
        fs_next_check = 0,
        side_score = 0,
        resolved_side = 1,

        -- AI & hit/miss memory
        ai_key = nil,
        ai_mode = "STATIC",
        ai_failed_mode = nil,
        ai_arm = 1,
        ai_conf = 0,
        ai_used = false,
        ai_failed_arms = {},
        ai_failed_roll = {},
        missed_yaws = {},
        tick_yaws = {},
        live_arm_bias = {},
        match_arm_bias = {},
        match_mode_lock = {},
        last_missed_yaw = nil,

        misses = 0,
        brute_step = 0,
        mode = "NATIVE",
        resolved_yaw = 0,
        ref_side = 1,
        max_desync = 58,
        onshot_active = false,
        override_active = false,
        hit_lock_mode = nil,
        hit_lock_yaw = nil,
        hit_lock_mult = nil,
        hit_lock_until = 0,

        -- Cached plist state
        p_force_yaw = nil,
        p_yaw_val = nil,
        p_force_pitch = nil,
        p_pitch_val = nil,
        p_safepoint = nil,
        p_baim = nil,
        p_priority = nil,
    }
end

local function get_record(ent)
    local rec = records[ent]
    if not rec then
        rec = create_record()
        records[ent] = rec
    end
    return rec
end

local function push_ring(buf, count, cap, val)
    if count < cap then
        count = count + 1
        buf[count] = val
    else
        for i = 1, cap - 1 do buf[i] = buf[i + 1] end
        buf[cap] = val
    end
    return count
end

local function clear_plist_for(ent, rec, keep_priority)
    if not rec then return end
    if rec.p_force_yaw ~= false then
        safe_plist_set(ent, "Force body yaw", false)
        rec.p_force_yaw = false
    end
    if rec.p_yaw_val ~= 0 then
        safe_plist_set(ent, "Force body yaw value", 0)
        rec.p_yaw_val = 0
    end
    if rec.p_force_pitch ~= false then
        safe_plist_set(ent, "Force pitch", false)
        rec.p_force_pitch = false
        rec.p_pitch_val = nil
    end
    rec.pitch_forced = false
    if rec.p_safepoint ~= nil and rec.p_safepoint ~= "-" then
        safe_plist_set(ent, "Override safe point", "-")
        rec.p_safepoint = "-"
    end
    if rec.p_baim ~= nil and rec.p_baim ~= "-" then
        safe_plist_set(ent, "Override prefer body aim", "-")
        rec.p_baim = "-"
    end
    if not keep_priority and rec.p_priority then
        safe_plist_set(ent, "High priority", false)
        rec.p_priority = false
    end
end

local function apply_roll_prop(ent, deg)
    local pitch, yaw = entity_get_prop(ent, "m_angEyeAngles")
    if pitch == nil or yaw == nil then return end
    entity_set_prop(ent, "m_angEyeAngles", pitch, yaw, deg)
end

local function reset_all(restore_game_state)
    if restore_game_state then
        local lp = entity_get_local_player()
        local maxp = globals_maxplayers()
        for ent = 1, maxp do
            local rec = records[ent]
            if rec then
                clear_plist_for(ent, rec)
                if rec.roll_applied and ent ~= lp and entity_is_alive(ent) then
                    apply_roll_prop(ent, 0)
                    rec.roll_applied = false
                end
            end
        end
        restore_aimtools_overrides()
        netcode_pred.restore()
        ai_engine.save(true)
    end
    records = {}
    shot_records = {}
    screen_logger.clear()
end

--------------------------------------------------------------------------
--            RECODED PREDICTION ENGINE v5 (STEP-BY-STEP SIM)           --
--------------------------------------------------------------------------

local pred_engine = {} do
    local PRED_BODY_HBS = { 3, 2 }
    local cached_sv_gravity = 800.0
    local next_grav_check = 0

    local function read_sv_gravity_raw()
        return cvar.sv_gravity:get_float()
    end

    local function get_sv_gravity()
        local rt = globals_realtime()
        if rt >= next_grav_check then
            next_grav_check = rt + 2.0
            local ok, g = pcall(read_sv_gravity_raw)
            if ok and type(g) == "number" and g > 100 and g < 2000 then
                cached_sv_gravity = g
            end
        end
        return cached_sv_gravity
    end

    function pred_engine.update_kinematics(rec, vx, vy, vz, speed_2d, on_ground, dt_sim)
        local ax = (vx - (rec.last_vx or vx)) / dt_sim
        local ay = (vy - (rec.last_vy or vy)) / dt_sim
        rec.accel_x = lerp(rec.accel_x or 0, clamp(ax, -900, 900), 0.45)
        rec.accel_y = lerp(rec.accel_y or 0, clamp(ay, -900, 900), 0.45)

        local speed_delta = speed_2d - (rec.last_speed_2d or speed_2d)
        rec.is_decelerating = on_ground and speed_delta < -14.0

        local dot = vx * (rec.last_vx or 0) + vy * (rec.last_vy or 0)
        if on_ground and speed_2d > 45 and (rec.last_speed_2d or 0) > 45 and dot < -900 then
            rec.vel_reversals = math_min(6, (rec.vel_reversals or 0) + 2)
        else
            rec.vel_reversals = math_max(0, (rec.vel_reversals or 0) - 0.18)
        end
        rec.is_jiggle_peeking = rec.vel_reversals >= 2.0

        if speed_2d >= 60 then
            local move_yaw = math_atan2(vy, vx) * RAD2DEG
            if rec.last_move_yaw ~= nil then
                local yaw_rate = angle_diff(move_yaw, rec.last_move_yaw) / dt_sim
                rec.move_ang_vel = lerp(rec.move_ang_vel or 0, clamp(yaw_rate, -360, 360), 0.40)
            end
            rec.last_move_yaw = move_yaw
        else
            rec.move_ang_vel = 0
            rec.last_move_yaw = nil
        end

        rec.last_vx, rec.last_vy, rec.last_vz = vx, vy, vz
        rec.last_speed_2d = speed_2d
    end

    local function compute_lookahead_ticks(rec, tick_interval, now)
        local ticks
        if cfg.pred_auto_ticks then
            local lat = client_latency() or 0
            local lat_ticks = lat / math_max(0.005, tick_interval)
            local choke_est = clamp(rec.choke_avg or 1.0, 0, 14)
            local def_bonus = rec.defensive_active and 1 or 0
            ticks = round_int(lat_ticks * 0.55 + choke_est * 0.45 + 1.5 + def_bonus)
        else
            ticks = cfg.pred_ticks or 5
        end
        if rec.is_jiggle_peeking or rec.is_decelerating then
            ticks = math_min(ticks, 3)
        end
        if now < gui_state.pred_backoff_until then
            ticks = ticks - 1
        end
        return clamp(ticks, 2, 10)
    end

    local function simulate_displacement(ent, rec, hx, hy, hz, vx, vy, vz, on_ground, n_ticks, tick_interval)
        local sv_g = get_sv_gravity()
        local svx, svy, svz = vx, vy, vz
        local dx, dy, dz = 0, 0, 0
        local max_disp = on_ground and 74.0 or 96.0

        local ax = (cfg.pred_physics and not rec.is_decelerating) and clamp(rec.accel_x or 0, -380, 380) or 0
        local ay = (cfg.pred_physics and not rec.is_decelerating) and clamp(rec.accel_y or 0, -380, 380) or 0
        local brake_mult = (cfg.pred_physics and rec.is_decelerating) and 0.74 or 1.0
        local air_rot_rad = (cfg.pred_air_curve and not on_ground)
            and ((rec.move_ang_vel or 0) * DEG2RAD * tick_interval) or 0

        local e_dx, e_dy, e_dz = 0, 0, 0
        local m_dx, m_dy, m_dz = 0, 0, 0
        local early_step = math_min(2, n_ticks)
        local mid_step = math_max(early_step, math_floor(n_ticks * 0.55))

        for step = 1, n_ticks do
            if on_ground then
                svx = (svx + ax * tick_interval) * brake_mult
                svy = (svy + ay * tick_interval) * brake_mult
                local spd = math_sqrt(svx * svx + svy * svy)
                if spd > 260 then
                    local s = 260 / spd
                    svx, svy = svx * s, svy * s
                end
            else
                if air_rot_rad ~= 0 then
                    local ca, sa = math_cos(air_rot_rad), math_sin(air_rot_rad)
                    svx, svy = svx * ca - svy * sa, svx * sa + svy * ca
                end
                svz = svz - sv_g * tick_interval
            end
            dx = dx + svx * tick_interval
            dy = dy + svy * tick_interval
            dz = dz + svz * tick_interval

            if step == early_step then e_dx, e_dy, e_dz = dx, dy, dz end
            if step == mid_step then m_dx, m_dy, m_dz = dx, dy, dz end
        end

        local h_sq = dx * dx + dy * dy
        if h_sq > max_disp * max_disp then
            local s = max_disp / math_sqrt(h_sq)
            dx, dy = dx * s, dy * s
        end

        if cfg.pred_wall_clip and (dx * dx + dy * dy + dz * dz) > 16 then
            local frac = client_trace_line(ent, hx, hy, hz, hx + dx, hy + dy, hz + dz)
            if type(frac) == "number" and frac < 0.98 then
                local sf = math_max(0, frac - 0.08)
                dx, dy, dz = dx * sf, dy * sf, dz * sf
                m_dx, m_dy, m_dz = m_dx * sf, m_dy * sf, m_dz * sf
                e_dx, e_dy, e_dz = e_dx * sf, e_dy * sf, e_dz * sf
            end
        end

        return dx, dy, dz, m_dx, m_dy, m_dz, mid_step, e_dx, e_dy, e_dz, early_step
    end

    function pred_engine.step_enemy(ent, lp, rec, vx, vy, vz, speed_2d, on_ground, eye_yaw, now, tick_interval, allow_heavy_trace)
        local ex, ey, ez = client_eye_position()
        local hx, hy, hz = entity_hitbox_position(ent, 0)
        if not ex or not hx then return rec.fs_side end

        if cfg.pred_enabled and allow_heavy_trace and now >= rec.pred_next_check then
            rec.pred_next_check = now + 0.036
            local look_ticks = compute_lookahead_ticks(rec, tick_interval, now)
            gui_state.last_lookahead = look_ticks

            local lvx, lvy, lvz = entity_get_prop(lp, "m_vecVelocity")
            lvx, lvy, lvz = lvx or 0, lvy or 0, lvz or 0
            local lspd_sq = lvx * lvx + lvy * lvy

            if speed_2d >= 22 or lspd_sq >= 500 then
                local dx, dy, dz, mdx, mdy, mdz, mid_step, edx, edy, edz, early_step = simulate_displacement(
                    ent, rec, hx, hy, hz, vx, vy, vz, on_ground, look_ticks, tick_interval
                )
                local dt_full = look_ticks * tick_interval

                local ldx, ldy, ldz = lvx * dt_full, lvy * dt_full, lvz * dt_full
                if cfg.pred_wall_clip and (ldx * ldx + ldy * ldy) > 16 then
                    local lfrac = client_trace_line(lp, ex, ey, ez, ex + ldx, ey + ldy, ez + ldz)
                    if type(lfrac) == "number" and lfrac < 0.98 then
                        local sf = math_max(0, lfrac - 0.08)
                        ldx, ldy, ldz = ldx * sf, ldy * sf, ldz * sf
                    end
                end
                local e_ratio = early_step / look_ticks
                local m_ratio = mid_step / look_ticks

                if not on_ground then
                    rec.pred_move_class = "air"
                elseif rec.is_jiggle_peeking then
                    rec.pred_move_class = "jiggle"
                elseif rec.is_decelerating then
                    rec.pred_move_class = "stop"
                elseif speed_2d >= 185 then
                    rec.pred_move_class = "wide"
                else
                    rec.pred_move_class = "peek"
                end

                local _, cur_h = client_trace_bullet(lp, ex, ey, ez, hx, hy, hz, true)
                if (cur_h or 0) == 0 then
                    local fut_dmg, hit_eta = 0, look_ticks
                    local hit_hx, hit_hy, hit_hz = hx + dx, hy + dy, hz + dz
                    local hit_ex, hit_ey, hit_ez = ex + ldx, ey + ldy, ez + ldz

                    -- 3-stage timeline check: early (2t) -> mid -> full
                    local _, d_early = client_trace_bullet(lp, ex + ldx * e_ratio, ey + ldy * e_ratio, ez + ldz * e_ratio, hx + edx, hy + edy, hz + edz, true)
                    if (d_early or 0) > 0 then
                        fut_dmg, hit_eta = d_early, early_step
                        hit_hx, hit_hy, hit_hz = hx + edx, hy + edy, hz + edz
                        hit_ex, hit_ey, hit_ez = ex + ldx * e_ratio, ey + ldy * e_ratio, ez + ldz * e_ratio
                    else
                        local _, d_mid = client_trace_bullet(lp, ex + ldx * m_ratio, ey + ldy * m_ratio, ez + ldz * m_ratio, hx + mdx, hy + mdy, hz + mdz, true)
                        if (d_mid or 0) > 0 then
                            fut_dmg, hit_eta = d_mid, mid_step
                            hit_hx, hit_hy, hit_hz = hx + mdx, hy + mdy, hz + mdz
                            hit_ex, hit_ey, hit_ez = ex + ldx * m_ratio, ey + ldy * m_ratio, ez + ldz * m_ratio
                        else
                            local _, d_full = client_trace_bullet(lp, hit_ex, hit_ey, hit_ez, hit_hx, hit_hy, hit_hz, true)
                            fut_dmg = d_full or 0
                        end
                    end

                    -- Multi-hitbox chest/pelvis fallback
                    if cfg.pred_multipoint and fut_dmg == 0 then
                        for idx = 1, 2 do
                            local bx, by, bz = entity_hitbox_position(ent, PRED_BODY_HBS[idx])
                            if bx then
                                local _, cb = client_trace_bullet(lp, ex, ey, ez, bx, by, bz, true)
                                if (cb or 0) == 0 then
                                    local _, fb = client_trace_bullet(lp, hit_ex, hit_ey, hit_ez, bx + dx, by + dy, bz + dz, true)
                                    if (fb or 0) > 0 then
                                        fut_dmg, hit_eta = fb, look_ticks
                                        hit_hx, hit_hy, hit_hz = bx + dx, by + dy, bz + dz
                                        break
                                    end
                                end
                            end
                        end
                    end

                    if fut_dmg > 0 then
                        rec.pred_peek = true
                        rec.pred_peek_until = now + 0.36
                        rec.pred_peek_eta = hit_eta
                        rec.pred_peek_dmg = fut_dmg
                        rec.pred_peek_score = fut_dmg * (12.0 / (hit_eta + 2.0)) + (rec.pred_move_class == "wide" and 18 or 0)
                        rec.pred_hx, rec.pred_hy, rec.pred_hz = hit_hx, hit_hy, hit_hz
                        rec.pred_ex, rec.pred_ey, rec.pred_ez = hit_ex, hit_ey, hit_ez
                    end
                end
            else
                rec.pred_move_class = "idle"
            end
        end

        if now >= rec.pred_peek_until then
            rec.pred_peek = false
            rec.pred_peek_dmg = 0
            rec.pred_peek_score = 0
        elseif rec.pred_peek then
            gui_state.any_peeking = true
            if rec.pred_peek_score > gui_state.best_peek_score then
                gui_state.best_peek_score = rec.pred_peek_score
                gui_state.best_peeker_ent = ent
                gui_state.best_peeker_name = entity_get_player_name(ent) or "enemy"
                gui_state.best_peek_ticks = rec.pred_peek_eta
                gui_state.best_peek_dmg = rec.pred_peek_dmg
                gui_state.best_peek_class = rec.pred_move_class
            end
        end

        -- 6-ray dual-height distance-adaptive anti-freestand anchored to predicted peek corner
        -- Geometry: yaw_to_enemy points us -> enemy; enemy facing away (Backward 180) has +yaw = our left (l_rad)
        -- Higher damage on l_rad (left_score > right_score) means l_rad is OPEN and r_rad (-1) is BEHIND WALL (real head).
        if cfg.anti_freestand and allow_heavy_trace and now >= rec.fs_next_check then
            rec.fs_next_check = now + 0.10
            local use_pred = rec.pred_peek and rec.pred_hx ~= nil
            local ref_ex = use_pred and rec.pred_ex or ex
            local ref_ey = use_pred and rec.pred_ey or ey
            local ref_ez = use_pred and rec.pred_ez or ez
            local ref_hx = use_pred and rec.pred_hx or hx
            local ref_hy = use_pred and rec.pred_hy or hy
            local ref_hz = use_pred and rec.pred_hz or hz

            local ddx, ddy = ref_hx - ref_ex, ref_hy - ref_ey
            local dist_2d = math_sqrt(ddx * ddx + ddy * ddy)
            local near_off = dist_2d < 240 and 14 or (dist_2d > 750 and 20 or 18)
            local far_off  = dist_2d < 240 and 26 or (dist_2d > 750 and 38 or 34)
            local mid_off  = round_int((near_off + far_off) * 0.5)

            local yaw_to_enemy = math_atan2(ddy, ddx)
            local l_rad = yaw_to_enemy + 1.5707963267948966
            local r_rad = yaw_to_enemy - 1.5707963267948966
            local lcx, lsy = math_cos(l_rad), math_sin(l_rad)
            local rcx, rsy = math_cos(r_rad), math_sin(r_rad)

            local _, l1 = client_trace_bullet(lp, ref_ex, ref_ey, ref_ez, ref_hx + lcx * near_off, ref_hy + lsy * near_off, ref_hz, true)
            local _, r1 = client_trace_bullet(lp, ref_ex, ref_ey, ref_ez, ref_hx + rcx * near_off, ref_hy + rsy * near_off, ref_hz, true)
            local _, l2 = client_trace_bullet(lp, ref_ex, ref_ey, ref_ez, ref_hx + lcx * far_off,  ref_hy + lsy * far_off,  ref_hz, true)
            local _, r2 = client_trace_bullet(lp, ref_ex, ref_ey, ref_ez, ref_hx + rcx * far_off,  ref_hy + rsy * far_off,  ref_hz, true)
            local chest_z = ref_hz - 14
            local _, lc = client_trace_bullet(lp, ref_ex, ref_ey, ref_ez, ref_hx + lcx * mid_off, ref_hy + lsy * mid_off, chest_z, true)
            local _, rc = client_trace_bullet(lp, ref_ex, ref_ey, ref_ez, ref_hx + rcx * mid_off, ref_hy + rsy * mid_off, chest_z, true)

            local left_score  = (l1 or 0) * 1.15 + (l2 or 0) * 0.75 + (lc or 0) * 0.65
            local right_score = (r1 or 0) * 1.15 + (r2 or 0) * 0.75 + (rc or 0) * 0.65

            if math_abs(left_score - right_score) >= 9 then
                -- Real head is hidden behind the wall (lower-damage side); account for enemy facing (backward vs forward/legit AA)
                local at_target_deg = yaw_to_enemy * RAD2DEG
                local facing_sign = math_cos(angle_diff(eye_yaw, at_target_deg) * DEG2RAD) >= 0 and 1 or -1
                rec.fs_side = (left_score > right_score and -1 or 1) * facing_sign
                rec.fs_confident = true
            else
                local at_target_deg = yaw_to_enemy * RAD2DEG
                local rel = angle_diff(eye_yaw, at_target_deg)
                if math_abs(rel) > 12 and math_abs(rel) < 168 then
                    rec.fs_side = rel > 0 and -1 or 1
                end
                rec.fs_confident = false
            end
        end

        return rec.fs_side
    end
end

--------------------------------------------------------------------------
--                  ANIM TELEMETRY & DESYNC ESTIMATOR                   --
--------------------------------------------------------------------------

-- Exact CS:GO CCSGOPlayerAnimState::Update m_flFootYaw simulator & telemetry head-center estimator
local feet_sim = {} do
    local function approach_angle(target, value, max_step)
        local delta = angle_diff(target, value)
        if delta > max_step then
            return normalize_angle(value + max_step)
        elseif delta < -max_step then
            return normalize_angle(value - max_step)
        end
        return normalize_angle(target)
    end

    function feet_sim.update(rec, eye_yaw, speed_2d, on_ground, max_desync, dt_sim)
        if rec.sim_feet_yaw == nil then
            rec.sim_feet_yaw = eye_yaw
            rec.sim_feet_delta = 0
            rec.sim_feet_clamped = false
            return
        end
        local feet = rec.sim_feet_yaw
        -- 1. Hard server body-yaw clamp: |eye_yaw - m_flFootYaw| <= max_desync
        local diff = angle_diff(eye_yaw, feet)
        local clamped = false
        if diff > max_desync then
            feet = normalize_angle(eye_yaw - max_desync)
            clamped = true
        elseif diff < -max_desync then
            feet = normalize_angle(eye_yaw + max_desync)
            clamped = true
        end
        -- 2. Server ApproachAngle convergence (30..50 deg/s moving/air, gentle idle decay standing)
        if speed_2d > 0.1 or not on_ground then
            local w2r = type(rec.anim_walk_to_run) == "number" and clamp(rec.anim_walk_to_run, 0, 1) or clamp(speed_2d / 230, 0, 1)
            feet = approach_angle(eye_yaw, feet, (30.0 + 20.0 * w2r) * dt_sim)
        else
            feet = approach_angle(eye_yaw, feet, 6.0 * dt_sim)
        end
        rec.sim_feet_yaw = feet
        rec.sim_feet_delta = clamp(angle_diff(feet, eye_yaw), -max_desync, max_desync)
        rec.sim_feet_clamped = clamped
    end

    -- Estimates dead-center head desync magnitude from live CS:GO telemetry (avoids 42-deg inner-edge head misses)
    function feet_sim.head_mag(rec, max_desync)
        if rec.anim_balance_adjust or rec.anim_extended then
            return clamp(max_desync * 0.96, 32, max_desync)
        end
        if rec.anim_low_delta then
            return clamp(rec.est_low_delta_deg or 26, 18, math_min(34, max_desync))
        end
        local base = rec.fs_confident and (max_desync * 0.92) or (max_desync * 0.86)
        if type(rec.pose_body_deg) == "number" then
            local ap = math_abs(rec.pose_body_deg)
            if ap >= 18 and ap <= 60 then
                base = lerp(base, math_min(ap, max_desync), 0.40)
            end
        end
        return clamp(base, 24, max_desync)
    end
end

local function sample_anim_state_inner(obj, rec, eye_yaw)
    local anim = obj.get_anim_state and obj:get_anim_state() or nil
    if anim and type(anim.goal_feet_yaw) == "number" then
        -- Real Gamesense CCSGOPlayerAnimState FFI field is stop_to_full_running_fraction
        local strf = anim.stop_to_full_running_fraction
        rec.anim_walk_to_run = type(strf) == "number" and strf or nil
        -- Only read client goal_feet_yaw when we are NOT overriding Force body yaw (avoids positive feedback loop)
        if rec.p_force_yaw ~= true then
            rec.anim_delta = angle_diff(anim.goal_feet_yaw, eye_yaw)
            if type(rec.anim_goal_feet_prev) == "number" then
                rec.anim_feet_vel = angle_diff(anim.goal_feet_yaw, rec.anim_goal_feet_prev)
            else
                rec.anim_feet_vel = 0
            end
            rec.anim_goal_feet_prev = anim.goal_feet_yaw
        else
            rec.anim_delta = nil
            rec.anim_feet_vel = 0
        end
    else
        rec.anim_delta = nil
        rec.anim_walk_to_run = nil
        rec.anim_feet_vel = 0
    end
end

local function sample_anim_layers_inner(obj, rec, speed_2d, on_ground)
    if not obj.get_anim_overlay then return end
    local l3 = obj:get_anim_overlay(3)
    if l3 and type(l3.weight) == "number" and type(l3.cycle) == "number" then
        rec.anim_layer3_weight = l3.weight
        rec.anim_layer3_cycle = l3.cycle
        local seq3 = type(l3.sequence) == "number" and l3.sequence or -1
        -- ACT_CSGO_IDLE_TURN_BALANCEADJUST is activity 979 (also support sequence 979 or standing Layer 3 adjust fallback)
        local act3 = nil
        if seq3 > 0 and type(obj.get_sequence_activity) == "function" then
            local aok, ares = pcall(obj.get_sequence_activity, obj, seq3)
            if aok and type(ares) == "number" then act3 = ares end
        end
        local is_bal_act = (act3 == 979) or (seq3 == 979)
            or (act3 == nil and on_ground and speed_2d < 12 and seq3 > 0 and l3.weight > 0.01 and l3.cycle > 0.0)
        local bal_adj = is_bal_act and l3.weight > 0.0 and l3.cycle < 0.92
        rec.anim_balance_adjust = bal_adj
        rec.anim_low_delta = on_ground and speed_2d < 45 and not bal_adj and l3.weight < 0.01 and l3.cycle < 0.01
        rec.anim_extended = on_ground and speed_2d < 45 and (bal_adj or l3.weight > 0.14)
    else
        rec.anim_balance_adjust = false
        rec.anim_low_delta = false
        rec.anim_extended = false
    end

    local l6 = obj:get_anim_overlay(6)
    if l6 and type(l6.playback_rate) == "number" then
        rec.anim_layer6_prev = rec.anim_layer6_rate
        rec.anim_layer6_rate = l6.playback_rate
        rec.anim_layer6_weight = type(l6.weight) == "number" and l6.weight or nil
        rec.anim_micro_move = on_ground and speed_2d < 12 and (l6.weight or 0) > 0.01 and l6.playback_rate > 0.0005
        rec.anim_l6_flip = on_ground and speed_2d >= 15 and type(rec.anim_layer6_prev) == "number"
            and math_abs(l6.playback_rate - rec.anim_layer6_prev) >= 0.0025
    else
        rec.anim_micro_move = false
        rec.anim_l6_flip = false
    end

    local l12 = obj:get_anim_overlay(12)
    if l12 and type(l12.weight) == "number" then
        rec.anim_layer12_weight = l12.weight
    end
end

local function sample_anim_telemetry(ent, rec, eye_yaw, speed_2d, on_ground)
    local pose_body = entity_get_prop(ent, "m_flPoseParameter", 11)
    if type(pose_body) == "number" then
        local body_deg = -((pose_body - 0.5) * 120.0)
        rec.pose_body_flip = type(rec.pose_body_deg) == "number"
            and math_abs(body_deg - rec.pose_body_deg) >= 52.0
            and (body_deg * rec.pose_body_deg) < 0
        rec.pose_body_deg = body_deg
    else
        rec.pose_body_deg = nil
        rec.pose_body_flip = false
    end

    if not c_entity then
        rec.anim_delta = nil
        rec.anim_low_delta = false
        rec.anim_extended = false
        rec.anim_balance_adjust = false
        rec.anim_micro_move = false
        return
    end

    local ok_obj, obj = pcall(c_entity.new, ent)
    if not ok_obj or not obj then
        rec.anim_delta = nil
        rec.anim_low_delta = false
        rec.anim_extended = false
        rec.anim_balance_adjust = false
        rec.anim_micro_move = false
        return
    end

    if not pcall(sample_anim_state_inner, obj, rec, eye_yaw) then
        rec.anim_delta = nil
        rec.anim_walk_to_run = nil
        rec.anim_feet_vel = 0
    end
    if not pcall(sample_anim_layers_inner, obj, rec, speed_2d, on_ground) then
        rec.anim_low_delta = false
        rec.anim_extended = false
        rec.anim_balance_adjust = false
        rec.anim_micro_move = false
        rec.anim_l6_flip = false
    end
end

local function estimate_desync_side(ent, rec, eye_yaw, lby, vx, vy, speed_2d, on_ground)
    local score = 0
    local is_standing = on_ground and speed_2d < 15

    if on_ground then
        local eff_fs = rec.fs_side * (rec.fs_polarity or 1)
        score = score + eff_fs * (rec.fs_confident and 1.95 or 0.45)
    end

    if type(rec.anim_delta) == "number" and math_abs(rec.anim_delta) >= 14 and math_abs(rec.anim_delta) <= 135 then
        local w_anim = rec.anim_extended and 1.45 or (is_standing and 1.10 or 0.90)
        score = score + (rec.anim_delta > 0 and w_anim or -w_anim)
    end

    local body_deg = rec.pose_body_deg
    if type(body_deg) == "number" and math_abs(body_deg) >= 13 then
        local w_pose = is_standing and 1.35 or 1.15
        score = score + (body_deg > 0 and w_pose or -w_pose)
    end

    -- Layer 6 playback-rate hit & miss signature lock for moving targets
    if on_ground and speed_2d >= 18 and type(rec.anim_layer6_rate) == "number" then
        if rec.l6_hit_rate and rec.l6_hit_side then
            local rate_diff = math_abs(rec.anim_layer6_rate - rec.l6_hit_rate)
            if rate_diff <= 0.0018 then
                score = score + rec.l6_hit_side * 1.65
            elseif rate_diff >= 0.0038 and rec.anim_l6_flip then
                score = score - rec.l6_hit_side * 1.10
            end
        elseif rec.l6_miss_rate and rec.l6_miss_side then
            local miss_diff = math_abs(rec.anim_layer6_rate - rec.l6_miss_rate)
            if miss_diff <= 0.0018 then
                score = score - rec.l6_miss_side * 1.45
            elseif miss_diff >= 0.0032 and rec.anim_l6_flip then
                score = score + rec.l6_miss_side * 1.05
            end
        end
    end

    rec.lby_last_side = nil
    if type(lby) == "number" then
        local lby_delta = angle_diff(lby, eye_yaw)
        local abs_lby = math_abs(lby_delta)
        if abs_lby >= 22 and abs_lby <= 145 then
            local raw_side = lby_delta > 0 and 1 or -1
            -- Opposite LBY breaker (balance_adjust + >95 deg offset) flicks LBY away from real; auto-calibrated by lby_polarity
            local base_pol = (is_standing and rec.anim_balance_adjust and not rec.anim_micro_move and abs_lby >= 95) and -1 or 1
            local eff_lby_side = raw_side * base_pol * (rec.lby_polarity or 1)
            rec.lby_last_side = eff_lby_side
            local w = is_standing and (rec.anim_micro_move and 1.40 or 1.25) or 0.65
            score = score + eff_lby_side * w
        end
    end

    if speed_2d >= 42 then
        local move_yaw = math_atan2(vy, vx) * RAD2DEG
        local move_rel = angle_diff(eye_yaw, move_yaw)
        if math_abs(move_rel) >= 20 and math_abs(move_rel) <= 160 then
            local move_side = move_rel > 0 and 1 or -1
            if not on_ground then
                local curve_bonus = (type(rec.move_ang_vel) == "number" and math_abs(rec.move_ang_vel) >= 18)
                    and (rec.move_ang_vel > 0 and 0.55 or -0.55) or 0
                rec.air_side = (move_side * 1.4 + curve_bonus) >= 0 and 1 or -1
                score = score + rec.air_side * 1.55
            else
                local l6_active = type(rec.anim_layer6_rate) == "number" and rec.anim_layer6_rate > 0.002
                local l12_lean  = type(rec.anim_layer12_weight) == "number" and rec.anim_layer12_weight > 0.15
                local move_w = (l6_active and 0.90 or 0.65) + (l12_lean and 0.25 or 0)
                score = score + move_side * move_w
            end
        end
    end

    rec.is_max_fakelag = (rec.choke_avg or 0) >= 9.5
    local side_alpha = (rec.is_max_fakelag or rec.is_fakeducking) and 0.20 or 0.36
    local side_thresh = (rec.is_max_fakelag or rec.is_fakeducking) and 0.55 or 0.45
    rec.side_score = lerp(rec.side_score, score, side_alpha)
    if rec.side_score >= side_thresh then
        rec.resolved_side = 1
    elseif rec.side_score <= -side_thresh then
        rec.resolved_side = -1
    end
    return rec.resolved_side
end

--------------------------------------------------------------------------
--                  AA ANALYZERS (JITTER, DEF, FLICK, AIR)              --
--------------------------------------------------------------------------

local _cluster_centers = {}
local _cluster_weights = {}
local _jitter_holds = {}

local function count_yaw_clusters(yaw_hist, count)
    if count < 4 then return 1, nil end
    local n_centers = 0
    for i = 1, count do
        local y = yaw_hist[i]
        local matched = false
        for c = 1, n_centers do
            local diff = angle_diff(y, _cluster_centers[c])
            if math_abs(diff) <= 18 then
                local w = _cluster_weights[c] + 1
                _cluster_weights[c] = w
                _cluster_centers[c] = normalize_angle(_cluster_centers[c] + diff / w)
                matched = true
                break
            end
        end
        if not matched and n_centers < 5 then
            n_centers = n_centers + 1
            _cluster_centers[n_centers] = y
            _cluster_weights[n_centers] = 1
        end
    end
    local sx, sy, sig_clusters = 0, 0, 0
    local min_w = count >= 6 and 2 or 1
    for c = 1, n_centers do
        local w = _cluster_weights[c]
        if w >= min_w then
            sig_clusters = sig_clusters + 1
        end
        local rad = _cluster_centers[c] * DEG2RAD
        sx = sx + math_cos(rad) * w
        sy = sy + math_sin(rad) * w
    end
    local centroid = (sx ~= 0 or sy ~= 0) and normalize_angle(math_atan2(sy, sx) * RAD2DEG) or nil
    return math_max(1, sig_clusters), centroid
end

local function analyze_jitter(rec, eye_yaw, at_target_yaw, cur_delta)
    local n = rec.delta_count
    if n < 3 then
        rec.jitter_active = false
        rec.jitter_class = "none"
        rec.jitter_delayed = false
        rec.jitter_3way = false
        rec.jitter_spin = false
        rec.jitter_phase_conf = false
        rec.jitter_asym_conf = false
        return false
    end

    local flips, pairs_checked, sig_count, mag_sum = 0, 0, 0, 0
    local same_sign_streak, max_same_streak = 0, 0
    local prev_sig = nil
    local delayed_flips, flat_between = 0, 0
    local hold_samples = 0
    local last_sig, tail_flat = 0, 0

    for i = 1, n do
        local d = rec.delta_hist[i]
        local ad = math_abs(d)
        if ad >= 18 and ad <= 172 then
            sig_count = sig_count + 1
            mag_sum = mag_sum + ad
            last_sig = d
            if prev_sig ~= nil then
                pairs_checked = pairs_checked + 1
                if (d > 0 and prev_sig < 0) or (d < 0 and prev_sig > 0) then
                    flips = flips + 1
                    same_sign_streak = 0
                    if flat_between >= 1 then
                        delayed_flips = delayed_flips + 1
                        hold_samples = hold_samples + 1
                        _jitter_holds[hold_samples] = flat_between + 1
                    end
                else
                    same_sign_streak = same_sign_streak + 1
                    if same_sign_streak > max_same_streak then max_same_streak = same_sign_streak end
                end
            end
            prev_sig = d
            flat_between = 0
            tail_flat = 0
        else
            flat_between = flat_between + 1
            tail_flat = tail_flat + 1
        end
    end

    local avg_delta = sig_count > 0 and (mag_sum / sig_count) or 0
    local flip_ratio = pairs_checked > 0 and (flips / pairs_checked) or 0

    if max_same_streak >= 4 and flip_ratio < 0.25 and avg_delta >= 25 and avg_delta <= 110 then
        rec.jitter_active = false
        rec.jitter_spin = true
        rec.jitter_class = "spin"
        rec.jitter_delayed = false
        rec.jitter_3way = false
        rec.jitter_phase_conf = false
        return false
    end
    rec.jitter_spin = false

    if flip_ratio < 0.45 and delayed_flips < 2 then
        rec.jitter_active = false
        rec.jitter_class = "none"
        rec.jitter_delayed = false
        rec.jitter_3way = false
        rec.jitter_phase_conf = false
        return false
    end

    local dev_sum = 0
    if sig_count >= 3 then
        for i = 1, n do
            local ad = math_abs(rec.delta_hist[i])
            if ad >= 18 and ad <= 172 then dev_sum = dev_sum + math_abs(ad - avg_delta) end
        end
    end
    local avg_dev = sig_count > 0 and (dev_sum / sig_count) or 0
    local use_rel_hist = type(at_target_yaw) == "number" and (rec.rel_yaw_count or 0) >= 4
    local clusters, cluster_centroid = count_yaw_clusters(
        use_rel_hist and rec.rel_yaw_hist or rec.yaw_hist,
        use_rel_hist and rec.rel_yaw_count or rec.yaw_count
    )
    if cluster_centroid ~= nil and eye_yaw ~= nil then
        local ref_eye = use_rel_hist and angle_diff(eye_yaw, at_target_yaw) or eye_yaw
        rec.jitter_centroid_off = clamp(angle_diff(cluster_centroid, ref_eye) * 0.55, -42, 42)
    else
        rec.jitter_centroid_off = 0
    end

    if type(cur_delta) == "number" and math_abs(cur_delta) >= 20 and eye_yaw ~= nil then
        if rec.jitter_pole_a == nil or math_abs(angle_diff(eye_yaw, rec.jitter_pole_a)) >= 18 then
            rec.jitter_pole_b = rec.jitter_pole_a
            rec.jitter_pole_a = eye_yaw
        else
            rec.jitter_pole_a = eye_yaw
        end
    end
    local pole_span = (rec.jitter_pole_a and rec.jitter_pole_b and math_abs(angle_diff(rec.jitter_pole_a, rec.jitter_pole_b)) >= 18)
        and math_abs(angle_diff(rec.jitter_pole_a, rec.jitter_pole_b)) or avg_delta

    -- Detect Offset Jitter asymmetry via circular midpoint of the two poles vs nearest at-target axis (backward or forward)
    if rec.jitter_pole_a and rec.jitter_pole_b and type(at_target_yaw) == "number" then
        local mid_yaw = angle_midpoint(rec.jitter_pole_a, rec.jitter_pole_b)
        local back_diff = angle_diff(mid_yaw, at_target_yaw)
        local fwd_diff = angle_diff(mid_yaw, at_target_yaw + 180)
        local asym = math_abs(back_diff) <= math_abs(fwd_diff) and back_diff or fwd_diff
        if math_abs(asym) >= 14 and math_abs(asym) <= 85 then
            rec.jitter_asym_side = asym > 0 and 1 or -1
            rec.jitter_asym_deg = clamp(asym, -58, 58)
            rec.jitter_asym_conf = true
        else
            rec.jitter_asym_deg = 0
            rec.jitter_asym_conf = false
        end
    else
        rec.jitter_asym_deg = 0
        rec.jitter_asym_conf = false
    end

    local recent_2way = false
    if n >= 4 and clusters <= 2 then
        local d1, d2, d3 = rec.delta_hist[n - 2], rec.delta_hist[n - 1], rec.delta_hist[n]
        local a1, a2, a3 = math_abs(d1), math_abs(d2), math_abs(d3)
        if a1 >= 22 and a2 >= 22 and a3 >= 22
            and (d1 * d2) < 0 and (d2 * d3) < 0
            and math_abs(a1 - a2) <= 14 and math_abs(a2 - a3) <= 14 then
            recent_2way = true
        end
    end

    local fast_2way = sig_count >= 3 and pairs_checked >= 2 and flip_ratio >= 0.99 and avg_delta >= 24 and avg_delta <= 165 and avg_dev <= 12.0
    local cyclic_3way = n >= 5 and clusters >= 3 and sig_count >= 4 and flips >= 2 and flip_ratio >= 0.48 and max_same_streak <= 3 and avg_delta >= 22 and avg_delta <= 165
    local rapid = fast_2way or recent_2way or cyclic_3way or (n >= 5 and sig_count >= 4 and pairs_checked >= 3 and flip_ratio >= 0.62 and avg_delta >= 20 and avg_delta <= 165)
    local delayed = n >= 5 and delayed_flips >= 2 and avg_delta >= 24 and avg_delta <= 160

    rec.jitter_active = rapid or delayed
    rec.jitter_delayed = delayed and not rapid
    rec.jitter_wide = avg_delta >= 38
    rec.jitter_3way = rapid and not fast_2way and not recent_2way and (cyclic_3way or avg_dev >= 13.5 or clusters >= 3)
    rec.jitter_clusters = clusters
    rec.jitter_amplitude = clamp(math_min(avg_delta, pole_span) * 0.56, 18, 60)
    rec.jitter_last_delta = last_sig

    if rapid and not rec.jitter_3way and flip_ratio >= 0.68 and math_abs(last_sig) >= 20 and tail_flat < 2 then
        -- GoalFeetYaw trails behind the direction eye_yaw just jumped: +delta -> feet lag on -1 side
        local base_phase = (last_sig > 0) and -1 or 1
        local phase_side = rec.jitter_phase_invert and -base_phase or base_phase
        local clean_2way = recent_2way or (flip_ratio >= 0.78 and clusters <= 2 and avg_dev <= 12.0)
        if type(rec.anim_delta) == "number" and math_abs(rec.anim_delta) >= 20 then
            local anim_side = rec.anim_delta > 0 and 1 or -1
            rec.jitter_phase_conf = (anim_side == phase_side) or rec.jitter_phase_invert or clean_2way
        else
            rec.jitter_phase_conf = rec.jitter_phase_invert or clean_2way
        end
        rec.jitter_phase_side = phase_side
    else
        rec.jitter_phase_conf = false
    end

    if not rec.jitter_active then
        rec.jitter_class = "none"
    elseif rec.jitter_delayed then
        rec.jitter_class = "delayed"
        if hold_samples > 0 then
            local sum = 0
            for i = 1, hold_samples do sum = sum + _jitter_holds[i] end
            local mean = sum / hold_samples
            local vsum = 0
            for i = 1, hold_samples do vsum = vsum + math_abs(_jitter_holds[i] - mean) end
            rec.jitter_avg_hold = clamp(mean, 2.0, 8.0)
            rec.jitter_hold_var = vsum / hold_samples
        end
        rec.jitter_hold_ticks = tail_flat
        if math_abs(last_sig) >= 20 then
            local cur_side = last_sig > 0 and 1 or -1
            local base_trend
            if tail_flat == 0 then
                -- Exact snap tick: feet lag behind the jump
                base_trend = -cur_side
            elseif cfg.jitter_antiswitch and rec.jitter_hold_var <= 1.25 and tail_flat >= math_floor(rec.jitter_avg_hold - 0.5) then
                base_trend = -cur_side
            else
                base_trend = cur_side
            end
            rec.jitter_trend_side = rec.jitter_phase_invert and -base_trend or base_trend
        end
    elseif rec.jitter_3way then
        rec.jitter_class = "3way"
    elseif avg_delta >= 92 then
        rec.jitter_class = "extreme"
    elseif avg_delta >= 38 then
        rec.jitter_class = "wide"
    else
        rec.jitter_class = "tight"
    end

    return rec.jitter_active
end

local function analyze_defensive(rec, simtime, eye_pitch, eye_yaw, delta, ox, oy, oz, lz, on_ground, now, tick_interval)
    local shifted = false
    local def_type = rec.defensive_type

    if type(eye_pitch) == "number" and eye_pitch >= 72 then
        rec.last_down_pitch = eye_pitch
        rec.last_down_pitch_time = now
    end

    if type(simtime) == "number" and simtime > 0 then
        if rec.last_simtime and simtime > rec.last_simtime then
            rec.choked_ticks = clamp(round_int((simtime - rec.last_simtime) / tick_interval) - 1, 0, 16)
            rec.choke_avg = lerp(rec.choke_avg, rec.choked_ticks, 0.25)
        end
        if rec.max_simtime > 0 and math_abs(simtime - rec.max_simtime) > 1.5 then
            rec.max_simtime = simtime
        end
        if simtime < rec.max_simtime - (tick_interval * 0.5) then
            local shift = clamp(round_int((rec.max_simtime - simtime) / tick_interval), 1, 14)
            rec.defensive_ticks = shift
            rec.def_shift_streak = math_min(6, (rec.def_shift_streak or 0) + 1)
            local streak_bonus = rec.def_shift_streak >= 2 and 0.06 or 0.0
            local hold = clamp(shift * tick_interval + 0.05 + streak_bonus, 0.11, 0.28)
            rec.defensive_until = math_max(rec.defensive_until, now + hold)
            rec.defensive_shift_until = math_max(rec.defensive_shift_until or 0, now + hold)
            rec.defensive_clean_updates = 0
            def_type = "SHIFT"
            shifted = true
        elseif simtime > rec.max_simtime then
            rec.max_simtime = simtime
            rec.defensive_clean_updates = (rec.defensive_clean_updates or 0) + 1
            if rec.defensive_clean_updates >= 3 then
                rec.def_shift_streak = 0
            end
        end
    end

    local vertical_diff = (type(lz) == "number" and type(oz) == "number") and (lz - oz) or 0
    local had_recent_down = (now - rec.last_down_pitch_time) <= 1.25
    local in_shift_window = shifted or (now < (rec.defensive_shift_until or 0))
    local pitch_zero_on_land = on_ground and type(eye_pitch) == "number" and math_abs(eye_pitch) <= 4.0 and not shifted
    local pitch_anomaly = false
    if type(eye_pitch) == "number" and vertical_diff < 96 and not pitch_zero_on_land then
        local snapped_up = in_shift_window and rec.last_pitch ~= nil and rec.last_pitch > 68 and eye_pitch < 20
        local direct_flick_up = rec.last_pitch ~= nil and rec.last_pitch > 68 and eye_pitch < -35
        local air_flick_up = (not on_ground) and rec.last_pitch ~= nil and rec.last_pitch > 68 and eye_pitch < 18
        local holding_fake_up = in_shift_window and had_recent_down and eye_pitch < 20
        local extreme_up = in_shift_window and eye_pitch < -30
        if snapped_up or direct_flick_up or air_flick_up or holding_fake_up or extreme_up then
            pitch_anomaly = true
            rec.defensive_ticks = math_max(rec.defensive_ticks, 4)
            rec.defensive_until = math_max(rec.defensive_until, now + 0.18)
            rec.defensive_clean_updates = 0
            if not shifted then def_type = "PITCH" end
        end
    end
    rec.defensive_pitch_flipped = pitch_anomaly

    if (shifted or now < rec.defensive_until) and math_abs(delta) >= 95 and not rec.jitter_active then
        rec.defensive_until = math_max(rec.defensive_until, now + 0.16)
        rec.defensive_clean_updates = 0
        if def_type == "NONE" then def_type = "SPIN" end
    end

    if ox and rec.last_ox then
        local dx, dy = ox - rec.last_ox, oy - rec.last_oy
        if (dx * dx + dy * dy) > 4096 then
            rec.defensive_ticks = math_max(rec.defensive_ticks, 6)
            rec.defensive_until = math_max(rec.defensive_until, now + 0.22)
            rec.defensive_clean_updates = 0
            def_type = "LC"
        end
    end

    if not shifted and not pitch_anomaly and (rec.defensive_clean_updates or 0) >= 2
        and type(eye_pitch) == "number" and eye_pitch >= 65 then
        rec.defensive_until = 0
    end

    rec.defensive_active = now < rec.defensive_until
    if rec.defensive_active then
        rec.defensive_type = def_type ~= "NONE" and def_type or "SHIFT"
        if rec.def_last_safe_yaw ~= nil and type(eye_yaw) == "number" then
            rec.def_yaw_flipped = math_abs(angle_diff(eye_yaw, rec.def_last_safe_yaw)) >= 60
        else
            rec.def_yaw_flipped = false
        end
    else
        rec.defensive_ticks = 0
        rec.defensive_type = "NONE"
        rec.defensive_pitch_flipped = false
        rec.def_yaw_flipped = false
        if type(eye_yaw) == "number" then
            rec.def_last_safe_yaw = eye_yaw
        end
        rec.def_last_safe_side = rec.resolved_side
    end
    return rec.defensive_active
end

local function analyze_flick(rec, eye_yaw, delta, lby, speed_2d, on_ground, cur_tick, now)
    local abs_delta = math_abs(delta)
    rec.flick_on_spike = false

    if rec.stable_yaw == nil then rec.stable_yaw = eye_yaw end

    if rec.jitter_active then
        rec.flick_active = false
        rec.flick_until = 0
        rec.flick_on_spike = false
        return false
    end

    if abs_delta >= 65 and abs_delta <= 150 and speed_2d < 75 then
        local gap = cur_tick - rec.flick_spike_tick
        if gap >= 1 and gap <= 5 and (delta * rec.flick_spike_delta) < 0 then
            if math_abs(angle_diff(eye_yaw, rec.stable_yaw)) <= 28 then
                rec.flick_active = true
                rec.flick_until = now + 1.40
                rec.flick_dir = rec.flick_spike_delta > 0 and 1 or -1
                local cycle = rec.flick_spike_tick - (rec.flick_last_cycle_tick or -200)
                if cycle >= 10 and cycle <= 48 then
                    rec.flick_cycle_ticks = rec.flick_cycle_ticks > 0 and lerp(rec.flick_cycle_ticks, cycle, 0.40) or cycle
                end
                rec.flick_last_cycle_tick = rec.flick_spike_tick
            end
        elseif rec.flat_ticks >= 1 or rec.flick_active then
            rec.flick_spike_tick = cur_tick
            rec.flick_spike_delta = delta
            if rec.flick_active then rec.flick_on_spike = true end
        end
    elseif abs_delta < 18 then
        rec.flat_ticks = rec.flat_ticks + 1
        if rec.flat_ticks >= 2 then rec.stable_yaw = eye_yaw end
    else
        rec.flat_ticks = 0
    end

    if rec.flick_active and not rec.flick_on_spike and rec.flick_cycle_ticks >= 10 then
        local elapsed = cur_tick - (rec.flick_last_cycle_tick or 0)
        if elapsed >= (rec.flick_cycle_ticks - 2) and elapsed <= (rec.flick_cycle_ticks + 2) then
            rec.flick_on_spike = true
        end
    end

    if cfg.flick_lby and on_ground and speed_2d < 5 and type(lby) == "number" and type(rec.last_lby) == "number" then
        local lby_jump = angle_diff(lby, rec.last_lby)
        if math_abs(lby_jump) >= 35 then
            rec.flick_active = true
            rec.flick_until = math_max(rec.flick_until, now + 0.65)
            rec.flick_dir = lby_jump > 0 and 1 or -1
            rec.flick_on_spike = true
        end
    end

    if now >= rec.flick_until then rec.flick_active = false end
    return rec.flick_active
end

local function analyze_air_phase(ent, rec, ox, oy, oz, vz, on_ground)
    if on_ground then
        rec.air_phase = "GROUND"
        return
    end
    if vz > 45 then
        rec.air_phase = "RISING"
    elseif math_abs(vz) <= 45 then
        rec.air_phase = "APEX"
    else
        if ox and oy and oz then
            local frac = client_trace_line(ent, ox, oy, oz, ox, oy, oz - 48)
            if type(frac) == "number" and frac < 0.58 then
                rec.air_phase = "LANDING"
                return
            end
        end
        rec.air_phase = "FALLING"
    end
end

--------------------------------------------------------------------------
--                    SYNAPSE-STYLE AIMTOOLS ENGINE                     --
--------------------------------------------------------------------------

local aimtools = {} do
    local orig_mp_scale = nil
    local orig_acc_boost = nil
    local orig_delay_shot = nil
    local air_stop_ref_tick = 0

    local peek_state = {
        left_active = false, left_dmg = 0, lx = 0, ly = 0, lz = 0,
        right_active = false, right_dmg = 0, rx = 0, ry = 0, rz = 0,
        next_trace = 0, threat = nil,
    }

    restore_aimtools_overrides = function()
        if orig_mp_scale ~= nil and ref_mp_scale then
            pcall(ui_set, ref_mp_scale, orig_mp_scale)
            orig_mp_scale = nil
        end
        if orig_acc_boost ~= nil and ref_acc_boost then
            pcall(ui_set, ref_acc_boost, orig_acc_boost)
            orig_acc_boost = nil
        end
        if orig_delay_shot ~= nil and ref_delay_shot then
            pcall(ui_set, ref_delay_shot, orig_delay_shot)
            orig_delay_shot = nil
        end
        gui_state.at_active_mp = "—"
        gui_state.at_active_mp_num = 0
        gui_state.at_active_ab = "—"
        gui_state.at_active_baim = false
        gui_state.at_active_sp = false
        gui_state.at_peek_left_dmg = 0
        gui_state.at_peek_right_dmg = 0
    end

    local AT_NON_GUN = {
        CKnife = true,
        CC4 = true,
        CHEGrenade = true,
        CSmokeGrenade = true,
        CFlashbang = true,
        CMolotovGrenade = true,
        CIncendiaryGrenade = true,
        CDecoyGrenade = true,
    }

    local function get_weapon_cfg(lp)
        local wep = entity_get_player_weapon(lp)
        if not wep then return nil, "—" end
        local raw_id = entity_get_prop(wep, "m_iItemDefinitionIndex")
        local item_id = type(raw_id) == "number" and bit_band(65535, raw_id) or 0
        local idx = AT_ID_TO_INDEX[item_id] or 1
        return menu.at_weapons_cfg[idx], AT_WEAPONS[idx]
    end

    -- Evaluates Synapse per-weapon Baim / Safepoint conditions for an enemy
    function aimtools.eval_target_overrides(ent, lp, hp)
        if not cfg.enabled or not cfg.at_enabled then
            return false, false
        end
        local wc, wname = get_weapon_cfg(lp)
        gui_state.at_active_weapon = wname
        if not wc then return false, false end

        local _, _, lz = entity_get_origin(lp)
        local _, _, ez = entity_get_origin(ent)
        local enemy_higher = (type(ez) == "number" and type(lz) == "number") and ((ez - lz) > 50) or false

        local want_baim = false
        if ui_get(wc.force_baim) then
            local sel = ui_get(wc.baim_select)
            if (contains(sel, "Enemy health < X") and hp < (ui_get(wc.baim_hp) or 92))
                or (contains(sel, "Enemy higher than you") and enemy_higher) then
                want_baim = true
            end
        end

        local want_sp = false
        if ui_get(wc.force_sp) then
            local sel = ui_get(wc.sp_select)
            if (contains(sel, "Enemy health < X") and hp < (ui_get(wc.sp_hp) or 92))
                or (contains(sel, "Enemy higher than you") and enemy_higher) then
                want_sp = true
            end
        end

        return want_baim, want_sp
    end

    local function is_local_vulnerable()
        local enemies = entity_get_players(true)
        for i = 1, #enemies do
            local ok, esp = pcall(entity_get_esp_data, enemies[i])
            if ok and type(esp) == "table" and type(esp.flags) == "number" then
                if bit_band(esp.flags, bit_lshift(1, 11)) ~= 0 then
                    return true
                end
            end
        end
        return false
    end

    -- Runs in setup_command: per-weapon Multi-point Scale, Accuracy Boost, Air Stop, Delay Shot, Auto Air Teleport
    function aimtools.setup_command(cmd)
        if not cfg.enabled or not cfg.at_enabled then
            restore_aimtools_overrides()
            return
        end

        local lp = entity_get_local_player()
        if not lp or not entity_is_alive(lp) then
            restore_aimtools_overrides()
            return
        end

        local wc, wname = get_weapon_cfg(lp)
        gui_state.at_active_weapon = wname

        -- 1. Per-weapon Multi-point scale (5 movement states)
        if wc and ref_mp_scale and ui_get(wc.multipoints) then
            if orig_mp_scale == nil then orig_mp_scale = ui_get(ref_mp_scale) end
            local vx, vy = entity_get_prop(lp, "m_vecVelocity")
            local spd = math_sqrt((vx or 0) * (vx or 0) + (vy or 0) * (vy or 0))
            local flags = entity_get_prop(lp, "m_fFlags") or 0
            local on_gnd = bit_band(flags, 1) ~= 0 and cmd.in_jump == 0
            local duck = (entity_get_prop(lp, "m_flDuckAmount") or 0) > 0.1
            local is_slow = ref_slow_1 and ref_slow_2 and ui_get(ref_slow_1) and ui_get(ref_slow_2)

            local mp_val = nil
            if on_gnd then
                if duck and spd < 5 then
                    mp_val = ui_get(wc.m_duck)
                elseif duck then
                    mp_val = ui_get(wc.m_duck_move)
                elseif is_slow then
                    mp_val = ui_get(wc.m_slow)
                elseif spd < 5 then
                    mp_val = ui_get(wc.m_stand)
                else
                    mp_val = ui_get(wc.m_move)
                end
            end
            if mp_val then
                local pt = client_current_threat()
                local pt_rec = pt and records[pt] or nil
                if pt_rec and (pt_rec.misses or 0) >= 2 then
                    mp_val = clamp(mp_val - 12, 35, 100)
                end
                pcall(ui_set, ref_mp_scale, mp_val)
                gui_state.at_active_mp = tostring(mp_val) .. "%"
                gui_state.at_active_mp_num = mp_val
            end
        elseif orig_mp_scale ~= nil and ref_mp_scale then
            pcall(ui_set, ref_mp_scale, orig_mp_scale)
            orig_mp_scale = nil
            gui_state.at_active_mp = "—"
            gui_state.at_active_mp_num = 0
        end

        -- 2. Per-weapon Accuracy boost
        if wc and ref_acc_boost and ui_get(wc.accuracy) then
            if orig_acc_boost == nil then orig_acc_boost = ui_get(ref_acc_boost) end
            local ab_val = ui_get(wc.ab_mode)
            if ab_val then
                pcall(ui_set, ref_acc_boost, ab_val)
                gui_state.at_active_ab = ab_val:lower()
            end
        elseif orig_acc_boost ~= nil and ref_acc_boost then
            pcall(ui_set, ref_acc_boost, orig_acc_boost)
            orig_acc_boost = nil
            gui_state.at_active_ab = "—"
        end

        -- 3. Delay shot on key
        if ref_delay_shot and not ui_is_menu_open() then
            if cfg.at_delay_shot then
                if orig_delay_shot == nil then orig_delay_shot = ui_get(ref_delay_shot) end
                pcall(ui_set, ref_delay_shot, ui_get(menu.at_delay_key) == true)
            elseif orig_delay_shot ~= nil then
                pcall(ui_set, ref_delay_shot, orig_delay_shot)
                orig_delay_shot = nil
            end
        end

        -- 4. Air Stop (On hotkey / Cycle / High priority — guarded against non-guns & reload)
        if cfg.at_air_stop then
            local lp_wep = entity_get_player_weapon(lp)
            local lp_cls = lp_wep and entity_get_classname(lp_wep) or nil
            local lp_reloading = lp_wep and (entity_get_prop(lp_wep, "m_bInReload") == 1) or false
            local next_atk = lp_wep and entity_get_prop(lp_wep, "m_flNextPrimaryAttack") or 0
            local can_fire = type(next_atk) ~= "number" or next_atk <= (globals_curtime() + globals_tickinterval() * 2.0)
            local weapon_ready = lp_wep ~= nil and not lp_reloading and can_fire and not AT_NON_GUN[lp_cls]
            local threat = weapon_ready and client_current_threat() or nil
            if threat and entity_is_alive(threat) then
                local lx, ly, lz = entity_get_origin(lp)
                local tx, ty, tz = entity_get_origin(threat)
                if lx and tx then
                    local dist = math_sqrt((tx - lx)^2 + (ty - ly)^2 + (tz - lz)^2)
                    local hp = entity_get_prop(threat, "m_iHealth") or 100
                    local mode = cfg.at_air_stop_mode
                    local trigger = (mode == "on hotkey" and ui_get(menu.at_air_stop_key) == true)
                        or (mode == "cycle" and dist < 700)
                        or (mode == "high priority" and ((dist < 1000 and hp <= 91) or dist < 500))
                    if trigger then
                        if cmd.quick_stop then
                            if (globals_tickcount() - air_stop_ref_tick) > 3 then
                                cmd.in_speed = 1
                            end
                        else
                            air_stop_ref_tick = globals_tickcount()
                        end
                    end
                end
            end
        end

        -- 5. Automatic Air Teleport (Synapse air defensive discharge when vulnerable)
        if cfg.at_auto_tp and ui_get(menu.at_auto_tp_key) == true then
            local _, _, vz = entity_get_prop(lp, "m_vecVelocity")
            local lp_hp = entity_get_prop(lp, "m_iHealth") or 100
            local mod_t = lp_hp >= 90 and 4 or 2
            if (vz or 0) > 20 and is_local_vulnerable() then
                if (globals_tickcount() % mod_t) == 0 then
                    cmd.discharge_pending = true
                end
                cmd.force_defensive = true
            end
        end
    end

    -- 6. Peek Helper (Crosshair arrows + damage OR World lines — scans both head & pelvis, throttled to ~30 Hz)
    function aimtools.update_and_render_peek()
        if not cfg.enabled or not cfg.at_enabled or not cfg.at_peek_helper then
            peek_state.left_active = false
            peek_state.right_active = false
            gui_state.at_peek_left_dmg = 0
            gui_state.at_peek_right_dmg = 0
            return
        end
        local lp = entity_get_local_player()
        if not lp or not entity_is_alive(lp) then
            peek_state.left_active = false
            peek_state.right_active = false
            gui_state.at_peek_left_dmg = 0
            gui_state.at_peek_right_dmg = 0
            return
        end

        local threat = client_current_threat()
        if not threat or not entity_is_alive(threat) or entity_is_dormant(threat) then
            peek_state.left_active = false
            peek_state.right_active = false
            peek_state.threat = nil
            gui_state.at_peek_left_dmg = 0
            gui_state.at_peek_right_dmg = 0
            return
        end

        local ex, ey, ez = client_eye_position()
        if not ex then return end

        local rt = globals_realtime()
        if rt >= peek_state.next_trace or peek_state.threat ~= threat then
            peek_state.next_trace = rt + 0.033
            peek_state.threat = threat
            peek_state.left_active = false
            peek_state.right_active = false
            peek_state.left_dmg = 0
            peek_state.right_dmg = 0
            gui_state.at_peek_left_dmg = 0
            gui_state.at_peek_right_dmg = 0

            local tx, ty, tz = entity_hitbox_position(threat, 2)
            local hx, hy, hz = entity_hitbox_position(threat, 0)
            if tx then
                local yaw = math_atan2(ey - ty, ex - tx) * RAD2DEG
                local l_rad = math_rad(yaw - 90)
                local r_rad = math_rad(yaw + 90)
                local dist = 48.0
                local lx, ly, lz = ex + math_cos(l_rad) * dist, ey + math_sin(l_rad) * dist, ez
                local rx, ry, rz = ex + math_cos(r_rad) * dist, ey + math_sin(r_rad) * dist, ez

                local _, ld_p = client_trace_bullet(lp, lx, ly, lz, tx, ty, tz, false)
                local _, rd_p = client_trace_bullet(lp, rx, ry, rz, tx, ty, tz, false)
                local ld_h, rd_h = 0, 0
                if hx then
                    local _, dh1 = client_trace_bullet(lp, lx, ly, lz, hx, hy, hz, false)
                    local _, dh2 = client_trace_bullet(lp, rx, ry, rz, hx, hy, hz, false)
                    ld_h, rd_h = dh1 or 0, dh2 or 0
                end
                local ld = math_max(ld_p or 0, ld_h)
                local rd = math_max(rd_p or 0, rd_h)
                if ld > 0 then
                    peek_state.left_active = true
                    peek_state.left_dmg = ld
                    peek_state.lx, peek_state.ly, peek_state.lz = lx, ly, lz
                    gui_state.at_peek_left_dmg = ld
                end
                if rd > 0 then
                    peek_state.right_active = true
                    peek_state.right_dmg = rd
                    peek_state.rx, peek_state.ry, peek_state.rz = rx, ry, rz
                    gui_state.at_peek_right_dmg = rd
                end
            end
        end

        if not peek_state.left_active and not peek_state.right_active then return end

        local ar, ag, ab = get_accent_rgb()

        if cfg.at_peek_vis == "crosshair" then
            local sw, sh = client_screen_size()
            if not sw then return end
            local cx, cy = math_floor(sw * 0.5), math_floor(sh * 0.5) + (cfg.at_peek_y or 38)
            if peek_state.left_active then
                local s = string_format("< %d", peek_state.left_dmg)
                local w = renderer_measure_text("b", s)
                renderer_text(cx - 14 - w, cy, ar, ag, ab, 235, "b", 0, s)
            end
            if peek_state.right_active then
                local s = string_format("%d >", peek_state.right_dmg)
                renderer_text(cx + 14, cy, ar, ag, ab, 235, "b", 0, s)
            end
        elseif renderer_world_to_screen then
            local sx0, sy0 = renderer_world_to_screen(ex, ey, ez - 18)
            if sx0 and sy0 then
                if peek_state.left_active then
                    local sx1, sy1 = renderer_world_to_screen(peek_state.lx, peek_state.ly, peek_state.lz - 18)
                    if sx1 and sy1 then
                        renderer_line(sx0, sy0, sx1, sy1, ar, ag, ab, 220)
                        renderer_text(sx1, sy1 - 10, ar, ag, ab, 235, "-", 0, tostring(peek_state.left_dmg))
                    end
                end
                if peek_state.right_active then
                    local sx2, sy2 = renderer_world_to_screen(peek_state.rx, peek_state.ry, peek_state.rz - 18)
                    if sx2 and sy2 then
                        renderer_line(sx0, sy0, sx2, sy2, ar, ag, ab, 220)
                        renderer_text(sx2, sy2 - 10, ar, ag, ab, 235, "-", 0, tostring(peek_state.right_dmg))
                    end
                end
            end
        end
    end
end

--------------------------------------------------------------------------
--                        MAIN RESOLVER PIPELINE                        --
--------------------------------------------------------------------------

local function is_yaw_recently_missed(rec, arch_mode, yaw_deg, now, max_desync)
    local my = rec.missed_yaws
    if not my or #my == 0 then return false end
    local radius = clamp((max_desync or 58) * 0.24, 7, 14)
    for i = 1, #my do
        local m = my[i]
        if (now - m.at) <= 12.0 and (m.mode == arch_mode) and math_abs(yaw_deg - m.yaw) <= radius then
            return true
        end
    end
    return false
end

local function choose_best_unblocked_yaw(rec, arch_mode, ref_side, max_desync, steps, step_idx, now)
    local n = #steps
    local start = (step_idx % n) + 1
    local fallback = clamp(round_int(ref_side * max_desync * steps[start]), -60, 60)
    for k = 0, n - 1 do
        local idx = ((start - 1 + k) % n) + 1
        local cand = clamp(round_int(ref_side * max_desync * steps[idx]), -60, 60)
        if not is_yaw_recently_missed(rec, arch_mode, cand, now, max_desync) then
            return cand
        end
    end
    return fallback
end

local function resolve_enemy(ent, lp, now, cur_tick, tick_interval, roll_key_down, local_wep_cls, primary_threat, allow_heavy_trace)
    local rec = get_record(ent)

    if not entity_is_alive(ent) or entity_is_dormant(ent) then
        rec.defensive_active = false
        rec.defensive_type = "NONE"
        rec.defensive_pitch_flipped = false
        rec.jitter_active = false
        rec.jitter_spin = false
        rec.jitter_phase_conf = false
        rec.flick_active = false
        rec.air_active = false
        rec.low_delta_active = false
        rec.roll_active = false
        rec.pred_peek = false
        rec.pred_peek_score = 0
        rec.onshot_active = false
        rec.override_active = false
        rec.mode = "NATIVE"
        rec.ai_used = false
        if rec.p_force_pitch then
            safe_plist_set(ent, "Force pitch", false)
            rec.p_force_pitch = false
            rec.p_pitch_val = nil
            rec.pitch_forced = false
        end
        return
    end

    local eye_pitch, eye_yaw, eye_roll = entity_get_prop(ent, "m_angEyeAngles")
    if eye_yaw == nil then return end
    eye_yaw = normalize_angle(eye_yaw)

    local simtime = entity_get_prop(ent, "m_flSimulationTime")
    local sim_updated = (rec.last_simtime == nil) or (simtime ~= rec.last_simtime)

    local ox, oy, oz = entity_get_origin(ent)
    local lx, ly, lz = entity_get_origin(lp)
    local at_target_yaw = (ox and oy and lx and ly) and (math_atan2(oy - ly, ox - lx) * RAD2DEG) or nil
    local vx, vy, vz = entity_get_prop(ent, "m_vecVelocity")
    vx, vy, vz = vx or 0, vy or 0, vz or 0
    local speed_2d = math_sqrt(vx * vx + vy * vy)
    local flags = entity_get_prop(ent, "m_fFlags") or 0
    local on_ground = bit_band(flags, 1) ~= 0
    local duck_amount = entity_get_prop(ent, "m_flDuckAmount") or 0
    local lby = entity_get_prop(ent, "m_flLowerBodyYawTarget")
    local hp = entity_get_prop(ent, "m_iHealth") or 100

    rec.air_active = cfg.air and not on_ground
    analyze_air_phase(ent, rec, ox, oy, oz, vz, on_ground)

    if sim_updated then
        -- Reset ephemeral slot record if a different player joined the same entity index (no SteamID tracking)
        local cur_pid = entity_get_player_name(ent)
        if cur_pid ~= nil then
            if rec.player_id ~= nil and rec.player_id ~= cur_pid then
                clear_plist_for(ent, rec)
                rec = create_record()
                records[ent] = rec
            end
            rec.player_id = cur_pid
        end

        local dt_sim = (rec.last_simtime and simtime and simtime > rec.last_simtime)
            and clamp(simtime - rec.last_simtime, tick_interval, 0.25) or tick_interval
        pred_engine.update_kinematics(rec, vx, vy, vz, speed_2d, on_ground, dt_sim)

        local delta = rec.last_yaw ~= nil and angle_diff(eye_yaw, rec.last_yaw) or 0
        if rec.last_yaw ~= nil then
            rec.delta_count = push_ring(rec.delta_hist, rec.delta_count, DELTA_CAP, delta)
        end
        rec.yaw_count = push_ring(rec.yaw_hist, rec.yaw_count, YAW_CAP, eye_yaw)
        if type(at_target_yaw) == "number" then
            rec.rel_yaw_count = push_ring(rec.rel_yaw_hist, rec.rel_yaw_count or 0, YAW_CAP, angle_diff(eye_yaw, at_target_yaw))
        end

        sample_anim_telemetry(ent, rec, eye_yaw, speed_2d, on_ground)
        local sim_max_d = get_max_desync(speed_2d, duck_amount, on_ground, nil, rec.anim_walk_to_run)
        feet_sim.update(rec, eye_yaw, speed_2d, on_ground, sim_max_d, dt_sim)

        if cfg.jitter then
            analyze_jitter(rec, eye_yaw, at_target_yaw, delta)
        else
            rec.jitter_active = false
            rec.jitter_spin = false
            rec.jitter_class = "none"
            rec.jitter_phase_conf = false
            rec.jitter_asym_conf = false
        end

        if cfg.defensive then
            analyze_defensive(rec, simtime, eye_pitch, eye_yaw, delta, ox, oy, oz, lz, on_ground, now, tick_interval)
        else
            rec.defensive_active = false
            rec.defensive_shift_until = 0
            rec.defensive_ticks = 0
            rec.def_shift_streak = 0
            rec.defensive_type = "NONE"
            rec.defensive_pitch_flipped = false
        end

        if cfg.flick then
            analyze_flick(rec, eye_yaw, delta, lby, speed_2d, on_ground, cur_tick, now)
        else
            rec.flick_active = false
        end

        local pose_abs = type(rec.pose_body_deg) == "number" and math_abs(rec.pose_body_deg) or 0
        local anim_abs = type(rec.anim_delta) == "number" and math_abs(rec.anim_delta) or 0
        local measured_low = (pose_abs >= 10 and pose_abs <= 34) and pose_abs
            or ((anim_abs >= 10 and anim_abs <= 34) and anim_abs or nil)
        if measured_low then
            rec.est_low_delta_deg = lerp(rec.est_low_delta_deg or 24, measured_low, 0.35)
        end
        local low_stance = (speed_2d < 82) or (duck_amount > 0.6)
        local low_cue = rec.anim_low_delta or (measured_low ~= nil and measured_low <= 32)
        rec.low_delta_active = cfg.low_delta and on_ground and low_stance
            and not rec.jitter_active and not rec.jitter_spin and not rec.defensive_active and not rec.flick_active
            and not rec.anim_extended and low_cue and rec.flat_ticks >= 3

        -- Fake-duck detector: oscillating intermediate duck_amount with high choke while slow/standing
        local duck_delta = math_abs(duck_amount - (rec.last_duck or 0))
        if on_ground and speed_2d < 40 and duck_amount > 0.08 and duck_amount < 0.92 and duck_delta >= 0.04 and (rec.choke_avg or 0) >= 5.0 then
            rec.duck_osc_count = math_min(10, (rec.duck_osc_count or 0) + 1)
        elseif not on_ground or duck_amount <= 0.02 or duck_amount >= 0.98 or speed_2d >= 65 then
            rec.duck_osc_count = math_max(0, (rec.duck_osc_count or 0) - 2)
        end
        rec.is_fakeducking = (rec.duck_osc_count or 0) >= 3
        rec.last_duck = duck_amount

        rec.last_yaw = eye_yaw
        rec.last_pitch = eye_pitch
        rec.last_lby = lby
        rec.last_simtime = simtime
        rec.last_ox, rec.last_oy = ox, oy
    end

    -- Smart On-Shot / Reload Backtrack Exploiter (guarded against Hide-Shots / Defensive shift ticks)
    local enemy_wep = entity_get_player_weapon(ent)
    local enemy_wep_cls = enemy_wep and entity_get_classname(enemy_wep) or nil
    local enemy_scoped = entity_get_prop(ent, "m_bIsScoped") == 1
    local enemy_reloading = enemy_wep and (entity_get_prop(enemy_wep, "m_bInReload") == 1) or false
    local in_onshot = (now - rec.last_shot_time) <= (cfg.onshot_boost and 0.20 or 0.15)
        and not rec.defensive_active
        and not rec.is_fakeducking
    if in_onshot or enemy_reloading then
        rec.mode = "ONSHOT"
        rec.onshot_active = in_onshot and cfg.onshot_boost
        rec.override_active = false
        rec.ai_used = false
        clear_plist_for(ent, rec, true)
        return
    end
    rec.onshot_active = false

    -- Don't corrupt Gamesense native resolver on unchoked full-speed runners or confirmed non-desyncing legit players
    local corr_active = safe_plist_get(ent, "Correction active")
    local no_desync_legit = (corr_active == false) and rec.choke_avg < 0.8 and rec.misses == 0
        and not rec.jitter_active and not rec.jitter_spin and not rec.defensive_active and not rec.flick_active and not rec.roll_active
    if no_desync_legit or (on_ground and speed_2d > 215 and rec.choke_avg < 0.6 and rec.misses == 0
        and not rec.jitter_active and not rec.defensive_active and not rec.flick_active) then
        rec.mode = "NATIVE"
        rec.override_active = false
        rec.ai_used = false
        clear_plist_for(ent, rec)
        return
    end

    local enemy_max_spd = get_enemy_max_speed(enemy_wep_cls, enemy_scoped)
    local max_desync = get_max_desync(speed_2d, duck_amount, on_ground, enemy_max_spd, rec.anim_walk_to_run)
    pred_engine.step_enemy(ent, lp, rec, vx, vy, vz, speed_2d, on_ground, eye_yaw, now, tick_interval, allow_heavy_trace)
    local fs_side = estimate_desync_side(ent, rec, eye_yaw, lby, vx, vy, speed_2d, on_ground)

    -- Invalidate stale hit-lock immediately if enemy inverted desync mid-round (server-networked Layer 6 or pose_11 flip)
    if rec.hit_lock_yaw ~= nil and now < rec.hit_lock_until then
        if rec.anim_l6_flip or rec.pose_body_flip then
            rec.hit_lock_until = 0
            rec.hit_lock_yaw = nil
            rec.hit_lock_mult = nil
        end
    end

    -- Peek-corner pre-resolve alignment: snap side_score to confident polarity-adjusted freestand side
    if rec.pred_peek and rec.fs_confident and on_ground and rec.misses == 0 then
        local aligned_fs = rec.fs_side * (rec.fs_polarity or 1)
        rec.side_score = lerp(rec.side_score, aligned_fs * 1.65, 0.55)
        fs_side = aligned_fs
    end

    local arch_mode = "STATIC"
    local sub_class = rec.is_fakeducking and "fd" or "std"
    if cfg.defensive and rec.defensive_active then
        arch_mode = "DEF"
        sub_class = rec.defensive_type:lower()
    elseif cfg.flick and rec.flick_active then
        arch_mode = "FLICK"
    elseif cfg.jitter and rec.jitter_spin then
        arch_mode = "SPIN"
        sub_class = on_ground and "gnd" or "air"
    elseif cfg.jitter and rec.jitter_active then
        arch_mode = "JITTER"
        sub_class = rec.jitter_class
    elseif rec.air_active then
        arch_mode = "AIR"
        sub_class = duck_amount > 0.55 and "crouch" or rec.air_phase:lower()
    elseif rec.low_delta_active then
        arch_mode = "LOW"
    end

    local ai_key = ai_engine.build_key(arch_mode, speed_2d, on_ground, duck_amount, sub_class)
    rec.ai_key = ai_key
    rec.ai_mode = arch_mode

    -- Roll resolution
    if cfg.roll then
        local slow_or_crouch = on_ground and (speed_2d < 72 or duck_amount > 0.55)
        if type(eye_roll) == "number" and math_abs(eye_roll) > 3 then
            local is_self_roll = rec.roll_applied and math_abs(eye_roll - rec.roll_deg) <= 3.0
            if not is_self_roll then
                rec.roll_suspected_until = now + 8.0
                rec.roll_side = eye_roll > 0 and 1 or -1
            end
        end

        if roll_key_down and on_ground and speed_2d < 95 then
            rec.roll_active = true
        elseif cfg.roll_mode == "slow / crouch" then
            rec.roll_active = slow_or_crouch
        elseif cfg.roll_mode == "auto" then
            rec.roll_active = slow_or_crouch and (now < rec.roll_suspected_until)
        else
            rec.roll_active = false
        end

        if rec.roll_active then
            if rec.roll_locked_deg ~= nil then
                rec.roll_deg = rec.roll_locked_deg
            elseif cfg.ai_enabled then
                local r_idx, r_mult = ai_engine.select_roll_arm(ai_key, rec)
                rec.roll_arm = r_idx
                rec.roll_deg = clamp(round_int(cfg.roll_angle * rec.roll_side * r_mult), -90, 90)
            else
                local r_idx = (rec.roll_step % #ROLL_ARMS) + 1
                rec.roll_arm = r_idx
                rec.roll_deg = clamp(round_int(cfg.roll_angle * rec.roll_side * ROLL_ARMS[r_idx]), -90, 90)
            end
        else
            rec.roll_deg = 0
        end
    else
        rec.roll_active = false
        rec.roll_deg = 0
    end

    local ref_side = fs_side
    if arch_mode == "FLICK" then
        ref_side = rec.flick_on_spike and rec.flick_dir or -rec.flick_dir
    elseif arch_mode == "AIR" and speed_2d >= 90 then
        ref_side = rec.air_side
    elseif arch_mode == "JITTER" and (cfg.jitter_mode == "phase + ai" or cfg.jitter_mode == "phase lock") then
        if rec.jitter_delayed then
            ref_side = rec.jitter_trend_side
        elseif rec.jitter_phase_conf then
            ref_side = rec.jitter_phase_side
        elseif rec.jitter_asym_conf then
            ref_side = rec.jitter_asym_side
        end
    end
    rec.ref_side = ref_side
    rec.max_desync = max_desync

    local ai_arm, ai_mult, ai_conf = ai_engine.select_yaw_arm(ai_key, arch_mode, rec, ref_side, max_desync)
    rec.ai_arm = ai_arm
    rec.ai_conf = ai_conf
    rec.ai_used = false

    local hit_locked   = rec.hit_lock_yaw ~= nil and now < rec.hit_lock_until
    local is_ai_mode   = cfg.resolver_mode == "ai hybrid"
    local is_pred_mode = cfg.resolver_mode == "predictive"
    local is_adap_mode = cfg.resolver_mode == "adaptive"
    local is_safe_mode = cfg.resolver_mode == "safe"

    local min_conf = is_safe_mode and math_max(0.58, cfg.ai_min_conf / 100.0) or (cfg.ai_min_conf / 100.0)
    local ai_confident = ai_conf >= min_conf
    local ai_ready = cfg.ai_enabled and (ai_confident or rec.misses > 0)
    local allow_proactive = (not is_adap_mode) or (rec.misses > 0)

    local mode = "NATIVE"
    local use_override = false
    local target_yaw = 0
    local want_safepoint = now < rec.pred_error_until and (cfg.adaptive_sp or is_safe_mode)
    local want_pitch_fix = false
    local force_pitch_val = 89

    -- Fast deterministic opposite-side snap right on Miss #1 (skip if opposite was already missed)
    local has_enemy_lock = rec.match_mode_lock[arch_mode] ~= nil
    local fast_flip = (rec.misses == 1)
        and (type(rec.last_missed_yaw) == "number")
        and (math_abs(rec.last_missed_yaw) >= 16)
        and not is_yaw_recently_missed(rec, arch_mode, -rec.last_missed_yaw, now, max_desync)

    if arch_mode == "DEF" then
        mode = "DEF"
        use_override = true
        local ml_def = rec.match_mode_lock.DEF
        if cfg.def_pitch_fix and rec.defensive_pitch_flipped and now >= rec.def_pitch_backoff_until then
            want_pitch_fix = true
            force_pitch_val = clamp(round_int(rec.last_down_pitch or 89), 84, 89)
        end
        if hit_locked and rec.hit_lock_mode == "DEF" then
            target_yaw = rec.hit_lock_yaw
        elseif fast_flip and not has_enemy_lock then
            target_yaw = -rec.last_missed_yaw
        elseif (cfg.def_mode == "center safe" or is_safe_mode or rec.defensive_type == "LC" or rec.defensive_type == "SPIN" or rec.def_yaw_flipped) and rec.defensive_step == 0 then
            target_yaw = 0
        elseif ml_def and rec.defensive_step == 0 then
            target_yaw = clamp(ml_def.side * clamp(math_abs(ml_def.yaw), 20, max_desync), -max_desync, max_desync)
        elseif ai_ready and cfg.def_mode ~= "center safe" then
            target_yaw = ref_side * max_desync * ai_mult
            rec.ai_used = true
        elseif (cfg.def_mode == "aggressive" or is_pred_mode) and rec.defensive_step == 0 then
            local def_side = rec.def_last_safe_side or ref_side
            target_yaw = def_side * max_desync * 0.58
        else
            target_yaw = choose_best_unblocked_yaw(rec, arch_mode, ref_side, max_desync, STEPS.defensive, rec.defensive_step, now)
        end
        want_safepoint = want_safepoint or cfg.def_force_sp or is_safe_mode
            or (cfg.adaptive_sp and (rec.defensive_type == "LC" or rec.defensive_type == "SPIN" or rec.misses >= 1))
    elseif arch_mode == "SPIN" then
        mode = "SPIN"
        use_override = true
        if hit_locked and rec.hit_lock_mode == "SPIN" then
            target_yaw = rec.hit_lock_yaw
        elseif rec.jitter_step == 0 and math_abs(rec.sim_feet_delta or 0) >= 18 then
            -- CS:GO GoalFeetYaw physically trails behind spin rotation
            target_yaw = clamp(rec.sim_feet_delta, -max_desync, max_desync)
        elseif ai_ready then
            target_yaw = ref_side * max_desync * ai_mult
            rec.ai_used = true
        else
            target_yaw = choose_best_unblocked_yaw(rec, arch_mode, ref_side, max_desync, STEPS.defensive, rec.jitter_step, now)
        end
        want_safepoint = want_safepoint or cfg.jitter_force_sp or is_safe_mode or (cfg.adaptive_sp and rec.misses >= 1)
    elseif arch_mode == "FLICK" then
        mode = "FLICK"
        use_override = true
        if hit_locked and rec.hit_lock_mode == "FLICK" then
            if type(rec.hit_lock_mult) == "number" then
                target_yaw = clamp(ref_side * max_desync * rec.hit_lock_mult, -max_desync, max_desync)
            else
                target_yaw = rec.hit_lock_yaw
            end
        elseif rec.flick_on_spike and rec.flick_step == 0 then
            target_yaw = rec.flick_dir * clamp(max_desync * 0.72, 24, 48)
        elseif fast_flip and not has_enemy_lock then
            target_yaw = -rec.last_missed_yaw
        elseif ai_ready then
            target_yaw = ref_side * max_desync * ai_mult
            rec.ai_used = true
        else
            target_yaw = choose_best_unblocked_yaw(rec, arch_mode, ref_side, max_desync, STEPS.flick, rec.flick_step, now)
        end
    elseif arch_mode == "JITTER" then
        if (cfg.jitter_mode ~= "on miss" and (allow_proactive or rec.jitter_3way or rec.jitter_class == "extreme")) or rec.misses > 0 then
            mode = "JITTER"
            use_override = true
            local sim_mag = math_abs(rec.sim_feet_delta or 0)
            local base_amp
            if rec.jitter_wide then
                -- Blend exact GoalFeetYaw clamp lag with jitter amplitude so neither tight nor wide jitter overshoots head
                local geom_amp = math_max(rec.jitter_amplitude, sim_mag)
                base_amp = clamp(geom_amp, 32, max_desync * 0.95)
            else
                base_amp = clamp(math_max(rec.jitter_amplitude, sim_mag * 0.92), 20, max_desync * 0.88)
            end
            -- True "phase + ai" fusion: fuse live jitter phase side with AI-learned magnitude when AI is confident
            local ai_mag = (ai_confident and math_abs(ai_mult) >= 0.25) and clamp(max_desync * math_abs(ai_mult), 20, max_desync) or nil
            local amp_scale = (cfg.jitter_mode == "phase + ai" and ai_mag) and ai_mag or base_amp
            local allow_phase = (cfg.jitter_mode == "phase lock" or cfg.jitter_mode == "phase + ai" or is_pred_mode)

            if hit_locked and rec.hit_lock_mode == "JITTER" then
                if type(rec.hit_lock_mult) == "number" and (rec.jitter_phase_conf or rec.jitter_delayed) then
                    target_yaw = clamp(ref_side * max_desync * rec.hit_lock_mult, -max_desync, max_desync)
                else
                    target_yaw = rec.hit_lock_yaw
                end
            elseif allow_phase and rec.jitter_step <= 1 and rec.jitter_delayed then
                local del_amp = (cfg.jitter_mode == "phase + ai" and ai_mag) and clamp(ai_mag, 22, 48) or clamp(math_max(sim_mag, max_desync * 0.65), 22, 48)
                target_yaw = rec.jitter_trend_side * del_amp
                if cfg.jitter_mode == "phase + ai" and ai_mag then rec.ai_used = true end
            elseif allow_phase and rec.jitter_step <= 1 and rec.jitter_phase_conf then
                target_yaw = rec.jitter_phase_side * amp_scale
                if cfg.jitter_mode == "phase + ai" and ai_mag then rec.ai_used = true end
            elseif fast_flip and not has_enemy_lock then
                target_yaw = -rec.last_missed_yaw
            elseif (is_safe_mode or cfg.jitter_mode == "center") and rec.jitter_step == 0 then
                target_yaw = 0
                if is_safe_mode then want_safepoint = true end
            elseif rec.jitter_3way and cfg.jitter_antiswitch and rec.jitter_step == 0 and not ai_confident then
                -- 3-way / random jitter: follow physically simulated server GoalFeetYaw lag for real headshots
                if sim_mag >= 16 then
                    target_yaw = clamp(rec.sim_feet_delta * 0.88, -max_desync * 0.85, max_desync * 0.85)
                elseif math_abs(rec.jitter_centroid_off or 0) >= 12 then
                    target_yaw = clamp(rec.jitter_centroid_off * 1.15, -max_desync * 0.68, max_desync * 0.68)
                elseif rec.jitter_asym_conf and math_abs(rec.jitter_asym_deg or 0) >= 14 then
                    target_yaw = clamp(rec.jitter_asym_deg * 0.65, -max_desync * 0.65, max_desync * 0.65)
                else
                    target_yaw = 0
                end
            elseif rec.jitter_asym_conf and rec.jitter_step == 0 and not ai_confident and math_abs(rec.jitter_asym_deg or 0) >= 16 then
                target_yaw = clamp(rec.jitter_asym_deg * 0.62, -max_desync * 0.68, max_desync * 0.68)
            elseif rec.jitter_step == 0 and not ai_confident and rec.misses == 0 then
                -- Unconfirmed jitter phase: use physical GoalFeetYaw lag if strong, else center overlap
                target_yaw = sim_mag >= 22 and clamp(rec.sim_feet_delta * 0.80, -max_desync * 0.78, max_desync * 0.78) or 0
            elseif ai_ready then
                target_yaw = ref_side * max_desync * ai_mult
                rec.ai_used = true
            else
                local tbl = rec.jitter_3way and STEPS.jitter_3way
                    or (rec.jitter_wide and STEPS.jitter_wide or STEPS.jitter_tight)
                target_yaw = choose_best_unblocked_yaw(rec, arch_mode, ref_side, max_desync, tbl, rec.jitter_step, now)
            end

            if cfg.jitter_force_sp and (rec.jitter_3way or rec.jitter_class == "extreme" or rec.misses >= 2) then
                want_safepoint = true
            end
            want_safepoint = want_safepoint or ((cfg.adaptive_sp or is_safe_mode) and rec.misses >= 2)
        end
    elseif arch_mode == "AIR" and (rec.misses > 0 or hit_locked or ai_confident or rec.match_mode_lock.AIR ~= nil or rec.choke_avg >= 1.2 or duck_amount > 0.55) then
        mode = "AIR"
        use_override = true
        local ml_air = rec.match_mode_lock.AIR
        if hit_locked and rec.hit_lock_mode == "AIR" then
            target_yaw = rec.hit_lock_yaw
        elseif ml_air and rec.air_step == 0 then
            target_yaw = clamp(ml_air.side * clamp(math_abs(ml_air.yaw), 16, max_desync), -max_desync, max_desync)
        elseif (is_safe_mode or (rec.misses == 0 and rec.choke_avg < 1.2 and duck_amount > 0.55)) and rec.air_step == 0 then
            target_yaw = 0
            if is_safe_mode then want_safepoint = true end
        elseif (rec.air_phase == "APEX" or rec.air_phase == "LANDING") and rec.air_step == 0 and not ai_confident then
            target_yaw = rec.air_side * clamp(max_desync * 0.60, 16, 28)
        elseif is_pred_mode and rec.air_step == 0 and speed_2d >= 110 then
            target_yaw = rec.air_side * clamp(max_desync * 0.78, 20, 32)
        elseif ai_ready then
            target_yaw = ref_side * max_desync * ai_mult
            rec.ai_used = true
        else
            target_yaw = choose_best_unblocked_yaw(rec, arch_mode, ref_side, max_desync, STEPS.air, rec.air_step, now)
        end
        want_safepoint = want_safepoint or ((cfg.adaptive_sp or is_safe_mode) and rec.misses >= 2)
    elseif arch_mode == "LOW" and (allow_proactive or rec.misses > 0) then
        mode = "LOW"
        use_override = true
        local ml_low = rec.match_mode_lock.LOW
        if hit_locked and rec.hit_lock_mode == "LOW" then
            target_yaw = rec.hit_lock_yaw
        elseif ml_low and rec.low_delta_step == 0 then
            target_yaw = clamp(ml_low.side * clamp(math_abs(ml_low.yaw), 16, 36), -max_desync, max_desync)
        elseif ai_ready then
            target_yaw = ref_side * max_desync * ai_mult
            rec.ai_used = true
        elseif rec.low_delta_step == 0 then
            target_yaw = ref_side * clamp(rec.est_low_delta_deg or 24, 16, 34)
        elseif rec.low_delta_step == 1 then
            target_yaw = -ref_side * clamp(rec.est_low_delta_deg or 24, 16, 34)
        else
            target_yaw = choose_best_unblocked_yaw(rec, arch_mode, ref_side, max_desync, STEPS.low_delta, rec.low_delta_step, now)
        end
    elseif cfg.roll and rec.roll_active and rec.roll_deg ~= 0 then
        mode = "ROLL"
        use_override = true
        local lean_side = rec.roll_deg > 0 and 1 or -1
        target_yaw = lean_side * clamp(max_desync * 0.82, 26, 52)
    elseif rec.misses > 0 then
        mode = "BRUTE"
        use_override = true
        if hit_locked and rec.hit_lock_mode == "BRUTE" then
            target_yaw = rec.hit_lock_yaw
        elseif fast_flip then
            target_yaw = -rec.last_missed_yaw
        elseif cfg.ai_enabled then
            target_yaw = ref_side * max_desync * ai_mult
            rec.ai_used = true
        else
            target_yaw = choose_best_unblocked_yaw(rec, arch_mode, ref_side, max_desync, STEPS.brute, rec.brute_step, now)
        end
        want_safepoint = want_safepoint or (cfg.adaptive_sp and rec.misses >= 2) or (is_safe_mode and rec.misses >= 1)
    elseif (is_ai_mode or is_pred_mode) and rec.match_mode_lock[arch_mode] ~= nil then
        local ml = rec.match_mode_lock[arch_mode]
        mode = "LOCK"
        use_override = true
        target_yaw = clamp(ml.side * clamp(math_abs(ml.yaw), 22, max_desync), -max_desync, max_desync)
    elseif is_ai_mode and cfg.ai_enabled and ai_conf >= math_max(0.62, min_conf) then
        mode = "AI"
        use_override = true
        target_yaw = ref_side * max_desync * ai_mult
        rec.ai_used = true
    elseif is_pred_mode and (math_abs(rec.side_score) >= 1.35 or rec.pred_peek) then
        mode = rec.pred_peek and "PEEK" or "PRED"
        use_override = true
        if hit_locked and (rec.hit_lock_mode == "PRED" or rec.hit_lock_mode == "PEEK") then
            target_yaw = rec.hit_lock_yaw
        elseif ai_confident then
            target_yaw = ref_side * max_desync * ai_mult
            rec.ai_used = true
        else
            target_yaw = ref_side * feet_sim.head_mag(rec, max_desync)
        end
    elseif is_safe_mode then
        mode = "SAFE"
        use_override = false
        want_safepoint = want_safepoint or rec.pred_peek
    elseif rec.pred_peek and cfg.pred_enabled then
        mode = "PEEK"
        use_override = false
    end

    -- Layer 3 Balance Adjust (seq 979) guarantees extended desync: enforce floor on non-center resolves
    if use_override and rec.anim_balance_adjust and not hit_locked and math_abs(target_yaw) >= 14 and math_abs(target_yaw) < 46 then
        target_yaw = (target_yaw > 0 and 1 or -1) * math_min(max_desync, 52)
    end

    -- Escape 0-deg center if a center shot recently missed on this enemy
    if use_override and not hit_locked and math_abs(target_yaw) < 12 and now < (rec.avoid_center_until or 0) then
        target_yaw = ref_side * clamp(max_desync * 0.82, 30, 54)
    end

    -- Universal anti-repeat guard: never shoot a recently missed yaw on the same archetype
    if use_override and not hit_locked and manual_override_state == 0 and rec.misses > 0
        and is_yaw_recently_missed(rec, arch_mode, target_yaw, now, max_desync) then
        target_yaw = choose_best_unblocked_yaw(rec, arch_mode, ref_side, max_desync, STEPS.brute, rec.misses, now)
        rec.ai_used = false
    end

    -- Fake-ducking enemies get safepoint bias only when adaptive_sp or safe mode is enabled
    if rec.is_fakeducking and (cfg.adaptive_sp or is_safe_mode) then
        want_safepoint = true
    end

    -- Manual side-flip / center override hotkey (applies to primary threat)
    if manual_override_state ~= 0 and ent == primary_threat then
        use_override = true
        rec.override_active = true
        if manual_override_state == 1 then
            target_yaw = (target_yaw == 0) and (-ref_side * clamp(max_desync * 0.78, 28, 52)) or (-target_yaw)
        else
            target_yaw = 0
        end
        mode = "OVR"
    else
        rec.override_active = false
    end

    -- Quantize & apply 4-deg hysteresis deadband on same-side static overrides so Skeet builds rock-steady head matrices
    if use_override and mode ~= "JITTER" and mode ~= "SPIN" and mode ~= "FLICK" and not hit_locked then
        target_yaw = round_int(target_yaw * 0.5) * 2
        if rec.p_force_yaw == true and type(rec.p_yaw_val) == "number"
            and (target_yaw * rec.p_yaw_val) > 0
            and rec.p_yaw_misses == rec.misses
            and math_abs(target_yaw - rec.p_yaw_val) < 4 then
            target_yaw = rec.p_yaw_val
        end
    end
    target_yaw = clamp(round_int(target_yaw), -60, 60)
    rec.p_yaw_misses = rec.misses
    if use_override and not rec.ai_used then
        rec.ai_arm = nearest_yaw_arm(target_yaw, ref_side, max_desync)
    end
    rec.mode = mode
    rec.resolved_yaw = target_yaw
    local slot_idx = cur_tick % 64
    local slot = rec.tick_yaws[slot_idx]
    if not slot then
        slot = {}
        rec.tick_yaws[slot_idx] = slot
    end
    slot.tick = cur_tick
    slot.yaw = target_yaw
    slot.override_used = use_override
    slot.ref_side = ref_side
    slot.max_desync = max_desync
    slot.mode = mode
    slot.ai_mode = arch_mode
    slot.ai_key = ai_key
    slot.ai_arm = rec.ai_arm
    slot.ai_used = rec.ai_used
    slot.fs_conf = rec.fs_confident == true
    slot.fs_eff = rec.fs_side * (rec.fs_polarity or 1)
    slot.lby_side = rec.lby_last_side
    slot.l6_rate = (on_ground and speed_2d >= 18) and rec.anim_layer6_rate or nil
    slot.pitch_forced = want_pitch_fix
    slot.roll_active = rec.roll_active
    slot.roll_arm = rec.roll_arm
    slot.roll_deg = rec.roll_deg
    slot.jitter_phase = (mode == "JITTER" and (rec.jitter_phase_conf or rec.jitter_delayed) and rec.jitter_step <= 1)

    if use_override then
        if rec.p_force_yaw ~= true then
            safe_plist_set(ent, "Force body yaw", true)
            rec.p_force_yaw = true
        end
        if rec.p_yaw_val ~= target_yaw then
            safe_plist_set(ent, "Force body yaw value", target_yaw)
            rec.p_yaw_val = target_yaw
        end
    else
        if rec.p_force_yaw ~= false then
            safe_plist_set(ent, "Force body yaw", false)
            rec.p_force_yaw = false
        end
        if rec.p_yaw_val ~= 0 then
            safe_plist_set(ent, "Force body yaw value", 0)
            rec.p_yaw_val = 0
        end
    end

    if want_pitch_fix then
        if rec.p_force_pitch ~= true then
            safe_plist_set(ent, "Force pitch", true)
            rec.p_force_pitch = true
        end
        if rec.p_pitch_val ~= force_pitch_val then
            safe_plist_set(ent, "Force pitch value", force_pitch_val)
            rec.p_pitch_val = force_pitch_val
        end
        rec.pitch_forced = true
    else
        if rec.p_force_pitch ~= false then
            safe_plist_set(ent, "Force pitch", false)
            rec.p_force_pitch = false
            rec.p_pitch_val = nil
        end
        rec.pitch_forced = false
    end

    -- Fuse Synapse Aimtools per-weapon Safepoint & Baim with Resolver overrides cleanly
    local at_baim, at_sp = aimtools.eval_target_overrides(ent, lp, hp)
    if ent == primary_threat then
        gui_state.at_active_baim = at_baim
        gui_state.at_active_sp = at_sp
    end

    -- High-confidence head locks suppress strict safepoint so Skeet targets the resolved head instead of choking onto body
    local high_conf_head = use_override and rec.misses == 0 and not is_safe_mode
        and not rec.is_fakeducking and arch_mode ~= "DEF" and arch_mode ~= "SPIN"
        and (hit_locked or has_enemy_lock or (mode == "JITTER" and rec.jitter_phase_conf) or (rec.ai_used and ai_conf >= 0.68))
    if high_conf_head then
        want_safepoint = false
    end
    if cfg.adaptive_sp and rec.misses >= 2 then
        want_safepoint = true
    end
    if (cfg.adaptive_sp or is_safe_mode) then
        if local_wep_cls == "CWeaponAWP" and (rec.misses >= 1 or arch_mode == "DEF" or arch_mode == "SPIN") then
            want_safepoint = true
        elseif (local_wep_cls == "CWeaponSCAR20" or local_wep_cls == "CWeaponG3SG1") and hp <= 70 and rec.misses >= 2 then
            want_safepoint = true
        elseif local_wep_cls == "CWeaponSSG08" and hp <= 65 and rec.misses >= 3 then
            want_safepoint = true
        end
    end
    want_safepoint = want_safepoint or at_sp

    local sp_val = want_safepoint and "On" or "-"
    if rec.p_safepoint ~= sp_val then
        safe_plist_set(ent, "Override safe point", sp_val)
        rec.p_safepoint = sp_val
    end

    local enemy_armor = entity_get_prop(ent, "m_ArmorValue") or 100
    local armor_bonus = enemy_armor <= 0 and 14 or 0
    local lethal_hp = (is_safe_mode and math_max(cfg.smart_baim_hp, 52) or cfg.smart_baim_hp) + armor_bonus
    local hard_aa = (arch_mode == "DEF" or arch_mode == "SPIN" or rec.jitter_3way or rec.is_fakeducking)
    local force_baim_misses = (is_safe_mode or hard_aa) and 2 or 3
    if local_wep_cls == "CWeaponAWP" then
        lethal_hp = math_max(lethal_hp, 92)
        force_baim_misses = 2
    elseif local_wep_cls == "CWeaponSSG08" then
        lethal_hp = math_max(lethal_hp, 70 + armor_bonus)
        force_baim_misses = 3
    elseif local_wep_cls == "CWeaponSCAR20" or local_wep_cls == "CWeaponG3SG1" then
        lethal_hp = math_max(lethal_hp, 52 + armor_bonus)
        force_baim_misses = 3
    elseif local_wep_cls == "CDEagle" then
        local lp_wep = entity_get_player_weapon(lp)
        local raw_id = lp_wep and entity_get_prop(lp_wep, "m_iItemDefinitionIndex") or 0
        local is_r8 = type(raw_id) == "number" and bit_band(65535, raw_id) == 64
        lethal_hp = math_max(lethal_hp, (is_r8 and 72 or 46) + armor_bonus)
    end
    local resolver_force_baim = cfg.smart_baim and (hp <= lethal_hp or rec.misses >= force_baim_misses)
    local baim_val = (resolver_force_baim or at_baim) and "Force" or "-"
    if rec.p_baim ~= baim_val then
        safe_plist_set(ent, "Override prefer body aim", baim_val)
        rec.p_baim = baim_val
    end
end

--------------------------------------------------------------------------
--        RECODED FLOATING SELENE v6 VISUAL DASHBOARD & 3D PEEK         --
--------------------------------------------------------------------------

local selene_gui = {} do
    local st = {
        alpha = 0,
        smooth_hitrate = 1.0,
        smooth_yaw = 0.0,
        smooth_ai_conf = 0.0,
        smooth_mp = 0.0,
        smooth_look = 5.0,
        active_page = 1, -- 1: live, 2: ai, 3: pred, 4: aim
        page_names = { "live", "ai", "pred", "aim" },
        tab_slider_x = 0.0,
        page_fade = 1.0,
        custom_x = nil, custom_y = nil,
        draw_x = nil, draw_y = nil,
        smooth_h = 206,
        dragging = false,
        drag_ox = 0, drag_oy = 0,
        prev_lmb = false,
    }

    local function load_gui_pos()
        if type(database) ~= "table" or type(database.read) ~= "function" then return end
        local ok, saved = pcall(database.read, GUI_DB_KEY)
        if ok and type(saved) == "table" and type(saved.x) == "number" and type(saved.y) == "number" then
            st.custom_x, st.custom_y = saved.x, saved.y
        end
    end

    local function save_gui_pos()
        if type(database) ~= "table" or type(database.write) ~= "function" then return end
        if st.custom_x and st.custom_y then
            pcall(database.write, GUI_DB_KEY, { x = round_int(st.custom_x), y = round_int(st.custom_y) })
        else
            pcall(database.write, GUI_DB_KEY, nil)
        end
    end

    reset_gui_position = function()
        st.custom_x, st.custom_y = nil, nil
        st.dragging = false
        save_gui_pos()
    end

    load_gui_pos()

    local G = {}

    function G.rrect(x, y, w, h, r, cr, cg, cb, ca)
        if ca <= 0 or w <= 0 or h <= 0 then return end
        r = math_min(r, math_floor(w * 0.5), math_floor(h * 0.5))
        renderer_rectangle(x + r, y, w - r * 2, h, cr, cg, cb, ca)
        renderer_rectangle(x, y + r, r, h - r * 2, cr, cg, cb, ca)
        renderer_rectangle(x + w - r, y + r, r, h - r * 2, cr, cg, cb, ca)
        if r > 0 then
            renderer_circle(x + r, y + r, cr, cg, cb, ca, r, 180, 0.25)
            renderer_circle(x + w - r, y + r, cr, cg, cb, ca, r, 270, 0.25)
            renderer_circle(x + w - r, y + h - r, cr, cg, cb, ca, r, 0, 0.25)
            renderer_circle(x + r, y + h - r, cr, cg, cb, ca, r, 90, 0.25)
        end
    end

    function G.routline(x, y, w, h, r, cr, cg, cb, ca)
        if ca <= 0 or w <= 1 or h <= 1 then return end
        r = math_min(r, math_floor(w * 0.5), math_floor(h * 0.5))
        renderer_rectangle(x + r, y, w - r * 2, 1, cr, cg, cb, ca)
        renderer_rectangle(x + r, y + h - 1, w - r * 2, 1, cr, cg, cb, ca)
        renderer_rectangle(x, y + r, 1, h - r * 2, cr, cg, cb, ca)
        renderer_rectangle(x + w - 1, y + r, 1, h - r * 2, cr, cg, cb, ca)
        if r > 0 then
            renderer_circle_outline(x + r, y + r, cr, cg, cb, ca, r, 180, 0.25, 1)
            renderer_circle_outline(x + w - r, y + r, cr, cg, cb, ca, r, 270, 0.25, 1)
            renderer_circle_outline(x + w - r, y + h - r, cr, cg, cb, ca, r, 0, 0.25, 1)
            renderer_circle_outline(x + r, y + h - r, cr, cg, cb, ca, r, 90, 0.25, 1)
        end
    end

    function G.in_rect(mx, my, x, y, w, h)
        return mx >= x and mx <= (x + w) and my >= y and my <= (y + h)
    end

    function G.row(x, y, w, k, v, vr, vg, vb, a)
        renderer_text(x, y, 138, 142, 162, math_floor(215 * a), "", 0, k)
        local vw = renderer_measure_text("b", v)
        renderer_text(x + w - vw, y, vr, vg, vb, math_floor(245 * a), "b", 0, v)
    end

    function G.pill(x, y, text, cr, cg, cb, a, fill_a, border_a)
        local tw = renderer_measure_text("-", text)
        local pw = tw + 10
        local ph = 14
        G.rrect(x, y, pw, ph, 3, cr, cg, cb, math_floor((fill_a or 38) * a))
        G.routline(x, y, pw, ph, 3, cr, cg, cb, math_floor((border_a or 125) * a))
        renderer_text(x + 5, y + 2, cr, cg, cb, math_floor(245 * a), "-", 0, text)
        return pw
    end

    function G.chip(x, y, w, h, label, active, cr, cg, cb, a)
        if active then
            G.rrect(x, y, w, h, 4, cr, cg, cb, math_floor(36 * a))
            G.routline(x, y, w, h, 4, cr, cg, cb, math_floor(150 * a))
            renderer_circle(x + 9, y + math_floor(h * 0.5), cr, cg, cb, math_floor(245 * a), 2, 0, 1.0)
            local tw = renderer_measure_text("-", label)
            renderer_text(x + 15 + math_floor((w - 19 - tw) * 0.5), y + math_floor((h - 9) * 0.5), 240, 242, 252, math_floor(245 * a), "-", 0, label)
        else
            G.rrect(x, y, w, h, 4, 16, 16, 23, math_floor(215 * a))
            G.routline(x, y, w, h, 4, 255, 255, 255, math_floor(16 * a))
            renderer_circle(x + 9, y + math_floor(h * 0.5), 76, 80, 96, math_floor(180 * a), 2, 0, 1.0)
            local tw = renderer_measure_text("-", label)
            renderer_text(x + 15 + math_floor((w - 19 - tw) * 0.5), y + math_floor((h - 9) * 0.5), 116, 120, 138, math_floor(205 * a), "-", 0, label)
        end
    end

    local function render_page_live(c)
        local ix, iw, y, h, ar, ag, ab, pa = c.ix, c.iw, c.y, c.h, c.ar, c.ag, c.ab, c.pa
        local trec, threat_valid, threat_name, threat_hp = c.trec, c.threat_valid, c.threat_name, c.threat_hp
        local card_y = y + 42

        G.rrect(ix, card_y, iw, 40, 5, 16, 16, 23, math_floor(220 * pa))
        G.routline(ix, card_y, iw, 40, 5, 255, 255, 255, math_floor(16 * pa))

        local mode_str, mr, mg, mb
        if not cfg.enabled then
            mode_str, mr, mg, mb = "DISABLED", 224, 74, 84
        elseif c.now < gui_state.status_hold_until then
            mode_str = gui_state.status_text:upper()
            mr, mg, mb = gui_state.status_r, gui_state.status_g, gui_state.status_b
        elseif trec and trec.mode ~= "NATIVE" then
            local suf = (trec.mode == "DEF" and trec.pitch_forced) and "+P" or ""
            mode_str = string_format("%s%s %+d°", trec.mode, suf, trec.resolved_yaw or 0)
            mr, mg, mb = ar, ag, ab
        else
            mode_str, mr, mg, mb = "STANDBY", 136, 140, 160
        end

        renderer_text(ix + 8, card_y + 5, threat_name and 244 or 126, threat_name and 246 or 130, threat_name and 254 or 148, math_floor(245 * pa), "b", 0, threat_name or "no target")
        local mpw = renderer_measure_text("-", mode_str) + 10
        G.pill(ix + iw - mpw - 6, card_y + 5, mode_str, mr, mg, mb, pa, 38, 130)

        local hpx, hpy, hpw = ix + 8, card_y + 27, 64
        G.rrect(hpx, hpy, hpw, 4, 2, 24, 24, 34, math_floor(220 * pa))
        if threat_valid and threat_hp > 0 then
            local hpr = threat_hp > 50 and 108 or (threat_hp > 25 and 248 or 240)
            local hpg = threat_hp > 50 and 224 or (threat_hp > 25 and 198 or 88)
            local hpb = threat_hp > 50 and 122 or (threat_hp > 25 and 88 or 96)
            G.rrect(hpx, hpy, clamp(round_int(hpw * (threat_hp / 100)), 2, hpw), 4, 2, hpr, hpg, hpb, math_floor(235 * pa))
            renderer_text(hpx + hpw + 5, card_y + 23, 198, 202, 218, math_floor(225 * pa), "-", 0, tostring(threat_hp) .. "hp")
        else
            renderer_text(hpx + hpw + 5, card_y + 23, 100, 104, 122, math_floor(180 * pa), "-", 0, "--")
        end

        local bx = ix + iw - 6
        local function push_badge(txt, br, bg, bb)
            local tw = renderer_measure_text("-", txt) + 8
            bx = bx - tw
            if bx > (hpx + hpw + 34) then
                G.rrect(bx, card_y + 22, tw, 12, 3, br, bg, bb, math_floor(36 * pa))
                renderer_text(bx + 4, card_y + 23, br, bg, bb, math_floor(238 * pa), "-", 0, txt)
                bx = bx - 3
            end
        end
        if trec and trec.p_safepoint == "On" then push_badge("SP", 112, 206, 250) end
        if trec and trec.p_baim == "Force" then push_badge("BAIM", 248, 198, 88) end
        if trec and trec.pred_peek then push_badge("PEEK", 112, 232, 200) end
        if trec and trec.is_max_fakelag then push_badge("FL", 248, 140, 110) end
        if c_entity then push_badge("AL", 168, 196, 248) end

        local ny = card_y + 46
        if cfg.hud_gauge then
            local side_ch = (st.smooth_yaw > 4) and "R" or ((st.smooth_yaw < -4) and "L" or "C")
            renderer_text(ix, ny, 136, 140, 160, math_floor(215 * pa), "", 0, "desync")
            local dtw = renderer_measure_text("", "desync")
            G.rrect(ix + dtw + 6, ny + 1, 14, 12, 3, ar, ag, ab, math_floor(40 * pa))
            local scw = renderer_measure_text("-", side_ch)
            renderer_text(ix + dtw + 6 + math_floor((14 - scw) * 0.5), ny + 2, ar, ag, ab, math_floor(245 * pa), "-", 0, side_ch)

            local y_lbl = string_format("%+d°", round_int(st.smooth_yaw))
            local ylw = renderer_measure_text("b", y_lbl)
            renderer_text(ix + iw - ylw, ny, 232, 234, 246, math_floor(240 * pa), "b", 0, y_lbl)

            local gy = ny + 16
            G.rrect(ix, gy, iw, 5, 2, 20, 20, 30, math_floor(225 * pa))
            local mid = ix + math_floor(iw * 0.5)
            renderer_rectangle(mid, gy - 2, 1, 9, 255, 255, 255, math_floor(52 * pa))
            local frac = clamp(st.smooth_yaw / 60.0, -1, 1)
            local fw = round_int(math_abs(frac) * (iw * 0.5))
            local tip_x = mid + round_int(frac * (iw * 0.5))
            if fw > 0 then
                if frac >= 0 then
                    renderer_gradient(mid, gy, fw, 5, ar, ag, ab, math_floor(135 * pa), ar, ag, ab, math_floor(248 * pa), true)
                else
                    renderer_gradient(mid - fw, gy, fw, 5, ar, ag, ab, math_floor(248 * pa), ar, ag, ab, math_floor(135 * pa), true)
                end
            end
            renderer_circle(tip_x, gy + 2, ar, ag, ab, math_floor(80 * pa), 5, 0, 1.0)
            renderer_circle(tip_x, gy + 2, 248, 248, 255, math_floor(245 * pa), 2, 0, 1.0)

            renderer_text(ix, gy + 7, 94, 98, 118, math_floor(185 * pa), "-", 0, "-60")
            local p60w = renderer_measure_text("-", "+60")
            renderer_text(ix + iw - p60w, gy + 7, 94, 98, 118, math_floor(185 * pa), "-", 0, "+60")
            ny = ny + 34
        end

        renderer_text(ix, ny + 1, 136, 140, 160, math_floor(215 * pa), "", 0, "shots")
        local slots = session_stats.recent_shots
        local slot_w, slot_gap = 12, 3
        local tape_x = ix + iw - (12 * slot_w + 11 * slot_gap)
        for i = 1, 12 do
            local sx = tape_x + (i - 1) * (slot_w + slot_gap)
            local code = slots[i]
            if code == "H" then
                G.rrect(sx, ny + 1, slot_w, 12, 3, 108, 224, 122, math_floor(52 * pa))
                G.routline(sx, ny + 1, slot_w, 12, 3, 108, 224, 122, math_floor(165 * pa))
                renderer_text(sx + 3, ny + 2, 138, 245, 150, math_floor(245 * pa), "-", 0, "H")
            elseif code == "M" then
                G.rrect(sx, ny + 1, slot_w, 12, 3, 240, 88, 96, math_floor(52 * pa))
                G.routline(sx, ny + 1, slot_w, 12, 3, 240, 88, 96, math_floor(165 * pa))
                renderer_text(sx + 3, ny + 2, 255, 122, 128, math_floor(245 * pa), "-", 0, "M")
            elseif code == "P" then
                G.rrect(sx, ny + 1, slot_w, 12, 3, 248, 198, 88, math_floor(48 * pa))
                G.routline(sx, ny + 1, slot_w, 12, 3, 248, 198, 88, math_floor(155 * pa))
                renderer_text(sx + 3, ny + 2, 255, 214, 118, math_floor(245 * pa), "-", 0, "P")
            elseif code == "S" then
                G.rrect(sx, ny + 1, slot_w, 12, 3, 156, 162, 184, math_floor(42 * pa))
                G.routline(sx, ny + 1, slot_w, 12, 3, 156, 162, 184, math_floor(130 * pa))
                renderer_text(sx + 3, ny + 2, 196, 202, 220, math_floor(235 * pa), "-", 0, "S")
            else
                G.rrect(sx, ny + 1, slot_w, 12, 3, 18, 18, 26, math_floor(195 * pa))
                G.routline(sx, ny + 1, slot_w, 12, 3, 255, 255, 255, math_floor(14 * pa))
            end
        end

        renderer_rectangle(ix, ny + 20, iw, 1, 255, 255, 255, math_floor(14 * pa))

        local mode_disp = manual_override_state == 1 and "ovr: flip" or (manual_override_state == 2 and "ovr: center" or cfg.resolver_mode)
        G.row(ix, ny + 26, iw, "mode", mode_disp, manual_override_state ~= 0 and 248 or 212, manual_override_state ~= 0 and 198 or 216, manual_override_state ~= 0 and 88 or 230, pa)

        local hr = c.hitrate_frac
        local hm = string_format("%d / %d  (%.1f%%)", session_stats.hits, session_stats.misses, hr * 100)
        local hcr = hr >= 0.65 and 108 or (hr >= 0.45 and 248 or 240)
        local hcg = hr >= 0.65 and 224 or (hr >= 0.45 and 198 or 88)
        local hcb = hr >= 0.65 and 122 or (hr >= 0.45 and 88 or 96)
        G.row(ix, ny + 43, iw, "hitrate", hm, hcr, hcg, hcb, pa)

        local by = y + h - 13
        G.rrect(ix, by, iw, 4, 2, 20, 20, 30, math_floor(215 * pa))
        local hfill = clamp(round_int(iw * st.smooth_hitrate), 0, iw)
        if hfill > 0 then
            renderer_gradient(ix, by, hfill, 4, ar, ag, ab, math_floor(210 * pa), 108, 224, 122, math_floor(245 * pa), true)
        end
    end

    local function render_page_ai(c)
        local ix, iw, y, ar, ag, ab, pa = c.ix, c.iw, c.y, c.ar, c.ag, c.ab, c.pa
        local trec = c.trec
        local c1y = y + 42

        G.rrect(ix, c1y, iw, 46, 5, 16, 16, 23, math_floor(220 * pa))
        G.routline(ix, c1y, iw, 46, 5, 255, 255, 255, math_floor(16 * pa))

        renderer_text(ix + 8, c1y + 5, 232, 234, 246, math_floor(242 * pa), "b", 0, "ai confidence")
        local samp_lbl = cfg.ai_enabled and (cfg.ai_thompson and "THOMPSON" or "UCB1") or "OFF"
        local slw = renderer_measure_text("-", samp_lbl) + 10
        local conf_txt = string_format("%.0f%%", st.smooth_ai_conf * 100)
        local ctw = renderer_measure_text("b", conf_txt)
        renderer_text(ix + iw - ctw - 8, c1y + 5, ar, ag, ab, math_floor(248 * pa), "b", 0, conf_txt)
        G.pill(ix + iw - ctw - slw - 14, c1y + 5, samp_lbl, cfg.ai_enabled and 146 or 120, cfg.ai_enabled and 212 or 124, cfg.ai_enabled and 255 or 140, pa, 34, 115)

        local bx, by, bw_in = ix + 8, c1y + 24, iw - 16
        G.rrect(bx, by, bw_in, 6, 3, 22, 22, 32, math_floor(225 * pa))
        local cfill = clamp(round_int(bw_in * st.smooth_ai_conf), 0, bw_in)
        if cfill > 0 then
            renderer_gradient(bx, by, cfill, 6, 112, 198, 255, math_floor(200 * pa), ar, ag, ab, math_floor(248 * pa), true)
        end
        local thresh_x = bx + clamp(round_int(bw_in * (cfg.ai_min_conf / 100.0)), 2, bw_in - 2)
        renderer_rectangle(thresh_x, by - 2, 2, 10, 250, 250, 255, math_floor(215 * pa))

        renderer_text(bx, c1y + 34, 134, 138, 158, math_floor(210 * pa), "-", 0, cfg.ai_enabled and c.ai_lbl or "disabled")
        local ltxt = string_format("lock %d%%", cfg.ai_min_conf)
        local ltw = renderer_measure_text("-", ltxt)
        renderer_text(bx + bw_in - ltw, c1y + 34, 152, 156, 178, math_floor(210 * pa), "-", 0, ltxt)

        local c2y = c1y + 52
        G.rrect(ix, c2y, iw, 68, 5, 16, 16, 23, math_floor(220 * pa))
        G.routline(ix, c2y, iw, 68, 5, 255, 255, 255, math_floor(16 * pa))

        local ctx_mode = (trec and trec.ai_mode) or "STATIC"
        local ctx_key  = trec and trec.ai_key or nil
        local ctx_side = (trec and trec.ref_side) or 1
        local ctx_max  = (trec and trec.max_desync) or 58
        renderer_text(ix + 8, c2y + 5, 194, 198, 218, math_floor(230 * pa), "-", 0, "TOP LEARNED ARMS")
        local cmw = renderer_measure_text("-", ctx_mode) + 10
        G.pill(ix + iw - cmw - 6, c2y + 4, ctx_mode, ar, ag, ab, pa, 32, 110)

        local a1, a2, a3 = ai_engine.top_arms(ctx_key, ctx_mode, ctx_side, ctx_max, trec)
        for idx = 1, 3 do
            local arm = idx == 1 and a1 or (idx == 2 and a2 or a3)
            local ry = c2y + 21 + (idx - 1) * 15
            if arm then
                local ystr = string_format("%+d°", arm.yaw)
                local pstr = string_format("%.0f%%", arm.rate * 100)
                local bar_x, bar_w = ix + 44, iw - 86
                local cr = idx == 1 and ar or (idx == 2 and 126 or 124)
                local cg = idx == 1 and ag or (idx == 2 and 188 or 130)
                local cb = idx == 1 and ab or (idx == 2 and 246 or 154)

                renderer_text(ix + 8, ry, idx == 1 and 244 or 178, idx == 1 and 246 or 182, idx == 1 and 254 or 202, math_floor(240 * pa), "-", 0, ystr)
                G.rrect(bar_x, ry + 2, bar_w, 5, 2, 22, 22, 32, math_floor(220 * pa))
                local fw = clamp(round_int(bar_w * clamp(arm.rate, 0, 1)), 2, bar_w)
                G.rrect(bar_x, ry + 2, fw, 5, 2, cr, cg, cb, math_floor((idx == 1 and 238 or 175) * pa))
                local pw = renderer_measure_text("-", pstr)
                renderer_text(ix + iw - pw - 8, ry, cr, cg, cb, math_floor(240 * pa), "-", 0, pstr)
            end
        end

        G.row(ix, c2y + 74, iw, "memory", string_format("%dp • %d shots (%.0f%%)", c.profs, c.updates, c.ai_pct), 218, 222, 236, pa)
        local bd = string_format("ai:%d  jit:%d  def:%d  os:%d", session_stats.ai_hits, session_stats.jitter_hits, session_stats.def_hits, session_stats.onshot_hits)
        G.row(ix, c2y + 90, iw, "hits", bd, 168, 196, 242, pa)
    end

    local function render_page_pred(c)
        local ix, iw, y, ar, ag, ab, pa = c.ix, c.iw, c.y, c.ar, c.ag, c.ab, c.pa
        local c1y = y + 42

        G.rrect(ix, c1y, iw, 44, 5, 16, 16, 23, math_floor(220 * pa))
        G.routline(ix, c1y, iw, 44, 5, 255, 255, 255, math_floor(16 * pa))

        local cls_txt, cr, cg, cb
        if not cfg.pred_enabled then
            cls_txt, cr, cg, cb = "OFF", 126, 130, 148
        elseif c.now < gui_state.pred_hold_until then
            cls_txt, cr, cg, cb = gui_state.pred_text:upper(), gui_state.pred_r, gui_state.pred_g, gui_state.pred_b
        elseif gui_state.any_peeking then
            cls_txt = (gui_state.best_peek_class or "peek"):upper()
            cr, cg, cb = 108, 224, 122
        else
            cls_txt, cr, cg, cb = "SCANNING", 168, 174, 196
        end

        G.pill(ix + 8, c1y + 6, cls_txt, cr, cg, cb, pa, 40, 145)
        local peeker = gui_state.any_peeking and (gui_state.best_peeker_name or "enemy") or "no incoming peek"
        if #peeker > 18 then peeker = peeker:sub(1, 17) .. ".." end
        renderer_text(ix + 8, c1y + 25, gui_state.any_peeking and 242 or 126, gui_state.any_peeking and 244 or 130, gui_state.any_peeking and 254 or 148, math_floor(235 * pa), "", 0, peeker)

        if gui_state.any_peeking then
            local eta_txt = string_format("+%dt · %ddmg", gui_state.best_peek_ticks, gui_state.best_peek_dmg)
            local ew = renderer_measure_text("b", eta_txt)
            renderer_text(ix + iw - ew - 8, c1y + 7, ar, ag, ab, math_floor(248 * pa), "b", 0, eta_txt)
        end

        local ly = c1y + 52
        local in_backoff = globals_curtime() < gui_state.pred_backoff_until
        local t_str = cfg.pred_auto_ticks and string_format("auto · %dt", gui_state.last_lookahead) or string_format("fixed · %dt", cfg.pred_ticks)
        if in_backoff then t_str = t_str .. " (backoff)" end
        G.row(ix, ly, iw, "lookahead", t_str, in_backoff and 248 or 228, in_backoff and 198 or 232, in_backoff and 88 or 244, pa)

        local lby = ly + 16
        G.rrect(ix, lby, iw, 5, 2, 20, 20, 30, math_floor(220 * pa))
        local lfrac = clamp((st.smooth_look - 2.0) / 8.0, 0, 1)
        local lfill = clamp(round_int(iw * lfrac), 4, iw)
        renderer_gradient(ix, lby, lfill, 5, ar, ag, ab, math_floor(190 * pa), 112, 232, 200, math_floor(245 * pa), true)

        local phys_str = (cfg.pred_physics and "accel" or "lin")
            .. (cfg.pred_wall_clip and " · clip" or "")
            .. (cfg.pred_air_curve and " · curve" or "")
        local ping_ms = math_floor((client_latency() or 0) * 1000 + 0.5)
        G.row(ix, ly + 30, iw, "physics", phys_str, 198, 204, 222, pa)
        G.row(ix, ly + 48, iw, "netcode", string_format("%dms · %s", ping_ms, netcode_pred.label()), 168, 196, 248, pa)
        G.row(ix, ly + 66, iw, "pred errs", tostring(session_stats.pred_errors),
            session_stats.pred_errors > 0 and 248 or 108,
            session_stats.pred_errors > 0 and 198 or 224,
            session_stats.pred_errors > 0 and 88 or 122, pa)
    end

    local function render_page_aim(c)
        local ix, iw, y, ar, ag, ab, pa = c.ix, c.iw, c.y, c.ar, c.ag, c.ab, c.pa
        local c1y = y + 42

        G.rrect(ix, c1y, iw, 34, 5, 16, 16, 23, math_floor(220 * pa))
        G.routline(ix, c1y, iw, 34, 5, 255, 255, 255, math_floor(16 * pa))
        renderer_text(ix + 8, c1y + 10, 240, 242, 252, math_floor(245 * pa), "b", 0, gui_state.at_active_weapon)
        local st_txt = cfg.at_enabled and "ACTIVE" or "OFF"
        local stw = renderer_measure_text("-", st_txt) + 10
        G.pill(ix + iw - stw - 7, c1y + 10, st_txt, cfg.at_enabled and 108 or 128, cfg.at_enabled and 224 or 132, cfg.at_enabled and 122 or 150, pa, 38, 140)

        local my2 = c1y + 40
        local mp_w = 152
        G.rrect(ix, my2, mp_w, 34, 5, 16, 16, 23, math_floor(220 * pa))
        G.routline(ix, my2, mp_w, 34, 5, 255, 255, 255, math_floor(16 * pa))
        renderer_text(ix + 8, my2 + 5, 138, 142, 162, math_floor(215 * pa), "-", 0, "MP SCALE")
        local mpw_t = renderer_measure_text("b", gui_state.at_active_mp)
        renderer_text(ix + mp_w - mpw_t - 8, my2 + 4, 234, 236, 248, math_floor(245 * pa), "b", 0, gui_state.at_active_mp)
        G.rrect(ix + 8, my2 + 22, mp_w - 16, 5, 2, 22, 22, 32, math_floor(220 * pa))
        if st.smooth_mp > 1 then
            local mf = clamp(round_int((mp_w - 16) * clamp((st.smooth_mp - 25) / 75.0, 0.05, 1.0)), 3, mp_w - 16)
            renderer_gradient(ix + 8, my2 + 22, mf, 5, ar, ag, ab, math_floor(205 * pa), 168, 198, 255, math_floor(245 * pa), true)
        end

        local ab_x = ix + mp_w + 6
        local ab_w = iw - mp_w - 6
        G.rrect(ab_x, my2, ab_w, 34, 5, 16, 16, 23, math_floor(220 * pa))
        G.routline(ab_x, my2, ab_w, 34, 5, 255, 255, 255, math_floor(16 * pa))
        local abh_w = renderer_measure_text("-", "ACC BOOST")
        renderer_text(ab_x + math_floor((ab_w - abh_w) * 0.5), my2 + 5, 138, 142, 162, math_floor(210 * pa), "-", 0, "ACC BOOST")
        local abv = gui_state.at_active_ab:upper()
        local abv_w = renderer_measure_text("b", abv)
        renderer_text(ab_x + math_floor((ab_w - abv_w) * 0.5), my2 + 17, 168, 202, 255, math_floor(245 * pa), "b", 0, abv)

        local gy = my2 + 40
        local cw, ch, cg_gap = 80, 22, 6
        local peek_lbl = "PEEK"
        if gui_state.at_peek_left_dmg > 0 and gui_state.at_peek_right_dmg > 0 then
            peek_lbl = "PEEK L/R"
        elseif gui_state.at_peek_left_dmg > 0 then
            peek_lbl = "PEEK L"
        elseif gui_state.at_peek_right_dmg > 0 then
            peek_lbl = "PEEK R"
        end
        local peek_lit = cfg.at_enabled and cfg.at_peek_helper and (gui_state.at_peek_left_dmg > 0 or gui_state.at_peek_right_dmg > 0)
        local stop_lit = cfg.at_enabled and cfg.at_air_stop
        local del_lit  = cfg.at_enabled and cfg.at_delay_shot and (ui_get(menu.at_delay_key) == true)
        local tp_lit   = cfg.at_enabled and cfg.at_auto_tp and (ui_get(menu.at_auto_tp_key) == true)

        G.chip(ix,                     gy, cw, ch, "BAIM",      gui_state.at_active_baim, 248, 198, 88,  pa)
        G.chip(ix + cw + cg_gap,       gy, cw, ch, "SAFEPOINT", gui_state.at_active_sp,   112, 206, 250, pa)
        G.chip(ix + (cw + cg_gap) * 2, gy, cw, ch, peek_lbl,    peek_lit or (cfg.at_enabled and cfg.at_peek_helper), ar, ag, ab, pa)

        G.chip(ix,                     gy + ch + cg_gap, cw, ch, "AIR STOP", stop_lit, 108, 224, 122, pa)
        G.chip(ix + cw + cg_gap,       gy + ch + cg_gap, cw, ch, "DELAY",    del_lit,  248, 160, 96,  pa)
        G.chip(ix + (cw + cg_gap) * 2, gy + ch + cg_gap, cw, ch, "AIR TP",   tp_lit,   186, 152, 248, pa)
    end

    local _gui_tw_cache = {}
    local function gui_measure_w(flags, txt)
        local fc = _gui_tw_cache[flags]
        if not fc then
            fc = {}
            _gui_tw_cache[flags] = fc
        end
        local w = fc[txt]
        if not w then
            w = renderer_measure_text(flags, txt) or 0
            fc[txt] = w
        end
        return w
    end

    local _render_ctx = {}

    function selene_gui.render_world()
        if not cfg.enabled or not cfg.pred_enabled or not cfg.pred_world_vis or not gui_state.any_peeking then return end
        if not renderer_world_to_screen then return end
        local ar, ag, ab = get_accent_rgb()

        local lp = entity_get_local_player()
        if not lp then return end
        local now = globals_curtime()
        local ft = clamp(globals_frametime(), 0.001, 0.05)
        local smooth_t = math_min(1, ft * 18)
        local pulse = 0.65 + 0.35 * math_abs(math_sin(globals_realtime() * 5.0))
        local alpha_p = math_floor(235 * pulse)

        for ent, rec in pairs(records) do
            if ent ~= lp and rec.pred_peek and now < rec.pred_peek_until and rec.pred_hx and entity_is_alive(ent) then
                if rec.vis_px == nil then
                    rec.vis_px, rec.vis_py, rec.vis_pz = rec.pred_hx, rec.pred_hy, rec.pred_hz
                else
                    local ddx = rec.pred_hx - rec.vis_px
                    local ddy = rec.pred_hy - rec.vis_py
                    local ddz = rec.pred_hz - rec.vis_pz
                    if (ddx * ddx + ddy * ddy + ddz * ddz) > 8100 then
                        rec.vis_px, rec.vis_py, rec.vis_pz = rec.pred_hx, rec.pred_hy, rec.pred_hz
                    else
                        rec.vis_px = lerp(rec.vis_px, rec.pred_hx, smooth_t)
                        rec.vis_py = lerp(rec.vis_py, rec.pred_hy, smooth_t)
                        rec.vis_pz = lerp(rec.vis_pz, rec.pred_hz, smooth_t)
                    end
                end

                local sx, sy = renderer_world_to_screen(rec.vis_px, rec.vis_py, rec.vis_pz)
                if sx and sy then
                    local is_best = (ent == gui_state.best_peeker_ent)
                    local cr = is_best and ar or 112
                    local cg = is_best and ag or 232
                    local cb = is_best and ab or 200
                    local sz = is_best and 6 or 4

                    renderer_line(sx, sy - sz, sx + sz, sy, cr, cg, cb, alpha_p)
                    renderer_line(sx + sz, sy, sx, sy + sz, cr, cg, cb, alpha_p)
                    renderer_line(sx, sy + sz, sx - sz, sy, cr, cg, cb, alpha_p)
                    renderer_line(sx - sz, sy, sx, sy - sz, cr, cg, cb, alpha_p)
                    renderer_circle(sx, sy, cr, cg, cb, 225, 2, 0, 1.0)

                    local eta_v = rec.pred_peek_eta or 0
                    local dmg_v = rec.pred_peek_dmg or 0
                    if rec.vis_peek_eta ~= eta_v or rec.vis_peek_dmg ~= dmg_v then
                        rec.vis_peek_eta = eta_v
                        rec.vis_peek_dmg = dmg_v
                        rec.vis_peek_lbl = string_format("PEEK +%dt · %d", eta_v, dmg_v)
                        rec.vis_peek_tw = renderer_measure_text("-", rec.vis_peek_lbl) or 0
                    end
                    renderer_text(sx - math_floor(rec.vis_peek_tw * 0.5), sy - sz - 12, cr, cg, cb, 235, "-", 0, rec.vis_peek_lbl)
                end
            else
                rec.vis_px = nil
            end
        end
    end

    local page_renderers = {
        render_page_live,
        render_page_ai,
        render_page_pred,
        render_page_aim,
    }

    function selene_gui.render()
        local ft = clamp(globals_frametime(), 0.001, 0.05)
        local menu_open = ui_is_menu_open()
        local want_show = cfg.hud_enabled and (menu_open or (cfg.enabled and cfg.hud_always))
        st.alpha = lerp(st.alpha, want_show and 1 or 0, math_min(1, ft * 12))
        if st.alpha < 0.02 then
            st.dragging = false
            st.prev_lmb = false
            return
        end

        local sw, sh = client_screen_size()
        if not sw or sw < 320 then return end

        local now = globals_realtime()
        local ar, ag, ab = get_accent_rgb()
        local a = st.alpha

        local w = 276
        local target_h
        if st.active_page == 1 then
            target_h = cfg.hud_gauge and 206 or 172
        elseif st.active_page == 2 then
            target_h = 204
        elseif st.active_page == 3 then
            target_h = 186
        else
            target_h = 188
        end
        st.smooth_h = lerp(st.smooth_h, target_h, math_min(1, ft * 16))
        local h = round_int(st.smooth_h)
        st.page_fade = lerp(st.page_fade, 1.0, math_min(1, ft * 14))

        local tx, ty = 20, math_floor(sh * 0.30)
        if st.custom_x and st.custom_y then
            tx, ty = st.custom_x, st.custom_y
        elseif menu_open then
            local mx, my = ui_menu_position()
            local mw = ui_menu_size()
            if mx and my and mw then
                tx = mx + mw + 12
                if tx + w > sw - 8 then tx = mx - w - 12 end
                ty = my
            end
        end
        tx = clamp(tx, 6, math_max(6, sw - w - 6))
        ty = clamp(ty, 6, math_max(6, sh - h - 6))

        if st.draw_x == nil then
            st.draw_x, st.draw_y = tx, ty
        else
            local smooth = st.dragging and 1.0 or math_min(1, ft * 16)
            st.draw_x = lerp(st.draw_x, tx, smooth)
            st.draw_y = lerp(st.draw_y, ty, smooth)
        end
        local x, y = round_int(st.draw_x), round_int(st.draw_y)

        local lmb = menu_open and (client_key_state(0x01) == true) or false
        local clicked = lmb and not st.prev_lmb
        local mx, my = 0, 0
        if menu_open and ui_mouse_position then
            mx, my = ui_mouse_position()
        end

        local tab_hit = false
        local tab_w, tab_gap = 29, 3
        local tabs_total_w = tab_w * 4 + tab_gap * 3
        local tabs_x = x + w - tabs_total_w - 10
        local tabs_y = y + 8
        if clicked then
            for i = 1, 4 do
                local bx = tabs_x + (i - 1) * (tab_w + tab_gap)
                if G.in_rect(mx, my, bx, tabs_y, tab_w, 18) then
                    if st.active_page ~= i then
                        st.active_page = i
                        st.page_fade = 0.25
                    end
                    tab_hit = true
                    break
                end
            end
        end

        if clicked and not tab_hit and G.in_rect(mx, my, x, y, w, 34) then
            st.dragging = true
            st.drag_ox = mx - x
            st.drag_oy = my - y
        elseif not lmb and st.dragging then
            st.dragging = false
            save_gui_pos()
        end
        if st.dragging then
            st.custom_x = clamp(mx - st.drag_ox, 6, math_max(6, sw - w - 6))
            st.custom_y = clamp(my - st.drag_oy, 6, math_max(6, sh - h - 6))
            st.draw_x, st.draw_y = st.custom_x, st.custom_y
            x, y = round_int(st.draw_x), round_int(st.draw_y)
        end
        st.prev_lmb = lmb

        if cfg.hud_blur and renderer_blur then
            renderer_blur(x + 2, y + 2, w - 4, h - 4)
        end
        G.rrect(x - 4, y + 5, w + 8, h + 2, 10, 0, 0, 0, math_floor(92 * a))
        G.rrect(x, y, w, h, 8, 10, 10, 15, math_floor(236 * a))
        G.rrect(x + 1, y + 1, w - 2, 33, 7, 16, 16, 24, math_floor(225 * a))
        local xmas_on = is_xmas_theme()
        if xmas_on then
            G.routline(x, y, w, h, 8, 130, 210, 255, math_floor(68 * a))
            for ix = x + 16, x + w - 16, 24 do
                local ii = math_floor((ix - x) / 24)
                local ih = 4 + ((ii * 5 + 2) % 5)
                renderer.triangle(ix - 2, y + 1, ix + 2, y + 1, ix, y + 1 + ih, 155, 222, 255, math_floor(110 * a))
            end
            local gpx, gpy = nil, nil
            for gi = 0, 10 do
                local gt = gi / 10
                local gbx = math_floor(x + 10 + gt * (w - 20))
                local gby = math_floor(y + h - 3 - math_sin((gt * 3) % 1 * 3.14159265) * 4.0)
                if gpx ~= nil then renderer_line(gpx, gpy, gbx, gby, 58, 108, 156, math_floor(180 * a)) end
                gpx, gpy = gbx, gby
                if gi > 0 and gi < 10 then
                    local gtw = 0.5 + 0.5 * math_sin(now * 2.8 + gi * 1.2)
                    local gr = (gi % 2 == 0) and 100 or 230
                    local gg = (gi % 2 == 0) and 212 or 246
                    renderer_circle(gbx, gby - 1, gr, gg, 255, math_floor(95 * gtw * a), 4, 0, 1.0)
                    renderer_circle(gbx, gby - 1, gr, gg, 255, math_floor(235 * a), 2, 0, 1.0)
                end
            end
            for si = 1, 14 do
                local s1 = ((si * 73 + 11) % 197) / 197
                local s2 = ((si * 131 + 29) % 193) / 193
                local fy_n = (s2 + now * (0.09 + s1 * 0.08)) % 1.0
                local fx_p = x + 8 + ((s1 + math_sin(now * 1.4 + si) * 0.03) % 1.0) * (w - 16)
                local fy_p = y + 36 + fy_n * (h - 42)
                local fa_p = math_floor(110 * a * math_min(1, fy_n * 6, (1 - fy_n) * 6))
                if fa_p > 8 then renderer_circle(fx_p, fy_p, 225, 244, 255, fa_p, (si % 3 == 0) and 2 or 1, 0, 1.0) end
            end
        else
            G.routline(x, y, w, h, 8, 255, 255, 255, math_floor(22 * a))
        end

        local hw = math_floor((w - 16) * 0.5)
        renderer_gradient(x + 8, y + 1, hw, 6, ar, ag, ab, 0, ar, ag, ab, math_floor(34 * a), true)
        renderer_gradient(x + 8 + hw, y + 1, hw, 6, ar, ag, ab, math_floor(34 * a), ar, ag, ab, 0, true)
        renderer_gradient(x + 8, y, hw, 2, ar, ag, ab, math_floor(15 * a), ar, ag, ab, math_floor(250 * a), true)
        renderer_gradient(x + 8 + hw, y, hw, 2, ar, ag, ab, math_floor(250 * a), ar, ag, ab, math_floor(15 * a), true)

        local pulse = 0.55 + 0.45 * math_abs(math_sin(now * 2.6))
        if xmas_on then
            if st.sf_tex == nil then
                local _sf_raw = "\137PNG\013\010\026\010\000\000\000\013IHDR\000\000\000@\000\000\000@\008\006\000\000\000\170iq\222\000\000\000\009pHYs\000\000,K\000\000,K\001\165=\150\169\000\000\003\235IDATx\218\237[MHUA\020~\254\245o%\153I\004i\154\130\155\254\016\130P\196\138\218DB\005\210\194]\225\"\210e\254d\217\174V\181\009k\021\197\243\233S\"p\211\"\136\168\150\149ETBh\164\017D\189\130\202Z\148\183s\224H\151i\230\254\156\153\247\186\215{\015|\248df\206\204\249\238\220\2499\231\220D\"\150X\254\139X\150\149\015\168%\228G\205x4\250\169\245W\240wm\148\158\188\221\248y\025\007\228E\229\233\171\164&\010\00449\016\208\020\019\016\019\016\019\176\160\140]\003H\001f\000\195\128un\004P\1574`\026\144D\029a& )\024\248\010\208\234@@+\213\177K2\204\004LI\140\252\234@\128\172l*\204\004\164,}I\006\221\200\181\128+\128\007\128.@\129\173\172\012\240R\195xl[f\211W\000\232\005<\164>Ksa`\009`\007`\165\162\252\1420\232\030\161\188\156I\002\182)\023t\245\009un+\198\180\138\198\\\162k<v\248\131:\195\191\151\237\172\195\239E\1289aP\147\018=~I\248\199x\197\154\242[\152q8\027\007lc\158\005ts\141?\172\024\\\006\208\001(\162z\031$u\1704HP\025_-\169\251\158\202\138\000\157\128\207\010\157-\028\002F\\\006\250\002\176\0150$)kW\232t#Aj<\181m\151-\144\128\253\030\136Mq\008H{\156\174\178\0250\234\160\183\217AW\179C\187Q\143}\203d\144C\192!\141\213\251\147\253\221\020\24468\180kP\180) \157\\9\200]\007N\211B\195\145z\131\004\2123\199\240\139\189\008\218:\223\006\184\199\232\188\223 \001\253\140\254\239\002\182\152<\015\028\192-\206\231 \198\000\149\\\002\224\255\013\128\235\146\173\214I\240\018\213\150\021\247\026(]J\175\197w\031\003\194\189\248\028`\185W\002\176.\181\153\245\209\2077<\132\001\150d\235D\184\009p\129\028\154s\140)\137O\230(\160\209\161N#\213\153f\232\159#\199\234y@\133i\227\241\016\242\1972#o\152e~$#\190z\186\004\156\177\194'\221&\009\232t\233\012=>\215\000\151\000?\179h\020\234\190H}\189s\169{\194$\001x\187z\"8.p\133?\009\168\147\188.\183\178`\252M\\\135\132\190\234\232^2&8S\030\169n\175:$\020\002v\001v\206_\132\\\234\239\001<7`\2483\192n\015\253\021\209\216p\140\133A\010\131\181\2498\179\139\199\233\142\192\024\1631k\1423\009\200\004\138\128H\191\002!]\004\139M\018\208\017\245m0\242\007\161h\031\133\137\132J\205\203\208[\010}5\229\2242\1801[;\001\231:\140u\207\002\150y\136\014\007\250:\204u\136T\248\008\143\007\207!\162\225\018\235c\228\007\004\199%\134\012Rd\136\235\020\221n\144\000\029\167h\015\151\128#\026\171\240GU\242#\147\000]\183xK\174\003#\195\014z\247\134%0\146\214\008\141\029S\232\\/\201\000\009lhL'8Z\2010\222-8Z\149\211\224()\238\177\237\197\179\146\240\248b\201\022\245Za\252\132\129\240\248$#<~\202D\130\004n\133+<&Hti\026\239\148 \209\2351A\162\024\176\021\176:\023~\002L\131\185\010\184\143l\219W\127\010\135OXfSd\186\169\175\129\156\164\200h\1463b\233K*\145\008\175Kl\198\210O\147\155\0123\001i\201\148\246\155(y#\204\004\148\210^\141\247\252AZ/\188\164\202\014-\136T\2178[<& & &@B@\141\003\001\213Q\249ln\\b\252\227H|6g\251t\206N\002F\1576'\018\209\250z4\143^\135\154\200<\249X\002(\127\000\230*\128`avD\181\000\000\000\000IEND\174B`\130"
                local ok_sf, tex_sf = pcall(renderer.load_png, _sf_raw, 64, 64)
                st.sf_tex = (ok_sf and tex_sf and tex_sf > 0) and tex_sf or false
                if st.sf_tex then selene_gui.sf_tex = st.sf_tex end
            end
            if st.sf_tex then
                renderer.texture(st.sf_tex, x + 7, y + 10, 13, 13, 150, 222, 255, math_floor((185 + 65 * pulse) * a), "f")
            else
                renderer_circle(x + 14, y + 17, 110, 195, 255, math_floor(245 * pulse * a), 3, 0, 1.0)
            end
        else
            local dr, dg, db = cfg.enabled and 108 or 224, cfg.enabled and 224 or 74, cfg.enabled and 122 or 84
            renderer_circle(x + 14, y + 17, dr, dg, db, math_floor(52 * pulse * a), 5, 0, 1.0)
            renderer_circle(x + 14, y + 17, dr, dg, db, math_floor(245 * pulse * a), 3, 0, 1.0)
        end
        renderer_text(x + 23, y + 10, 246, 246, 254, math_floor(248 * a), "b", 0, "selene")
        local bw = gui_measure_w("b", "selene")
        renderer_text(x + 23 + bw + 1, y + 10, ar, ag, ab, math_floor(225 * a), "", 0, ".ws")
        local wsw = gui_measure_w("", ".ws")
        renderer_text(x + 23 + bw + wsw + 5, y + 12, 114, 118, 138, math_floor(195 * a), "-", 0, "v1")

        local target_sx = (st.active_page - 1) * (tab_w + tab_gap)
        st.tab_slider_x = lerp(st.tab_slider_x, target_sx, math_min(1, ft * 18))
        for i = 1, 4 do
            local bx = tabs_x + (i - 1) * (tab_w + tab_gap)
            local is_act = (st.active_page == i)
            local is_hov = menu_open and G.in_rect(mx, my, bx, tabs_y, tab_w, 18)
            if is_act then
                G.rrect(bx, tabs_y, tab_w, 17, 4, ar, ag, ab, math_floor(36 * a))
            elseif is_hov then
                G.rrect(bx, tabs_y, tab_w, 17, 4, 255, 255, 255, math_floor(14 * a))
            end
            local lbl = st.page_names[i]
            local lw = gui_measure_w("-", lbl)
            local tc = is_act and 248 or (is_hov and 204 or 122)
            renderer_text(bx + math_floor((tab_w - lw) * 0.5), tabs_y + 4, tc, tc, is_act and 255 or tc + 12, math_floor(238 * a), "-", 0, lbl)
        end
        local slx = tabs_x + round_int(st.tab_slider_x)
        G.rrect(slx + 3, tabs_y + 18, tab_w - 6, 2, 1, ar, ag, ab, math_floor(245 * a))

        renderer_rectangle(x + 10, y + 34, w - 20, 1, 255, 255, 255, math_floor(16 * a))

        local threat = client_current_threat()
        local threat_valid = threat ~= nil and entity_is_alive(threat) and not entity_is_dormant(threat)
        local trec = threat_valid and records[threat] or nil
        local threat_name = threat_valid and (entity_get_player_name(threat) or "target") or nil
        if threat_name and #threat_name > 13 then threat_name = threat_name:sub(1, 12) .. ".." end
        local threat_hp = threat_valid and clamp(entity_get_prop(threat, "m_iHealth") or 0, 0, 100) or 0

        local cur_yaw = (trec and trec.mode ~= "NATIVE") and (trec.resolved_yaw or 0) or 0
        st.smooth_yaw = lerp(st.smooth_yaw, cur_yaw, math_min(1, ft * 14))
        local total = session_stats.hits + session_stats.misses
        local hitrate_frac = total > 0 and (session_stats.hits / total) or 1.0
        st.smooth_hitrate = lerp(st.smooth_hitrate, hitrate_frac, math_min(1, ft * 10))
        local profs, updates, ai_pct, last_ai_conf, ai_lbl = ai_engine.stats()
        local live_conf = (trec and type(trec.ai_conf) == "number") and trec.ai_conf or (last_ai_conf or 0)
        st.smooth_ai_conf = lerp(st.smooth_ai_conf, clamp(live_conf, 0, 1), math_min(1, ft * 10))
        st.smooth_mp = lerp(st.smooth_mp, clamp(gui_state.at_active_mp_num or 0, 0, 100), math_min(1, ft * 12))
        st.smooth_look = lerp(st.smooth_look, clamp(gui_state.last_lookahead or 5, 2, 10), math_min(1, ft * 12))

        local fn = page_renderers[st.active_page]
        if fn then
            _render_ctx.ix = x + 12
            _render_ctx.iw = w - 24
            _render_ctx.y = y
            _render_ctx.h = h
            _render_ctx.ar = ar
            _render_ctx.ag = ag
            _render_ctx.ab = ab
            _render_ctx.pa = a * st.page_fade
            _render_ctx.now = now
            _render_ctx.trec = trec
            _render_ctx.threat_valid = threat_valid
            _render_ctx.threat_name = threat_name
            _render_ctx.threat_hp = threat_hp
            _render_ctx.hitrate_frac = hitrate_frac
            _render_ctx.profs = profs
            _render_ctx.updates = updates
            _render_ctx.ai_pct = ai_pct
            _render_ctx.ai_lbl = ai_lbl
            fn(_render_ctx)
        end
    end
end

--------------------------------------------------------------------------
--                              TRASH TALK                              --
--------------------------------------------------------------------------

local trash_talk_mod = {} do
    local phrases = {
        "1 | selene.ws resolver",
        "learned & tapped by selene ai",
        "your aa just trained selene",
        "jitter, defensive, roll — all resolved",
        "sit down, selene logic on top",
        "nice defensive pitch, fixed by selene",
        "predicted your peek | selene.ws",
        "resolved on first tick | selene",
    }
    local idx, last_time = 0, 0

    local function shuffle()
        for i = #phrases, 2, -1 do
            local j = math_random(1, i)
            phrases[i], phrases[j] = phrases[j], phrases[i]
        end
    end
    shuffle()

    function trash_talk_mod.trigger()
        if not cfg.enabled or not cfg.trash_talk then return end
        local now = globals_realtime()
        if (now - last_time) < 1.2 then return end
        idx = idx + 1
        if idx > #phrases then shuffle(); idx = 1 end
        last_time = now
        client_exec("say " .. phrases[idx])
    end
end

--------------------------------------------------------------------------
--                              CALLBACKS                               --
--------------------------------------------------------------------------

local was_enabled = false

client.set_event_callback("setup_command", function(cmd)
    aimtools.setup_command(cmd)
end)

client.set_event_callback("paint", function()
    selene_gui.render_world()
    aimtools.update_and_render_peek()
    screen_logger.render()
end)

local xmas_menu_snow = { flakes = nil, big = nil, last_t = 0, sf_tried = false, sf_tex = nil, cols = { {100, 212, 255}, {235, 248, 255}, {72, 156, 255}, {165, 234, 255} } }
local function render_xmas_menu_snow()
    if not is_xmas_theme() or not ui_is_menu_open() then return end
    local fc = globals.framecount()
    if _G._selene_xmas_snow_fc == fc then return end
    _G._selene_xmas_snow_fc = fc
    local mx0, my0 = ui_menu_position()
    local mw0, mh0 = ui_menu_size()
    if not mx0 or not my0 or not mw0 or not mh0 or mw0 < 60 or mh0 < 60 then return end
    local now = globals_realtime()
    local dt = xmas_menu_snow.last_t > 0 and clamp(now - xmas_menu_snow.last_t, 0.001, 0.05) or (1 / 60)
    xmas_menu_snow.last_t = now
    if not xmas_menu_snow.sf_tex then
        if selene_gui and selene_gui.sf_tex then
            xmas_menu_snow.sf_tex = selene_gui.sf_tex
        elseif not xmas_menu_snow.sf_tried then
            xmas_menu_snow.sf_tried = true
            local ok_sf, tex_sf = pcall(renderer.load_png, "\137PNG\013\010\026\010\000\000\000\013IHDR\000\000\000@\000\000\000@\008\006\000\000\000\170iq\222\000\000\000\009pHYs\000\000,K\000\000,K\001\165=\150\169\000\000\003\235IDATx\218\237[MHUA\020~\254\245o%\153I\004i\154\130\155\254\016\130P\196\138\218DB\005\210\194]\225\"\210e\254d\217\174V\181\009k\021\197\243\233S\"p\211\"\136\168\150\149ETBh\164\017D\189\130\202Z\148\183s\224H\151i\230\254\156\153\247\186\215{\015|\248df\206\204\249\238\220\2499\231\220D\"\150X\254\139X\150\149\015\168%\228G\205x4\250\169\245W\240wm\148\158\188\221\248y\025\007\228E\229\233\171\164&\010\00449\016\208\020\019\016\019\016\019\176\160\140]\003H\001f\000\195\128un\004P\1574`\026\144D\029a& )\024\248\010\208\234@@+\213\177K2\204\004LI\140\252\234@\128\172l*\204\004\164,}I\006\221\200\181\128+\128\007\128.@\129\173\172\012\240R\195xl[f\211W\000\232\005<\164>Ksa`\009`\007`\165\162\252\1420\232\030\161\188\156I\002\182)\023t\245\009un+\198\180\138\198\\\162k<v\248\131:\195\191\151\237\172\195\239E\1289aP\147\018=~I\248\199x\197\154\242[\152q8\027\007lc\158\005ts\141?\172\024\\\006\208\001(\162z\031$u\1704HP\025_-\169\251\158\202\138\000\157\128\207\010\157-\028\002F\\\006\250\002\176\0150$)kW\232t#Aj<\181m\151-\144\128\253\030\136Mq\008H{\156\174\178\0250\234\160\183\217AW\179C\187Q\143}\203d\144C\192!\141\213\251\147\253\221\020\24468\180kP\180) \157\\9\200]\007N\211B\195\145z\131\004\2123\199\240\139\189\008\218:\223\006\184\199\232\188\223 \001\253\140\254\239\002\182\152<\015\028\192-\206\231 \198\000\149\\\002\224\255\013\128\235\146\173\214I\240\018\213\150\021\247\026(]J\175\197w\031\003\194\189\248\028`\185W\002\176.\181\153\245\209\2077<\132\001\150d\235D\184\009p\129\028\154s\140)\137O\230(\160\209\161N#\213\153f\232\159#\199\234y@\133i\227\241\016\242\1972#o\152e~$#\190z\186\004\156\177\194'\221&\009\232t\233\012=>\215\000\151\000?\179h\020\234\190H}\189s\169{\194$\001x\187z\"8.p\133?\009\168\147\188.\183\178`\252M\\\135\132\190\234\232^2&8S\030\169n\175:$\020\002v\001v\206_\132\\\234\239\001<7`\2483\192n\015\253\021\209\216p\140\133A\010\131\181\2498\179\139\199\233\142\192\024\1631k\1423\009\200\004\138\128H\191\002!]\004\139M\018\208\017\245m0\242\007\161h\031\133\137\132J\205\203\208[\010}5\229\2242\1801[;\001\231:\140u\207\002\150y\136\014\007\250:\204u\136T\248\008\143\007\207!\162\225\018\235c\228\007\004\199%\134\012Rd\136\235\020\221n\144\000\029\167h\015\151\128#\026\171\240GU\242#\147\000]\183xK\174\003#\195\014z\247\134%0\146\214\008\141\029S\232\\/\201\000\009lhL'8Z\2010\222-8Z\149\211\224()\238\177\237\197\179\146\240\248b\201\022\245Za\252\132\129\240\248$#<~\202D\130\004n\133+<&Hti\026\239\148 \209\2351A\162\024\176\021\176:\023~\002L\131\185\010\184\143l\219W\127\010\135OXfSd\186\169\175\129\156\164\200h\1463b\233K*\145\008\175Kl\198\210O\147\155\0123\001i\201\148\246\155(y#\204\004\148\210^\141\247\252AZ/\188\164\202\014-\136T\2178[<& & &@B@\141\003\001\213Q\249ln\\b\252\227H|6g\251t\206N\002F\1576'\018\209\250z4\143^\135\154\200<\249X\002(\127\000\230*\128`avD\181\000\000\000\000IEND\174B`\130", 64, 64)
            if ok_sf and tex_sf and tex_sf > 0 then xmas_menu_snow.sf_tex = tex_sf end
        end
    end
    local flakes = xmas_menu_snow.flakes
    if not flakes then
        flakes = {}
        for i = 1, 70 do
            local s1 = ((i * 73 + 19) % 997) / 997
            local s2 = ((i * 191 + 47) % 991) / 991
            local s3 = ((i * 313 + 83) % 983) / 983
            flakes[i] = { x = s1, y = s2, vy = 0.045 + s3 * 0.085, amp = 0.006 + s1 * 0.014, freq = 0.8 + s2 * 1.4, phase = s3 * 6.28318, r = (i % 5 == 0) and 3 or ((i % 2 == 0) and 2 or 1), a = math_floor(125 + s3 * 115) }
        end
        xmas_menu_snow.flakes = flakes
        local bf = {}
        for i = 1, 14 do
            local s1 = ((i * 137 + 29) % 509) / 509
            local s2 = ((i * 223 + 61) % 503) / 503
            local s3 = ((i * 353 + 97) % 499) / 499
            bf[i] = { x = s1, y = s2, vy = 0.024 + s3 * 0.038, amp = 0.012 + s1 * 0.018, freq = 0.55 + s2 * 0.85, phase = s3 * 6.28318, sz = 10 + (i % 4) * 2, a = math_floor(85 + s3 * 90) }
        end
        xmas_menu_snow.big = bf
    end
    local cols = xmas_menu_snow.cols
    local sf_tex = xmas_menu_snow.sf_tex
    local function garland_h(x0, y0, w0, dir, step_px, phase_off, amp_px)
        if w0 < 24 then return end
        local cnt = math_max(5, math_floor(w0 / step_px))
        local px, py = nil, nil
        local waves = math_max(2, math_floor(w0 / 130))
        local sag_amp = amp_px or 6.0
        for bi = 0, cnt do
            local t = bi / cnt
            local bx = math_floor(x0 + t * w0)
            local by = math_floor(y0 + math_sin((t * waves) % 1 * 3.14159265) * sag_amp * dir)
            if px ~= nil then
                renderer_line(px, py, bx, by, 58, 108, 156, 200)
                renderer_line(px, py + dir, bx, by + dir, 145, 212, 255, 60)
            end
            px, py = bx, by
            if bi > 0 and bi < cnt then
                local col = cols[((bi + phase_off) % 4) + 1]
                local tw = 0.45 + 0.55 * math_sin(now * 2.9 + bi * 1.15 + phase_off)
                local ly = by + dir * 2
                renderer_circle(bx, ly, col[1], col[2], col[3], math_floor(44 * tw), 6, 0, 1.0)
                renderer_circle(bx, ly, col[1], col[2], col[3], math_floor(110 * tw), 4, 0, 1.0)
                renderer_circle(bx, ly, col[1], col[2], col[3], math_floor(200 + 55 * tw), 2, 0, 1.0)
                renderer_rectangle(bx - 1, by, 2, 1, 195, 232, 255, 190)
            end
        end
    end
    local function garland_v(x0, y0, h0, dir, step_px, phase_off)
        if h0 < 30 then return end
        local cnt = math_max(5, math_floor(h0 / step_px))
        local px, py = nil, nil
        local waves = math_max(2, math_floor(h0 / 140))
        for bi = 0, cnt do
            local t = bi / cnt
            local by = math_floor(y0 + t * h0)
            local bx = math_floor(x0 + math_sin((t * waves) % 1 * 3.14159265) * 4.5 * dir)
            if px ~= nil then renderer_line(px, py, bx, by, 58, 108, 156, 190) end
            px, py = bx, by
            if bi > 0 and bi < cnt then
                local col = cols[((bi + phase_off) % 4) + 1]
                local tw = 0.45 + 0.55 * math_sin(now * 2.7 + bi * 1.25 + phase_off)
                local lx = bx + dir * 2
                renderer_circle(lx, by, col[1], col[2], col[3], math_floor(38 * tw), 5, 0, 1.0)
                renderer_circle(lx, by, col[1], col[2], col[3], math_floor(100 * tw), 3, 0, 1.0)
                renderer_circle(lx, by, col[1], col[2], col[3], math_floor(195 + 55 * tw), 2, 0, 1.0)
            end
        end
    end
    local function groupbox_decor(gx, gy, gw, gh, phase_off)
        if gw < 70 or gh < 50 then return end
        renderer_rectangle(gx, gy, gw, gh, 85, 170, 255, 8)
        renderer_rectangle(gx, gy, gw, 1, 130, 208, 255, 115)
        renderer_rectangle(gx, gy + gh - 1, gw, 1, 110, 195, 255, 80)
        renderer_rectangle(gx, gy, 1, gh, 110, 195, 255, 70)
        renderer_rectangle(gx + gw - 1, gy, 1, gh, 110, 195, 255, 70)
        renderer_gradient(gx + 1, gy + 1, gw - 2, 10, 110, 195, 255, 26, 110, 195, 255, 0, false)
        garland_h(gx + 12, gy + 1, gw - 24, 1, 34, phase_off, 3.2)
        for ix = gx + 18, gx + gw - 18, 28 do
            local ii = math_floor((ix - gx) / 28)
            local ih = 4 + ((ii * 5 + phase_off) % 5)
            renderer.triangle(ix - 2, gy + 1, ix + 2, gy + 1, ix, gy + 1 + ih, 165, 226, 255, 105)
        end
        if sf_tex then
            local cp = math_floor(150 + 65 * math_abs(math_sin(now * 2.0 + phase_off)))
            renderer.texture(sf_tex, gx + gw - 16, gy - 6, 13, 13, 175, 232, 255, cp, "f")
            renderer.texture(sf_tex, gx + 4, gy + gh - 15, 11, 11, 155, 220, 255, math_floor(cp * 0.7), "f")
        end
    end
    local pulse = 0.72 + 0.28 * math_sin(now * 2.0)
    local hw = math_floor(mw0 * 0.5)
    renderer_rectangle(mx0, my0, mw0, mh0, 70, 155, 255, 11)
    renderer_rectangle(mx0 - 1, my0 - 1, mw0 + 2, 1, 110, 195, 255, math_floor(145 * pulse))
    renderer_rectangle(mx0 - 1, my0 + mh0, mw0 + 2, 1, 110, 195, 255, math_floor(110 * pulse))
    renderer_rectangle(mx0 - 1, my0, 1, mh0, 110, 195, 255, math_floor(120 * pulse))
    renderer_rectangle(mx0 + mw0, my0, 1, mh0, 110, 195, 255, math_floor(120 * pulse))
    renderer_gradient(mx0, my0, hw, 2, 110, 195, 255, 85, 230, 248, 255, 245, true)
    renderer_gradient(mx0 + hw, my0, mw0 - hw, 2, 230, 248, 255, 245, 110, 195, 255, 85, true)
    renderer_gradient(mx0, my0 + 2, mw0, 18, 110, 195, 255, 42, 110, 195, 255, 0, false)
    renderer_gradient(mx0, my0 + mh0 - 18, mw0, 18, 110, 195, 255, 0, 110, 195, 255, 32, false)
    renderer_gradient(mx0, my0, 14, mh0, 110, 195, 255, 24, 110, 195, 255, 0, true)
    renderer_gradient(mx0 + mw0 - 14, my0, 14, mh0, 110, 195, 255, 0, 110, 195, 255, 24, true)
    local rail_x = mx0 + math_floor(math_max(62, math_min(96, mw0 * 0.115)))
    renderer_rectangle(rail_x, my0 + 8, 1, mh0 - 16, 110, 195, 255, 85)
    garland_v(rail_x + 1, my0 + 18, mh0 - 36, 1, 38, 2)
    local inner_x = rail_x + 16
    local inner_w = (mx0 + mw0 - 16) - inner_x
    local col_w = math_floor((inner_w - 16) * 0.5)
    if col_w > 110 then
        groupbox_decor(inner_x, my0 + 20, col_w, mh0 - 36, 1)
        groupbox_decor(inner_x + col_w + 16, my0 + 20, col_w, mh0 - 36, 3)
    end
    local snow_step = 24
    for sx = mx0 + 12, mx0 + mw0 - 14, snow_step do
        local idx = math_floor((sx - mx0) / snow_step)
        local rad = 4 + (idx % 3)
        renderer_circle(sx, my0 - 1, 215, 242, 255, 200, rad, 0, 1.0)
        renderer_circle(sx + 6, my0, 238, 250, 255, 220, rad - 1, 0, 1.0)
        local ic_h = 6 + ((idx * 7 + 3) % 9)
        local ic_w = 2 + (idx % 2)
        renderer.triangle(sx - ic_w, my0 + 2, sx + ic_w, my0 + 2, sx, my0 + 2 + ic_h, 155, 220, 255, 140)
        renderer_line(sx, my0 + 2, sx, my0 + 1 + math_floor(ic_h * 0.75), 235, 250, 255, 175)
        renderer_circle(sx + 3, my0 + mh0 - 1, 205, 238, 255, 95, rad + 1, 0, 1.0)
        renderer_circle(sx + 9, my0 + mh0, 235, 248, 255, 125, rad - 1, 0, 1.0)
    end
    garland_h(mx0 + 14, my0 + 2, mw0 - 28, 1, 34, 0, 6.0)
    garland_h(mx0 + 14, my0 + mh0 - 3, mw0 - 28, -1, 38, 2, 5.5)
    garland_v(mx0 + 2, my0 + 18, mh0 - 36, 1, 42, 1)
    garland_v(mx0 + mw0 - 3, my0 + 18, mh0 - 36, -1, 42, 3)
    if sf_tex then
        local cp1 = math_floor(190 + 65 * math_abs(math_sin(now * 1.9)))
        local cp2 = math_floor(175 + 65 * math_abs(math_sin(now * 1.9 + 1.5)))
        renderer_circle(mx0 + 2, my0 + 2, 110, 195, 255, 48, 13, 0, 1.0)
        renderer.texture(sf_tex, mx0 - 8, my0 - 8, 20, 20, 180, 235, 255, cp1, "f")
        renderer_circle(mx0 + mw0 - 2, my0 + 2, 110, 195, 255, 48, 13, 0, 1.0)
        renderer.texture(sf_tex, mx0 + mw0 - 12, my0 - 8, 20, 20, 180, 235, 255, cp1, "f")
        renderer_circle(mx0 + 2, my0 + mh0 - 2, 110, 195, 255, 38, 11, 0, 1.0)
        renderer.texture(sf_tex, mx0 - 6, my0 + mh0 - 10, 16, 16, 165, 226, 255, cp2, "f")
        renderer_circle(mx0 + mw0 - 2, my0 + mh0 - 2, 110, 195, 255, 38, 11, 0, 1.0)
        renderer.texture(sf_tex, mx0 + mw0 - 10, my0 + mh0 - 10, 16, 16, 165, 226, 255, cp2, "f")
        renderer.texture(sf_tex, rail_x - 6, my0 + 4, 13, 13, 170, 230, 255, cp2, "f")
        renderer.texture(sf_tex, rail_x - 6, my0 + mh0 - 17, 13, 13, 170, 230, 255, cp2, "f")
    end
    for sp = 1, 14 do
        local sx0 = mx0 + 18 + (((sp * 157 + 41) % 887) / 887) * (mw0 - 36)
        local sy0 = my0 + 22 + (((sp * 269 + 73) % 883) / 883) * (mh0 - 44)
        local tw = math_max(0, math_sin(now * 2.4 + sp * 1.73))
        local sa = math_floor(tw * tw * 175)
        if sa > 15 then
            local arm = 2 + math_floor(tw * 3)
            renderer_line(sx0 - arm, sy0, sx0 + arm, sy0, 210, 244, 255, sa)
            renderer_line(sx0, sy0 - arm, sx0, sy0 + arm, 210, 244, 255, sa)
        end
    end
    local x1, y1, w1, h1 = mx0 + 6, my0 + 6, mw0 - 12, mh0 - 12
    if sf_tex and xmas_menu_snow.big then
        local bf_list = xmas_menu_snow.big
        for i = 1, #bf_list do
            local bf = bf_list[i]
            bf.y = bf.y + bf.vy * dt
            if bf.y > 1.0 then bf.y = bf.y - 1.0; bf.x = (bf.x + 0.417) % 1.0 end
            local fx = math_floor(x1 + ((bf.x + math_sin(now * bf.freq + bf.phase) * bf.amp) % 1.0) * (w1 - bf.sz))
            local fy = math_floor(y1 + bf.y * (h1 - bf.sz))
            local fade = math_min(1, bf.y * 6, (1 - bf.y) * 5)
            local fa = math_floor(bf.a * fade)
            if fa > 8 then renderer.texture(sf_tex, fx, fy, bf.sz, bf.sz, 165, 226, 255, fa, "f") end
        end
    end
    for i = 1, #flakes do
        local f = flakes[i]
        f.y = f.y + f.vy * dt
        if f.y > 1.0 then f.y = f.y - 1.0; f.x = (f.x + 0.371) % 1.0 end
        local fx = x1 + ((f.x + math_sin(now * f.freq + f.phase) * f.amp) % 1.0) * w1
        local fy = y1 + f.y * h1
        local fade = math_min(1, f.y * 8, (1 - f.y) * 6)
        local fa = math_floor(f.a * fade)
        if fa > 6 then
            if f.r >= 2 then renderer_circle(fx, fy, 110, 195, 255, math_floor(fa * 0.35), f.r + 1, 0, 1.0) end
            renderer_circle(fx, fy, 230, 246, 255, fa, f.r, 0, 1.0)
        end
    end
end

client.set_event_callback("paint_ui", function()
    menu_anim.step()
    selene_gui.render()
    render_xmas_menu_snow()
end)

client.set_event_callback("net_update_start", function()
    if not cfg.enabled or not cfg.roll then
        if was_enabled then
            local lp = entity_get_local_player()
            local enemies = entity_get_players(true)
            for i = 1, #enemies do
                local ent = enemies[i]
                local rec = records[ent]
                if rec and rec.roll_applied and ent ~= lp and entity_is_alive(ent) then
                    apply_roll_prop(ent, 0)
                    rec.roll_applied = false
                end
            end
        end
        return
    end

    local lp = entity_get_local_player()
    if not lp then return end
    local enemies = entity_get_players(true)

    for i = 1, #enemies do
        local ent = enemies[i]
        if ent ~= lp and entity_is_alive(ent) and not entity_is_dormant(ent) then
            local rec = records[ent]
            if rec and rec.roll_active and rec.roll_deg ~= 0 then
                apply_roll_prop(ent, rec.roll_deg)
                rec.roll_applied = true
            elseif rec and rec.roll_applied then
                apply_roll_prop(ent, 0)
                rec.roll_applied = false
            end
        end
    end
end)

client.set_event_callback("net_update_end", function()
    if not cfg.enabled then
        if was_enabled then
            reset_all(true)
            was_enabled = false
        end
        return
    end
    was_enabled = true

    -- Edge-triggered manual side-flip / center override cycle (0 -> Flip -> Center -> 0)
    local ovr_down = ui_get(menu.override_key) == true
    if ovr_down and not prev_override_key then
        manual_override_state = (manual_override_state + 1) % 3
        local lbl = manual_override_state == 1 and "override: flip side"
            or (manual_override_state == 2 and "override: center 0°" or "override: off")
        set_gui_status(lbl, 248, 198, 88, 1.4)
    end
    prev_override_key = ovr_down

    local lp = entity_get_local_player()
    if not lp then return end

    local now = globals_curtime()
    local rt = globals_realtime()
    local cur_tick = globals_tickcount()
    local tick_interval = globals_tickinterval()
    local roll_key_down = cfg.roll and (ui_get(menu.roll_key) == true) or false
    local local_wep = entity_get_player_weapon(lp)
    local local_wep_cls = local_wep and entity_get_classname(local_wep) or nil
    local primary_threat = client_current_threat()
    local enemies = entity_get_players(true)

    netcode_pred.step(rt)
    ai_engine.save(false)
    gui_state.any_peeking = false
    gui_state.best_peeker_ent = nil
    gui_state.best_peeker_name = nil
    gui_state.best_peek_score = 0
    gui_state.best_peek_ticks = 0
    gui_state.best_peek_dmg = 0
    gui_state.best_peek_class = "ready"

    -- Zero-allocation O(N) distance scoping: primary threat + 2 nearest enemies within 2200u
    local lx0, ly0 = entity_get_origin(lp)
    local n_enemies = #enemies
    local near1_ent, near1_dsq = nil, 4840001
    local near2_ent, near2_dsq = nil, 4840001
    if lx0 and n_enemies > 0 then
        for i = 1, n_enemies do
            local e = enemies[i]
            if e ~= lp and e ~= primary_threat and entity_is_enemy(e) and entity_is_alive(e) and not entity_is_dormant(e) then
                local ex0, ey0 = entity_get_origin(e)
                if ex0 then
                    local dx, dy = ex0 - lx0, ey0 - ly0
                    local dsq = dx * dx + dy * dy
                    if dsq < near1_dsq then
                        near2_ent, near2_dsq = near1_ent, near1_dsq
                        near1_ent, near1_dsq = e, dsq
                    elseif dsq < near2_dsq then
                        near2_ent, near2_dsq = e, dsq
                    end
                end
            end
        end
    end

    local onshot_ent = nil
    for i = 1, n_enemies do
        local ent = enemies[i]
        if ent ~= lp and entity_is_enemy(ent) then
            local allow_trace = (ent == primary_threat) or (ent == near1_ent) or (ent == near2_ent)
            resolve_enemy(ent, lp, now, cur_tick, tick_interval, roll_key_down, local_wep_cls, primary_threat, allow_trace)
            if onshot_ent == nil then
                local rec = records[ent]
                if rec and rec.onshot_active then
                    onshot_ent = ent
                end
            end
        end
    end

    -- Priority: On-Shot Backtrack target beats incoming peeker, which beats standard enemies
    local prio_ent = onshot_ent or (cfg.pred_enabled and cfg.pred_priority and gui_state.best_peeker_ent or nil)
    for i = 1, n_enemies do
        local ent = enemies[i]
        local rec = records[ent]
        if rec then
            local want_prio = (prio_ent ~= nil and ent == prio_ent)
            if rec.p_priority ~= want_prio then
                safe_plist_set(ent, "High priority", want_prio)
                rec.p_priority = want_prio
            end
        end
    end
end)

local NON_ONSHOT_WEAPONS = {
    weapon_knife = true,
    weapon_knife_t = true,
    weapon_bayonet = true,
    weapon_hegrenade = true,
    weapon_flashbang = true,
    weapon_smokegrenade = true,
    weapon_molotov = true,
    weapon_incgrenade = true,
    weapon_decoy = true,
    weapon_c4 = true,
    weapon_healthshot = true,
}

client.set_event_callback("weapon_fire", function(e)
    if not cfg.enabled or type(e) ~= "table" or type(e.userid) ~= "number" then return end
    local wname = type(e.weapon) == "string" and e.weapon or nil
    if wname and (NON_ONSHOT_WEAPONS[wname] or wname:find("knife", 1, true) or wname:find("bayonet", 1, true)) then
        return
    end
    local ent = client_userid_to_entindex(e.userid)
    if ent and records[ent] then
        local rec = records[ent]
        rec.last_shot_time = globals_curtime()
        -- Release Force body yaw immediately on real gunshot tick so Gamesense backtracks on-shot head without 1-tick lag
        if not rec.defensive_active and not rec.is_fakeducking then
            if rec.p_force_yaw ~= false then
                safe_plist_set(ent, "Force body yaw", false)
                rec.p_force_yaw = false
            end
            if rec.p_force_pitch ~= false then
                safe_plist_set(ent, "Force pitch", false)
                rec.p_force_pitch = false
                rec.pitch_forced = false
            end
        end
    end
end)

client.set_event_callback("aim_fire", function(e)
    if not cfg.enabled or type(e) ~= "table" or type(e.id) ~= "number" or type(e.target) ~= "number" then
        return
    end
    local rec = records[e.target]
    if not rec then return end

    local now = globals_curtime()
    local count = 0
    for id, sr in pairs(shot_records) do
        if (now - sr.at) > 4.0 then shot_records[id] = nil else count = count + 1 end
    end
    if count > 48 then shot_records = {} end

    local bt_ticks = type(e.tick) == "number" and math_max(0, globals_tickcount() - e.tick) or 0
    local hist = nil
    if type(e.tick) == "number" and rec.tick_yaws then
        for off = 0, 3 do
            local c1 = rec.tick_yaws[(e.tick - off) % 64]
            if c1 and c1.tick == (e.tick - off) then hist = c1; break end
            if off > 0 then
                local c2 = rec.tick_yaws[(e.tick + off) % 64]
                if c2 and c2.tick == (e.tick + off) then hist = c2; break end
            end
        end
    end

    shot_records[e.id] = {
        target = e.target,
        mode = hist and hist.mode or rec.mode,
        ai_mode = hist and hist.ai_mode or rec.ai_mode,
        yaw = hist and hist.yaw or rec.resolved_yaw,
        override_used = hist and (hist.override_used == true) or (rec.p_force_yaw == true),
        ref_side = hist and hist.ref_side or rec.ref_side,
        max_desync = hist and hist.max_desync or rec.max_desync,
        ai_key = hist and hist.ai_key or rec.ai_key,
        ai_arm = hist and hist.ai_arm or rec.ai_arm,
        ai_used = hist and hist.ai_used or rec.ai_used,
        jitter_phase = hist and hist.jitter_phase or false,
        fs_conf = hist and hist.fs_conf or (rec.fs_confident == true),
        fs_eff = hist and hist.fs_eff or (rec.fs_side * (rec.fs_polarity or 1)),
        lby_side = hist and hist.lby_side or rec.lby_last_side,
        l6_rate = hist and hist.l6_rate or nil,
        bt_exact = (hist ~= nil) or (bt_ticks <= 3),
        pitch_forced = hist and (hist.pitch_forced == true) or rec.pitch_forced,
        roll_active = hist and (hist.roll_active == true) or rec.roll_active,
        roll_arm = hist and hist.roll_arm or rec.roll_arm,
        roll_deg = hist and hist.roll_deg or rec.roll_deg,
        bt_ticks = bt_ticks,
        at = now,
    }
end)

client.set_event_callback("aim_hit", function(e)
    if not cfg.enabled or type(e) ~= "table" or type(e.target) ~= "number" then return end
    session_stats.hits = session_stats.hits + 1
    push_shot_outcome("H")

    local shot = type(e.id) == "number" and shot_records[e.id] or nil
    if type(e.id) == "number" then shot_records[e.id] = nil end

    local rec = records[e.target]
    if not rec then
        update_menu_telemetry()
        return
    end

    local used_mode    = shot and shot.mode or rec.mode
    local used_ai_mode = shot and shot.ai_mode or rec.ai_mode
    local used_yaw     = shot and shot.yaw or rec.resolved_yaw
    local used_key     = shot and shot.ai_key or rec.ai_key
    local used_arm     = shot and shot.ai_arm or rec.ai_arm
    local used_roll    = (shot and shot.roll_active) and shot.roll_arm or nil
    local bt_ticks     = shot and shot.bt_ticks or 0

    if used_mode == "DEF" then session_stats.def_hits = session_stats.def_hits + 1 end
    if used_mode == "JITTER" then session_stats.jitter_hits = session_stats.jitter_hits + 1 end
    if used_mode == "FLICK" then session_stats.flick_hits = session_stats.flick_hits + 1 end
    if used_mode == "ONSHOT" then session_stats.onshot_hits = session_stats.onshot_hits + 1 end

    local hit_was_override = (shot and shot.override_used == true) or (used_mode ~= "NATIVE" and used_mode ~= "SAFE" and used_mode ~= "ONSHOT")
    if hit_was_override and used_key then
        local learn_arm = used_arm
        ai_engine.record_hit(used_key, used_ai_mode, learn_arm, used_roll, e.hitgroup, bt_ticks)
        if learn_arm then
            local mkey = used_ai_mode or "STATIC"
            local live_m = rec.live_arm_bias[mkey]
            if not live_m then live_m = {}; rec.live_arm_bias[mkey] = live_m end
            local match_m = rec.match_arm_bias[mkey]
            if not match_m then match_m = {}; rec.match_arm_bias[mkey] = match_m end
            local bump = e.hitgroup == 1 and 0.44 or 0.18
            live_m[learn_arm] = clamp((live_m[learn_arm] or 0) + bump, -0.8, 0.75)
            if bt_ticks <= 6 then
                match_m[learn_arm] = clamp((match_m[learn_arm] or 0) + bump * 0.5, -0.6, 0.65)
            end
            -- Symmetric suppression of opposite-side mirror arm on clean non-jitter headshots
            if e.hitgroup == 1 and bt_ticks <= 6 and learn_arm >= 2 and used_ai_mode ~= "JITTER" and used_ai_mode ~= "SPIN" then
                local mirror_arm = (learn_arm % 2 == 0) and (learn_arm + 1) or (learn_arm - 1)
                live_m[mirror_arm] = clamp((live_m[mirror_arm] or 0) - 0.18, -0.95, 0.75)
            end
        end
        if shot and shot.ai_used then session_stats.ai_hits = session_stats.ai_hits + 1 end
    end

    if used_mode ~= "NATIVE" and used_mode ~= "ONSHOT" and used_mode ~= "SAFE" and bt_ticks <= 6 then
        local shot_ref = (shot and shot.ref_side) or rec.ref_side or 1
        local shot_max = math_max(18, (shot and shot.max_desync) or rec.max_desync or 58)
        local rel_mult = clamp((used_yaw or 0) / (shot_ref * shot_max), -1.0, 1.0)
        if e.hitgroup == 1 then
            rec.hit_lock_mode = used_mode
            rec.hit_lock_yaw = used_yaw
            rec.hit_lock_mult = rel_mult
            rec.hit_lock_until = globals_curtime() + 11.0
        elseif rec.misses == 0 then
            rec.hit_lock_mode = used_mode
            rec.hit_lock_yaw = used_yaw
            rec.hit_lock_mult = rel_mult
            rec.hit_lock_until = globals_curtime() + 1.2
        end
    end
    if e.hitgroup == 1 and type(used_yaw) == "number" and math_abs(used_yaw) >= 16 then
        local hit_side = used_yaw > 0 and 1 or -1
        local static_arch = (used_ai_mode == "STATIC" or used_ai_mode == "LOW")
        if static_arch and shot and shot.fs_conf and hit_side ~= shot.fs_eff then
            rec.fs_polarity = -(rec.fs_polarity or 1)
        end
        if static_arch and shot and shot.lby_side and hit_side ~= shot.lby_side then
            rec.lby_polarity = -(rec.lby_polarity or 1)
        end
        local hit_l6 = (shot and shot.l6_rate) or rec.anim_layer6_rate
        if type(hit_l6) == "number" and hit_l6 > 0.001 then
            rec.l6_hit_rate = hit_l6
            rec.l6_hit_side = hit_side
            rec.l6_miss_rate = nil
            rec.l6_miss_side = nil
        end
        if used_mode ~= "NATIVE" and used_mode ~= "ONSHOT" and used_mode ~= "SAFE" and bt_ticks <= 6 then
            local mkey = used_ai_mode or "STATIC"
            local prev = rec.match_mode_lock[mkey]
            rec.match_mode_lock[mkey] = {
                yaw = used_yaw,
                side = hit_side,
                hits = (prev and prev.side == hit_side) and (prev.hits + 1) or 1,
                misses = 0,
            }
        end
    end
    if shot and shot.roll_active and shot.roll_deg ~= 0 then
        rec.roll_locked_deg = shot.roll_deg
        rec.ai_failed_roll = {}
    end
    rec.roll_misses = 0
    if e.hitgroup == 1 then
        rec.missed_yaws = {}
        rec.last_missed_yaw = nil
        rec.ai_failed_arms = {}
        rec.misses = 0
    else
        rec.misses = math_max(0, rec.misses - 1)
    end

    update_menu_telemetry()
    set_gui_status(string_format("hit %s %+d°", used_mode:lower(), used_yaw), 108, 224, 122, 1.5)

    local name = entity_get_player_name(e.target) or "enemy"
    local hg_name = HITGROUP_NAMES[e.hitgroup] or "body"
    screen_logger.push("HIT", string_format("%s • %s (-%d) [%s %+d° | bt:%dt]",
        name:sub(1, 14), hg_name, tonumber(e.damage) or 0, used_mode, used_yaw, bt_ticks), 108, 224, 122)

    if cfg.debug_logs then
        debug_log(string_format("hit %s [%s | key:%s | arm:#%d | yaw:%+d° | hg:%s]",
            name, used_mode, tostring(used_key), used_arm or 0, used_yaw, hg_name))
    end
end)

client.set_event_callback("aim_miss", function(e)
    if not cfg.enabled or type(e) ~= "table" or type(e.target) ~= "number" then return end
    local shot = type(e.id) == "number" and shot_records[e.id] or nil
    if type(e.id) == "number" then shot_records[e.id] = nil end
    local name = entity_get_player_name(e.target) or "enemy"

    if e.reason == "prediction error" or e.reason == "unregistered shot" then
        session_stats.pred_errors = session_stats.pred_errors + 1
        push_shot_outcome("P")
        local rec = get_record(e.target)
        rec.pred_error_until = globals_curtime() + 0.60
        gui_state.pred_backoff_until = globals_curtime() + 3.0
        set_gui_pred("stabilizing", 248, 198, 88, 1.8)
        screen_logger.push("PRED", string_format("%s • %s", name:sub(1, 14), tostring(e.reason)), 248, 198, 88)
        return
    end

    if e.reason ~= "?" then
        if e.reason == "spread" then
            push_shot_outcome("S")
            screen_logger.push("SPREAD", name:sub(1, 14) .. " • spread miss", 168, 172, 190)
        end
        return
    end

    session_stats.misses = session_stats.misses + 1
    push_shot_outcome("M")

    local rec          = get_record(e.target)
    local used_mode    = shot and shot.mode or rec.mode
    local used_ai_mode = shot and shot.ai_mode or rec.ai_mode
    local used_key     = shot and shot.ai_key or rec.ai_key
    local used_arm     = shot and shot.ai_arm or rec.ai_arm
    local used_roll    = (shot and shot.roll_active) and shot.roll_arm or nil
    local used_yaw     = shot and shot.yaw or rec.resolved_yaw
    local bt_ticks     = shot and shot.bt_ticks or 0
    local stale_bt     = (bt_ticks >= 6) and not (shot and shot.bt_exact)

    -- Stale deep-backtrack miss without exact historical yaw match: don't corrupt live side/AI state
    if stale_bt then
        screen_logger.push("MISS", string_format("%s • bt miss (%dt)", name:sub(1, 14), bt_ticks), 210, 145, 110)
        update_menu_telemetry()
        return
    end

    if shot and (shot.jitter_phase or used_mode == "JITTER") and used_mode == "JITTER" then
        rec.jitter_phase_invert = not rec.jitter_phase_invert
        rec.missed_yaws = {}
    end

    local ml_entry = rec.match_mode_lock[used_ai_mode or "STATIC"]
    if ml_entry then
        ml_entry.misses = (ml_entry.misses or 0) + 1
        if ml_entry.misses >= 1 then
            rec.match_mode_lock[used_ai_mode or "STATIC"] = nil
        end
    end

    rec.misses = rec.misses + 1
    rec.hit_lock_until = 0
    rec.hit_lock_yaw = nil
    rec.hit_lock_mult = nil
    rec.ai_ts_until = 0
    rec.roll_locked_deg = nil

    if shot and shot.pitch_forced then
        rec.def_pitch_backoff_until = globals_curtime() + 6.0
    end

    local was_override = (shot and shot.override_used == true) or (used_mode ~= "NATIVE" and used_mode ~= "SAFE" and used_mode ~= "ONSHOT")
    if was_override and type(used_yaw) == "number" then
        rec.last_missed_yaw = used_yaw
        rec.missed_yaws[#rec.missed_yaws + 1] = {
            yaw = used_yaw,
            mode = used_ai_mode or "STATIC",
            at = globals_curtime(),
        }
        if #rec.missed_yaws > 10 then table_remove(rec.missed_yaws, 1) end
        if math_abs(used_yaw) >= 15 then
            local failed_side = used_yaw > 0 and 1 or -1
            rec.side_score = -failed_side * 1.25
            rec.resolved_side = -failed_side
            -- Reversed-freestand & LBY polarity learning: only calibrate on static/low-delta shots (never jitter/def/spin)
            local static_arch = (used_ai_mode == "STATIC" or used_ai_mode == "LOW")
            if static_arch and shot and shot.fs_conf and failed_side == shot.fs_eff then
                rec.fs_polarity = -(rec.fs_polarity or 1)
            end
            if static_arch and shot and shot.lby_side and failed_side == shot.lby_side then
                rec.lby_polarity = -(rec.lby_polarity or 1)
            end
            local miss_l6 = (shot and shot.l6_rate) or rec.anim_layer6_rate
            if type(miss_l6) == "number" and miss_l6 > 0.001 then
                rec.l6_miss_rate = miss_l6
                rec.l6_miss_side = failed_side
                if rec.l6_hit_side == failed_side then
                    rec.l6_hit_rate = nil
                    rec.l6_hit_side = nil
                end
            end
        else
            -- Missed a 0-deg center shot: escape center and snap wide on the next shot
            rec.avoid_center_until = globals_curtime() + 8.0
        end
    end

    if was_override and used_key then
        local miss_arm = used_arm
        ai_engine.record_miss(used_key, used_ai_mode, miss_arm, used_roll)
        if miss_arm then
            local mkey = used_ai_mode or "STATIC"
            local live_m = rec.live_arm_bias[mkey]
            if not live_m then live_m = {}; rec.live_arm_bias[mkey] = live_m end
            local match_m = rec.match_arm_bias[mkey]
            if not match_m then match_m = {}; rec.match_arm_bias[mkey] = match_m end
            if rec.ai_failed_mode ~= used_ai_mode then
                rec.ai_failed_arms = {}
                rec.ai_failed_mode = used_ai_mode
            end
            rec.ai_failed_arms[miss_arm] = true
            live_m[miss_arm] = clamp((live_m[miss_arm] or 0) - 0.55, -0.95, 0.75)
            match_m[miss_arm] = clamp((match_m[miss_arm] or 0) - 0.25, -0.6, 0.65)
        end
        if used_roll then rec.ai_failed_roll[used_roll] = true end
    end

    if used_mode == "JITTER" or used_mode == "SPIN" then
        rec.jitter_step = rec.jitter_step + 1
    elseif used_mode == "DEF" then
        rec.defensive_step = rec.defensive_step + 1
    elseif used_mode == "FLICK" then
        rec.flick_step = rec.flick_step + 1
    elseif used_mode == "AIR" then
        rec.air_step = rec.air_step + 1
    elseif used_mode == "LOW" then
        rec.low_delta_step = rec.low_delta_step + 1
    elseif used_mode == "BRUTE" then
        rec.brute_step = rec.brute_step + 1
    end

    if cfg.roll and cfg.roll_mode == "auto" then
        local vx, vy = entity_get_prop(e.target, "m_vecVelocity")
        local speed_2d = math_sqrt((vx or 0) * (vx or 0) + (vy or 0) * (vy or 0))
        local duck = entity_get_prop(e.target, "m_flDuckAmount") or 0
        if (speed_2d < 72 or duck > 0.55) and not rec.jitter_active and not rec.defensive_active then
            rec.roll_misses = rec.roll_misses + 1
            if rec.roll_misses >= 2 then
                rec.roll_suspected_until = globals_curtime() + 10.0
                if not rec.roll_active then
                    rec.roll_side = rec.resolved_side or 1
                else
                    rec.roll_side = -(rec.roll_side or 1)
                end
            end
        end
    end

    if cfg.roll and (rec.roll_active or (shot and shot.roll_active)) then
        rec.roll_step = rec.roll_step + 1
    end

    update_menu_telemetry()
    set_gui_status("adapt #" .. tostring(rec.misses), 248, 160, 96, 1.5)
    screen_logger.push("MISS", string_format("%s • resolver [%s %+d° | #%d]",
        name:sub(1, 14), used_mode, used_yaw or 0, rec.misses), 240, 88, 96)

    if cfg.debug_logs then
        debug_log(string_format("miss (?) %s [%s | key:%s | drop arm:#%d | yaw:%+d° | misses:%d]",
            name, used_mode, tostring(used_key), used_arm or 0, used_yaw or 0, rec.misses))
    end
end)

local function reset_enemy_record(ent, rec, lp, reset_live_bias)
    clear_plist_for(ent, rec)
    if rec.roll_applied and ent ~= lp and entity_is_alive(ent) then
        apply_roll_prop(ent, 0)
        rec.roll_applied = false
    end
    rec.delta_count = 0
    rec.yaw_count = 0
    rec.rel_yaw_count = 0
    rec.last_yaw = nil
    rec.last_pitch = nil
    rec.last_lby = nil
    rec.last_simtime = nil
    rec.max_simtime = 0
    rec.last_shot_time = -10
    rec.last_ox = nil
    rec.last_vx, rec.last_vy, rec.last_vz = 0, 0, 0
    rec.last_speed_2d = 0
    rec.last_move_yaw = nil
    rec.move_ang_vel = 0
    rec.accel_x, rec.accel_y = 0, 0
    rec.vel_reversals = 0
    rec.is_decelerating = false
    rec.is_jiggle_peeking = false
    rec.defensive_active = false
    rec.defensive_until = 0
    rec.defensive_shift_until = 0
    rec.defensive_ticks = 0
    rec.defensive_clean_updates = 0
    rec.def_shift_streak = 0
    rec.def_last_safe_side = nil
    rec.defensive_type = "NONE"
    rec.defensive_pitch_flipped = false
    rec.def_last_safe_yaw = nil
    rec.def_yaw_flipped = false
    rec.def_pitch_backoff_until = 0
    for _, slot in pairs(rec.tick_yaws) do
        slot.tick = -1
    end
    rec.jitter_active = false
    rec.jitter_spin = false
    rec.jitter_class = "none"
    rec.jitter_phase_conf = false
    rec.jitter_step = 0
    rec.defensive_step = 0
    rec.flick_step = 0
    rec.air_step = 0
    rec.low_delta_step = 0
    rec.brute_step = 0
    rec.roll_step = 0
    rec.hit_lock_mode = nil
    rec.hit_lock_yaw = nil
    rec.hit_lock_mult = nil
    rec.hit_lock_until = 0
    rec.side_score = 0
    -- Keep per-enemy match learning (jitter_phase_invert, fs_polarity, l6_hit_*, match_mode_lock) across rounds
    rec.jitter_asym_conf = false
    rec.jitter_asym_deg = 0
    rec.jitter_pole_a = nil
    rec.jitter_pole_b = nil
    rec.is_max_fakelag = false
    rec.choked_ticks = 0
    rec.choke_avg = 1.0
    rec.is_fakeducking = false
    rec.duck_osc_count = 0
    rec.avoid_center_until = 0
    rec.anim_delta = nil
    rec.anim_walk_to_run = nil
    rec.anim_goal_feet_prev = nil
    rec.anim_feet_vel = 0
    rec.anim_l6_flip = false
    rec.anim_low_delta = false
    rec.anim_extended = false
    rec.anim_balance_adjust = false
    rec.anim_micro_move = false
    rec.pose_body_deg = nil
    rec.pose_body_flip = false
    rec.sim_feet_yaw = nil
    rec.sim_feet_delta = 0
    rec.sim_feet_clamped = false
    rec.flick_active = false
    rec.flick_until = 0
    rec.flick_on_spike = false
    rec.flick_cycle_ticks = 0
    rec.air_active = false
    rec.air_phase = "GROUND"
    rec.low_delta_active = false
    rec.roll_active = false
    rec.roll_locked_deg = nil
    rec.pred_peek = false
    rec.pred_peek_dmg = 0
    rec.pred_peek_score = 0
    rec.pred_move_class = "idle"
    rec.pred_next_check = 0
    rec.fs_next_check = 0
    rec.fs_confident = false
    rec.vis_px, rec.vis_py, rec.vis_pz = nil, nil, nil
    rec.onshot_active = false
    rec.override_active = false
    rec.last_missed_yaw = nil
    rec.misses = 0
    rec.roll_misses = 0
    rec.ai_failed_arms = {}
    rec.ai_failed_mode = nil
    rec.ai_failed_roll = {}
    rec.missed_yaws = {}
    if reset_live_bias then rec.live_arm_bias = {} end
    rec.mode = "NATIVE"
    rec.ai_used = false
end

client.set_event_callback("player_death", function(e)
    if type(e) ~= "table" or type(e.userid) ~= "number" then return end
    local ent = client_userid_to_entindex(e.userid)
    local attacker = type(e.attacker) == "number" and client_userid_to_entindex(e.attacker) or nil
    local lp = entity_get_local_player()

    if lp and attacker == lp and ent and ent ~= lp then
        trash_talk_mod.trigger()
    end

    if ent and records[ent] then
        reset_enemy_record(ent, records[ent], lp, false)
    end
end)

local function on_round_reset()
    local lp = entity_get_local_player()
    for ent, rec in pairs(records) do
        reset_enemy_record(ent, rec, lp, true)
    end
    shot_records = {}
    ai_engine.save(false)
end

local function on_full_reset()
    reset_all(true)
end

client.set_event_callback("round_prestart", on_round_reset)
client.set_event_callback("round_end", function() ai_engine.save(false) end)
client.set_event_callback("level_init", on_full_reset)
client.set_event_callback("cs_game_disconnected", on_full_reset)
client.set_event_callback("shutdown", on_full_reset)

--------------------------------------------------------------------------
--                              ESP FLAGS                               --
--------------------------------------------------------------------------

client.register_esp_flag("AI", 108, 224, 122, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.ai_used
end)

client.register_esp_flag("JITTER", 186, 152, 232, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.mode == "JITTER"
end)

client.register_esp_flag("SPIN", 214, 156, 255, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.mode == "SPIN"
end)

client.register_esp_flag("DEF", 248, 102, 108, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.mode == "DEF"
end)

client.register_esp_flag("PITCH", 255, 140, 105, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.pitch_forced
end)

client.register_esp_flag("FLICK", 248, 198, 88, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.mode == "FLICK"
end)

client.register_esp_flag("LOW", 176, 196, 255, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.mode == "LOW"
end)

client.register_esp_flag("AIR", 126, 232, 168, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.mode == "AIR"
end)

client.register_esp_flag("PEEK", 112, 232, 200, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.pred_peek
end)

client.register_esp_flag("ONSHOT", 136, 245, 186, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.onshot_active
end)

client.register_esp_flag("OVR", 248, 198, 88, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.override_active
end)

client.register_esp_flag("ROLL", 112, 206, 250, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.roll_active
end)

client.register_esp_flag("BRUTE", 248, 160, 96, function(ent)
    if not cfg.enabled or not cfg.esp_flags then return false end
    local rec = records[ent]
    return rec ~= nil and rec.mode == "BRUTE"
end)

-- netgraph_bottom_brand
do
    local _ng_png_def = "\137PNG\013\010\026\010\000\000\000\013IHDR\000\000\001T\000\000\000/\008\006\000\000\000\188\0002\003\000\000\000\009pHYs\000\000\003\232\000\000\003\232\001\181{Rk\000\000\028\227IDATx\218\237]\009\184\021\197\149\246\190\251@\016T\020\023@%\232\168\184\160\002\238\136\010\002\002\026q\012jT\\\0185*\238\001q!\227\128\226\158Q\016W\220\157\137\162ht\008\193\160\137c\130\006\196A\134qA\145\232\184\005\016\145\176\200\246.\183{\186\242\254\194\159\243\170\187N\221\247\008\200\215\253}\245\245\187\239\222\238Z\206\169S\167\206\249\207\169\2056\203\175\252Z\207W\028\199\005\220\183H\2026Ii\145\148\173M\137\162h+|n\146\143T~\229W~\229W\1820\173\194\253\216\164|\153\008\208\191\154;\202\023I\249,\249\223W\201}JR\154\178\000\206\175\252\202\175\252\202/\183v\250\135\164\196\137\240\\\019\211E\159'\230\1944\191\242\203\163\157$\165ZS\242\209\218$\233_\196\189'\009\2072\023\018\168=\248\153\252\202\175\245\200\151\185L\202\175\239\245v\2557\030\237\244\213\\;\205\175\252\242O\164#\146r\127R~\153\148\187\1462\018\247;\241?SF'ep\174\153l\178<p\148\149\159(|\149q?iS\208N\205\130\160)9wl8\211S\178\136o\158\252}}R\238\131\0282\229\223\196\223\247&\229_\146\210xc\219\234=\130\009S\138\221\151\157P\031\217\198\231\012\183\201\009\212\023<\218\233\155\246\183\155\194\132m\168\223\229\215z\227\199\003\153\0133d\210'Ii\182Q\209\012\147\197\\\171 TeY\137\239\199r\167\243k\147\218\161D.\230%\129z\238\166b;M\250\208\220@\192\000\005\219\018\159\183\164\210<\223\137m8\187)\238?\241\200\164U\248\254\153\141\130/\201\171\187C\194X\1392V\002\214\\\175\227N\231\215&#P\199\186\180S\210\002f\025!\243}\214\220\168\175\029\001\0033\208\176\207\013\028\204\022\2439)\255\135\2490<w\190m\208]\243\189\158]\179\253\255\181\027\133L\162\134\031\147a;\147\019\171w\206d\155\1560=\136\152\211\169\157&\247+\191\239t'\205\231|\229D\1891W\0306\168\162\247j\202\"o\249\212\202\164^\235\1577\005\012\170H\197~.\016\131\013\2410\152\157d\203\146\210\214\181\229G}EG}\252\191\170J\181\027\180\215\247\254\194?\192\145!\219P\167nG\251\\\165\202C\187\162\160\223:\245P[2\139F\160&\012\251\031)\140k\233>7);\018\140%\173\190B\202Xq\031\1706\004\2371\166\214\246\127?\250\181ZB\195P\236<8\022\191o\164\160W\181\131/\170\028}\240\210K\201?\133\140q.\004\240U\1579\170Q\196\180\237K\025\159\212vR\191\182\196\238\129\1499\023o.MJ\155\012\136U\229r\193\010I\229\160\020\136\193\158\2148\164\146\014\254\175c\210\004M\146\208g4\130\161>\191\015lsAQw\161>;\006\141\016l\008\2515i\167\251\147-*\205vz\147V\003\176\147V\209\207\170\134\164\165\134F4Y\223\240h>\230\187\191%\183\157\178L\028\154~\132\210+\132\127\180\252\214\144s\168\130\246U\133\244\129\248r_\162O\157]3}7C\185\160\134\205MI\184\228\239]\147rzR\238H\202\147Iy<)c\146r\149\129\199\024H\002=7#\131\193X\208>!V(\030\136]\146r|R\174\128\006\240\239\230\247\168\215\192\026NMJ\007\170\183\144EdI\140\228\239m\147\210-)\151&\229\001\244\201\188\255\225\228\157\215\024SDRZ\138U\187\208\000\130\167HDn\010\231\141\025\195\135\209\183;\209\183\237h<\015F{\012H\190\023\238=\233\179\249n\007\001\223)R\157\173\146r\\R\134%\229A\140\231\240\164t\167E\176%\222\211\203Qz\226\187c\210\226\238I\027z\"K;M\254\255Mr\219#\185\031\150\220\2518\234\225\191\183\161\247oo VI\025\001z\025{\216%I\217\139\250]\165\017\202\200)\208\205\152\0290\022O\160\152w\014\004M\182H\019\232\160a\167\164tA\031\022*<\199\179\147r(\250\2215\185\239-\181M\250\252\131\164\156\001\024\207\019@\204\012F\157U\196\191v\172z\008~0\247>\168\203\188\1873\218\217C\140\177\229\157\1744\143\012O\246\196\028\184-)g\210\206S\206\161\237\193\019f\014\141\162q|\008ckB\142[e\009!,Z]\209\190cQ$\255\2450\206>\251\140\025\187\164\252\012\176\203G\000\193\236o\218#e\023\241\229iJ\1534\142v\017\029\146r!\230\228h\140G\12717\171\212+\021J?\019:\1524dE\010\211\216\207\239\160\243-\177\026k\028R\151[|\024\017\243l\216:\150f\188#\162\193y/)Ci0\139Y\171Ir?\018\026\244|\223\251\147\235k0\200>\013\1651\162\191[\129a\231d\244\237\0270M\219\164|\155\209\214\018~\255\011b\004\203D\251AH/v<o\235y\011u\\\149\177\171\224\231:J\019\0131\239~\132\222\136Rh~CR\014\201\216z1\211\159l\004~R\238\134 \142\029\200\001\243\222qf\193O1\029\021\133\243\232Q\228\015\240]\031'\229j\147\196E\190\007\130*\139\191\211\204\\l\167\251\011\229/\176\244\234\138@\136o3\2221\009\136\129!>za\030v\205\224u\030\195=\160\192\204\017\1801\187\141\221Y\128@\248\253\218A\019\215\187\151\152\223\026\165\139\222QH\025\203\172\005\201`\154\219'\191\127\009\166\149:\188\128\246\220L\144\167*\026\219\187\148v\238!\024\1797\029\191\181\245-\132p\221\210\171e\211jd4\210\137\014\001\230\130\027\216-\188\017\186\143R\135c\143\013\181\027\213\2197)\239\139\239\203)\245\149\028\234\187I\184\209\1991\217\173\016\219;\249{\188\152\196Q\218\251\241;\251\238\149F`eiA\129\161\152\127\017L\148\2147\243\247k\201\189\134&\163,5\248\237)\150~\0000\223F\223\165\141%O\238\233\196X\206\016Q\008\162\029$\019Q\223\030\242\216N\205\228\2201\249\254\231i6G<\027A0\027!\255\129p\026\164\245\193\216e\247\019\002\190H\218\247C\130g\178h\207\147\219`\018\187\227=V\155\191H\140U\136P\181\147\244\143\164\1576\131\166\028}\183\166\212\157k\212\254i\214\193\226\162\023\2131#y\230G\190\208_\131B\000\1910\175\2169\252\001i\235\007\128\031\1650\203\154C|\025\229\164\133]\248q\031\232\225\005s-\199\014ri\198\248\148I\014\189E\230\021\203\003/{4\212\152\020\195U\154z\146\235u\187\139r\010U\018\166\189\236\234c^HL\158\206)\223\017L\195Tv5i\133\250Fp\0074\2459:l\223}\162\180\219$\247\243@\020\022,\218\1822#?T\009\204\135\218q!\017\2217^eE\027y\161\235\128:\182co\166o,\233{\223o\2045%\195v\170\209N\199\224\183\207y\180\005\187\152\172P\140UD\147\255\191I\235\179\188|\128\213\186\136W4\180g\193d&\216\015\169\207\143(\218\239\019\168\247\224]m! 5\244\138\002\230\162\185\030\163\197\171\148\241\251\021$D\202\002\141\241\018\020\146\001\180K-W:G\147\191\255\012\172n\129\023a\207XF\202\254\179\130\241'Z\000\155'\207}\154\181+\146\239\241\008^^p\158t\226\232i\210\247%\225S\009\195\148\149\196\158\130\250\134\211\004Z\227\217.e]%^Q\137`C\196\004\137\226\240+\"\134\248Y\008\164\130\198\245l1i\180\151O\232\198`\022\187\205\249\029\190\171\009\232\171o|\237\216> \251N\253\187/\133g\"\210@\172\006\249\190\146\185\203\001\026\160\173\247\028j\219\225\180-\173\136\246D\171\005Ii'\130V\202\245x\223\233x\215\140\010\232UV\210kP\198\174\193\247N\203\239\255\010\153 \023\153J.+\132~i\133\016\180\201J\218\151uY\161:\016\245t&ZE\013T\143\1573\171\1722\227\2102:\176f\026\175\159\203\018d\004:\154\217\009\210N\"\165\182e\174\227y;\017\160=k\004\219,\218\002\021\148\158\239C\200.Vn\168\129\164\254\190\130zF\009\134j\232z\206\021\218\159\237\223?\165\217\205\233Y\027\017\215\014v\181\184\194\197\205\215F\027\229\178'\204\000\153\188\172\212Z-\207\026\225\212\140\250Z\142+\176\159\162\206}\225hmpzQ\187N\135\214\030kw;\142\221\207/`\246\200zG\217\163\016\201w~\005\199\224\182\138\000\160\138\251oPDJ\135T}e\217\181i\137\003\166\006j\166\229P\001A\1572\158\236\231+\232h\029;\011i}v\219bl\\m3\028iq\138\029\181\172dT/\240\1514\228j;\174\158~F\129[R\166\211pl\1855\218&\215\163]\137\237uP\138\141r\164G;5\255?\028\191\237Q\161&\160\229\171i\168g\146\002\011\029)wW\246w_\152\173o\003\008\186\153\208\030c\165\016*\133\210\011B\191\159\199\185\235\163\249\018+\144\133i(\0186\253\216\019#\239\026\131n@-\168i\028`j\224\239\219\146I\177\212@;6\201s\207\186<\207?\215V\234\232T9pr.\001\028\227[\005\220d\012\146\026t\001tA\211\193A\240\252z\133\152cRi\182RC}\017/4\174\003\148\237(\007l\245\229oNV\246\183\028\216_\174c\030\027\224I\168\182K\243\246J\173\017\191\031\172\228\179\200\225D\210\180s:\197l\251\004\164\209\012'#Lv\142O \160=\1913\194\010\002k\165R\137Xa41\140\147Y\244_\196NGc\210\169\148^S\173f\166\225%a\191\141\168n\205\188\158\009m{z\128\016:\159\022\167R\160\226\022\005\216\145O\1816{\165Y\161\\A\029\191\151Z\212v\136=\142\003\180\180\149\000\230\207\010\212hc\216\160.Wl#L\163\007\008m\200\224D\255\007\134|C\192i0t\255\025\239}\021\1841\159\144\183\239\255+\160\022\023`r\197\130\153\248o\1875\187+KC\165q-Z\027\145br\151\224\1374\216\195\183\149\154u\012H\212\197\025\014!9\246\139!|\199x\160c\146i\254$\251\134\251\173\030\237\180l\181S\142\241W8!\"\242\240\174\014\224\173w\193\031ic\206t?\146\023\008\163idL<kS\188\006gb\025\028\232S\158\137j\181\197\001x\166\029 O\151(\023\191\0249\002\030D\244\217\210\000z=\030\215\226\142\181\002\203E\187\217\152\223\134O\230b\171\190\000e\030\218s\179\216\181\140V\226=/\003~T\203\011\166\204\004\202`e\1928\220\001\207\189O\182E\164\005/\210\152a\228\137\019<)\174\008\216~\196X\141\246\164\201u\172\007\147&\027\240(\024S\165\169$\229\195\184\0226a\132\222\129\012\242M\177YN\240\244\167LQ\017;\209\243M\176H\164\013\190m\235mY\026*\181\163\139g\181\227\237Y\031!\176\158S\246\225m\133\227\129a\030?\224`\013O8\030\247\249^\007\166wGk\167\204\208N_\020\193\017\239*\023\152\1330\221\236\002\252\232L\229sK\201\244\147\181\0198\203\134$\018\214\180k\006\189\2368\140\164\241\155\236\139\144\194.\172\157\152o\147\148\244z\222b\029\241\\w\154\232\145\194!\165\221\181\196\016T\167\129g\015\141k\029Q\237`\178\218\026\165y\134\018\161\205kP&\205\241\247\202q\248\018\237)8\156\141>\005b\156'\240b\157\197\024X\250\022\024\135/\149sc\140\028\1407\148\198{s\141J\177\163]\173 ^\137l\156\131\003\004\170l\203W\00860\006\243\003D;\218{l\167\236u\1826\193\198\020\\p\007\2184\223\212#V\229\2490W\244\243h\168\150\185\134*\153\203:{\026Q;\178\1463\175\227\144\"\1416+Fy\030\229MX[\015\188\184\169m\164z\206\225\216{\252}\173B\160\028#\162\223\150)hc\250\209S`?/\013\176\131E\010[\220\231\176\137~\010\148\196g\208Z}\130\234!\138>\155\2393YA[f\128\249nJS\215\251Vq@\176\134\197m\142Wj\197?\242(\007\252\255[\\NV\153+\003A\022\029\160q\223\128\200\178gqf\216$\236\0225`\255\165\224\239y\138\223\174\"\251{\145\230\214HM\190\016\236\0165\144\172\185V\217\160\177\030\165\012\006\184\148\007\173}\192v\241\003\130\231T\011A\214)-\255\165\227=\135X(\134R+f@\183\011\1319\129\162\153\006*\005\196\011.-3\174\141\214\218!\174\005\131o\011odK*-\002\188\251\175d\244\209\142\197\028\011\243\138)\171{r\223\157\224kY\0127\209\227)\181\227p\179`\022K\183\179\020B1\162\008\169\181`\2494l\031\189k\130\168\179_\022\205\029\135\2465\"\129:\168\210\0058nX\143\238H\017\225\147\025\027n\182\234ba8E9\006\023\167\208k\180\"\162\237k\132p.S\196\174O\163\232%Np\210\152\234<\004&\162\143+@\011\1649\229\250*\199\251^\018\230\156\128\233\010\005\190v\013\009m_=\183\146s\222\214\241\164g\172m_\143\224\201\127V\128f9L\010!\018\030\135z\006\149W'\179\1867\001\129B\241\174\017y\251\216#n\152\168M\236\007]\175\181\2258\250RP&\135\208$\204hJ\253+g\216\228~%&LQ\235\013\199\024\140U\218\134\186\011zU{l\160\210\222\1845?g\157\152)QQv\177;\154\133\137O\027\166\255\223\226\208\134\031\175\016\027\173B\139(\016+\235h#\008\011V\011F\229\142\1285\244\003Rv\130\019\021\139\244\027\228\240\241mWo\200\152\211\219#L;JA\137\172\141\224bx\163b\151;\2143~\145\140\166t\204\143;\021\252\176\218\007\209\163\250Or`\172g(v~\011ll\255f\202\164\171\252p\015G\165vb^\172\177\135`\011d\007\229\004\018,k\028!\159Z\001k\237J\019\009\250\229\179\181uq\132\169\170\133\169cE\175\230-\018\152\241k\133\230\2488\173\192E\210d\030Vh\142\243\144(\196\219_\022nV\235A\196\202\156\180\231\029\014\169*\178;\206\246h\167\191u\196S\143\215\008!\179]uL\242\183\027\010\199\203P;M\017\187\163c\003\"|L]\135\009\013\245>E\012\254\026\010\130\168\166g\247\207\218M\010\135\212p\165\185\169\159\016TU\180s\253\20037\165p\213\006\223\012\246\008Dv\184\238$\230\157m\223\031\021\243cYF^\004iVh/\198a\167\148\028\024r\172__Gv\196\136\172Q\216d\2148VM\158,S\148\222\189\167\005\131u'\135C$\026\\\019\026\226\166\128'\217\251>\"Y\131\141\169\222\021\024\214\1571\168\166\236b>\227\127\213YyXI\131\219Yc+\131-o{A\2043\148g\223\188m\237<\010M\233n\135Si\140\146f\247\136$6\151fh\167\206\196\225\216J\205\246\173\248\176\127\239.\198c\151\245\017\012\016\135\2272\023\218<\174\030\244F\029\237\133\020\143\167\148\244\026*\158\219\194\010\017ER\153\235\145\144\196\151Rp\133H|R\160l\\\179<\017\\\229\010ha\127\223\007\014R\013/\236\230XX\014LK`.\237\162\228O\137=gH5\017<\215]\169\225\143^\251\028\132\136\023R@D9MhS\018\195\170\2172]E\003\196\224\247^\208\150g*<\153\245\177\159\2176Z\175z\019b\218\007\227\239p\178\203`\158X\138\191\151\224\217\019,\211a\2192\022\204{\011\135\160A\008|\171\180)OF\166\031c\171\186\201\023\144@\244xB\129\150`X\214\029\148\010pR\000\221\207\164P\193\205\211xF\174\218b\241\221--O\170\195\211*\183\185\221*\140\246I\243\024\159\001[\166-?\142k\177\188\199\129\014?\196\2538\148\222\248\220\201\194\012)cU\150\253\2445\222\205\240\206CA\175\229p\244\030\128\157\220\155\001\161\200\003<\225\189\236\019i$S\008\002F\152\021\193\197\026\224\235@#\220K8\212\178'J\170K\128\151\254l\161\168l\238[X\232\187\169J\254\158\192\137\17156Zz\246,\022\168\213Y[\190\020foK\004h\010o_9 z\161'\158\1810\140\022\184\023h\027\218\030Lq\023\132\205\242\000\129\169\005\227\142\021Y\230\007d\196\251\242\231}\224\144\248\196a\2391\002\227\"{\174\0224\020\013\1584\1700V\251R\159\163G\169\233\250\180\249\003I@\158\161\152\168\253\029\009j\250)W\252g$s+\131NjH\208G\030\\g\011i\226\193D\221\009;\011\222\145\236\130\224\133\157i\178uU\010\131i\164UU+\237\200Y\161\160ee\210\161\147=\139\178\173\2519\135v\186\029l\230\190q|\153\224`!NX3\159\2559\128\255\230\003\177\17634\2197\148&\189\249H\133\168\225\185\027\0296\251'\131m\221\024\200\247\002W\255\175\001\149\024+0\140\026\016\250g\000)/\130\1660\023v@S\022`\245ZB\137#\236\234\185\151B\219\251\187@\243\168\248\178=\198Lq;<\229k\028@\254\136#v\128\213\235Bv,N\171VC\204thH\018\013a\208/\005\134\239\237\019\176\216\148\132SOS\199\023\004\223)\"\128\"\235\240\189\183\133\214S\029\232\144\026D\204m'\2348\133\221\241+:\138\196\183%\190Zh\192\205\144g3\022\233\251\216\193\182\194&\133\006(]\0272m\020\150\169@D\028\023\130n\161\223\132\208k:\178\171iL9C\029\130\164\151\194\148Q\162\177\168\166]DY!\196\239A\242\233\144E%\"\165J\187\171\026oi\170\192\185\158 sTx\240\210l\174\219R\218P\255\016\192\028\229\020\000w\164LV\240\154'~\1591a\231`\187\211\009\219\233H\177\197zI\129\211K#JY\177\197\190\140V\189\154\140,7\247clo\170 \134X\251\027S\215\030\168\231\189\000\135MTI\226\021\212s\188\194H\255\147\020\175\236\179J[\253\209\210I\226\233\031\031\167s\162\167\143l\254x\026\233\020\175s\228\225M\011\229\180\019\238\186\016\129@}>\017P\176y\235\145^&\232\230F\165C\170\175\003\223y\137\134N6\249v\\\139\2169'\203\004\"\218r\177E\226(e\206:Ie\002vbg  \200\1838\024$\192\158B\160fb\133\029I\137\010\236D\025]\193\164/U\152\196\227v\178S\1864\129( ~\216\213\193\019(\142\187\164\205y\169\200\177\024\003B\209-\203\024N\237\152LGY\204\015l\1436\244\247\019\194\004\159\027\146\002N\185\008\174\165\025\241\202\203\129\218i\129&\236\187\010\251\218\"\202\145[\164\236T\026<\229\139f\219\238\217\174\250\182\211.>\180\139\228Oi\028\134h\005\002\253f\0259\128\134\211d\142\0024Um\162\156_+\148\150\197f\027\2370\175\\\019\192\175\011D\1501\205\152\031\031\144\001+ta)Q\132Y'\165\185k6\241l\181P\028|\166\130\155\235`\217\003lp\149\228\235\148L\213_\017\154V'1\134\167m5\"\191j\171@\013@+\224\014\135\179B\227\161}^\140o\201a\"\224\172\228%\210\178\181)\010'\008\193\243\024C\\d\134vG\134\169\213\129y;{(\132\218\133)\016\156v\202\232\160i\142<\171}\148\204=BD\208\212(\017!Y\138A\013\217\011\217isJ\224\174.\134\022\\MN\221I\129\244\210.\180\231f\161)\136\207\222\242\229\237\013\152\247Z\147\223\002\248P\150U\176\232ie\204b\200\000m\000\197s\014\135\212\141J\135\212\137u\"&A\220\153\149\008\213\000\149\221^\029\224\172Y\028`\183\141\020I\159\205vc\127\234\211%\245I*\2368\222\226\162\144\149\139\146P7\166cO>R\192<f\210\2177q\000\248\221bbG8\206\219q\209aL\198Q\207\210\232n#\164^\244h\167\031\019\248\191\224HZ\174\017\138\1438\182\160W)\153\219\230\192\221\133l\251\165z\192\164jH\131i+\250\211\134\226\195\203!)\222\216n\027\215bY#\133\185`\1642\188x!\182\186\171\020\182\204GR\022\191}3x(+\200F#|_\007\162B;\247\203\001r(\018\201\148nW\218\236\175u\216\236\199+\230\198j\178#W\201U\233\164\000\227\183\196{\206\016+\142\211\161\019\215:\161\182\017g\242\148\003M\007\145\227\153\1438\158\159&\243\253!G\184\164\028y\178\\d\128\223\222z\238\029\249!k(\219\209V\212\158Ft.\248\000\192\172\222\131\183\2493\008\209g\009~1Di\255:\133\015\229\163-\219\222\176\221N\198YA_B\216\025\239\232\157\022hn\207\006\242xd\191\192\202\2211\237\008^\250\255\144\140\160\143!\194$\145\182\173\190\\:I\172\224Oy\150\2072\219\147\234\237I\026qI\155CSD\252\196\1368\2189%b\137\237\227\165\012\147\129\021N\131]\144\195\184\022Si\022\2097a\174\152\007s\206\020\248\014\246\130\211\236s\133\029\249-\2350\2030\169\149\196n\162\218\017\180\242\130\194$\017\009\173:\203\132g\235|R\233W(\197\223e\214*\165\1651\020\199\031\173\022s\245\183Y\227@|\219[\226}1o\1569`\233\185O\156\137\230\0096t\165\231@7\215\001f\015\"k\140\215\179J\152\188\"\009\213\229\202C\211J\142\179\143Va\133o)\222kS\177\021\144<e\181\231\1447i\015\182\239\127\133=\153\244\254\225\142\193\230\131\226::\207\152\169\027\000\208\012\144\177\162H\244\253\154bu\\JZS\149\231\244\218\181\1764\206\176\175\180KN\228\176\207\140\195\247\230\147\237\211u&\2508M\152\161\195!\213\216\1477\148\023\213\198bb\028.\014\248\139\210\014\153t,\022F\024\015\227\163\209]\001\02860B\185u=F\145\148\188\017\242Gl)\142B>\198\179c[\027\247\030\215b\14158\215\131\210\"\005\161\129\127 \204^\174\185\024\211\217U\159*\180\226\171\149\246\221%p\224}\2288\241\160\236pP\207\178\241\244\224\243\230\158S\0068p\160\157\224\155\014i\202\131h\247\127\166\206?\001\153\152\174\192\216M#\176\247\165\132\127[\012c\247\"\024\171\205\231\133h\1960\0076q/0\229\023\001\170\189\025\228\145\172n;\206Mg{WGxt\023*\152\223B\194zs\208\129L|b\012\247\208&\202$\224\158%\175{\027 \020,J\161#\202\193(F+i\238H\214|\1336\195\020\141_\007d\235\239\136\186\014D9(\174\013\031,8Nf\024\175\132\023]\012\\\226\010\143vz\171KXP\191\158\193\179_\227x\236EH\210l\147./\005]w\016\139\252V\192\150~\011>ZD\229\027\236\022\204d}4E\139l\142\164*\239(\004\204j\236\022\134Q\214\161b\218\130Eu\025\219\242\011\224\007y\202\236\018h;\227\144XgO\226\011[:\131V\007\131\158\005!\220Z\250r\234\018\029\250\"7\131\029\235E\024\239o\224\240[\008a5S\154g\028\253\218\017\010KZ\132Z\013`\129}a\1794\202\1962A#[\231\215\160\215\169\158h\185\181\246f\180\1615\022\137\185\142\250\151\161\254\203h.5\162\252\206\031\2257\011\209\255\191Y\217\1326\173F\128@\209\145\228\137\229\024\243\234\"\244\197\236d\174\204\\ \233\133f\229=\002\169\217\030\132\154\254$b\144\007\129\240E\001\238oKa\154;A\160\180\161\207\173\237j/\180'\006\243\031\133LQ#p\220\236\227\168\247~\024\137\207\132\224h\226:s\221\021s/L\000\219AP\014\006\145\030@\255n\005Qz[m7MP;\226\217;\003\228\223F\2129]\177\157\254/lM;\003\159\248T\192\233\163?F\\w\218yYl\003\029\005z\154I\251SJ\248\016)\226\155[A\203O\213N\193d\237\178r!`\172\218b\130\180&\254`>\2176\229\217m\000\234\230\231Zc\018\219\2555M\209\206\011\164\249u@\190\207a\160\253=\024\155\171`\242jo'\164|>\131\191\170(0`+\152[\236\130\214\017\237nFf\008\159\003'\002?Z!{\129G\000\241\255?\195<\170\182s\142J+\186\183\178\194T\2117<\215\031|p\027vh\231\196\181\248g\150\025\173\209\2236\014:\253\157F\190\012]\142\132AVk\220\026\227\209\023~\140.\008\184(J\005\138\250\208\018\237a>\177\178\1695\0027\210\242*\239\232\232K\027\193\131\141T'tj\019\132hO\253\204J<\146&\1804u\251\182\212\162O\197\128\247W\249\206\138J\017\180\150\248\173\235q\240X\217\007\2232\026\015\029\141]\009:#R\134\008?\134\176\220\185\158\163\161G\135\156\002\187>\174\012A^\224\016g%oUkyK\195_\196\023\023\173gz]\223\144t\208\204M\237\252\1651\184@\025p0\136\237\205\010z\0216\219X/\018X\156I\201~\174\150B\151m\150\190\162\1723\171\222\170J\007/\180_\202\247Uq\161\024\254\197\142\163T\\\198\237\178\242x^6\236\159\199\233\227|x^\225\001]\163\140\005\255\006[\212\129\030\219\233rN2\163\024\171`\254\208\240\149\"?\173\173\159i]\221P\188\149\198\015(\141\028yz5\244\138\180\244\138k\163\177\182m\168\241r\009M1^u\022\029\234\175\171>\153+\163\020\024\220Q\160v\168hU\159q\208\240\235f\249\245\143\209\146\176\189\156\029\024\009\019)\207\025\127\152\182\152\135\005FW\133\000\200m\018\156\247=IP\030\222\208\218\233\247\128/\138\142-\127C\208\139\0294\1895\142\208\141`,\166*\028R\011\201\150\158\011\174|\242\172\019}V\211\000\129\005v5\159\000\135\018g\232z\167!\206\027\0230\184\027%\148.\195>{\240\247a\"o$\011msO\194\241P\252\183}\199\192\141yQ\019\249\129\023(\188\231Sr\174\201/\233\176\218\131\210\147\149*H\152]\022\207\141\129\230[\016\014\131\211\002b\156}xb\227\132\186\192\129\227[-\146-\175\246\194F\242+m\161=O`c\131\233E\011\236*\1537a#\239\251QJ\232\215}\249\174'\191\\B\181\175\008\183,\185B\012E\152aI\2242?\165\237wU\010\198shJn\130rZ=\018g\135\012R\157\233\221\187\166\132\138\242\223G\229\002\181\"\190\024!\023N\031\189\028\248\2397(\152\165z#\239w\181\008\230Y\153\130\003\183\209]\231\231\0025\191\210V\229}\017\178\185:0\001\246\187\128\168m\157\133\190\224\208N:\139^\155\151v9b\212\251\197u\207\153j\140C\222NB\194\153\019mAn\202\163sAZ/\161\218\223uJ\133\002';\025\161\165\197\239\139\208!\158zH\025p\208%\023\168\249\149\230\029-\144`\029\002\172\233T\128\142?D\132\199,\000\148\159\001F\182\019E\253\020\020\208\149\"9\195\142\004\206\242EL\2169\168g6\132\244+\176\239\158f\193\235\245\129\175\229T\174\151Pm\132\236e\006w\250\027,\136\031\"B\201\242\133\201\163\250\171\228~\0090\174\133J\233\181\017\244\215\224G\031M\202\221\224\193Q\008\185\029\133r\031r\2306\205\249+\191\1780\138\018^R\128s\1691&U\181#Z%\020?Yt\188\163H\2454vm\013\009JTH\195W\166\149\156\186\245\230\139\130\131\022\141D)h\233\149_\027\254\250\127T3\204\141)\232\174A\000\000\000\000IEND\174B`\130"
    local _ng_png_xmas = "\137PNG\013\010\026\010\000\000\000\013IHDR\000\000\001T\000\000\000@\008\006\000\000\000E\162\143\140\000\000\000\009pHYs\000\000\003\232\000\000\003\232\001\181{Rk\000\000 \000IDATx\218\237\221\011\208nWY\031p\176\128\014\029\024q\152 \195%\002\010\149\017\202\128L\203M\129\130\005\004\134\152H\149K\"D\202\253r B\133F\135;\130\025\134J\161\194\0002\180\208$C\029\161 \133\206)Uh\017QH\003\003\129\1361\136'\145\128G(\164pr\206\219\253[\223\251\127\207\243\173\179\246\251}\231\156$\230\132\247\155yf\239o\191{\175\189\214s\249\175g=\235Yk\223\224\145O\223s\131k\139\030\244\139\191~\195\231\238\249\1837r\204\181\231<{\207\201\167?\237%\015\189\223/\191\252\180{=\226\005/\012\249\223\245W\190\245\015\239\141\214\149wm\182aC\027\218\208\134\230\232Z{Q\005R\231\000\243\174\015\222\243\145\219\223\229\148\131\232\030\247\127\230\226a\143{\217\226A\015\127\230\193\\C\183\250'O:\2287\247>\224\009\175|\231S_u\222\243\001- \014\168\206\129\245\1346\180\161\013]\175\000\181z\145\231\127\242K\183\228}\254\232O>\2383@\242\201O\127\197U\231\189\245\003\139\143\253\159\203\014}\238\175\191\187\248\139\203\015,\190\244W\223:t\193\023\254\246\208\007?zQ\163\223~\235\031\029z\242Yo?\004l\239x\143']\021\160u\014d\127\238\201\175y.p\221\000\235\1346\180\161\2355\160\214\2258\224\187\203}\158u\005 |\197\203\222\185\000\154_\187r\209\000\244\162?\190lq\225k\246.\254\236W\222\213\142\159~\207E\011\215r\221\255\238\251\227O\\r\240-\255\249\147\135<\255\236\151\156{\000(\243`\149y\175\135<\251\188\231\159s\254i@{\019\014\216\208\1346t\189\002\212x\136\000\206P\029\232\241H\001\233\229\251\015.\128#\176\252\224C\127g\241?\239\246\140\197\255\186\221)\013P/\248\217\023\183\255\029\253\143\220\131\220\031\002\182@6^\236\189\030\250\146\003\192\149\247+\156\016`\005\170\027`\221\208\1346t\194\002*0}\2013\159ts\177\206x\165<KCz\222f@\244\220\155\221w\241\166\155\222sE@\021\144:~\228\022?\219\200y\165\010\180\202\170\000\251\031\223w\225!\160\237}wy\224Y\023\240X7a\128\013mhC',\160\198\027|\234\211\246\188\205\144\028\184\241F\001^\245F\001\232\203\127\232n\139=7\185\243\226\140\027\223\161\029\001l\1924 \235\026\138\215\154\208@<\217\144\178\227\181z\159\152\171X\171P@\178\004\000\234\006T7\180\161\013\157\016\128\0260\005`<S\128j\194)^\233y'?v\229\149\006L\209)7>y\005\168\2457G\255\007L\003\162\213\131\013\160\250\205;>\242\252\1436\207Uh\129W\028P\023\195\173\030t\188\214M8`C\027\218\208u\014P\215\129i@/\128\025 \229\153>\248\031\221\166Q\1923\215\145k\253\208?\231\142\202\011\168\006p\019\014\200d\022oU\024\224\022w|\\K\189\026\229\180n<\215\013mhC\215\025@\173`jr\168\014\243\227QV0\229\145\"@z\183\0318\169\157\199+u\0300\013`\206Q\013\007\228=\136'\1560\000\143U=~\227\013\031^\220\236\199N]\000{\147d\183=\229\181\231;\138\243n\178\0026\180\161\013]\167<T\179\234\143\248\2137\252o3\237f\222\235\228S\192\015HV\175\020\152\162\196P\003\1665vZ\169N`U\002\160\232u\183yL{\135\227\127\184\231\217\171c\128U\186\213\015\222\250Q\135x\171\247=\237\156C\234z\242=\158\213<\215\154\021\176Q\140k\1512B\216\1376\188\218\208\247\005\160\002\163'<\239\013\255\013PIa\226\017f\232\029@\173\222i\128\244Got\203\006\172\025\226\251\189\130i\226\1695\222Z\195\005\245\255g\253\212\153\139\199\221\233_,\246\220\226\129\011\139\005B\192\2211y\173\226\170\200uY\001\234\140\238\243\152\179/{\234\175>\227\244\141R\252\195\128\233\209\164\226mhC\215K@\141\130?\241\223\188\227]<=\201\246f\217\147;\202k\140\023Y\189S@\1382\220w=\222e?aU\001\020\213p\001r\0140MB\133\190{h\177\216\255\157C\139o\030X,\190\241\205\171\022\022\016\228\252;\255\239\208\162\254\174\003@b\190\150\189\214T\171\141\130\\{\158i]\158L\006\137u\235\172\235b\141\141\\6t\189\004\212Uz\212\180\182\030\152>\236\137\175?\240\177\139\190\211&\1312\027\223O2\197;\013\160\006\016y\149\0218\003\154y.\228~^h\245@\197j\001\227\215\254\254\224\226\235\223\218\002I\231\192\243\155\223\222:\134\254\230\235\007\218o\200\226\002\228~\000\203c\213\014\160\250\148\127\253\220{l@u\207\181\178\138N\012\219\232F\184H\23802Z\200y\200\239\155\206nC\199\235\252\213\142\251\154\15279.c\160\224\255\2361\1758\148\025}qJ\222if\225\227\149V\1752`z\239\155\220\241\008\208\236=\207\026gu\191a\189\247\2408\129`\008p\254\221\255\221\002J\160\185o\255\022\184\134\252\230\030\191Y\\\240\151W\028\\\252\213\215\015.\178\127\128\251y\172&\174\128jR\1726\241\212kV\193\127\229\201\207>\251\023\159\245\250K\196\179\211)?\252)\239X\160G?\231\220E\206O{\218\155\015\254\228\207\188\240\144\243\154S\188\225\227\134\142vO\145\216\244\232\252\234X\000t\204HoC\146'\158\245\206\2073\132\186\140\148w\218OBUp\204P?\160\217\015\225+\241FM$!\222\168pB\027\190\127\251\22462\140\015\197+\005\146\127\253\141-\224D\206\003\168\128\244\207/\221:\002\215\128\170\216jv\183\218\024\2385\171\220\244\199\226\143\199\191\224\221\135nv\199g4\222/\022[\161\153J:L2\127\209\155\254dq\231\007\255\246Bxi\211\217m\232h\029@+7\003\156FE\254G\230MF\186t\172v\127\\qS\224\195\1713\217\147\217\244\186t\180\002j\029\234\2436C\241>s\158\255\031p\235_jKI\025\021\239\145a\0050y\156@3\222g\139\135\022\128\245?o\021\136\198\0275\188\007\154\001X`\250\169/_\185\248\236\190\173\255/\186\252\224\226+\223Z\180w\222\233~\191\1770\012\221\000\2345\007\168\148\250\201/y\251o\241N\159\249[\127\212@\179v\140\1455z\227\231\014-N}\195e-3#\195\254\019\021P7q\224k\127\152\223\128s\010M\210\183G>\225E\255\238\180'\2389\224\136\228\168\231\\\026\165{\142\199\153:\166\202y\233]\031\250\210\005O\206$\144\161\254n\001u\004\166<Q\191i\028o4\179\240@\144WY\19321P\004LCm\242i\025\027\173qR\160\186o\255\225\152\169\243x\169b\190\2009\250\210\254\197\226\191~\242\178\133\225\165|\218\019\221x\175\235Jn\132s\2553\222\177x\235\005\007W\000\218\131\170\206\238\140\247\030X\252\248#\223\179\184\239c\223\1888\145dR\227t}\010X\188\165\141n]\243\186\006\175\132\139\140\166\217\246\237\255\249Y\237\008\195\156s\160\028QBO\199\170gG]9\232-\166\245C'\159\222\188\185\186\172\020%\185\190\207;\005\152w\250\193\195`\234<\255\003V\147A\031\190\240;\205K\004\130\001\201P@\178\198H\221\227\152\223\246\237\223N\202\225y&V\154\248i\134\252\192\148\151\138\252\255\233\175n\129-\134\254\227\1598s\227\165^\131`\026%\127\2403\222\183\248\216%\007W\177\240\010\166\254\232\196O=r\239\226V?}v\147KR\219\174\235@\212\235L\141\209]\157C\204\013\173\231?^'4\153,$N\160\185\152\158\\\151\241SCKG+\151\163\138C\180\184\233r\168\207\131\003\166\20155\163_\151\133\250?`\0104\003\168s\004\156\013\251\000&\000\173\147L\188\148\028Q\1922\222g\254\015h\002\200\010\154+\154\012\151\129\250\221\255\206\223\247\169o6 \205\239\188T\204\141\151\186\137\165^\253JN\143(7\197\253W\175\253t\011\209\244\158i\243X\167p\207\153\231|e\241\195\183\127\241\226\182\015|\197\194\176\237\186\014\166\213\011\205\231{x;\226\197\206u$:\234\\\239\247\240\221\232\201\213\159E\"Td\146\243\252\207o\133\014\253\213I\237\144\191\247~\238@\235\228M\150\234\248\143V.G\135\244\203|S\171\141\222\253\230\207\182\213Gu\141~\150\132&\151\180\159\140\234A\212\016_\012\246u\231~\174\129\028`\204\140|\134\251\1534\010\245\195\246L,%&\010 \223\243\177ol\1637~\224\242\021\189\244?]\1868\231\189_m\231\142\254\127\219\127\255\219\021\184\006T3\227O\249#\156\239g\133?\222\216_\158m\177\211I\238F9\183\190\2479\141\247m2\170x\167\206\253\145\197\189\030\243\251\011\163\161;<\234\229_\001J\199\162\228W\151\151y4\004\252y\212Y\141\135~d\178\021\244\195\247~\222\161\156\027f\154\152K\199\189\009\001\\\189\128*\147DX\233\225\207\252\200\226\247>}`[l~4\185\253\244s.l\147\159-\222Z\202\217\173\254\031U\138\020\143\013\152\002\027`Z\147\247\179\246\190&\230\003\212x\167=\025\226\243Jy\134\241.\129\"\015\020@f\216oH\031\000\205uG\224\025\016\2041\224\009$\127\237-\127\211\1429Gg\190\253\239\182\142\147\215\131\218=\239\253z;\006`\149\161<\006\207\024\174\235)T}\156\238\234\002\196u\203>\143\005\\\235p_'u\247G\158\179\184\231c\222\214\228=\154\140\2261\144\203-\239\252\170\006<w\250\133W\127\\~\240:9\\\019KV\143\166\188\234\021%f\199V\204\009d\001IO>\239#\150\199Y\153+\1277Krwz\246X:\205\221\182}T\143\154\138t42\024\001\216\232\188\127G\213\139\220+<\164\243\166g\247?\253\195\205\174\251\206\187\146p\227\003\158x^\003T\019T\253\183\240v\163\003\1876\004\137\2137>\233\212\0064\134\250&\161*\152f\217h\221\227\180z\167\1494R\227\128db\162\213\227L\026S\242Hy\165@4\241PCy\000\026\138\167\217\192\241\223\127\177\013#\2454\\\247[\221\253\215\022\020V/\133\177\024\022:\237\133\159X\145\251\003\194\031\190\248`\139\183\136\163\214X\202N\010\213\199\201\250\201\136\171\179\247\157\003\208\254\253\163|\187\190~\235\190L[G(}\155F\231s\134T\001\181\237\2490\201E*\212\200;u\252\236\021\139\022;\189\201\143\156\209>s\243\243\167<\229\162x\167\1636\236\212\153\236\166C\236\191K6\199\227\209o\171\133.\147\017\155E\214a${a\221\031]k\1868\217U\221\168g\244q\203\157\190$<\146\253\156\220{\254\141&\206v\243\174\221\214u\196\179^\183\250\021s;\189o\157\238g\147{\157\183p\145\145\014\236\024M~\230\127\161?`\234\254'\156\254\244\247'\213\170\207[=f@M\001\1884;5\153\2137\212\207\166'\001\212\236]\218\131\233\200;\229\153\254\238\251/n\160X\135\242\001\211P\031\031M<\180\002\232\185\159\252v\243,\003\162\233]\016\133v\188\225M\031\184\184\225\141\2391\164\027\221\242A\013p\245^\232\140\151}r\241\172\183_\188x\211\167\014.\158r\246\127Y\000T\177\148\145\162\239\182\199\154\251\198\214\241~9\182\214A\012\206\008b]\249\235f\148\231\192C\185\025\138\026n\027>%\006\154\213d\206\2350|T\191^\151\204\214\027\238\147g&\163\162\212\241N\201\152wjD\228\1796\187Q\230\196-\213\2051\245\175@\188\027 u\174\140'\157\249\236O{\222\181\186\004v\206;\243\012~\240nt\222\2079\247\242\166\187I\245K;\235D+\221uo?\001Z\235\018\025gR8\019sU\014\1429\175\237L\190e\239\253\141\244j\206\211\027\181\189v\144\137\003'&\188\138\027Oa\015\215\2512\231@8\159\148\239\219\227\029\249\202\177\223S\031\186T\223\215op\228\249\251=\2545_\184\249\157\2474\231\138s67\228\247\007[\220{\210\003_x\165\178\200?\177\239v\190\204YU\151\185\142|W\019\008\020:q\211\128i\150\151\026\230\2155\2475I\191\002\170\221\243\129\169x\169\212\164\000g&\144\128j\157y\207\239\185\150x( \005|<JD\025\245(\001R\198*\000\253\216_\255p\003\213\000\234\013nz\159\197\141nq\191mt\147\147~\174\025\172\180\009`\012T\133\005^\245\161\191_\165Q\140\134\252\189\178G\233ze\202\255~\027y3\199\186\230]\185<g\134kY\166P\012\162<\174G\177\157\171\191ol1X\255\171W\174\165~\181n\234\234\030^\164%\160\202\189\253\195\206\222oE\156\242\197\1502\177\162<\029\142se:\230\247\212c\180\024D'F>\1283K\132\147?\236h\232E\022FD:r\245H\157\029\181\187\242X\157\189O\157\197-\019\1794\177\168\222Y\182:\002\148\202\219\2000e\133\175H9\234\225zr\021\171\247\146N'\207\210E#\158u\030Q\134\152\248\225\185\128E\159U\019>\011{D&Y\162\203\208=\0239\168\127d\128?\185\158<L\199\156\135\135\2459\231\209\001\178\138\030 \245\208\169\006\208\243,\158\171\147\145 [2\162H:\018\025D/\003\176}x$rl\245\158F\175)W\221[=\166gSG\215\194\131\164;E\214\222\147\207\204\215\248\169\133#0c\014L\233\160?\142\158x=@\245\142|\0044\228]\174\171C\213\237\170O;\002*%\161\212\134$\226\16655*\233Q\253\134\2095\2154`\250\188\215|\176U\184M\252,g\221\001\167a\1888Z\205\013ML4\244\155\191\247\133F\1924 \138(-\166:\250?Cw\247\242pn\243\240\183\028\218\006\168\147G\010D\003\166\217iJ\175dH\224yF\128\249\174SZ\202C0sC\021\010O\216\024M\1681\230\0002C\164p\0203Fx4K\220\170\231@\136\222\213@n*\155\002\155\1934\169\225\029\174Q\030\245@\012U](\131\137\016\188j\010?\165 \2297\207\007 (n\202\241\155\247(\027e\187C\241\204V\246T\134\142,\237\012\229\029(e\007L\025?\005\247\172\206\177\007T^\156k~\227\157\146\023\249e\203Ezh\212\160\238\153\216\009\216y\183\235\225\135\144\013j\239\155\174\251]\251F\027\173\240d\212\147\161\224\169\250\165\254\2022Z\009\015b\196\222\027\195\"\027mc#\158W/\161\010z8\138\217\197\011\167\255t\239\007n\254\232\214\158\228@6\240\017\255\155\234\020y \014B\228\161\205ub+\178\209Vr\137\140C\234\221\218V\174\245\164.\202\210N\199\022\187^\242\161\201|zG\171\223\004\180\192+\250\230\0301c|b\231\226\198!um\239]\002\146\231\002FY)\231z\228\169\188\190^\174E\223\221\019>\136A\139O{'\222\135\031\222\209:\247\009\156a\003\144\132\007x_G\010\021P\201C\136\230\1347\255\151[\029\249\244N<\214\166\180%\241\238\212\167\215\167\181\128\154\030\228^\143x\193\011)2\229\228\157\218\021*\223~\202f\206=\160&a\223L>@\245}'\0132\163\203X\002\170\188\207\128i&\157(Y\157\153\015\136\"\128\023\225$\014j\246.@\154w([\250\131ae\0005^)`u\141\129\166g\203\004I\202\162\140\148\220\204r\235\221'\193W\158d\152C\177\002\\\0172\225F\208\132\128o\004\147X\174gF_\013X\219\169M\198\021O\160\129\198\228\133+_N]\150gR\022\255\187\174]7\189\245S[*Z\182)<\127\239\151\219\177\146\186Q@J\1474&\229;\183\156\216\144t\181_\194\244\030yz~\163P\218(\189L\185#\242\187z\000\180\182\001\202\020\147\162\244\020\145\220\148\221+vV\189\145\001\254\219\168\2203\218M\153Q\1282D\023\128\172s\245\201\170\186\252\225K\1901\166>:\182:|m\029\201$\147&\163I\238F7xSy\1554\027e\135\199@\006\031t\164<\230\024\180r\212\133.\168O\159_[\195\027t\029\239\211\182L\132\002'\207\199a\160S\202\138\225\215\186\248M=\028#k\142\011\202V\149\228\161<\178X7A\134\180\139\238\184\031\223\216g\2302\188\003\232\170\019\219r\143\247\177\221\154zT\249\239\220<\137\186i\163\231\217L[\1494\253\031\192\238\235\220\2153\009\249\238\201^\030\245\207\255\244S\153\000\212\253\202\005\212\222Y;\240\128j]\020D\214\248N\239\148Qu\169\218\128\182hs\190\178\220\235\211\174\000\149\135p\214\003\222p(\1556\215\156S\195~\215\234\172>@\013\152r\155M>\000\186Pf\210\179\158\222\242O\158*r\221=mv~\138/\241\022\013\015\129\017\175\0188\002/F\2317\247\001^ \029\143\023\147\196W\227\229\000R\207\233\024\024\167\250\016L\234\225\185L\1449'L\202\029\192ep\188\133\012\011c\128~w\031e\153\155| \008\245i\159bY*\016E\004\2005\232=\023`\231=y_\134S\234M\176)\1877R\127\020Ko\155\216\208\220\223\155?\254\205\230\205\196k\164P\218_\193\168\002^\148X\216\1341\175+\251O\167l(r\003\254:\003\0195x\207\248=\239\175\174v\203\214\138\228\145\142P\135\148z|w\2406\241u\229\003\140\240\163\223a,^/Jg\128\159\025\1786\016[vRBQ\149\183\213\131\137\017\134\199\142m\239\135\165\247\007\136\241\146N\245\178\153\027j\166\172\180\205D\156\142\157~\007\220\217G-/\237\170\242\160\019\156\136u\127\244\193\252\192\186?\229\1395\146O\221x(\029+\187\225\189\209E\188\202\251\235\030\026u%cv}\171\157\\vu\003F\000\015\207^\176\247\192P\190\213\1348Li\227\232]\209\031\127\000X=\001+\199\137>\209\171\010\168\189\222\177\127:\000,\211\166\164nV\218\183\220\161\206o\193\136:q\189\163w\228\171\161\128\1401\000T[\237e\223\210\172\142\170+\162\002\166\008\1441\210\012\193\009>\128\026\0155C\252$\2217\175t\154\173'|\019M\140]\165\213\001@+3@\154\252QJ\151\173\2494\0203\252\174\167m\030\233\228\198k|\243^\167\247\152\205\003\226\241\138/_f\020\244J\174\151\138\1939&\174\196\128\244P\148c\164T=U\229\143\017\226\011A\140\226z5\168\014\132\181\159\145\245\01057|Q\023J\\\149\167\175\019\197\192_^\021\229S\159\244\252\181\222\189\007\025\030\165\204^9\243\0289Z.\218:\191\009L\013\191x\024\188.r\143\161fO\134\230\177\030\2162\028\195eu\002\148\241pb@9\006|\025v\192yT\231\188\1991\000\204k\137\199\207{\001\252\226\153;\241\182\007X\127\012\144\135\172\179\2146u\170\239\028\2410\158x]2\173=\244\019\144\222\248v\191\212<\215x\200\235\228\129b\252\149G\149x\153\128\026 \134\159\021\136RW\250\1490E\150p\231\029\158\163#t\159\221\248\171\239\235u`nYx\203/\158\236\138\012\240LX\206\228\157\251\002ZY&\158\178\019\014T\135\180\179\150_\223\225y\127:c\222&gP\2199ZUv\219\188\211oo\141\140\213\203\179\169G\221\2303\019\228\001Y:\203\169Hx-a\140\029\001\149Q\171\020\163\230\165\214\189K\235\230\209}\018\127b\167\148\149 \227I\162\012\251)\159\243\012\213\1477\010P\245\148\153\169O\138\019cP\143\012\235\147\183Z\153\031\247\029\232\134\161z\\ \138\169\241DG\138\215/s\205j\029\245g4\025\186\243\028\"\184\157\148\189n\230\018\133\002\020\012'\009\221<\213~6\2200?K\230(q\192td\236UA\250\025\229Q\189\180\011/\196\141\241\008\176\228z\223\150Z\238\174i\009\140V8\241f\000\170\014\136\199\208<\231e\015O)\195o\000\003ho\247\211o_\133d(\185:\245F\155\250d\133U\012\127\142\031Y(\194 u\234@\180yI\203\201\177l\204\210\243vTN\229q\228\201#\194Gr\162\147#\195]G\233L\232\153rt\222m\183\173o\031<\"\198\220\211H\222\189\247\133\143\244M\219\251\145A-\231\226\175\029Z-\174I\253\227hh\023`\138gZW4\134\234\150\153#`\013hz\158c\161\227\160#@<`\153}\141G\219o\166\222)\187\254\158c\221\251\152\206q\168`\009\025\143<\232\186\255\007}\138\023\218\003i\165\236Z\167L\216R\023\002\236*'\207,\191\198\003T{\146f\031\211\164K\213\225~]\167\207\152\128\015p3|\207\010\165x\169\171$\252\2337\006\232>\132\001\001\018\030j\155,\154\238\241\1562(H\150\160\214\205Pbx\020\131\240\227\229\132Q\233\221z\224\172\224Z\1491J\195{\209\014\195\197\024`\1404\207\196\227XG\201\169\165<\017\004\208\172iY\201\159\227\189\026\018\213\248\207\229\251\231\129c\206\216F^\145\178thB\"\134^z\218\000\211\168\236\017\152\205u\028\202\225\245\155\1657B\016\242I\252\146W\018\015n_\145[\219\000g\002\144\140*\132g\232\206\190\206\235\170u\208\150\222\011\223\009\180\212\013 \000R\250\204\227\010(\007\184F^O\140|\157\\\227\169\236\219?\246\210z\227\175{Pd\163s:\214\203c\244\1909\176\026\181\153\172\211f\188O\185\181>\189\140{\176\009\223\162\251#\015\183zs#\155\236AL\025t\131\188\217u\005\212\227\165\128\182\142N\231\012S\210\137\143\234\186o\013x\206-s\2072x#\222\134QS'(\028\184\171%\167\134G\220s\030g\253vS\205;\013\160\006L\221\203\195\164\180Is\170\147RI\129\010\152&\017\159!!\207\250?\147M\137\145f_\211}\003\2255\197\\\014](\016\134R\134\170\000#\001\207\0092\198!\030\155\221\142\178\251\213\229\003\195\233\013e\174L\207\0109\240\214x\135\253L\161I0\002\010\128G\025FF\148\247\213Nb7F\134\167\134\214\217\1354`=*;\128\185\147\017'\207\143\225\2424\129\0220\229\217;\007\024\238\137\252B\222\193c\214\009\010\207\000\212xis\1989\226u\015X\149\226\129\208!a\014#\142L\026\141x\150\206\165N\002\229\190Z\238\190\165\151j\136\169\003L\231\221\203}N/\162\195\156\000\014\004\157\029\201\163\182\163\238u1\002\251\232B:oe*\219;\250\029\219z\030\245\245\210\0222\229\000\176\229l\129Y\135\230\251\138\135\151\2376\231\244\127\181\131\220t\1590\016\029g\175\158\217\183\006P\251xf\181\255\138\003\169\143\246\152K\160w\009u\196\009[\007\156\217;y\029\213\137tv\012\023\224\149\209\230\238>s2\013?\245&\220gG\160j\"\170\143\159\206\001jR\153\000\019Jr>0\173\177\210U\186\205TA3\238\241J1<\233U\181\167\232\141-\1302\180\161\220\1856\002\204&\244+\1836/\142\167\211\011\142r\242\182,S\229)&fZ\193tn\2480\026:d\131\023\191\203B\208\238L\218$\185\030\175\197j\147\190\163\237\213\163\235\001%!\014^t\218\210\003D?\020\211\006@\205\163\170\202_\135N\181l{\027P\028\247\198\240\242{-;\222\140\145\135\161\156N\184\133I&\175\203p\159\\\148\209+\173k\244\129\183\146L\012\000\213\199\251\214\013\213\214u\140\249-\128\010L\205X'^\214{\143)\243\147\151\030l\245B\194\017\021t\170\236\241\200HH\153\145\197\190\025o-\186\224\158\016\185\177\011\246\194H\231:\132\180\001\255\200\163\233o\007\140\181^\251\150\128\154\148\175|\030h\029\176\247C\219\166\175\211{\180\141>\010\157\249?\160\149w\171\015[%{:;\242\002k\185\234e~@\153\177\137j\215\163\231\218\251\1506\187\206\163\172\239aG\153\200]\007\150=\182\212\189\147\179\028>T\023$\153H\132qF\155\236v\215\187\003\153\156\018\143\148\202b\232\159u\251\253p?\160\234>\010\"\254\201x3\228O\1564^\171\128\180F\183\2079\203\171,`\154\201\171$\254W\134\236\219\127\164\000\002\168<\191\024db\172\149\008F\217B\009\222\005\2361\166\010\012Q\030\241\\\179\132\132\191\206\192\227Qx\014\000\197\168\226Q\231\232w\157\131\005\004b\152\1882\169\023\217U\\\206\171<:F\207\016j\184b\244^\239\193W\237\192g\222\161g\234\253G\000\193T\007|\230\185\2126\029\225EM\2471\0162TO|\026ud\253\2085\019K\000U,\212\132\"\217\242\144zE\246n\252\242\014\222ir\132\001TF\023\151\015\188\145\024\024\005\255\232\197W5\158\214\017@\239\185dv\214\208\149\174\025V\143\248\1486\232\244\025\009\144G\234G\031rOm\179kt\148S`TE\014\254\159\219R2\177\183\164\233!\239JV\195H\199Z\135z\229V\142\174\231\200\003\159\241t\1743\185|\249\140N\141.%\237g'/-\239\163[\236\167-\180\152\218\198\219\227\\$t\167\019\208\233\252\193\023\182\150\207\2426u\164\234\134\127\253h$v\171\204\230\161N6\005#\018F\024\213-\207\208\017\239\204\136\021\128\215\225\248\136\212[\187\201\220;\178\023H\029\178\215\189C\210)\180\229\231\147\029\229\183\010\160\248\157\140$2\166\019x\147\221\208v\\\019\027/\213*\021\198!\208k\182\191~\201\180\130\169\157\246y$\012(k\231\019\027\173\020eR\153$-S\198\196K\179\173\030Ff\243\148Q\015\019!\228\220=\020\154AFP}\175\229\186\247\183\028\213e\"o\003}\155\168L\239\206f*\015\217s\225\226\199\127\230\252\166H\210\158\024`\191au5n\202\229ye\1834\143K\182\234E\008\132\197\240)\005\165Tv\146\227\019C\205$ \222e\191Y\1387\234@\162\240\222'\022j2C{\000%%\024\025Y\190\157\165\147\194oC\162\012[{\143\192}\2414S6\131a\2085x\223\215K\157\200\017_u\192\200\243\134]\218B\142\145]\171\231\018\180\189G\138\027\2394\019Ru\131\240\145\209Sz\188\022^\1607\188\200Q\204+\215\242\149[\134\\\193\165\014\023u\138\202!\155mK\149\167\246\003\193\017(y\150\222\241\248\221\203F\214yBxDN\248\162\227qD\012\127\164c\145G\022<D\030\128\030\184\204\201C\189\180E\136C\187\213\029\207\251\216`\015B\246\023\224H\212\013\132\216(\217x?~#\142\006\018^\235y\149\201\199\145\205\170\131\247\008w\005\232\171^\244\196~\216'^!u`_\176\161\002c\239Mz\150\222\209w\239\171^fH\217\142l\151.\025\137\210\197\182\153\202\197\135\247\016\233\137=\003T\207\145e[\1800a\228\142;\199\004L-\027\165\240\001\212\172\221\175\128\010L3\212\015\005$C*\157\025\252\164\209d\022?\189\143\158O( ^\151^\163~\206\164~'\170\254OI\128\152\242\128Ez\195^\161)\169\248Y\182Wk+r(\194\004\002\148\020CQ\155 \153\148C\015?*\171\026n\011NOB\240\\\004\159\149W\167\188\236\139\013@m\246\017b\176\192\006\015\178p\192p\031\159y\167\188\168li8\002\135x\2171\176\228\219\242\010)\144\223\231@\197\016\2000e\004\014\238\193\159\026\211le/W-\1970\251}i\243\220\199\191\186h2\205\178^\196\224\018\255N\199\024\197g\020\228\220\218\176\028\238\007\144\230\140\197{)\242\170~\211s:\197$}WO\164\007oC\215tT\163\152\026p\002lb\191\244C,7\139\011j\007\215w\234\202\167'\244\008`{Wmk\245\132\212]h+\203\161\003\194U\175\251\242\179L5+\254\154<\166\182\175\003.u\208\022\029a\192z\228\165\005\\\200\130w\198\137\160W! \019\253\170\139c\240\220H\148\206\226W\207\171\202\131\030\200\000\018\030\240\202\003\168\253=\174i\183\145Q\244#\178V\1998,\245Y\000\025\144t]gM\151\171g\217\003\163v'+(\229k7\028\242\\r\229+\233\168\028y\231Y1x\004\160\214\013\015\178\028\207J\016Lc\168\004/\134\154D\254:\220\007\166\200=\2265Y\026\026@e4\001\211,!s\140\007\155x\233\007\190x\176\221\175A\233\189\001\027c\169\155H\143\152\207 0\193{c\192=\008\135\242\201i\207\137\141\018,\165\200\226\129\170<\189\208{E$\244\164\009eik\004\227\154\1828RL\202\205\227\0054f\189\013\239-[\204\007\195(\167\231\2400\239\026y9\148\181*A\020>\222]\190\169\213S\210s\018\018\233\193'e\147\005\254\175\202^R@%\207U^\224)\254kg\000\149\209\243B\018\234\136\178;\226\219\182\005\024\203\142-\030\228:#\211\134\128i\234h\130-F<\242D\226\233\204u\182=\176&\244\147\015\006\2463\188i\183#\163\004\168\244E\221\210\222\190\014\1587\2502\002\201Rh\207\132G#\029\1397\206f\170,\128Z\245\252\251z%\180\160C\003\000\248\022\254\143x\154\013i\232_\005\208\240W=\201\020`\226u\248X\195d\161}\251\199\252\207\\H\218\147\145d\229U\005\197m\157O\2344\029\147\172\159\175r\212\242+X\210\175\156g\001Q\005F\255\187\135\019\179\218\239c*\031\031\148\175\204|\205\0039G\234\229y\139c8G\214\255\011\141\014\1838\003\164Y\009\196@\157gy\028\1317\195o\166\191.3\013\1526@]\198A\251\237\242x\165Y\031\\g\241\245\138-^z\201\022\152\002\159&\212\1650\003\210\226\156z\139\228\147&\166Q\149BY\233\145\195\236\145\171\159\231\003 \009\216'\153\159\177\006\020\008]\217Up\161\164N\200\002X)b\168l\192\226X\169\173\219\158\000<;8e7\155\187>x\207G\148\195\1922L\1533`\225\018F\1492\227\221\245\157G\015\150@%\192\216\027b\242\235V^\193\210\232\179\247A\246\175\013\031G\2075\015}\249\140\206#\252\139\002G\241\227\025\172d]\188`e\213\251\171\177\208\003:V\141L\135_e^e\148\255\213\157G7\215\209\142\192\178\007\231\218\145V\195gl\134\252\234\211\183\183\146\235@n5\170X\002\213:\016\214Q\233\224z\253JZ\224\168\019\137<,'\154\215P\000\000\029BIDAT\016\224`D\127G\188q\255\255\248\203C\171\221\217\182\233p\241\134\217E>\227\142\162\1595\198X\219:\007r\158\227 \001z2\201G2G\188\130\011\219\218\013\015\166:f\183\178\132\211j\249!\160\199As=\128\232z\005G\186\212:\231\180[\249S[\241\194\243\021D\003\164H\248\206o\028A\014\132}?\224\231\017;\147[c\155\141\016x\166\148;\233\016<\026\222\156O:\235\161\128\171\009(`\218\188\145\165g\007,\197_2\153\129\178qF\221\200$^\169\158@\229\156\183t\155\147N=\194KT\167\184\217#E\237]w\030\024\129\004\128{\138\176{%\136\023\231yL\198\007\012\028\149\017\161\235\165\018\003\220\137\240\137\151/\217=;\2478\182\173\202\166//\226\185\250\027\154\142\012%u\206D\001\2224\175\184\003\163j\152\021$\002F\2133\232\013,\010O\014\001Fe\143<\205\212)\207\001\235tF-\166;u\132\222\027e\174\1783\\jF\\<M\252\001\140\153\201\030y\020b[t\169zN:\168\200\169\215\143\232\006\227\172\192\213w\142\149\191\209\139^?\250rWu\154tX\135C_\140\016b\232\149\242!\200l\194Q\193\010\191G\157v\248\138'U\030\218\204\206\2506\244\186\217\156\155\229*\184\145-\1327\028\145m\163\157Ngk\168';\193\213rF\215z\217\133\188\143~\027\161&\131d\196\171t>\149W\001<\024B\151\003\142\021$s\014\244\232J\192\181\167\172\154\148\206W;g\229\195.\207\185\167\127F\185\2009}7\130\190\237)\175=\127\149\216\031\239\148g\010\184(\006@\193\188\164\202dB'\129\235,\213\002\176\148\129\177\001\003@\216\214\184O\128\153\253I\147\164\159\205L\250\165\163*\166\242\188\213\186\254\190z\168<\175\244.#\001\132i\226\1521\176\204\254\214\024\200\156q\244\193\2306q5)\"~\140\140\163*GM\249\233\149\177z\165\254\2076\134\200>\009\192T>^\219\239q\002T\245\174\128:2\2526\163}\229ae\203nZ<\0082\235\239\175C-<!\011r\171^K\245\028\211^`\152\165\187F)\2482\138E\133\175\248\159-\019\027\160N\2071D<\170\138\222dx\197\214\142\252\149o\145[\2378\171G\129\188\0310\246\207\025\134\250m\164\031\153\220\228=\003\212\157:Z\191'S\163'\215+iG<)\237\005\018\174\141t%\237\142\001'<\004(\217\194\156W\027o\158<\218D\234\178\163\215)\006\144\230<\180\196)\149\221\203\160zi\173#,\163\157UG:\181)\233`\249\152e?|N\253\182\241eF~\158oq\243\201\182P_\175\026\163t\223\008P\217\135N\169}\255\237\1461X*\203P>\206\154\251zb\011<\243\232y-\031F\225K\128\179>\003\164y\190\028\002\029\150pAv\248\223\246\237\149|\152\014P\002\207\236O\153\181\225\251J\142\230\1902\211\156\029\2445\158\247\149\013LL\198X\171\2196\222X\002)\207\213\172\161\198\214\202\218L\003\008g\253}\141\221$\174\134\129\152\213+F\132\172L\030n\1885\141\213\232*\224^ps\138\239\153\150\207:\149\209+E\175\028\002\223\234\221+c\243\218\151\006\144!E\174\227\019\202~\155\249\246\144\161\171\246S\226u\006\022%6R\192\027\199\196\200\230:\010\128\202\240\133D\1701\142(\193x\128(<\016\239m\142_\222A\007Vq\190Iv\153X\027);E\206\210\215\026K\004\140\020yd$-nu\197\246pDd\141_\209\015\229W=\201s@\163\130K\223\142\180\161}\189A\182\199:Zf\130\228\188e6Lz\010$\188\171\215\209\212\139\174\215N'\030 \029R\2559\221\196{\188T\255\236>\021\253\024\129V\236\129\177\211cu\154\003\031\182\215\135\143\"\015`\019\190\166\013}\199\008`\236!\156E:\218R\219\156\243J:\158*\1799P$\015\252I\248L\157L\002\165-#\160D&G\213)\014\027}\139g\233\\\157\145|\240d0Do\197\183\233\024\190\184\167\130(\242\012\\\241\141*\216\214\182\012\156&\164V\030\170\180\029F\173\167\020sIP9\171\130F\203\2552\139\156\143\228\229\027O@\181\230\030j|\1925)\024\173\231XV\1802\000\232\206yz\148B\003\171RT\006b>An\155\224\152\020D\015M\200\222\137\145\205{X\014\021\018\023\233\135\011\181\135\211\009\212\216Io$\020W\187\197Q\"\020\134\133\143@+{BR\216x\255\020\004pf\022<9\184\148?)1\158\233=\187\145\135\158\196\240j\\#\192S\215:\180k\219\255\237\031{-\245}\241\204\230\238\169\128\197SO<4\157\130w\244\189<9\210\131\132IjX\1933\2133\168rv-\187X\213X\031\015\134\222\245\207\213g=\167s\236\129\183oC&\227P\235$\151\2315\189)\191\213\223\213\167\182y\014\188\232`\157d\201\008\128\\F\245\154\147Gt\184\130im\179\223\241\132\177\211\207\196\253F\224\003$\232_@+@\175\173\236n\174=\222\009T\204\031\132\023\241\030G\222]\202\000H\226\167\021\232G\229Gn\028\134d\022\152\200eW\001\242\128d\1282\228\029\240\166\130g(\222\165s\225:q\254:\177\171n\244\192\179\238\203\253H\185\239\254\236\2149\192f\179x\156\212\199\027\228\179\020\217P\216\204]]\205\146$\227\186\134:k\158\129nb'\217U\031\168\001\142\154\018\162\247\246r\149'\000\149R\201\202\016\140\003^=\160z\158\215\226\2479\133p\029 c`3\210\242|\020\022\208\2303'\012\031C\"\180^\136\185\022@\157\019x\245\154\218\214f\203\217{Co\215\212\185\014\013) \030\017\000\229h\203N'\229X\245\244\147\226\003\210\012\177{\229\157\003\245\000\254\156\129U\229\212\158j\248}\217\189W\177\174\221\163\178\027\208-\179\013x\023\228R\229\230\252\003\151nu\158\153l\136\001'\245)\158A5\144x\024\174\183t\169xx\203w\145U\202\175\186\145g\233\027C\209\209\237\228\173\181\161u\137\225;\247\174\164\005%K\133\188\235b\004\231\244`NW]\243n\157,C\004\014\228\172s\013\008\237\134\215\169\251\008Hk\199\163\173\234\154\250\132*\184\224M\155\169^\166\015V\239\148\231\230\247u^`\243\204\1512\143\221\001\163\188\179\151\161g`\004Y\140\244#\239\171\207h[\246G\1333\248\020\252\232\129\018y&\030\179\242\003\134\021\020\131A:\178~\178O\152\146>\213{C\192\020\134\249M\249t\000\222\229+\006\013P\205,\003\212,\173L\2044\169$\253\158\142YG\156\143\235e\135\253|9\148\187\172\188\154+\151\1388\162\184\205a\006&&\133&1\193\228\128bbz\154\024V5\176\144\\O=\164g\185\237I\156\207\166\212\202K\026\150\223\2125\002\237\013W}(\154\184\175\246\213\223\171\224C\132l\226\000\197`k\253\210\211)\211\144;#\129\024Q\226\200\217\136\133\144\129o\239\149\1753\180u\006\136\246~u\185\"i\185\249\136\178G\134\026\194\0274gP\225\131\246);\195F\252\207\208\183\002c:><0K[C \1401\222T5\142j,\142t\136\135\023@\245.\255\247\186\208?\023OD\189\170\177\247mQ?\186\220\246n\253\177\173O\176d\249\162\014\200\179\238\161\191\202\140\023\152\014!:\213w\008U\199\194w\163:ef/\213u\224UA\172\202j\020\223\139<2!\229}=/\227uyg@\165f\164\224/y\214\182\244\188u\013o\146\204\1598~\255\190\250^\229\233t\218\014j\151\028\028\202l\004\146\158KG\027\220\200oi\203\010(/\221\026\197\144\205\222\165\172\208\249\159?\180\194\031zt\222\151K\234a\153\144\018\138\170\247\214g\144o\206\189\243\194\173\009)|\147\250\152o^\181e\165&\147Pf~\147\026R\189\211\186\023dr\028\179\138 \222i6\144\006\172\1280\195n\128\250\246/.V\021\170\128Z]j\012\243<e\150R\164'\015\211s\223\200uG\024\192\003Ml\0063\219\164\215\197[\229\002kJ\027\193S\002\130\141\194\140\148E/\007xS\206HIz\176\152+\207\179\132k\169-\015K\157*xW\239\010\127\128.C[\231\153\247@\176\238wD\009\026\144-'B\024\255\186\242\251\014\164\167\218>u\206\204{\134\138\234\212\0272\030\008\255$\230\156O\155d\214:q\173\234Q\212!\026\153\180QL\137\187\002\141\024\206\200\027a`@\131\177\168\227H\142\149\246\198x\151\142\130s\212\215)\224\232\253\244)<\221\187lw\223)\140\244&\157\156g\213q\206;\239e\128\183#y\132W\236!\187\253\127|\007\222\008\137\145Y:\144\240U\189\250\182T\242\027;\203gh\226\157W\187\172\242\243>\207\208k`\031\158\206\149\223\015\181\2516\140\128\210y6Ng\183\137u\210\253\220\227<8\180\242\176\203\132\148\209\019\190\004\175*\144\162\215}\226\170\197\235\255|k\201)\253\173\159\156n\241\211|\2094\233\030\025\198\215\149$\241Hk~^>\178\151\175\145\006L)=%#\020\004\201\001\170\202\244\160Z\025\021\134\199\011\024\185\235#\165p\212H\177\028\239\247\252\222\165\194%\136\188w\233\137R\000@]\013~$D\012\181y\137\184\016E\241\127\222\213\223?\010X\143\148I\143\008L\212\161\007\155\234\005xW\155\184\152\000 \195\150\222\016\171\199\190w\233\245\197\227\232\193\174\014\131\218\170\151e\140\019\184\146Io\156=\184\144Wb\208s\188R\182QA\188\223\026\127Z\221\247\197-\133\180\202%\006\156\021xIn\247\190\024F%\215<\207\248k\168 \029\182:\204>w\233\225P\007y\138\223\174\147g\005\240t\2301\220Z.\190\188\245\130\195\153%\145W-\187\234\193H_\024\183\1615\190\153P\197\159\1893\157r\228\161<\242\158s.\242;Y\211\181\202\155z\140\151\006T\218\016\127\202@\009\160&u\168/\183\218\\\000\153\254\236]\218k\207\255\158g\222G\183\141\208F@\223c\194\186\178*\225#Y\164=\028!\247\185\214S\128\017\169K\157\144\162\031tL9\245\190\000i\232\165\031\187\170\129\182\209I\253\144\231*~\154\152Z\0002\147M\001\206\028\147V\148\251j\236t\2451\189Ia\129h\012W\003\003\168\021T1\161\246\028\024\1448E\206w\195L\141\231\249\001@\231\181G\218&\2522t\024y4)\223u\140\231\250S,\189\169rG\006\139FeTR\023\207?\255\015\174lY\015\248UA\16678\239\225\197\226\029oLfD\128!\212<\135K\183\020\216\239\140z\212\179W\197\183\1567+t\018\142\001n\228\165\156\148[\203\022\151\214Q\181:_\1868\162\173\169\023%l)\\\203\213;=\127S\190\186&\206\205\128u\228\025j\209\157\000x\140$\228\026\029\2022\213:q\226\185\200}\238\185\132:\218Pv\226\149\251\215\025\255\156\174U\227\245\251S>t`q\242\163?\184\026\141\169\159\178\2213\210\145Z\174#\227\204*\029\029\133e\201:'eTy\163\024\185\250\227w?\156\173\160E\214\000UG\024\029\236\249\146\014!\160\146\204\147\228\017\211U\247\204\241\161\242\163z}\189\012\234\239\234\015\136\002\244\245\153\010\246\163w\204\149\027\144$g8\000\020\201\027\031x\146\021\020\253_A\177\133k\1501pG\186\201\030\148U\0014\247\135\216r[\247?\197\1933!\181\013P\019\171l1\172\011\191\179\237\019%\001\216\250\127v\219'0`Z\2475U!\238pMs\168\021\171\013\012\248U\144\029\009\171\130oe$\210x\158\031\016\239\001\181\007\193\026\203\237\175\167\030\202`\248m\249\235\212\006FKAk\217}\157\230\148,u\212n\198B\008UIG=8\131J\1401\189\166g\213\137 \145\221\170\180\025\232\251\189\246\248}\217)WZZr\250* y\151\248\179\242\149{\234\027.\219V6\221\216\219y\031\181\157\241\010\146\131<\242\230\194\011\237\008 Z\220\000T\213\003\208\243\170f\189\138\207lQ\214\239\167\254\134\\\158\235=\143\222\136L4d\162\148\209\232(\212\219s\189\028{]\139\204\171\135C\231^\246\167\211\250\253g\127\245\240D\232D\2412\235s#\157\142\014\000\128:)\162\003UF\147\199$\139*o\215\200\010\175\2182\237\165\231\217\131\154v\177\005C\254\180q\027\031;\175+\031\165\180\204\156LR\023\250\223\243\169\150\213\131Z\189'\242\170\239t^\195hu8\222\2439\247\215\243#@\2443\135\203~\227\231\014\181oS\165-F$\234\221\131b\232\183\254\236\2246\222\007P\181Y\029+\240\246`\138\216\0089\024]$~\218\190)%\127*\219\242\213O8g\223\210\017\128:\230\211%\226><\132\236\184\207KT\2096)U\214\180S\008\141H\252aN\249+#\195\180Y\003\251\212a\229\214k3\1549\001\172\163\222Pt\008<7q\204:<\198\232\230i\207\212iD\017\244\221\127\249\240Z\255x \181\142}\231\144l\135\213*\168\229\198-\004\174.\142\217\188\133\2522\228\159\235\225\213\153\167YScj\186R\027\130O\237\005\248\202\173\233O\163ac\229\031y\182\248\244\004\168\012\217\189i[:0\237\002\012\234\238\157<\161\246\157\169\009P3\177\228\222Y\221\152\234O\145\025L\141\159\154a\245\158\232U\168\026C3\226iV9\029\020~\145/\176\168:\214\003Fo\180);2\005\166\192/\0199\202'c\192\231\025m\238\193\165\234.\029`/\233 \170\172ud\217\007\002\181= \150+\0089+:\184\240\183\175\179\247\234x2\178j<]\214\161\242\199\145\173\002\006m\016\011\252\249S\158rQ&\009\189\159\222\186\183\215\251\021_>sX>\202\011\024\141d\225\030\142\009]\153\2358\171\003\194\014R\246\234X@\186\202\131n\145iFud\219ly\210\025\029\031\170\128\232\255\202\251\1400\200s\004\160!r\127\193'\182\150\200\147\135%\167u\131\248\022C\005\166\0203\187\233\231\219O\249\154h&\1562\139\031 \197\028\148-\249\188\004r\171hb1Q|\002~\241\1809|*V\021\190\023@e\020\016\222fd\003\197p\015\176\192\028\239^\133\023>3\211[v\020\133\139`(\017\198\134\209mM\250\196<\030\027\005t_(\207\141\234\238\168#Q^<\206\164\145EAC\238w\205\253uqB\219^p\154\157F\217\184\165.|H\010\020\016\235\013\172\246\250\218\213rt\151k\161\181'\169;b\158mW\253\147N]\149\157,\011\019\008\025\154\029\209\001-A\131\014\180o\153O2\007\236\001\146\234\229\185\006h\000\005\131\021;\013\160&!\190\013i\151\188\168\020~\198\248k\2524\207EOB\181\243\246\\]x\225y\000E.\248\237\190*\2079}D\012\241\140\247n\129i\219\218qj7\217$\247\218\185\235\192\128\158\143\218\019\189\246{\221A*_\234l\025*SVJK\203*)I\248d\136\202\169\233\129\180\234\184\178u\140F-s\128\234\158*;\239\179R\207\176\181}\242h\217.\225\012mU\215\017\143r\013_\200\151c\165\220\200\163\202\208u\191\195\130x\143sN\149\223\146\234X\223\221\219\154\223\200\016\207\147\194\230\185\134W\203z\245\148\242\178\133g\005T\239\011\016k\003\202s\240\011\160\190\244\130\173\017\025]\150!U\247C\185\001t\229\234\231\203\151\012\130\199\153\021!\249\184^\210\161\178A4A`\014\000\171\027\229R\164\182/\228T9^\008\176VaJ\130\225*U{\139\218PLt\212\136x\001\152\213+y\239\186\187/\159\030\166H@\189\026\201:\003\169\130y\252\187\190\215\012\133\018\005\192\146\128\031c1dU>\128\202\251+\165\023ct\015\248\205\253+\195k\189\254\210C\"pe4\030\\\1765tT\030\222\197H\179)\013\163\192\247thz\247({v\158\143G\216\007\221\211\017\225A\192L{\148)\167O\153u\"\208{\012a\178\159m&\227v\242\216t4mU\205\228\017\185\127\228\193kk\235(\150\177S+\243\158p\250\211\223\223v1\155\012A\253\240\013\031\240\014\145G\200o\143\254\253\171V\192\152}V)\1828f\189\183\146r2<\195S\250\152a\030]\001\170\228\148\225u:\2519\153>\228w\191\183\234 \213\129\028\238r\159g]\193\176\226D\000kz\162\220\212!C\247\212\167\238\181\171^\188N\147kF\003\025mdx\028Y\211\007\206M\015\146=\192\009\221\224\013}\194\155\240\179'\191\221\245\213\127\209\248\143/\201\165\180$:y\169\222[y\212\000\165zk{\183x\159\017\152\182\245\242\240\028r~\242\153\031<\168\147\014\160\246\030s<Y\157 \254\178\0216\020\249\228\157y\135z\197f\002\140\156\171\240\189\215\133\\\227e\222\233\172?i9\223\145[\251D\246\196\143\2203\226\025\029lq\243\169\029t*3\252\217\015\165m\213\199\205'T\004,\0092\241\208l\173\1352\164G\134v\217\146/\128J\144\142\024A\016\004\147\178\227\021P$\021\139`\230z\144xv\148\130\146\184\006\140{\002H\026\152\161db?\017B\222S\005V\227\"\132\132y\012\165\009g\018F\012\1337\160\013\188)\204K\199\144^\219\253\158\195\2280\027\165\172\024\030AeUT\188+J\160\140\127\250;\251W\247\002\028\134 \177<\147\026\153\144X\157O\019N\140\014\025=\004\240\170a\141:\028e\003=@\153\009\142:\209V'\1892\137\213\151]A4\252\196\227\182Rh9\169\164w\175\030z\206\025\026\000\195\003\195\164\186iy\134\224@\008o\1354)0J\231\150#\254\246\247\246\229d'0\160!F\232\184\147<+\221\243\220\2395bl\238\213\142\2289sF\236\020\150O\174'\225\223\239\222\203h=G\206\222\0179g\139C\198\172\163\236'\159\018\247v\212\241%\009>`\218{\227\177\0276\193\003\164G\222?\203\207%\153x\202\208\181\238\133L\239\181\165\173\234[v\016\209\215\240#m\";\029]xY\249\238\183\186!\181\251\226\197\198\011\236\135\216\174\181\225\2482\156\021[!\159\188\223\145>$f\234\221x\153\173\253vj\183g\141\206\178SY\213\133\221<\219\028\155I\206Yr\154%\252\171\141Q\244\176\148\155w\153\153\250\000*\240\172\000\202+\008q\145]\003|\192\148\135\163\129r\211l\156\172l\138\230:\230\196+``\233\005\000bz\210\244:Q<\002\199\188\000\207\028ab\221p\162z\031##\169\134\162l\138\223\188\001{\152N\140\190\253\195\206\222\031f\241\164\128j>\238\134\145br1\152\212\0155\163\155\024\158\201\131\0003/F\025\1409\224\234\030ehc\139\215.\211\135x*@\168\134Dj\156/`\024\240\010\144\198\163\218\022H\191`k\168\157=\018\164&\213\231\018sK\008\162z\245\2530\1867`\164\238\134\162b\160\025\234\229\185\234\229\145\005\222\226E\190a\17437\188\012O\241\203y\165\2400\228\026]\194\199\254\222\220_\159\2039}\144\219\204\011\179\179\023 \180\135e\222\237wm!\187\128 r\238Zd\164,\250q\135G\189\252+>]\163,:\030;\002D\234\023`U\190\178\233K\158O\199\031\175\190\130\228(N\153\016J\229g\229o\005Sv\229=u?\1378\008=/\195+z/9\157<*8h\011\030e\005\160r\195\163\202\147\140\152\250\242s}\021c\006^\211\253\028\182x\254}l3\128\218\127\245\193s\236\197;Q\227\2392D\162\142\228iD\156\144\201H\135\170n\2287\178\244\\\174\135\182\181c\249l\158S\151\0222\154\178#\178\253\230\202C\205\137X*\163\143\135\004P\147\138\212o\016\141\156W0u_SN\189\221T\142\023%\157\192\145kL\209R9L\009\024\005\216V^\192\018\144\154@&\138B\018\188\163\255Ci\\\132g\168R\013\2123\173\167^c(\238q/!\233y\008\167\166BP\180l\186m\155\174\024b\235\021\151\0199}}\",\134G1=\219\152?\197\169tZ~\139\224j8@\167\022\133\235\001\173\031\222\245 W\129.`\154\152,\185z\015\185\214\184\228\136\2502+%\150\020\160\230\157\002\134x\029\009\217\172\012}Y\135dL\240\132\204\138\006\128\240\004O\0254\189s\142g:\180\156\163\156\187\015\015\197_\239\244\011\175\254\184\235\134\194\206Q\127\238w\231\158\243\174\204\200F\030\174{W\228\017\131\169\242\204zm\186\161,\1531\244!@Z\013J\185\228M\223\181G\157\149\157\017\224\182\016\210\164\179\156\151u1\248\145\028\250\017]Fk\134\177\205\027_\234\148N\007\191\181\015\169{=\015\169k\248\210\127\181\003\143\216\131g\226P\224K\005$\250\236\030N\217\232]:\205\2328\187\2149l\171\247r\024\031\242[\1789\178\232\168\239$\227\244\180m\243&}\136m\169G\244\002\255{\189\200uGd\159\000\014\211\253\031\251\162\015\229~2\139\238\244\250\151s\139\143\170\030\132w\219\190n\010D0'Aj\001\243\164\208\0044\145k\185\174\225\188\019\202\162\193^H\169\"\148\250\021\000C#^B\029\022Q\216,\017u\012\024\198\179\195\184\221P6a\193T\158%Er}\004|\206yl\185\230\189\132C\177<\219\246&-|\233\141\006\159(O\148\006\192f\215n\020#\214\222\148Q\191 \203sW\006!\186O]\179Z\136 \129P\013\138\239\150z\003\227\245g8\006\172\241\162/w\183F[\203U?\178\02333,#\167\234A\229~\006\142x\167I\228\143\018\006P+\192\229S0\137\175\134_\233\220\220\0270\246{\174\199\235\244\027\158\231>\215k\135\216o\164\158\253h\253O\0221\178\024N\228K/\212\219;k9\021|\234\007-S\167\180\193{\132\190\232\150c<T:\211\226\182\023l\239\136v+\223\128(r\174\131KXE\156:\239w\012o\241'^U\237\016\230>\208\233\185\196V\149\003\176\240\"_\1540\007\211\238\025\148\159s\178\201\215\027\196\2193?\146\186\247\128\234\026{\206\228e\202h[^N\163]|\020\186I\189\252V\157\158\232\149\247\143\244\"\215\219W2\150\163h\255\183\145\232\212\238\166\139\203\178\189;!\157\218\206<\223\243\237\136OFg8\212f\025\001+\207p\"C\147L@\001ZAtiJm8\177\028\202\213\207y\2122\243\177?\149UQ\204H\175\023\016\0100\006\220\132\012(\178\250\184\159\194\135\145\245\156p\227mT \175\1581b\028\226\135\2335\219NX\147\241\024\182\213\181\184y\190\246:\253\245\149\178-7\135v\222\004\188dv\255\129\195:$\204\179\021`\147\143\153\156]@\024\131\025\001\219\028\197\192\002\166\128l\219\238[\203\201\159\024\240n\203\236\009\152&]H\157M2\240N\243\238j\232\234\145\140\009\029\199\008\144\194\151\254{f\213\216w\186\191\007\183\017\224U\153\246@\210\203+\020\240\031\233\192\008\140\234\007.{\135\130~\208Q\030[b\253\153\168]'\235\252\214\2436\252v\020\218\202( \243\023iO\245\162\234\249\028\175\231\1901\023~\164\156j\231\181\147\172\188d\031Y\013\007'\140vW\128Z&\152*\009\253\181\016\201\178\003N=F\237\1682\169\237\154\163Z\191\221\180\127\212\182\145\158\029\001\168\253\176%\159A1LO\016>.\127\134F\254\143G\006\224\188\0240\245`\212\011/\030\133\251<\151\201+G \232\186c<\197\220?:\175@X\1530\026\138\017n\234\216\190\2234\253\230<\158N\015z;}^;e\005\188\171g\219\191\127\004\204\241h\242\233\019\000\197\155\020J\169=x\015h\163k\1492\161\151\175\031\196#\170\025\006\025\142\175+\167'\202\158\220\203\228\169\1825\232S\024AY\219\188\142%\001_#\001#\152>\128\191\027\163\030}4rt>zv\029\128\206\001\198HwG\000\185[\234\013\143\172\133\1962!e\178\007\143zos\004\158#J\010W\178\014\216&]\138^\142tq\029 \236T\255u\029\218\136\247lBG\170\189\201\015\229m\211\165\017\152\186\1508\176\161\254h\1808\002\206\157ta'[^\215\249\238\1647\179\128Z+N \000\232\149o\253\195{\003:L\001\156\132\229\2205\195\235F;(\237\\%\2340)@\186\206\152\234\239=S{ \236\153s4\198z4\130\216\141W\181\174\140:\001\160\147\162x\241\\Z\154\200\014\006\181\141\150\202\024\208\203\164\132\209Fbw\012.3\182-\011\226\019\135c\162\021`s\030/S\185\021\1643\169\"\2042\231\157\"\179\162<c R\019\160\143EY\143\214@\142\005\248\230<\156\227)\175\031\145p\0308#\228cD\150l\150\006(\197\235\\'g\247\154l\173`J\127\140\252\230\194\018W\007ow*\179\239\160\028\225\006\253\203*\164\232\212\2003uL'\220\143h\142\182\029\235:\224\227m\243\028\237h\232\187)\244h{\240\222U\031\245~\253\240x\238\252h\024\211\191w\212\214c5\224\221x\182;\241Zg\197(\146\001\192X\000Y\210\204Fq\167(\"\2272\193Ws$\149%\022(D\"\246\148\0211\188\197\164\010y\174\230\220U\229\030\165\128e\21451\177\150?\186\244\148j\174^\2003\140)\223\2209Vc\190>\208\182\137\171)\164\149m\255\002\170\201H!\143\234\177UO\174\151\137\161q\011\205Me\008_\141Fl\255\016T;\144|\188\144.\1804\190\025@M\135\146\189r\241\232\186\210\158\221\210\174\001hnxt<=\222\028\128\127\191\026Z\203\180\152z\229\128*#\1377\025c\235S\192jvD\203),\159\1686\019\153\224\186\248\029\192\174\217\005\226\1812\029\146'Y\179-j\198Er\238\144\231[r\252\242\127\191\171\223\136\128m\210\140j\214\196\247\171\156C\153<\209\209\009\169\233p\200\188f\190\144s/\143\154\226\151\180\188\150F\182\1568\187.\129O\237<\140NZ>\233\148\129\144\212\194\232HM}\140\030\210)\186\197\009\232\227\189',\160\030\143\219\187\161cW@\000h\216\006\1322L\231\201\212\252?\006U\211\190j\202\015\016n\233ES\188\178\198\152\019\219\006l&\232<\147\\\193\246\220\228\233\000\206d[$\027\"\224\235~`\159\153j{5\244\185\163I\025K\170\017O\184}6|z\223\137f\024\215\022\216\228+\1955\243\165\166\250\213\156O\178i)\130\203\012\024\147\194I#;\158Q\2105\221Nm\164_}~h\213\149\154\003\138\180u\020s\191^\000\234\134\174=\005dd!\195\228\228H2\160(\155\243\154\031\153\204\136\154#9J\247\218fl\147\017&\231.Y\022\202\010%\207\207\239R\2212\233\152\137<F\146\172\137dj\244\148\188\209\186_\228F\206GN\218\200\140\193#\242\168\178\168)\127\145\011\143\022_\147\2267\154\181\190.v\028\209e\237\235uF{{\189\209\190^\1437\128\186\161\22768\134\150\2440C\246|~\154\241%'\144\242\245+6F\241\233>\188\146\012\003\199\188\135\145\230\188\207\231\236s\150\243N\249{\201y\172y\136&\161\230f\2067t\228\252C\192\007\239ux\228\1703K\234_\244\160\206\224\159\008\128SCZ\136^d\004\149\\\224\228\139\250\253D\004\210\013\160^\135\149\175\130^M\205rL\026I=\239c\219G\147\246U\223\147L\139$F\247\019wsa\159\154\147\216\175\028\217\012\243\143\174\003\205\234\177\000\140\243\200\163\239\216N\148\240\219\\\246Kt{\167\012\156\019\137\254?;\"\191BX\014\217J\000\000\000\000IEND\174B`\130"
    local _ng_tex_def, _ng_tried_def = nil, false
    local _ng_tex_xmas, _ng_tried_xmas = nil, false
    local _ng_w_def, _ng_h_def = 289, 40
    local _ng_w_xmas, _ng_h_xmas = 289, 54
    local _ng_floor = math.floor
    local _ng_screen_size = client.screen_size
    local _ng_framecount = globals.framecount
    local _ng_load_png = renderer.load_png
    local _ng_texture = renderer.texture

    client.set_event_callback("paint_ui", function()
        local xmas = (is_xmas_theme and is_xmas_theme()) == true
        local tex, w, h, pad_y
        if xmas then
            if not _ng_tried_xmas then
                _ng_tried_xmas = true
                local ok, t = pcall(_ng_load_png, _ng_png_xmas, 340, 64)
                if ok and t ~= nil then _ng_tex_xmas = tonumber(t) or t end
            end
            tex, w, h, pad_y = _ng_tex_xmas, _ng_w_xmas, _ng_h_xmas, 4
        else
            if not _ng_tried_def then
                _ng_tried_def = true
                local ok, t = pcall(_ng_load_png, _ng_png_def, 340, 47)
                if ok and t ~= nil then _ng_tex_def = tonumber(t) or t end
            end
            tex, w, h, pad_y = _ng_tex_def, _ng_w_def, _ng_h_def, 8
        end
        if not tex then return end
        local fc = _ng_framecount and _ng_framecount() or 0
        if fc > 0 then
            if _G._selene_ng_brand_fc == fc then return end
            _G._selene_ng_brand_fc = fc
        end
        local sw, sh = _ng_screen_size()
        if not sw or not sh or sw <= 0 or sh <= 0 then return end
        local x = _ng_floor((sw - w) * 0.5)
        local y = sh - h - pad_y
        _ng_texture(tex, x, y, w, h, 255, 255, 255, 255, "f")
    end)
end
