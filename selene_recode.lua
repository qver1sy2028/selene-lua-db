if not LPH_OBFUSCATED then
    LPH_NO_VIRTUALIZE = function (...)
        return ...;
    end
end

--------------------------------------------------------------------------
--                               LIBRARIES                              --
--------------------------------------------------------------------------

local libs = {
    pui = require("gamesense/pui") or error("Lua requires the PUI library to work."),
    ffi = require("ffi"),
    base64 = require("gamesense/base64") or error("Lua requires the BASE64 library to work."),
    vector = require("vector"),
    anti_aim = require("gamesense/antiaim_funcs")  or error("Lua requires the ANTIAIM_FUNCS library to work."),
    color = require("gamesense/color")  or error("Lua requires the COLOR library to work.")
}

--------------------------------------------------------------------------
--                              SCRIPT INFO                             --
--------------------------------------------------------------------------

local script_info = {
    name = "Selene",
    user = (_G.loader and _G.loader.user) or _G._USER_NAME or _USER_NAME or "svnhvh",
    version = "v1.0.0",
}

--------------------------------------------------------------------------
--                                 REFS                                 --
--------------------------------------------------------------------------

local reference = {
    rage = {
        weapon_type = ui.reference('RAGE', 'Weapon type', 'Weapon type'),
        aimbot = {
            enabled = ui.reference("RAGE", "Aimbot", "Enabled"),
            dt = {ui.reference("RAGE", "Aimbot", "Double tap")},
            dt_limit = ui.reference("RAGE", "Aimbot", "Double tap fake lag limit"),
            sp = ui.reference("RAGE", "Aimbot", "Force safe point"),
            baim = ui.reference("RAGE", "Aimbot", "Force body aim"),
            multipoint = ui.reference("RAGE", "Aimbot", "Multi-point scale"),
            hc = ui.reference("RAGE", "Aimbot", "Minimum hit chance"),
            dmg = ui.reference("RAGE", "Aimbot", "Minimum damage"),
            min_dmg = {ui.reference("RAGE", "Aimbot", "Minimum damage override")}
        },
        other = {
            fd = ui.reference("RAGE", "Other", "Duck peek assist"),
            quickpeek = {ui.reference("RAGE", "Other", "Quick peek assist")},
            delay = ui.reference('Rage', 'Other', 'Delay Shot'),
            boost = ui.reference('Rage', 'Other', 'Accuracy boost')
        }
    },

    aa = {
        other = {
            slow = {ui.reference("AA", "Other", "Slow motion")},
            leg_move = {ui.reference("AA", "Other", "Leg movement")},
            hs = {ui.reference("AA", "Other", "On shot anti-aim")},
            fake = {ui.reference("AA", "Other", "Fake Peek")},
        },
        fakelag = {
            enabled = {ui.reference("AA", "Fake lag", "Enabled")},
            amount = {ui.reference("AA", "Fake lag", "Amount")},
            variance = {ui.reference("AA", "Fake lag", "Variance")},
            limit = {ui.reference("AA", "Fake lag", "Limit")}
        },
        angles = {
            enabled = ui.reference("AA", "anti-aimbot angles", "enabled"),
            pitch = {ui.reference("AA", "anti-aimbot angles", "pitch")},
            base = ui.reference("AA", "anti-aimbot angles", "yaw base"),
            jitter = {ui.reference("AA", "anti-aimbot angles", "yaw jitter")},
            yaw = {ui.reference("AA", "anti-aimbot angles", "yaw")},
            body = {ui.reference("AA", "anti-aimbot angles", "body yaw")},
            fsbody = ui.reference("AA", "anti-aimbot angles", "freestanding body yaw"),
            edge = ui.reference("AA", "anti-aimbot angles", "edge yaw"),
            roll = {ui.reference("AA", "anti-aimbot angles", "roll")},
            fs = {ui.reference("AA", "anti-aimbot angles", "freestanding")},
            slow = {ui.reference("AA", "other", "slow motion")},
            fl = {ui.reference("AA", "Fake lag", "enabled")},
        }
    },

    legit = {
        weapon_type = {ui.reference("legit", "weapon type", "Weapon type")},
        aimbot = {
            enabled = {ui.reference("legit", "aimbot", "enabled")},
            speed = {ui.reference("legit", "aimbot", "speed")},
            speed_attack = {ui.reference("legit", "aimbot", "speed (in attack)")},
            speed_scale = {ui.reference("legit", "aimbot", "speed scale - fov")},
            max_lock = {ui.reference("legit", "aimbot", "maximum lock-on time")},
            reaction = {ui.reference("legit", "aimbot", "reaction time")},
            max_fov = {ui.reference("legit", "aimbot", "maximum fov")},
            recoil = {ui.reference("legit", "aimbot", "recoil compensation (p/y)")},
            recoil_1 = {ui.reference("legit", "aimbot", "\n")},
            quick_stop = {ui.reference("legit", "aimbot", "quick stop")},
            aim_smoke = {ui.reference("legit", "aimbot", "aim through smoke")},
            aim_blind = {ui.reference("legit", "aimbot", "aim while blind")},
            head = {ui.reference("legit", "aimbot", "head")},
            chest = {ui.reference("legit", "aimbot", "chest")},
            stomach = {ui.reference("legit", "aimbot", "stomach")}
        },
        triggerbot = {
            enabled = {ui.reference("legit", "triggerbot", "enabled")},
            min_hit = {ui.reference("legit", "triggerbot", "minimum hit chance")},
            reaction = {ui.reference("legit", "triggerbot", "reaction time")},
            burst = {ui.reference("legit", "triggerbot", "burst fire")},
            min_dmg = {ui.reference("legit", "triggerbot", "minimum damage")},
            auto_penetration = {ui.reference("legit", "triggerbot", "automatic penetration")},
            shoot_smoke = {ui.reference("legit", "triggerbot", "shoot through smoke")},
            shoot_blind = {ui.reference("legit", "triggerbot", "shoot while blind")},
            head = {ui.reference("legit", "triggerbot", "head")},
            chest = {ui.reference("legit", "triggerbot", "chest")},
            stomach = {ui.reference("legit", "triggerbot", "stomach")}
        },
        other = {
            accuracy = {ui.reference("legit", "other", "accuracy boost")},
            recoil = {ui.reference("legit", "other", "standalone recoil compensation")}
        },

    },

    visual = {
        esp = {
            mates = ui.reference("Visuals", "Player ESP", "Teammates")
        },
        effects = {
            remove_scope = ui.reference("Visuals", "Effects", "Remove scope overlay"),
            instant_scope = ui.reference("Visuals", "Effects", "Instant scope")
        }
    },

    misc = {
        settings = {
            menu_color = {ui.reference('MISC', 'Settings', 'Menu color')},
            menu_key = { ui.reference("MISC", "Settings", "Menu key") },
            dpi_scale = ui.reference("MISC", "Settings", "DPI scale")
        },

        misc = {
            ping = {ui.reference("MISC", "Miscellaneous", "Ping spike")},
            clan_tag_spammer = ui.reference("MISC", "Miscellaneous", "Clan tag spammer"),
        }
    }
}


--------------------------------------------------------------------------
--                                HELPS                                 --
--------------------------------------------------------------------------

local helps = { } do
    animation = {data = {}, list = {},  base_speed = 0.095}

    native_GetClipboardTextCount = vtable_bind("vgui2.dll", "VGUI_System010", 7, "int(__thiscall*)(void*)")
    native_SetClipboardText = vtable_bind("vgui2.dll", "VGUI_System010", 9, "void(__thiscall*)(void*, const char*, int)")
    native_GetClipboardText = vtable_bind("vgui2.dll", "VGUI_System010", 11, "int(__thiscall*)(void*, int, const char*, int)")
    new_char_arr = libs.ffi.typeof("char[?]")

    helps.link = function(link)
        panorama.open().SteamOverlayAPI.OpenExternalBrowserURL(link)
    end

    local ui_set_cache = {}
    helps.ui_set = function(ref, val)
        if ui_set_cache[ref] == val then return end
        ui_set_cache[ref] = val
        ui.set(ref, val)
    end

    helps.ui_cache_clear = function()
        ui_set_cache = {}
    end

    helps.normalize_yaw = function(yaw)
        if yaw >= -180 and yaw <= 180 then return yaw end
        return (yaw + 180) % 360 - 180
    end

    helps.frametime = function()
        local _ft = globals.frametime() * 8
        return _ft
    end 

    helps.lerp = function(a, b, t)
        return a + (b - a) * t
    end

    local _fmt, _abs, _cos, _min, _tconcat = string.format, math.abs, math.cos, math.min, table.concat
    local _grad_buf = {}

    helps.RGBAtoHEX = function(redArg, greenArg, blueArg, alphaArg)
        return _fmt('%.2x%.2x%.2x%.2x', redArg, greenArg, blueArg, alphaArg)
    end
    
    helps.gradient_text = function(time, str, r, g, b, a, r2, g2, b2, a2)
        local n = #str
        if n == 0 then return "" end
        local denom = n > 1 and (n - 1) or 1
        local r_add = r2 - r
        local g_add = g2 - g
        local b_add = b2 - b
        local a_add = a2 - a
        local out_i = 1

        for i = 1, n do
            local c = _abs(_cos((i - 1) / denom + time))
            _grad_buf[out_i] = "\a" .. _fmt('%.2x%.2x%.2x%.2x', r + r_add * c, g + g_add * c, b + b_add * c, a + a_add * c)
            _grad_buf[out_i + 1] = str:sub(i, i)
            out_i = out_i + 2
        end
        for i = out_i, #_grad_buf do _grad_buf[i] = nil end

        return _tconcat(_grad_buf)
    end

    helps.math_lerp = function(start, end_pos, time)
        if start == end_pos then
            return end_pos
        end

        local raw_ft = globals.frametime()
        local frametime = raw_ft * 170
        time = time * _min(frametime, 2.2222222222222)

        local val = start + (end_pos - start) * raw_ft * time

        if _abs(val - end_pos) < 0.01 then
            return end_pos
        end

        return val
    end

    helps.anim_old = function(name, new_value, speed, init)
        speed = speed or animation.base_speed
    
        if animation.list[name] == nil then
            animation.list[name] = (init and init) or 0
        end
    
        animation.list[name] = helps.math_lerp(animation.list[name], new_value, speed)
        
        return animation.list[name]
    end

    helps.contains = function(tbl, val) 
        for i=1, #tbl do
            if tbl[i] == val then return true end 
        end 
        return false 
    end
     
    helps.angle_forward = function(angle)
        local sin_pitch, cos_pitch = math.sin(math.rad(angle[1])), math.cos(math.rad(angle[1]))
        local sin_yaw, cos_yaw = math.sin(math.rad(angle[2])), math.cos(math.rad(angle[2]))
    
        return {cos_pitch * cos_yaw, cos_pitch * sin_yaw, -sin_pitch}
    end

    helps.is_xmas_theme = function()
        return menu and menu.misc and menu.misc.visuals and menu.misc.visuals.theme
            and menu.misc.visuals.theme.mode and menu.misc.visuals.theme.mode:get() == "Xmas"
    end

    helps.get_accent_rgb = function()
        local theme = menu and menu.misc and menu.misc.visuals and menu.misc.visuals.theme
        local mode = theme and theme.mode and theme.mode:get() or "GameSense"
        if mode == "Xmas" then
            return 110, 195, 255, 255
        elseif mode == "Custom" and theme and theme.color then
            local r, g, b, a = theme.color:get()
            return r or 110, g or 195, b or 255, a or 255
        end
        local r, g, b, a = ui.get(reference.misc.settings.menu_color[1])
        return r or 201, g or 164, b or 164, a or 255
    end

    helps.print_log = function(text, text2)
        local r, g, b = helps.get_accent_rgb()
        client.color_log(r, g, b, "[".. script_info.name .."] \0")
        client.color_log(255, 255, 255, text .. " \0")
        client.color_log(r, g, b, text2)
    end

    local function toticks(t)
        local ti = globals.tickinterval()
        if not ti or ti <= 0 then return 0 end
        return math.floor(0.5 + ((t or 0) / ti))
    end

    dt_charged = true
    helps.check_charge = function()
        local lp = entity.get_local_player()
        if not lp or not entity.is_alive(lp) then
            dt_charged = true
            return
        end
        local m_nTickBase = entity.get_prop(lp, 'm_nTickBase')
        if type(m_nTickBase) ~= "number" then
            dt_charged = true
            return
        end
        local client_latency = client.latency() or 0
        local shift = math.floor(m_nTickBase - globals.tickcount() - 3 - toticks(client_latency) * 0.5 + 0.5 * (client_latency * 10))
        local wanted = -14 + ((ui.get(reference.rage.aimbot.dt_limit) or 1) - 1) + 3
        dt_charged = shift <= wanted
    end

    helps.clipboard_get = function()
        len = native_GetClipboardTextCount()

        if len > 0 then
            local char_arr = new_char_arr(len)
            native_GetClipboardText(0, char_arr, len)
            return libs.ffi.string(char_arr, len-1)
        end
    
    end


    helps.clipboard_set = function(text)
        text = tostring(text)

	    native_SetClipboardText(text, string.len(text))
    
    end


    helps.is_scoreboard_open = function()
        return client.key_state(0x09)
    end


end

--------------------------------------------------------------------------
--                                 MENU                                 --
--------------------------------------------------------------------------

local menu_elements = { } do
    groups = {
        antiaim = libs.pui.group("AA", "anti-aimbot angles"),
        fakelag = libs.pui.group("AA", "fake lag"),
        other = libs.pui.group("AA", "other"),
    }

    do
        local mr, mg, mb = ui.get(reference.misc.settings.menu_color[1])
        if type(mr) == "number" and type(mg) == "number" and type(mb) == "number" then
            libs.pui.accent = helps.RGBAtoHEX(mr, mg, mb, 255)
        end
    end

    condition_list = {
        [1] = "Shared", [2] = "Standing", [3] = "Running", [4] = "Walking",
        [5] = "Crouching", [6] = "Sneaking", [7] = "Air", [8] = "Air Crouch",
        [9] = "Fake Duck", [10] = "Fakelag", [11] = "Manual", [12] = "Freestanding",
        [13] = "Backstab", [14] = "Height", [15] = "High Distance", [16] = "Legit",
    }
    aa_builder = {}

    log_date = "26.12.26"
    logs = {
        "RELEASED SCRIPTS(ALL)!!!",
        "added XMAS Themes",
        "fixed config importer",
        "fixed custom scope overlay",
        "added skeet slowed down indicator",
    }

    local nav_brand = groups.antiaim:label("\vselene.dev \a7E7E8AFF· " .. script_info.version)
    local nav_tab = groups.antiaim:slider("\n_ms_tab", 1, 5, 1, true, "", 1, {
        [1] = "home",
        [2] = "antiaim",
        [3] = "rage",
        [4] = "visuals",
        [5] = "misc",
    })
    local nav_aa_sub = groups.antiaim:slider("\n_ms_aa_sub", 0, 2, 0, true, "", 1, {
        [0] = "builder",
        [1] = "helpers",
        [2] = "hotkeys",
    })
    local nav_rage_sub = groups.antiaim:slider("\n_ms_rage_sub", 0, 1, 0, true, "", 1, {
        [0] = "aimbot",
        [1] = "logs & safety",
    })
    local nav_vis_sub = groups.antiaim:slider("\n_ms_vis_sub", 0, 1, 0, true, "", 1, {
        [0] = "screen",
        [1] = "local & world",
    })
    local nav_misc_sub = groups.antiaim:slider("\n_ms_misc_sub", 0, 1, 0, true, "", 1, {
        [0] = "misc",
        [1] = "helpers",
    })
    local nav_gap = groups.antiaim:label(" ")

    menu = {
        nav = {
            brand = nav_brand,
            tab = nav_tab,
            aa_sub = nav_aa_sub,
            rage_sub = nav_rage_sub,
            vis_sub = nav_vis_sub,
            misc_sub = nav_misc_sub,
            gap = nav_gap,
        },

        home = {
            info = {
                welcome = groups.antiaim:label("welcome to \vselene.ws"),
                user = groups.antiaim:label("user · \v" .. tostring(script_info.user)),
                build = groups.antiaim:label("build · \v" .. tostring(script_info.version)),
                air = groups.antiaim:label("  "),
                selector = {
                    state = nav_tab,
                },
                discord = groups.fakelag:button("\vdiscord", function() end),
            },

            change_log = {
                category_name = groups.fakelag:label("\vchangelog \a7E7E8AFF· " .. log_date),
                air = groups.fakelag:label("   "),
            },

            configs = {
                list = groups.antiaim:listbox("\n_ms_cfg_list", {}),
                input = groups.antiaim:textbox("config name"),
                load = groups.antiaim:button("\vload", function() end),
                save = groups.antiaim:button("\vsave", function() end),
                create = groups.antiaim:button("\vcreate", function() end),
                import = groups.antiaim:button("\vimport", function() end),
                export = groups.antiaim:button("\vexport", function() end),
                delete = groups.antiaim:button("\aE85D5DFFdelete", function() end),
            }
        },

        antiaim = {
            builder = {
                condition_list = groups.antiaim:combobox("condition", condition_list),
            },

            helpers = {
                fakelag = {
                    enabled = groups.antiaim:checkbox("fake lag", 0x00),
                    amount = groups.antiaim:combobox("fakelag type", {"Dynamic", "Maximum", "Fluctuate"}),
                    limit = groups.antiaim:slider("fakelag limit", 1, 15, 1),
                    variance = groups.antiaim:slider("fakelag variance", 0, 100, 1, 1, "%"),
                },

                other = {
                    slow_motion = groups.antiaim:checkbox("slow motion", 0x00),
                    leg_movement = groups.antiaim:combobox("leg movement", {"Off", "Always Slide", "Never Slide"}),
                    on_shot_aa = groups.antiaim:checkbox("on shot anti-aim", 0x00),
                    fake_flick = groups.antiaim:checkbox("fake flick"),
                    fake_flick_key = groups.antiaim:hotkey("fake flick key"),
                    fake_flick_side = groups.antiaim:combobox("flick side", {"Auto", "Left", "Right"}),
                    fake_flick_default_side = groups.antiaim:combobox("default flick side", {"Left", "Right"}),
                    fake_flick_duration = groups.antiaim:slider("flick duration", 1, 13, 1, 1, "t"),
                    antibrute = groups.antiaim:checkbox("anti-bruteforce"),
                    antibrute_method = groups.antiaim:combobox("bruteforce method", {"Invert", "Shift", "Random"}),
                    antibrute_shift = groups.antiaim:slider("bruteforce shift", 5, 60, 20, 1, "°"),
                    antibrute_duration = groups.antiaim:slider("bruteforce duration", 0, 15, 4, 1, "s"),
                }
            },

            other = {
                freestanding = {
                    enabled = groups.antiaim:hotkey("freestanding"),
                    freestand_static = groups.antiaim:checkbox("static freestand"),
                },

                manuals = {
                    enabled = groups.antiaim:checkbox("manuals"),
                    manual_static = groups.antiaim:checkbox("static manual"),
                    manual_left = groups.antiaim:hotkey("manual left"),
                    manual_right = groups.antiaim:hotkey("manual right"),
                    manual_forward = groups.antiaim:hotkey("manual forward"),
                    manual_reset = groups.antiaim:hotkey("manual reset"),
                },

                aa_tweakers = {
                    avoid_backstab = groups.antiaim:checkbox("avoid backstab"),
                    avoid_distance = groups.antiaim:slider("\n_ms_avoid_dist", 150, 300, 200, true, "ft", 1),
                    safe_head = groups.antiaim:checkbox("safe head"),
                },

                fast_ladder = {
                    enabled = groups.antiaim:checkbox("fast ladder"),
                    types = groups.antiaim:multiselect("ladder modes", {"Ascending", "Descending"}),
                },

                anim_breaker = {
                    enabled = groups.antiaim:checkbox("anim breakers"),
                    a_ground = groups.antiaim:combobox("legs on ground", "Disabled", "Walking"),
                    a_air = groups.antiaim:combobox("legs in air", "Disabled", "Static", "Walking"),
                    a_other = groups.antiaim:multiselect("other animations", "Pitch 0 on Land", "Move Lean", "Earthquake"),
                    a_move_lean = groups.antiaim:slider("move lean amount", 0, 100, 0, 1, "%")
                },

                warmup_aa = {
                    enabled = groups.antiaim:checkbox("warmup anti-aim"),
                    force_on = groups.antiaim:multiselect("warmup triggers", {"On Round End", "On Warmup"}),
                }
            }
        },

        misc = {
            features = {
                autobuy = {
                    enabled = groups.antiaim:checkbox("autobuy"),
                    fast_buy = groups.antiaim:checkbox("fast buy primary"),
                    balance = groups.antiaim:slider("min balance", 0, 16000, 0, true, "$", 1),
                    primary = groups.antiaim:combobox("primary weapon", {"None", "AWP", "Auto", "Scout"}),
                    second = groups.antiaim:combobox("secondary weapon", {"None", "Deagle | R8", "Dualies", "P250", "CZ | FN57 | Tec9"}),
                    nades = groups.antiaim:multiselect("grenades", {'Molotov', 'Hegrenade', 'Smokegrenade'}),
                    other = groups.antiaim:multiselect("gear", {'Vesthelm', 'Vest', 'Taser', 'Defuser'}),
                },

                thirdperson = {
                    enabled = groups.antiaim:checkbox("thirdperson distance"),
                    distance = groups.antiaim:slider("\n_ms_tp_dist", 30, 200, 150),
                },

                clantag = {
                    enabled = groups.antiaim:checkbox("clantag"),
                    type = groups.antiaim:combobox("clantag style", {"None", "@dreamers", "selene[recode]"}),
                },

                aspect_ratio = {
                    enabled = groups.antiaim:checkbox("aspect ratio"),
                    ratio = groups.antiaim:slider("\n_ms_aspect", 0.01, 200, 200, 0.01, "", 0.01),
                },

                baim_and_safe = {
                    enabled = groups.antiaim:checkbox("baim & safe point"),
                    priority = groups.antiaim:checkbox("high priority"),
                    esp_flags = groups.antiaim:checkbox("esp flags"),
                    value_baim = groups.antiaim:slider("baim > hp", 0, 100, 0),
                    value_safe = groups.antiaim:slider("safe > hp", 0, 100, 0),
                },

                auto_delay = {
                    enabled = groups.antiaim:checkbox("auto delay weapon"),
                    weapon = groups.antiaim:multiselect("delay weapons", {'SSG 08', 'R8 Revolver', 'Zeus', 'Pistol', 'Shotgun', 'AWP', 'G3SG1 / SCAR-20', 'Rifles', 'Desert Eagle'}),
                    disable_on_crouch = groups.antiaim:checkbox("disable on crouch"),
                },

                console = {
                    enabled = groups.antiaim:checkbox("console commands"),
                    disabled_chat = groups.antiaim:checkbox("disable chat"),
                    enemy_mute = groups.antiaim:checkbox("mute enemy team"),
                    filter = groups.antiaim:checkbox("console filter"),
                },

                trash_talk = {
                    enabled = groups.antiaim:checkbox("trash talk"),
                    types = groups.antiaim:multiselect("trash talk events", {"kill", "death", "revenge", "1"}),
                },

                edge_stop = {
                    enabled = groups.antiaim:checkbox("edge stop", 0x00)
                }
            },

            ragebot = {
                doubletap_improve = {
                    enabled = groups.antiaim:checkbox("double tap improve"),
                },

                on_shot_fix = {
                    enabled = groups.antiaim:checkbox("fix on shot anti-aim"),
                },

                dormant_aimbot = {
                    enabled = groups.antiaim:checkbox("dormant aimbot"),
                    hotkey = groups.antiaim:hotkey("dormant aimbot key"),
                    hitboxes = groups.antiaim:multiselect("dormant hitboxes", {"Head", "Chest", "Stomach", "Legs"}),
                    accuracy = groups.antiaim:slider("dormant accuracy", 30, 100, 70, 1, "%"),
                    minimum_damage = groups.antiaim:slider("dormant min damage", 0, 130, 1, 1),
                    indicator = groups.antiaim:checkbox("dormant indicator"),
                },

                ssg08_air = {
                    enabled = groups.antiaim:checkbox("ssg-08 air stop"),
                    override_air_settings = groups.antiaim:checkbox("override air settings"),
                    hit_chance = groups.antiaim:slider("air hit chance", 0, 100, 70, 1, "%"),
                    minimum_damage = groups.antiaim:slider("air min damage", 0, 100, 1, 1),
                    timing = groups.antiaim:combobox("brake timing", {"Near apex", "Descending", "Any airborne", "Off"}),
                    strength = groups.antiaim:slider("brake strength", 10, 100, 100, 1, "%"),
                    respect_movement = groups.antiaim:checkbox("respect movement keys"),
                },

                aimbot_logs = {
                    enabled = groups.antiaim:checkbox("aimbot logs"),
                    input = groups.antiaim:multiselect("log output", {"Console", "Screen"}),
                    events = groups.antiaim:multiselect("log events", {
                        "Hit", "Miss", "Hurt", "Purchase", "Evade", "Presets", "Anti-bruteforce"
                    }),
                    avatars = groups.antiaim:checkbox("steam avatars"),
                    blur = groups.antiaim:checkbox("log blur"),
                },
            },

            visuals = {
                theme = {
                    mode = groups.antiaim:combobox("accent color", {"GameSense", "Custom", "Xmas"}),
                    color = groups.antiaim:color_picker("\n_ms_accent_clr", 110, 195, 255, 255),
                },

                screen_indicators = {
                    enabled = groups.antiaim:checkbox("crosshair indicators"),
                    style = groups.antiaim:combobox("indicator style", {"Original", "Pixel", "Pretty"}),
                    pretty_color = groups.antiaim:color_picker("\n_ms_pretty_clr", 172, 167, 209, 255),
                },

                manual_arrows = {
                    enabled = groups.antiaim:checkbox("manual arrows", {172, 167, 209, 255}),
                    style = groups.antiaim:combobox("arrows style", {"TeamSkeet", "Minimal", "Chevron", "Triangle"}),
                    distance = groups.antiaim:slider("arrows distance", 25, 120, 48, 1, "px"),
                    size = groups.antiaim:slider("arrows size", 6, 26, 11, 1, "px"),
                    show_inactive = groups.antiaim:checkbox("always show arrows", {20, 20, 26, 125}),
                    desync_bar = groups.antiaim:checkbox("desync side bar", {255, 255, 255, 230}),
                },

                watermark = {
                    enabled = groups.antiaim:checkbox("watermark"),
                    style = groups.antiaim:combobox("watermark style", {"Classic", "Modern"}),
                    elements = groups.antiaim:multiselect("classic elements", {"Username", "Build", "Time", "Ping"}),
                    gs_elements = groups.antiaim:multiselect("modern elements", {"Logo", "Username", "Build", "FPS", "Tickrate", "Ping", "Time"}),
                    time_format = groups.antiaim:combobox("time format", {"24h", "12h"}),
                    steam_avatar = groups.antiaim:checkbox("watermark avatar"),
                    blur = groups.antiaim:checkbox("watermark blur"),
                    hide_logo = groups.antiaim:checkbox("hide logo"),
                    girl = groups.antiaim:checkbox("selene girl"),
                    color = groups.antiaim:color_picker("\n_ms_wm_clr", 201, 164, 164, 255),
                },

                custom_scope = {
                    enabled = groups.antiaim:checkbox("custom scope"),
                    scopetype = groups.antiaim:combobox("scope type", {"Default", "Inverted"}),
                    scopeGap = groups.antiaim:slider("scope gap", 4, 300, 5, 1, "px"),
                    scopeLength = groups.antiaim:slider("scope length", 2, 300, 120, 1, "px"),
                    scopeColor = groups.antiaim:color_picker("\n_ms_scope_clr", 255, 255, 255, 255),
                },

                awall_crosshair = {
                    enabled = groups.antiaim:checkbox("awall crosshair"),
                },

                bullet_tracer = {
                    enabled = groups.antiaim:checkbox("bullet tracer", {255, 255, 255, 255}),
                    width = groups.antiaim:slider("tracer width", 1, 10, 3, 1, "px"),
                    duration = groups.antiaim:slider("tracer duration", 500, 4000, 2000, 1, "ms"),
                },

                netgraph = {
                    enabled = groups.antiaim:checkbox("netgraph"),
                    color = groups.antiaim:color_picker("\n_ms_ng_clr", 229, 229, 178, 255),
                    font = groups.antiaim:combobox("netgraph font", {"Default", "Small", "Bold"}),
                    display = groups.antiaim:multiselect("netgraph info", {"Framerate", "Connection", "Server response"}),
                    offset = groups.antiaim:slider("netgraph offset", 0, 100, 66, 1, "%"),
                },

                healthshot = {
                    enabled = groups.antiaim:checkbox("healthshot effect"),
                },

                hitrate = {
                    enabled = groups.antiaim:checkbox("hit/miss ratio"),
                },

                console_modulation = {
                    enabled = groups.antiaim:checkbox("console modulation", {20, 25, 30, 150}),
                },
                dmg_indicator = {
                    enabled = groups.antiaim:checkbox("damage indicator", {255, 255, 255, 255}),
                },
                enemy_dmg_print = {
                    enabled = groups.antiaim:checkbox("3d damage marker"),
                },
                slowed_down = {
                    enabled = groups.antiaim:checkbox("slowed down"),
                },
            }
        }
    }

    for i, log_text in ipairs(logs) do
        menu.home.change_log["log"..i] = groups.fakelag:label("\a7E7E8AFF· \r" .. log_text)
    end

    local condition_name_to_idx = {}
    for i = 1, #condition_list do
        condition_name_to_idx[condition_list[i]] = i
    end

    local aa_ui = {
        enable = groups.antiaim:checkbox("\voverride condition"),
        pitch = groups.antiaim:combobox("pitch", {"Off", "Down", "Up", "Zero", "Custom", "Random"}),
        pitch_custom = groups.antiaim:slider("pitch angle", -89, 89, 0, true, "°"),
        pitch_random_min = groups.antiaim:slider("pitch min", -89, 89, -45, true, "°"),
        pitch_random_max = groups.antiaim:slider("pitch max", -89, 89, 45, true, "°"),
        yaw = groups.antiaim:combobox("yaw base", {"Backward", "Static ", "At targets", "Local view"}),
        yaw_type = groups.antiaim:combobox("yaw mode", {"Static ", "L&R", "Spin", "Random", "X-Way"}),
        angle_yaw = groups.antiaim:slider("yaw offset", -180, 180, 0, true, "°"),
        left_yaw = groups.antiaim:slider("left yaw", -180, 180, 0, true, "°"),
        right_yaw = groups.antiaim:slider("right yaw", -180, 180, 0, true, "°"),
        yaw_spin_speed = groups.antiaim:slider("spin speed", 1, 30, 10),
        yaw_random_min = groups.antiaim:slider("yaw min", -180, 180, -90, true, "°"),
        yaw_random_max = groups.antiaim:slider("yaw max", -180, 180, 90, true, "°"),
        yaw_way_count = groups.antiaim:slider("x-way count", 2, 10, 3),
        yaw_way_delay = groups.antiaim:slider("x-way delay", 1, 16, 2, 1, "t"),
        yaw_way_step = groups.antiaim:slider("x-way step", -180, 180, 60, true, "°"),
        yaw_way_manual = groups.antiaim:checkbox("custom x-way"),
        yaw_way_1 = groups.antiaim:slider("way 1", -180, 180, -60, true, "°"),
        yaw_way_2 = groups.antiaim:slider("way 2", -180, 180, 0, true, "°"),
        yaw_way_3 = groups.antiaim:slider("way 3", -180, 180, 60, true, "°"),
        yaw_way_4 = groups.antiaim:slider("way 4", -180, 180, -60, true, "°"),
        yaw_way_5 = groups.antiaim:slider("way 5", -180, 180, 0, true, "°"),
        yaw_way_6 = groups.antiaim:slider("way 6", -180, 180, 60, true, "°"),
        yaw_way_7 = groups.antiaim:slider("way 7", -180, 180, 0, true, "°"),
        lr_randomization = groups.antiaim:slider("randomization", 0, 100, 0, 1, "%"),
        delayed = groups.antiaim:checkbox("delay switch"),
        delay_type = groups.antiaim:combobox("delay mode", {"Default", "Custom", "Random"}),
        body_yaw_delay = groups.antiaim:slider("delay ticks", 2, 16, 2, 1, "t"),
        delay_random_min = groups.antiaim:slider("delay min", 1, 16, 2, 1, "t"),
        delay_random_max = groups.antiaim:slider("delay max", 1, 16, 8, 1, "t"),
        stages_delay = groups.antiaim:slider("delay stages", 3, 10, 3),
        delay_1 = groups.antiaim:slider("stage 1", 1, 16, 1, 1, "t"),
        delay_2 = groups.antiaim:slider("stage 2", 1, 16, 1, 1, "t"),
        delay_3 = groups.antiaim:slider("stage 3", 1, 16, 1, 1, "t"),
        delay_4 = groups.antiaim:slider("stage 4", 1, 16, 1, 1, "t"),
        delay_5 = groups.antiaim:slider("stage 5", 1, 16, 1, 1, "t"),
        delay_6 = groups.antiaim:slider("stage 6", 1, 16, 1, 1, "t"),
        delay_7 = groups.antiaim:slider("stage 7", 1, 16, 1, 1, "t"),
        delay_8 = groups.antiaim:slider("stage 8", 1, 16, 1, 1, "t"),
        delay_9 = groups.antiaim:slider("stage 9", 1, 16, 1, 1, "t"),
        delay_10 = groups.antiaim:slider("stage 10", 1, 16, 1, 1, "t"),

        yaw_jitter = groups.antiaim:combobox("modifier", {"Off", "Center", "Offset", "Random", "Skitter", "Jitter", "Spin", "X Way", "Sway", "Rotate"}),
        yaw_jitter_degree = groups.antiaim:slider("modifier degree", -90, 90, 0, true, "°"),
        yaw_jitter_randomization = groups.antiaim:slider("modifier rand", -90, 90, 0, true, "°"),
        yaw_jitter_randomization_degree = groups.antiaim:slider("modifier rand deg", -90, 90, 0, true, "°"),
        yaw_jitter_min = groups.antiaim:slider("modifier min", -90, 90, -30, true, "°"),
        yaw_jitter_max = groups.antiaim:slider("modifier max", -90, 90, 30, true, "°"),
        yaw_jitter_add = groups.antiaim:checkbox("add yaw per side"),
        yaw_jitter_add_left = groups.antiaim:slider("add left", -60, 60, 0, true, "°"),
        yaw_jitter_add_right = groups.antiaim:slider("add right", -60, 60, 0, true, "°"),

        body_yaw = groups.antiaim:combobox("body yaw", {"Off", "Opposite", "Jitter", "Static", "Random", "Sway", "Ticks", "Random Ticks", "Side Based"}),
        body_yaw_amount = groups.antiaim:slider("body yaw amount", -60, 60, 30, true, "°"),

        line5 = groups.antiaim:label("\a7E7E8AFF· \vdefensive\a7E7E8AFF ·"),

        static_fakelag = groups.antiaim:checkbox("static fakelag"),
        force_defensive = groups.antiaim:checkbox("force defensive"),

        defensive_pitch = groups.antiaim:combobox("defensive pitch", {"Disabled", "Custom", "Jitter", "Spin", "Random", "Up", "Down", "Zero", "Switch", "Random Static", "Sway", "Camera", "At Target", "Swap", "Selenic"}),
        defensive_pitch_custom = groups.antiaim:slider("def pitch angle", -89, 89, 0, true, "°"),
        defensive_pitch_jitter = groups.antiaim:slider("def pitch 1", -89, 89, 0, true, "°"),
        defensive_pitch_jitter_2 = groups.antiaim:slider("def pitch 2", -89, 89, 0, true, "°"),
        defensive_pitch_jitter_delay = groups.antiaim:slider("def pitch delay", 2, 16, 2, 1, "t"),
        defensive_pitch_spin = groups.antiaim:slider("def spin from", -89, 89, 0, true, "°"),
        defensive_pitch_spin_2 = groups.antiaim:slider("def spin to", -89, 89, 0, true, "°"),
        defensive_pitch_spin_speed = groups.antiaim:slider("def pitch speed", 1, 20, 1),
        defensive_pitch_random = groups.antiaim:slider("def pitch min", -89, 89, 0, true, "°"),
        defensive_pitch_random_2 = groups.antiaim:slider("def pitch max", -89, 89, 0, true, "°"),

        defensive_yaw = groups.antiaim:combobox("defensive yaw", {"Disabled", "Custom", "Jitter", "Spin", "Random", "Left/Right", "Side Based", "Flow", "Switch", "Static", "Random Jitter", "Spin Jitter", "Sway", "Timed Side", "Camera", "At Target", "Swap", "Peek Side"}),
        defensive_yaw_custom = groups.antiaim:slider("def yaw angle", -180, 180, 0, true, "°"),
        defensive_yaw_lr_left = groups.antiaim:slider("def yaw left", -180, 180, 0, true, "°"),
        defensive_yaw_lr_right = groups.antiaim:slider("def yaw right", -180, 180, 0, true, "°"),
        defensive_yaw_lr_delay = groups.antiaim:checkbox("def lr delay"),
        defensive_yaw_lr_delay_1 = groups.antiaim:slider("def delay 1", 1, 14, 1, 1, "t"),
        defensive_yaw_lr_delay_2 = groups.antiaim:slider("def delay 2", 1, 14, 1, 1, "t"),
        defensive_yaw_jitter = groups.antiaim:slider("def yaw 1", -180, 180, 0, true, "°"),
        defensive_yaw_jitter_2 = groups.antiaim:slider("def yaw 2", -180, 180, 0, true, "°"),
        defensive_yaw_jitter_delay = groups.antiaim:slider("def yaw delay", 2, 16, 2, 1, "t"),
        defensive_yaw_spin_speed = groups.antiaim:slider("def yaw speed", 1, 30, 1),
        defensive_yaw_random = groups.antiaim:slider("def yaw min", -180, 180, 0, true, "°"),
        defensive_yaw_random_2 = groups.antiaim:slider("def yaw max", -180, 180, 0, true, "°"),
        defensive_yaw_flow_min = groups.antiaim:slider("flow left", -180, 180, -55, true, "°"),
        defensive_yaw_flow_max = groups.antiaim:slider("flow right", -180, 180, 55, true, "°"),
        defensive_yaw_flow_swing = groups.antiaim:slider("flow swing", -180, 180, 42, true, "°"),
        defensive_yaw_flow_speed = groups.antiaim:slider("flow speed", 1, 30, 8),
        defensive_yaw_left_delay = groups.antiaim:slider("left delay", 1, 14, 2, 1, "t"),
        defensive_yaw_right_delay = groups.antiaim:slider("right delay", 1, 14, 2, 1, "t"),
        defensive_yaw_left_random = groups.antiaim:slider("left rand", 0, 8, 0, 1, "t"),
        defensive_yaw_right_random = groups.antiaim:slider("right rand", 0, 8, 0, 1, "t"),
    }

    local aa_field_keys = {}
    local aa_field_defaults = {}
    for k, ctrl in pairs(aa_ui) do
        if k ~= "line5" then
            aa_field_keys[#aa_field_keys + 1] = k
            aa_field_defaults[k] = ctrl:get()
        end
    end

    local aa_states = {}
    local aa_selected_idx = 1
    local syncing_aa_ui = false

    local function sync_aa_ui_from_state()
        aa_selected_idx = condition_name_to_idx[menu.antiaim.builder.condition_list:get()] or 1
        local st = aa_states[aa_selected_idx]
        if not st then return end
        syncing_aa_ui = true
        for f = 1, #aa_field_keys do
            local k = aa_field_keys[f]
            if st[k] ~= nil then
                pcall(function() aa_ui[k]:set(st[k]) end)
            end
        end
        syncing_aa_ui = false
    end

    for i = 1, #condition_list do
        aa_states[i] = {}
        aa_builder[i] = {}
        for f = 1, #aa_field_keys do
            local k = aa_field_keys[f]
            local state_i = i
            aa_states[i][k] = aa_field_defaults[k]
            aa_builder[i][k] = {
                get = function()
                    return aa_states[state_i][k]
                end,
                set = function(_, val)
                    if val == nil then return end
                    aa_states[state_i][k] = val
                    if state_i == aa_selected_idx and aa_ui[k] then
                        local prev = syncing_aa_ui
                        syncing_aa_ui = true
                        pcall(function() aa_ui[k]:set(val) end)
                        syncing_aa_ui = prev
                    end
                end,
            }
        end
    end

    for f = 1, #aa_field_keys do
        local k = aa_field_keys[f]
        aa_ui[k]:set_callback(function()
            if syncing_aa_ui then return end
            local st = aa_states[aa_selected_idx]
            if st then
                st[k] = aa_ui[k]:get()
            end
        end)
    end

    menu.antiaim.builder.condition_list:set_callback(function()
        sync_aa_ui_from_state()
    end)

    menu_elements.export_aa_states = function()
        local out = {}
        for i = 1, #condition_list do
            local copy = {}
            local st = aa_states[i]
            for f = 1, #aa_field_keys do
                local k = aa_field_keys[f]
                copy[k] = st[k]
            end
            out[i] = copy
        end
        return out
    end

    menu_elements.import_aa_states = function(src)
        if type(src) ~= "table" then return end
        for i = 1, #condition_list do
            local dst = aa_states[i]
            local row = src[i]
            for f = 1, #aa_field_keys do
                local k = aa_field_keys[f]
                if type(row) == "table" and row[k] ~= nil then
                    dst[k] = row[k]
                else
                    dst[k] = aa_field_defaults[k]
                end
            end
        end
        sync_aa_ui_from_state()
    end

    menu.antiaim.helpers.other.fake_flick_key:set("Always on")
    menu.antiaim.other.warmup_aa.force_on:set({"On Round End", "On Warmup"})
    menu.misc.visuals.watermark.enabled:set(true)
    menu.misc.visuals.watermark.style:set("Classic")
    menu.misc.visuals.watermark.elements:set({"Username", "Build", "Time"})
    menu.misc.visuals.watermark.gs_elements:set({"Logo", "Username", "Build", "FPS", "Tickrate", "Ping", "Time"})
    menu.misc.visuals.watermark.time_format:set("24h")
    menu.misc.visuals.watermark.steam_avatar:set(true)
    menu.misc.visuals.watermark.blur:set(true)
    menu.misc.visuals.watermark.hide_logo:set(false)
    menu.misc.visuals.watermark.girl:set(true)
    menu.misc.ragebot.dormant_aimbot.hitboxes:set({"Head", "Chest", "Stomach", "Legs"})
    menu.misc.ragebot.ssg08_air.respect_movement:set(true)
    menu.misc.ragebot.aimbot_logs.enabled:set(true)
    menu.misc.ragebot.aimbot_logs.input:set({"Console", "Screen"})
    menu.misc.ragebot.aimbot_logs.events:set({
        "Hit", "Miss", "Hurt", "Purchase", "Evade", "Presets", "Anti-bruteforce"
    })
    menu.misc.ragebot.aimbot_logs.avatars:set(true)
    menu.misc.ragebot.aimbot_logs.blur:set(true)
    menu.misc.visuals.netgraph.display:set({"Framerate", "Connection", "Server response"})
    menu.misc.visuals.netgraph.display:set_callback(function()
        if #menu.misc.visuals.netgraph.display:get() == 0 then
            menu.misc.visuals.netgraph.display:set({"Framerate"})
        end
    end)
    menu.misc.visuals.screen_indicators.style:set("Original")
    menu.misc.visuals.manual_arrows.style:set("TeamSkeet")
    menu.misc.visuals.manual_arrows.show_inactive:set(true)
    menu.misc.visuals.manual_arrows.desync_bar:set(true)

    -- Tab & sub-tab visibility gates (Metaset slider navigation)
    local t_home = {nav_tab, 1}
    local t_aa   = {nav_tab, 2}
    local t_rage = {nav_tab, 3}
    local t_vis  = {nav_tab, 4}
    local t_misc = {nav_tab, 5}

    local s_aa_bld = {nav_aa_sub, 0}
    local s_aa_hlp = {nav_aa_sub, 1}
    local s_aa_key = {nav_aa_sub, 2}
    local s_rg_aim = {nav_rage_sub, 0}
    local s_rg_log = {nav_rage_sub, 1}
    local s_vs_scr = {nav_vis_sub, 0}
    local s_vs_loc = {nav_vis_sub, 1}
    local s_ms_gen = {nav_misc_sub, 0}
    local s_ms_hlp = {nav_misc_sub, 1}

    nav_aa_sub:depend(t_aa)
    nav_rage_sub:depend(t_rage)
    nav_vis_sub:depend(t_vis)
    nav_misc_sub:depend(t_misc)

    menu_visiblity = {
        home = {
            info = {
                menu.home.info.welcome:depend(t_home),
                menu.home.info.user:depend(t_home),
                menu.home.info.build:depend(t_home),
                menu.home.info.air:depend(t_home),
                menu.home.info.discord:depend(t_home),
            },

            change_log = {
                menu.home.change_log.category_name:depend(t_home),
                menu.home.change_log.air:depend(t_home),
            },

            configs = {
                menu.home.configs.list:depend(t_home),
                menu.home.configs.input:depend(t_home),
                menu.home.configs.load:depend(t_home),
                menu.home.configs.save:depend(t_home),
                menu.home.configs.create:depend(t_home),
                menu.home.configs.import:depend(t_home),
                menu.home.configs.export:depend(t_home),
                menu.home.configs.delete:depend(t_home),
            }
        },

        antiaim = {
            builder = {
                menu.antiaim.builder.condition_list:depend(t_aa, s_aa_bld),
            },

            helpers = {
                fakelag = {
                    menu.antiaim.helpers.fakelag.enabled:depend(t_aa, s_aa_hlp),
                    menu.antiaim.helpers.fakelag.amount:depend(t_aa, s_aa_hlp, {menu.antiaim.helpers.fakelag.enabled, true}),
                    menu.antiaim.helpers.fakelag.limit:depend(t_aa, s_aa_hlp, {menu.antiaim.helpers.fakelag.enabled, true}),
                    menu.antiaim.helpers.fakelag.variance:depend(t_aa, s_aa_hlp, {menu.antiaim.helpers.fakelag.enabled, true}),
                },

                other = {
                    menu.antiaim.helpers.other.slow_motion:depend(t_aa, s_aa_hlp),
                    menu.antiaim.helpers.other.leg_movement:depend(t_aa, s_aa_hlp, {menu.antiaim.helpers.other.slow_motion, true}),
                    menu.antiaim.helpers.other.on_shot_aa:depend(t_aa, s_aa_hlp),
                    menu.antiaim.helpers.other.fake_flick:depend(t_aa, s_aa_hlp),
                    menu.antiaim.helpers.other.fake_flick_key:depend(t_aa, s_aa_hlp, {menu.antiaim.helpers.other.fake_flick, true}),
                    menu.antiaim.helpers.other.fake_flick_side:depend(t_aa, s_aa_hlp, {menu.antiaim.helpers.other.fake_flick, true}),
                    menu.antiaim.helpers.other.fake_flick_default_side:depend(t_aa, s_aa_hlp, {menu.antiaim.helpers.other.fake_flick, true}, {menu.antiaim.helpers.other.fake_flick_side, "Auto"}),
                    menu.antiaim.helpers.other.fake_flick_duration:depend(t_aa, s_aa_hlp, {menu.antiaim.helpers.other.fake_flick, true}),
                    menu.antiaim.helpers.other.antibrute:depend(t_aa, s_aa_hlp),
                    menu.antiaim.helpers.other.antibrute_method:depend(t_aa, s_aa_hlp, {menu.antiaim.helpers.other.antibrute, true}),
                    menu.antiaim.helpers.other.antibrute_shift:depend(t_aa, s_aa_hlp, {menu.antiaim.helpers.other.antibrute, true}, {menu.antiaim.helpers.other.antibrute_method, function() return menu.antiaim.helpers.other.antibrute_method:get() ~= "Invert" end}),
                    menu.antiaim.helpers.other.antibrute_duration:depend(t_aa, s_aa_hlp, {menu.antiaim.helpers.other.antibrute, true}),
                }
            },

            other = {
                freestanding = {
                    menu.antiaim.other.freestanding.enabled:depend(t_aa, s_aa_key),
                    menu.antiaim.other.freestanding.freestand_static:depend(t_aa, s_aa_key),
                },

                manuals = {
                    menu.antiaim.other.manuals.enabled:depend(t_aa, s_aa_key),
                    menu.antiaim.other.manuals.manual_static:depend(t_aa, s_aa_key, {menu.antiaim.other.manuals.enabled, true}),
                    menu.antiaim.other.manuals.manual_left:depend(t_aa, s_aa_key, {menu.antiaim.other.manuals.enabled, true}),
                    menu.antiaim.other.manuals.manual_right:depend(t_aa, s_aa_key, {menu.antiaim.other.manuals.enabled, true}),
                    menu.antiaim.other.manuals.manual_forward:depend(t_aa, s_aa_key, {menu.antiaim.other.manuals.enabled, true}),
                    menu.antiaim.other.manuals.manual_reset:depend(t_aa, s_aa_key, {menu.antiaim.other.manuals.enabled, true}),
                },

                aa_tweakers = {
                    menu.antiaim.other.aa_tweakers.avoid_backstab:depend(t_aa, s_aa_key),
                    menu.antiaim.other.aa_tweakers.avoid_distance:depend(t_aa, s_aa_key, {menu.antiaim.other.aa_tweakers.avoid_backstab, true}),
                    menu.antiaim.other.aa_tweakers.safe_head:depend(t_aa, s_aa_key),
                },

                fast_ladder = {
                    menu.antiaim.other.fast_ladder.enabled:depend(t_aa, s_aa_key),
                    menu.antiaim.other.fast_ladder.types:depend(t_aa, s_aa_key, {menu.antiaim.other.fast_ladder.enabled, true}),
                },

                anim_breaker = {
                    menu.antiaim.other.anim_breaker.enabled:depend(t_vis, s_vs_loc),
                    menu.antiaim.other.anim_breaker.a_ground:depend(t_vis, s_vs_loc, {menu.antiaim.other.anim_breaker.enabled, true}),
                    menu.antiaim.other.anim_breaker.a_air:depend(t_vis, s_vs_loc, {menu.antiaim.other.anim_breaker.enabled, true}),
                    menu.antiaim.other.anim_breaker.a_other:depend(t_vis, s_vs_loc, {menu.antiaim.other.anim_breaker.enabled, true}),
                    menu.antiaim.other.anim_breaker.a_move_lean:depend(t_vis, s_vs_loc, {menu.antiaim.other.anim_breaker.enabled, true}, {menu.antiaim.other.anim_breaker.a_other, "Move Lean"}),
                },

                warmup_aa = {
                    menu.antiaim.other.warmup_aa.enabled:depend(t_aa, s_aa_key),
                    menu.antiaim.other.warmup_aa.force_on:depend(t_aa, s_aa_key, {menu.antiaim.other.warmup_aa.enabled, true}),
                },
            }
        },

        misc = {
            features = {
                autobuy = {
                    menu.misc.features.autobuy.enabled:depend(t_misc, s_ms_hlp),
                    menu.misc.features.autobuy.fast_buy:depend(t_misc, s_ms_hlp, {menu.misc.features.autobuy.enabled, true}),
                    menu.misc.features.autobuy.balance:depend(t_misc, s_ms_hlp, {menu.misc.features.autobuy.enabled, true}),
                    menu.misc.features.autobuy.primary:depend(t_misc, s_ms_hlp, {menu.misc.features.autobuy.enabled, true}),
                    menu.misc.features.autobuy.second:depend(t_misc, s_ms_hlp, {menu.misc.features.autobuy.enabled, true}),
                    menu.misc.features.autobuy.nades:depend(t_misc, s_ms_hlp, {menu.misc.features.autobuy.enabled, true}),
                    menu.misc.features.autobuy.other:depend(t_misc, s_ms_hlp, {menu.misc.features.autobuy.enabled, true}),
                },

                thirdperson = {
                    menu.misc.features.thirdperson.enabled:depend(t_vis, s_vs_loc),
                    menu.misc.features.thirdperson.distance:depend(t_vis, s_vs_loc, {menu.misc.features.thirdperson.enabled, true}),
                },

                clantag = {
                    menu.misc.features.clantag.enabled:depend(t_misc, s_ms_gen),
                    menu.misc.features.clantag.type:depend(t_misc, s_ms_gen, {menu.misc.features.clantag.enabled, true}),
                },

                aspect_ratio = {
                    menu.misc.features.aspect_ratio.enabled:depend(t_vis, s_vs_loc),
                    menu.misc.features.aspect_ratio.ratio:depend(t_vis, s_vs_loc, {menu.misc.features.aspect_ratio.enabled, true}),
                },

                baim_and_safe = {
                    menu.misc.features.baim_and_safe.enabled:depend(t_rage, s_rg_log),
                    menu.misc.features.baim_and_safe.priority:depend(t_rage, s_rg_log, {menu.misc.features.baim_and_safe.enabled, true}),
                    menu.misc.features.baim_and_safe.esp_flags:depend(t_rage, s_rg_log, {menu.misc.features.baim_and_safe.enabled, true}),
                    menu.misc.features.baim_and_safe.value_baim:depend(t_rage, s_rg_log, {menu.misc.features.baim_and_safe.enabled, true}),
                    menu.misc.features.baim_and_safe.value_safe:depend(t_rage, s_rg_log, {menu.misc.features.baim_and_safe.enabled, true}),
                },

                auto_delay = {
                    menu.misc.features.auto_delay.enabled:depend(t_rage, s_rg_log),
                    menu.misc.features.auto_delay.weapon:depend(t_rage, s_rg_log, {menu.misc.features.auto_delay.enabled, true}),
                    menu.misc.features.auto_delay.disable_on_crouch:depend(t_rage, s_rg_log, {menu.misc.features.auto_delay.enabled, true}),
                },

                console = {
                    menu.misc.features.console.enabled:depend(t_misc, s_ms_gen),
                    menu.misc.features.console.disabled_chat:depend(t_misc, s_ms_gen, {menu.misc.features.console.enabled, true}),
                    menu.misc.features.console.enemy_mute:depend(t_misc, s_ms_gen, {menu.misc.features.console.enabled, true}),
                    menu.misc.features.console.filter:depend(t_misc, s_ms_gen, {menu.misc.features.console.enabled, true}),
                },

                trash_talk = {
                    menu.misc.features.trash_talk.enabled:depend(t_misc, s_ms_gen),
                    menu.misc.features.trash_talk.types:depend(t_misc, s_ms_gen, {menu.misc.features.trash_talk.enabled, true}),
                },

                edge_stop = {
                    menu.misc.features.edge_stop.enabled:depend(t_misc, s_ms_hlp),
                }
            },

            ragebot = {
                doubletap_improve = {
                    menu.misc.ragebot.doubletap_improve.enabled:depend(t_rage, s_rg_aim),
                },

                on_shot_fix = {
                    menu.misc.ragebot.on_shot_fix.enabled:depend(t_rage, s_rg_aim),
                },

                aimbot_logs = {
                    menu.misc.ragebot.aimbot_logs.enabled:depend(t_rage, s_rg_log),
                    menu.misc.ragebot.aimbot_logs.input:depend(t_rage, s_rg_log, {menu.misc.ragebot.aimbot_logs.enabled, true}),
                    menu.misc.ragebot.aimbot_logs.events:depend(t_rage, s_rg_log, {menu.misc.ragebot.aimbot_logs.enabled, true}),
                    menu.misc.ragebot.aimbot_logs.avatars:depend(t_rage, s_rg_log, {menu.misc.ragebot.aimbot_logs.enabled, true}),
                    menu.misc.ragebot.aimbot_logs.blur:depend(t_rage, s_rg_log, {menu.misc.ragebot.aimbot_logs.enabled, true}),
                },

                dormant_aimbot = {
                    menu.misc.ragebot.dormant_aimbot.enabled:depend(t_rage, s_rg_aim),
                    menu.misc.ragebot.dormant_aimbot.hotkey:depend(t_rage, s_rg_aim, {menu.misc.ragebot.dormant_aimbot.enabled, true}),
                    menu.misc.ragebot.dormant_aimbot.hitboxes:depend(t_rage, s_rg_aim, {menu.misc.ragebot.dormant_aimbot.enabled, true}),
                    menu.misc.ragebot.dormant_aimbot.accuracy:depend(t_rage, s_rg_aim, {menu.misc.ragebot.dormant_aimbot.enabled, true}),
                    menu.misc.ragebot.dormant_aimbot.minimum_damage:depend(t_rage, s_rg_aim, {menu.misc.ragebot.dormant_aimbot.enabled, true}),
                    menu.misc.ragebot.dormant_aimbot.indicator:depend(t_rage, s_rg_aim, {menu.misc.ragebot.dormant_aimbot.enabled, true}),
                },

                ssg08_air = {
                    menu.misc.ragebot.ssg08_air.enabled:depend(t_rage, s_rg_aim),
                    menu.misc.ragebot.ssg08_air.timing:depend(t_rage, s_rg_aim, {menu.misc.ragebot.ssg08_air.enabled, true}),
                    menu.misc.ragebot.ssg08_air.strength:depend(t_rage, s_rg_aim, {menu.misc.ragebot.ssg08_air.enabled, true}),
                    menu.misc.ragebot.ssg08_air.respect_movement:depend(t_rage, s_rg_aim, {menu.misc.ragebot.ssg08_air.enabled, true}),
                    menu.misc.ragebot.ssg08_air.override_air_settings:depend(t_rage, s_rg_aim, {menu.misc.ragebot.ssg08_air.enabled, true}),
                    menu.misc.ragebot.ssg08_air.hit_chance:depend(t_rage, s_rg_aim, {menu.misc.ragebot.ssg08_air.enabled, true}, {menu.misc.ragebot.ssg08_air.override_air_settings, true}),
                    menu.misc.ragebot.ssg08_air.minimum_damage:depend(t_rage, s_rg_aim, {menu.misc.ragebot.ssg08_air.enabled, true}, {menu.misc.ragebot.ssg08_air.override_air_settings, true}),
                },
            },

            visuals = {
                screen_indicators = {
                    menu.misc.visuals.screen_indicators.enabled:depend(t_vis, s_vs_scr),
                    menu.misc.visuals.screen_indicators.style:depend(t_vis, s_vs_scr, {menu.misc.visuals.screen_indicators.enabled, true}),
                    menu.misc.visuals.screen_indicators.pretty_color:depend(t_vis, s_vs_scr, {menu.misc.visuals.screen_indicators.enabled, true}, {menu.misc.visuals.screen_indicators.style, "Pretty"}),
                },

                theme = {
                    menu.misc.visuals.theme.mode:depend(t_vis, s_vs_scr),
                    menu.misc.visuals.theme.color:depend(t_vis, s_vs_scr, {menu.misc.visuals.theme.mode, "Custom"}),
                },

                manual_arrows = {
                    menu.misc.visuals.manual_arrows.enabled:depend(t_vis, s_vs_scr),
                    menu.misc.visuals.manual_arrows.style:depend(t_vis, s_vs_scr, {menu.misc.visuals.manual_arrows.enabled, true}),
                    menu.misc.visuals.manual_arrows.distance:depend(t_vis, s_vs_scr, {menu.misc.visuals.manual_arrows.enabled, true}),
                    menu.misc.visuals.manual_arrows.size:depend(t_vis, s_vs_scr, {menu.misc.visuals.manual_arrows.enabled, true}),
                    menu.misc.visuals.manual_arrows.show_inactive:depend(t_vis, s_vs_scr, {menu.misc.visuals.manual_arrows.enabled, true}),
                    menu.misc.visuals.manual_arrows.desync_bar:depend(t_vis, s_vs_scr, {menu.misc.visuals.manual_arrows.enabled, true}),
                },

                watermark = {
                    menu.misc.visuals.watermark.enabled:depend(t_vis, s_vs_scr),
                    menu.misc.visuals.watermark.style:depend(t_vis, s_vs_scr, {menu.misc.visuals.watermark.enabled, true}),
                    menu.misc.visuals.watermark.elements:depend(t_vis, s_vs_scr, {menu.misc.visuals.watermark.enabled, true}, {menu.misc.visuals.watermark.style, "Classic"}),
                    menu.misc.visuals.watermark.gs_elements:depend(t_vis, s_vs_scr, {menu.misc.visuals.watermark.enabled, true}, {menu.misc.visuals.watermark.style, "Modern"}),
                    menu.misc.visuals.watermark.time_format:depend(
                        t_vis, s_vs_scr,
                        {menu.misc.visuals.watermark.enabled, true},
                        {menu.misc.visuals.watermark.style, function() return true end},
                        {menu.misc.visuals.watermark.elements, function()
                            if menu.misc.visuals.watermark.style:get() == "Classic" then
                                return menu.misc.visuals.watermark.elements:get("Time")
                            end
                            return true
                        end},
                        {menu.misc.visuals.watermark.gs_elements, function()
                            if menu.misc.visuals.watermark.style:get() == "Modern" then
                                return menu.misc.visuals.watermark.gs_elements:get("Time")
                            end
                            return true
                        end}
                    ),
                    menu.misc.visuals.watermark.steam_avatar:depend(t_vis, s_vs_scr, {menu.misc.visuals.watermark.enabled, true}, {menu.misc.visuals.watermark.style, "Modern"}, {menu.misc.visuals.watermark.gs_elements, "Username"}),
                    menu.misc.visuals.watermark.blur:depend(t_vis, s_vs_scr, {menu.misc.visuals.watermark.enabled, true}, {menu.misc.visuals.watermark.style, "Modern"}),
                    menu.misc.visuals.watermark.hide_logo:depend(t_vis, s_vs_scr, {menu.misc.visuals.watermark.enabled, true}, {menu.misc.visuals.watermark.style, "Classic"}, {menu.misc.visuals.watermark.elements, function()
                        local items = menu.misc.visuals.watermark.elements:get()
                        return type(items) == "table" and #items > 0
                    end}),
                    menu.misc.visuals.watermark.girl:depend(t_vis, s_vs_scr, {menu.misc.visuals.watermark.enabled, true}),
                    menu.misc.visuals.watermark.color:depend(t_vis, {menu.misc.visuals.watermark.enabled, function() return false end}),
                },

                custom_scope = {
                    menu.misc.visuals.custom_scope.enabled:depend(t_vis, s_vs_scr),
                    menu.misc.visuals.custom_scope.scopetype:depend(t_vis, s_vs_scr, {menu.misc.visuals.custom_scope.enabled, true}),
                    menu.misc.visuals.custom_scope.scopeGap:depend(t_vis, s_vs_scr, {menu.misc.visuals.custom_scope.enabled, true}),
                    menu.misc.visuals.custom_scope.scopeLength:depend(t_vis, s_vs_scr, {menu.misc.visuals.custom_scope.enabled, true}),
                    menu.misc.visuals.custom_scope.scopeColor:depend(t_vis, s_vs_scr, {menu.misc.visuals.custom_scope.enabled, true}),
                },

                awall_crosshair = {
                    menu.misc.visuals.awall_crosshair.enabled:depend(t_vis, s_vs_scr),
                },
                bullet_tracer = {
                    menu.misc.visuals.bullet_tracer.enabled:depend(t_vis, s_vs_loc),
                    menu.misc.visuals.bullet_tracer.width:depend(t_vis, s_vs_loc, {menu.misc.visuals.bullet_tracer.enabled, true}),
                    menu.misc.visuals.bullet_tracer.duration:depend(t_vis, s_vs_loc, {menu.misc.visuals.bullet_tracer.enabled, true})
                },
                netgraph = {
                    menu.misc.visuals.netgraph.enabled:depend(t_vis, s_vs_scr),
                    menu.misc.visuals.netgraph.color:depend(t_vis, s_vs_scr, {menu.misc.visuals.netgraph.enabled, true}),
                    menu.misc.visuals.netgraph.font:depend(t_vis, s_vs_scr, {menu.misc.visuals.netgraph.enabled, true}),
                    menu.misc.visuals.netgraph.display:depend(t_vis, s_vs_scr, {menu.misc.visuals.netgraph.enabled, true}),
                    menu.misc.visuals.netgraph.offset:depend(t_vis, s_vs_scr, {menu.misc.visuals.netgraph.enabled, true}),
                },
                healthshot = {
                    menu.misc.visuals.healthshot.enabled:depend(t_vis, s_vs_loc),
                },
                hitrate = {
                    menu.misc.visuals.hitrate.enabled:depend(t_vis, s_vs_scr),
                },
                console_modulation = {
                    menu.misc.visuals.console_modulation.enabled:depend(t_vis, s_vs_loc),
                },
                dmg_indicator = {
                    menu.misc.visuals.dmg_indicator.enabled:depend(t_vis, s_vs_scr),
                },
                enemy_dmg_print = {
                    menu.misc.visuals.enemy_dmg_print.enabled:depend(t_vis, s_vs_loc),
                },
                slowed_down = {
                    menu.misc.visuals.slowed_down.enabled:depend(t_vis, s_vs_scr),
                }
            }
        }
    }

    for i = 1, #logs do
        menu.home.change_log["log"..i]:depend(t_home)
    end

    local function sync_recode_theme_labels()
        local ar, ag, ab = helps.get_accent_rgb()
        local hex = helps.RGBAtoHEX(ar, ag, ab, 255)
        libs.pui.accent = hex
        local xmas = helps.is_xmas_theme()
        local brand_txt = xmas and ("\a" .. hex .. "❄ selene.ws \a7E7E8AFF· " .. script_info.version .. " \a" .. hex .. "❄")
            or ("\a" .. hex .. "selene.ws \a7E7E8AFF· " .. script_info.version)
        pcall(menu.nav.brand.set, menu.nav.brand, brand_txt)
        pcall(menu.home.info.welcome.set, menu.home.info.welcome, xmas and ("\a" .. hex .. "❄ \aE2F2FFFFwelcome to \a" .. hex .. "selene.ws ❄") or ("welcome to \a" .. hex .. "selene.ws"))
        pcall(menu.home.info.user.set, menu.home.info.user, (xmas and ("\a" .. hex .. "❄ \aD0E8FFFFuser · \a" .. hex) or ("user · \a" .. hex)) .. tostring(script_info.user))
        pcall(menu.home.info.build.set, menu.home.info.build, (xmas and ("\a" .. hex .. "❄ \aD0E8FFFFbuild · \a" .. hex .. tostring(script_info.version) .. " [xmas]") or ("build · \a" .. hex .. tostring(script_info.version))))
        pcall(menu.home.change_log.category_name.set, menu.home.change_log.category_name, (xmas and ("\a" .. hex .. "❄ changelog \a7E7E8AFF· " .. log_date .. " \a" .. hex .. "❄") or ("\a" .. hex .. "changelog \a7E7E8AFF· " .. log_date)))
        if aa_ui and aa_ui.line5 then
            pcall(aa_ui.line5.set, aa_ui.line5, xmas and ("\a" .. hex .. "❄ \a7E7E8AFF· \a" .. hex .. "defensive \a7E7E8AFF· \a" .. hex .. "❄") or ("\a7E7E8AFF· \a" .. hex .. "defensive\a7E7E8AFF ·"))
        end
    end
    menu.misc.visuals.theme.mode:set_callback(sync_recode_theme_labels)
    menu.misc.visuals.theme.color:set_callback(sync_recode_theme_labels)
    helps.sync_theme_labels = sync_recode_theme_labels
    sync_recode_theme_labels()

    do
        local cond_not_shared = {menu.antiaim.builder.condition_list, function()
            return menu.antiaim.builder.condition_list:get() ~= "Shared"
        end}
        local function is_cond_active()
            return menu.antiaim.builder.condition_list:get() == "Shared" or aa_ui.enable:get()
        end
        local cnd_en_1 = {menu.antiaim.builder.condition_list, is_cond_active}
        local cnd_en_2 = {aa_ui.enable, is_cond_active}
        local aa_tab = t_aa
        local aa_sub = s_aa_bld

        aa_ui.enable:depend(cond_not_shared, aa_tab, aa_sub)

        aa_ui.pitch:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub)
        aa_ui.pitch_custom:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.pitch, "Custom"})
        aa_ui.pitch_random_min:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.pitch, "Random"})
        aa_ui.pitch_random_max:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.pitch, "Random"})
        aa_ui.yaw:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub)
        aa_ui.yaw_type:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub)
        aa_ui.angle_yaw:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, function()
            local mode = aa_ui.yaw_type:get()
            return mode == "Static " or mode == "L&R" or mode == "X-Way"
        end})
        aa_ui.left_yaw:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, "L&R"})
        aa_ui.right_yaw:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, "L&R"})
        aa_ui.yaw_spin_speed:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, "Spin"})
        aa_ui.yaw_random_min:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, "Random"})
        aa_ui.yaw_random_max:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, "Random"})
        aa_ui.yaw_way_count:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, function()
            return aa_ui.yaw_type:get() == "X-Way" or aa_ui.yaw_jitter:get() == "X Way"
        end}, {aa_ui.yaw_jitter, function()
            return aa_ui.yaw_type:get() == "X-Way" or aa_ui.yaw_jitter:get() == "X Way"
        end})
        aa_ui.yaw_way_delay:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, function()
            return aa_ui.yaw_type:get() == "X-Way" or aa_ui.yaw_jitter:get() == "X Way"
        end}, {aa_ui.yaw_jitter, function()
            return aa_ui.yaw_type:get() == "X-Way" or aa_ui.yaw_jitter:get() == "X Way"
        end})
        aa_ui.yaw_way_step:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, "X-Way"})
        aa_ui.yaw_way_manual:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, function()
            return aa_ui.yaw_type:get() == "X-Way" or aa_ui.yaw_jitter:get() == "X Way"
        end}, {aa_ui.yaw_jitter, function()
            return aa_ui.yaw_type:get() == "X-Way" or aa_ui.yaw_jitter:get() == "X Way"
        end})
        for way = 1, 7 do
            local way_index = way
            aa_ui["yaw_way_" .. way_index]:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_way_manual, true}, {aa_ui.yaw_way_count, function()
                return aa_ui.yaw_way_count:get() >= way_index
            end}, {aa_ui.yaw_type, function()
                return aa_ui.yaw_type:get() == "X-Way" or aa_ui.yaw_jitter:get() == "X Way"
            end}, {aa_ui.yaw_jitter, function()
                return aa_ui.yaw_type:get() == "X-Way" or aa_ui.yaw_jitter:get() == "X Way"
            end})
        end
        aa_ui.lr_randomization:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, "L&R"})
        aa_ui.yaw_jitter:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub)
        aa_ui.yaw_jitter_degree:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_jitter, function()
            return aa_ui.yaw_jitter:get() ~= "Off"
        end})
        aa_ui.yaw_jitter_randomization:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_jitter, "Center"})
        aa_ui.yaw_jitter_randomization_degree:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_jitter, "Center"})
        aa_ui.yaw_jitter_min:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_jitter, function()
            local mode = aa_ui.yaw_jitter:get()
            return mode == "Jitter" or mode == "Spin" or mode == "Sway" or mode == "Rotate" or mode == "X Way"
        end})
        aa_ui.yaw_jitter_max:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_jitter, function()
            local mode = aa_ui.yaw_jitter:get()
            return mode == "Jitter" or mode == "Spin" or mode == "Sway" or mode == "Rotate" or mode == "X Way"
        end})
        aa_ui.yaw_jitter_add:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_jitter, function()
            return aa_ui.yaw_jitter:get() ~= "Off"
        end})
        aa_ui.yaw_jitter_add_left:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_jitter_add, true})
        aa_ui.yaw_jitter_add_right:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_jitter_add, true})
        aa_ui.delayed:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, "L&R"})
        aa_ui.delay_type:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, "L&R"}, {aa_ui.delayed, true})
        local function need_body_delay()
            local is_lr_default = aa_ui.yaw_type:get() == "L&R" and aa_ui.delayed:get() and aa_ui.delay_type:get() == "Default"
            local is_body_tick = aa_ui.body_yaw:get() == "Ticks" or aa_ui.body_yaw:get() == "Random Ticks"
            return is_lr_default or is_body_tick
        end
        aa_ui.body_yaw_delay:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.body_yaw, need_body_delay}, {aa_ui.yaw_type, need_body_delay}, {aa_ui.delayed, need_body_delay}, {aa_ui.delay_type, need_body_delay})
        local function need_delay_rand()
            local is_lr_random = aa_ui.yaw_type:get() == "L&R" and aa_ui.delayed:get() and aa_ui.delay_type:get() == "Random"
            local is_body_random = aa_ui.body_yaw:get() == "Random Ticks"
            return is_lr_random or is_body_random
        end
        aa_ui.delay_random_min:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.delay_type, need_delay_rand}, {aa_ui.body_yaw, need_delay_rand}, {aa_ui.yaw_type, need_delay_rand}, {aa_ui.delayed, need_delay_rand})
        aa_ui.delay_random_max:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.delay_type, need_delay_rand}, {aa_ui.body_yaw, need_delay_rand}, {aa_ui.yaw_type, need_delay_rand}, {aa_ui.delayed, need_delay_rand})
        aa_ui.stages_delay:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, "L&R"}, {aa_ui.delayed, true}, {aa_ui.delay_type, "Custom"})
        for stg = 1, 10 do
            local stg_min = stg - 1
            aa_ui["delay_" .. stg]:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.yaw_type, "L&R"}, {aa_ui.delayed, true}, {aa_ui.delay_type, "Custom"}, {aa_ui.stages_delay, function() return aa_ui.stages_delay:get() > stg_min end})
        end

        aa_ui.body_yaw:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub)
        local function need_body_amount()
            local mode = aa_ui.body_yaw:get()
            return mode == "Static" or mode == "Random" or mode == "Sway" or mode == "Ticks" or mode == "Random Ticks" or mode == "Side Based" or (mode == "Jitter" and aa_ui.yaw_type:get() == "L&R" and aa_ui.delayed:get())
        end
        aa_ui.body_yaw_amount:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.body_yaw, need_body_amount}, {aa_ui.yaw_type, need_body_amount}, {aa_ui.delayed, need_body_amount})

        aa_ui.line5:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub)
        aa_ui.static_fakelag:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub)
        aa_ui.force_defensive:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub)
        aa_ui.defensive_pitch:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true})
        aa_ui.defensive_pitch_custom:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_pitch, function()
            local mode = aa_ui.defensive_pitch:get()
            return mode == "Custom" or mode == "Camera" or mode == "At Target"
        end})
        aa_ui.defensive_pitch_jitter:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_pitch, function()
            local mode = aa_ui.defensive_pitch:get()
            return mode == "Jitter" or mode == "Switch" or mode == "Swap"
        end})
        aa_ui.defensive_pitch_jitter_2:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_pitch, function()
            local mode = aa_ui.defensive_pitch:get()
            return mode == "Jitter" or mode == "Switch" or mode == "Swap"
        end})
        aa_ui.defensive_pitch_jitter_delay:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_pitch, function()
            local mode = aa_ui.defensive_pitch:get()
            return mode == "Jitter" or mode == "Switch" or mode == "Swap"
        end})
        aa_ui.defensive_pitch_spin:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_pitch, function()
            local mode = aa_ui.defensive_pitch:get()
            return mode == "Spin" or mode == "Sway"
        end})
        aa_ui.defensive_pitch_spin_2:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_pitch, function()
            local mode = aa_ui.defensive_pitch:get()
            return mode == "Spin" or mode == "Sway"
        end})
        aa_ui.defensive_pitch_spin_speed:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_pitch, function()
            return aa_ui.defensive_pitch:get() == "Spin"
        end})
        aa_ui.defensive_pitch_random:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_pitch, function()
            local mode = aa_ui.defensive_pitch:get()
            return mode == "Random" or mode == "Random Static"
        end})
        aa_ui.defensive_pitch_random_2:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_pitch, function()
            local mode = aa_ui.defensive_pitch:get()
            return mode == "Random" or mode == "Random Static"
        end})

        aa_ui.defensive_yaw:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true})
        aa_ui.defensive_yaw_custom:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, function()
            local mode = aa_ui.defensive_yaw:get()
            return mode == "Custom" or mode == "Side Based" or mode == "Static" or mode == "Switch" or mode == "Spin Jitter" or mode == "Sway" or mode == "Camera" or mode == "At Target" or mode == "Swap" or mode == "Random Jitter" or mode == "Peek Side"
        end})
        aa_ui.defensive_yaw_jitter:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Jitter"})
        aa_ui.defensive_yaw_jitter_2:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Jitter"})
        aa_ui.defensive_yaw_jitter_delay:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, function()
            local mode = aa_ui.defensive_yaw:get()
            return mode == "Jitter" or mode == "Swap"
        end})
        aa_ui.defensive_yaw_random:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Random"})
        aa_ui.defensive_yaw_random_2:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Random"})
        aa_ui.defensive_yaw_spin_speed:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, function()
            local mode = aa_ui.defensive_yaw:get()
            return mode == "Spin" or mode == "Spin Jitter"
        end})
        aa_ui.defensive_yaw_flow_min:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Flow"})
        aa_ui.defensive_yaw_flow_max:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Flow"})
        aa_ui.defensive_yaw_flow_swing:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Flow"})
        aa_ui.defensive_yaw_flow_speed:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Flow"})
        aa_ui.defensive_yaw_left_delay:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Timed Side"})
        aa_ui.defensive_yaw_right_delay:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Timed Side"})
        aa_ui.defensive_yaw_left_random:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Timed Side"})
        aa_ui.defensive_yaw_right_random:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Timed Side"})
        aa_ui.defensive_yaw_lr_left:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Left/Right"})
        aa_ui.defensive_yaw_lr_right:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Left/Right"})
        aa_ui.defensive_yaw_lr_delay:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Left/Right"})
        aa_ui.defensive_yaw_lr_delay_1:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Left/Right"}, {aa_ui.defensive_yaw_lr_delay, true})
        aa_ui.defensive_yaw_lr_delay_2:depend(cnd_en_1, cnd_en_2, aa_tab, aa_sub, {aa_ui.force_defensive, true}, {aa_ui.defensive_yaw, "Left/Right"}, {aa_ui.defensive_yaw_lr_delay, true})
    end

    local last_orig_aa_visible = nil
    local function set_ref_visible(ref, visible)
        if type(ref) == "table" then
            for i = 1, #ref do
                if ref[i] ~= nil then
                    ui.set_visible(ref[i], visible)
                end
            end
        elseif ref ~= nil then
            ui.set_visible(ref, visible)
        end
    end

    menu_elements.hide_orig_aa = function(visible, force)
        if not force and last_orig_aa_visible == visible then
            return
        end
        last_orig_aa_visible = visible
        set_ref_visible(reference.aa.angles.enabled, visible)
        set_ref_visible(reference.aa.angles.pitch, visible)
        set_ref_visible(reference.aa.angles.base, visible)
        set_ref_visible(reference.aa.angles.yaw, visible)
        set_ref_visible(reference.aa.angles.jitter, visible)
        set_ref_visible(reference.aa.angles.roll, visible)
        set_ref_visible(reference.aa.angles.body, visible)
        set_ref_visible(reference.aa.angles.fsbody, visible)
        set_ref_visible(reference.aa.angles.edge, visible)
        set_ref_visible(reference.aa.angles.fs, visible)
        set_ref_visible(reference.aa.fakelag.enabled, visible)
        set_ref_visible(reference.aa.fakelag.amount, visible)
        set_ref_visible(reference.aa.fakelag.variance, visible)
        set_ref_visible(reference.aa.fakelag.limit, visible)
        set_ref_visible(reference.aa.other.slow, visible)
        set_ref_visible(reference.aa.other.leg_move, visible)
        set_ref_visible(reference.aa.other.hs, visible)
        set_ref_visible(reference.aa.other.fake, visible)
    end
    menu_elements.hide_orig_aa(false, true)
    
end

--------------------------------------------------------------------------
--                                ANTIAIM                               --
--------------------------------------------------------------------------

local amnesia_ui
local aimbot_screen_logs
local builder = { } do
    local aa_skitter = {-1, 1, 0, -1, 1, 0, -1, 0, 1, -1, 0, 1}
    aa_state = "Shared"
    aa_move_state = "Shared"
    debug_state = "Shared"
    stateid = 1
    builder.last_input_time  = 0

    -- defensive active check
    active = false
    untils = 0
    ticks = 0
    lastsimtime = 0
    builder.antibrute_until = nil
    builder.antibrute_side = false
    builder.antibrute_yaw_shift = 0
    builder.antibrute_count = 0

    local time2tick = function(t)
        return math.floor(0.5 + (t / globals.tickinterval()))
    end

    -- 
    

    data = {
        is_inverted = false,
        ticks = 0,
        switch = false,
        pitch = {
            type = "Off",
            amount = 0
        },
        yaw = {
            base = "At targets",
            type = "Off",
            degree = 0,
            lr = {
                yaw = 0,
                left_yaw = 0,
                right_yaw = 0,
            },
            jitter = {
                type = "Off",
                degree = 0,
                amount = 0,
            }
        },
        body_yaw = {
            type = "Off",
            amount = 0
        },
        freestanding = false,
        manual_direction = 0,
        ticks_yaw = 0,
        pitch_jitter = false,
        yaw_jitter = false,

    }

    builder.avoid_distance = function(x1, y1, z1, x2, y2, z2)
        return math.sqrt((x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2))
    end
    
    builder.avoid_extrapolate = function(player, ticks, x, y, z)
        local xv, yv, zv =  entity.get_prop(player, "m_vecVelocity")
        local new_x = x + globals.tickinterval() * xv * ticks
        local new_y = y + globals.tickinterval() * yv * ticks
        local new_z = z + globals.tickinterval() * zv * ticks
        return new_x, new_y, new_z
    end

    builder.get_desync_side = function(cmd)
        local lp = entity.get_local_player()
        if lp == nil then return end
    
        local body_yaw = entity.get_prop(lp, "m_flPoseParameter", 11) * 120 - 60
    
        return body_yaw > 0
    end

    builder.getstate = function(crouch, on_ground, moving, slow, air, velocity)
        if on_ground and not moving and not crouch then return "Standing" end
        if not air and not crouch and not slow then return "Running" end
        if on_ground and (slow and not air) then return "Walking" end
        if crouch and not moving and (not air and on_ground) then return "Crouching" end
        if crouch and moving and (not air and on_ground) and not slow then return "Sneaking" end
        if not crouch and (air or not on_ground) then return "Air" end
        if crouch and (air or not on_ground) then return "Air Crouch" end
        return "Shared"
    end
    
    local manuals_mode_initialized = false
    builder.update_manual_input = function()
        if not manuals_mode_initialized then
            menu.antiaim.other.manuals.manual_left:set("On hotkey")
            menu.antiaim.other.manuals.manual_right:set("On hotkey")
            menu.antiaim.other.manuals.manual_forward:set("On hotkey")
            menu.antiaim.other.manuals.manual_reset:set("On hotkey")
            manuals_mode_initialized = true
        end

        if not menu.antiaim.other.manuals.enabled:get() then
            data.manual_direction = 0
            return
        end

        if globals.curtime() > builder.last_input_time + 0.15 then
            local prev_direction = data.manual_direction or 0
            if menu.antiaim.other.manuals.manual_left:get() then
                data.manual_direction = (prev_direction == -90) and 0 or -90
                builder.last_input_time = globals.curtime()
            elseif menu.antiaim.other.manuals.manual_right:get() then
                data.manual_direction = (prev_direction == 90) and 0 or 90
                builder.last_input_time = globals.curtime()
            elseif menu.antiaim.other.manuals.manual_forward:get() then
                data.manual_direction = (prev_direction == 180) and 0 or 180
                builder.last_input_time = globals.curtime()
            elseif menu.antiaim.other.manuals.manual_reset:get() then
                data.manual_direction = 0
                builder.last_input_time = globals.curtime()
            end
        end
    end

    local legit_non_interact = {
        CWorld = true, CCSPlayer = true, CFuncBrush = true,
        CPhysicsPropMultiplayer = true, CBaseEntity = true, CC4 = true,
    }

    local function check_backstab_cond(lp, threat)
        if not threat or not entity.is_alive(threat) or entity.is_dormant(threat) then return false end
        local wep = entity.get_player_weapon(threat)
        if not wep or entity.get_classname(wep) ~= "CKnife" then return false end
        local tx, ty, tz = entity.get_origin(threat)
        local ex, ey, ez = client.eye_position()
        if not tx or not ex then return false end
        local vox, voy, voz = entity.get_prop(threat, "m_vecViewOffset")
        local tex, tey, tez = tx + (vox or 0), ty + (voy or 0), tz + (voz or 64)
        if (math.abs(tex - ex) + math.abs(tey - ey)) > 425 then return false end

        local frac1, hit1 = client.trace_line(lp, ex, ey, ez, tex, tey, tez)
        if hit1 == threat or frac1 == 1 then return true end
        local frac2, hit2 = client.trace_line(lp, ex, ey, ez, tx, ty, tz)
        if hit2 == threat or frac2 == 1 then return true end

        local lvx, lvy, lvz = entity.get_prop(lp, "m_vecVelocity")
        local tvx, tvy, tvz = entity.get_prop(threat, "m_vecVelocity")
        local dt = globals.tickinterval() * 16
        local lex, ley, lez = ex + (lvx or 0) * dt, ey + (lvy or 0) * dt, ez + (lvz or 0) * dt
        local fex, fey, fez = tex + (tvx or 0) * dt, tey + (tvy or 0) * dt, tez + (tvz or 0) * dt
        local frac3, hit3 = client.trace_line(lp, lex, ley, lez, fex, fey, fez)
        return hit3 == threat or frac3 == 1
    end

    local function check_legit_cond(cmd, lp)
        if not cmd or cmd.in_use ~= 1 then return false end
        if entity.get_prop(lp, "m_bIsDefusing") == 1 then return false end
        local wep = entity.get_player_weapon(lp)
        if wep and entity.get_classname(wep) == "CC4" and entity.get_prop(lp, "m_bInBombZone") == 1 then
            return false
        end
        if aa_builder[16] and aa_builder[16].enable:get() then
            local ex, ey, ez = client.eye_position()
            local pitch, yaw = client.camera_angles()
            local lx, ly, lz = entity.get_origin(lp)
            if ex and pitch and yaw and lx then
                local pr, yr = math.rad(pitch), math.rad(yaw)
                local cp = math.cos(pr)
                local _, hit_ent = client.trace_line(lp, ex, ey, ez,
                    ex + cp * math.cos(yr) * 8192,
                    ey + cp * math.sin(yr) * 8192,
                    ez - math.sin(pr) * 8192)
                local interactive = false
                if hit_ent and hit_ent ~= -1 then
                    local cls = entity.get_classname(hit_ent)
                    local is_door = type(cls) == "string" and cls:lower():find("door", 1, true) ~= nil
                    local ox, oy = entity.get_origin(hit_ent)
                    local close = ox and ((lx - ox) * (lx - ox) + (ly - oy) * (ly - oy)) <= (150 * 150) or false
                    if is_door or (close and not legit_non_interact[cls]) then
                        interactive = true
                    end
                end
                if not interactive then
                    cmd.in_use = 0
                end
            end
        end
        return true
    end

    local function check_height_cond(lp, threat)
        if not threat or not entity.is_alive(threat) or entity.is_dormant(threat) then return false end
        local _, _, tz = entity.get_origin(threat)
        local _, _, lz = entity.get_origin(lp)
        return tz ~= nil and lz ~= nil and (lz > tz + 55)
    end

    local function check_high_dist_cond(lp, threat, vel_sq)
        if not threat or not entity.is_alive(threat) or entity.is_dormant(threat) then return false end
        if vel_sq > 22500 then return false end
        local tx, ty = entity.get_origin(threat)
        local lx, ly = entity.get_origin(lp)
        if not tx or not lx then return false end
        local dx, dy = lx - tx, ly - ty
        return (dx * dx + dy * dy) > (1400 * 1400)
    end

    local move_state_to_id = {
        ["Air Crouch"] = 8,
        ["Air"] = 7,
        ["Sneaking"] = 6,
        ["Crouching"] = 5,
        ["Walking"] = 4,
        ["Running"] = 3,
        ["Standing"] = 2,
    }

    builder.set_states = function(cmd)
        local local_player = entity.get_local_player()
        if not local_player then return end
        builder.update_manual_input()

        local flags = entity.get_prop(local_player, 'm_fFlags') or 0
        local vx, vy = entity.get_prop(local_player, 'm_vecVelocity')
        vx, vy = vx or 0, vy or 0
        local vel_sq = vx * vx + vy * vy

        local fd_active = ui.get(reference.rage.other.fd) == true
        local crouch = entity.get_prop(local_player, 'm_flDuckAmount') == 1 or fd_active
        local on_ground = bit.band(flags, 1) ~= 0
        local moving = vel_sq > 13.1769
        local slow = ui.get(reference.aa.other.slow[1]) and ui.get(reference.aa.other.slow[2])
        local air = cmd.in_jump ~= 0

        aa_move_state = builder.getstate(crouch, on_ground, moving, slow, air, vel_sq)

        local threat = client.current_threat()
        local dt_on = ui.get(reference.rage.aimbot.dt[1]) and ui.get(reference.rage.aimbot.dt[2])
        local hs_on = ui.get(reference.aa.other.hs[1]) and ui.get(reference.aa.other.hs[2])
        local manual_on = menu.antiaim.other.manuals.enabled:get() and (data.manual_direction or 0) ~= 0
        local fs_on = menu.antiaim.other.freestanding.enabled:get() and (data.manual_direction or 0) == 0

        if aa_builder[13].enable:get() and check_backstab_cond(local_player, threat) then
            stateid = 13; aa_state = "Backstab"
        elseif aa_builder[16].enable:get() and check_legit_cond(cmd, local_player) then
            stateid = 16; aa_state = "Legit"
        elseif aa_builder[11].enable:get() and manual_on then
            stateid = 11; aa_state = "Manual"
        elseif aa_builder[12].enable:get() and fs_on then
            stateid = 12; aa_state = "Freestanding"
        elseif aa_builder[14].enable:get() and check_height_cond(local_player, threat) then
            stateid = 14; aa_state = "Height"
        elseif aa_builder[15].enable:get() and check_high_dist_cond(local_player, threat, vel_sq) then
            stateid = 15; aa_state = "High Distance"
        elseif aa_builder[9].enable:get() and fd_active and on_ground then
            stateid = 9; aa_state = "Fake Duck"
        elseif aa_builder[10].enable:get() and not dt_on and not hs_on then
            stateid = 10; aa_state = "Fakelag"
        else
            local mid = move_state_to_id[aa_move_state]
            if mid and aa_builder[mid].enable:get() then
                stateid = mid
                aa_state = aa_move_state
            else
                stateid = 1
                aa_state = aa_move_state
            end
        end
    end

    builder.defensive = function()
        local lp = entity.get_local_player()
        local sim_prop = lp and entity.get_prop(lp, "m_flSimulationTime") or nil
        local cursimtime = type(sim_prop) == "number" and time2tick(sim_prop) or lastsimtime
        local simdif = cursimtime - lastsimtime

        local dt_active = ui.get(reference.rage.aimbot.dt[1]) and ui.get(reference.rage.aimbot.dt[2])
        local hs_active = ui.get(reference.aa.other.hs[1]) and ui.get(reference.aa.other.hs[2])

        if not dt_active and not hs_active then
            untils = 0
            ticks = 0
            lastsimtime = cursimtime
            return false
        end

        if lastsimtime ~= 0 and simdif < 0 then
            untils = globals.tickcount() + math.min(14, math.abs(simdif))
            ticks = untils - globals.tickcount()
        end

        lastsimtime = cursimtime
        local is_active = untils > globals.tickcount()
        time = ticks - (untils - globals.tickcount())

        return is_active
    end

    builder.gamesense_add = function()
        if menu.antiaim.helpers.fakelag.enabled:get() then
            helps.ui_set(reference.aa.fakelag.enabled[2], "Always on")
            helps.ui_set(reference.aa.fakelag.enabled[1], true)
            helps.ui_set(reference.aa.fakelag.amount[1], menu.antiaim.helpers.fakelag.amount:get())
            helps.ui_set(reference.aa.fakelag.limit[1], menu.antiaim.helpers.fakelag.limit:get())
            helps.ui_set(reference.aa.fakelag.variance[1], menu.antiaim.helpers.fakelag.variance:get())
        else
            helps.ui_set(reference.aa.fakelag.enabled[1], false)
        end

        if menu.antiaim.helpers.other.on_shot_aa:get() then
            if menu.antiaim.helpers.other.on_shot_aa.hotkey:get() then
                helps.ui_set(reference.aa.other.hs[2], "Always on")
                helps.ui_set(reference.aa.other.hs[1], true)
            else
                helps.ui_set(reference.aa.other.hs[1], false)
            end
        else
            helps.ui_set(reference.aa.other.hs[1], false)
        end

        if menu.antiaim.helpers.other.slow_motion:get() then
            if menu.antiaim.helpers.other.slow_motion.hotkey:get(true) then
                helps.ui_set(reference.aa.angles.slow[2], "Always on")
                helps.ui_set(reference.aa.angles.slow[1], true)
            else
                helps.ui_set(reference.aa.angles.slow[1], false)
            end

            helps.ui_set(reference.aa.other.leg_move[1], menu.antiaim.helpers.other.leg_movement:get())
        else
            helps.ui_set(reference.aa.other.leg_move[1], "Off")
        end
    end

    builder.avoid_backstab = function(cmd)
        if menu.antiaim.other.aa_tweakers.avoid_backstab:get() then
            local enemy = client.current_threat()
            if enemy == nil then return end
            
            local lp = entity.get_local_player()
            local weapon = entity.get_player_weapon(enemy)

            if weapon == nil or entity.get_classname(weapon) ~= "CKnife" then return end

            local ex,ey,ez = entity.get_origin(enemy)
            local lx,ly,lz = entity.get_origin(lp)

            if ex == nil or lx == nil then return end


            for ticks = 1, 9 do
                local tex, tey, tez = builder.avoid_extrapolate(lp, ticks, lx, ly, lz)
                local distance = builder.avoid_distance(ex, ey, ez, tex, tey, tez)
                if math.abs(distance) < menu.antiaim.other.aa_tweakers.avoid_distance:get() then
                    data.yaw.base = "At targets"
                    data.yaw.degree = -180
                    cmd.force_defensive = false

                    return true
                end
            end
        end
    end

    builder.safe_head = function(cmd)
        if menu.antiaim.other.aa_tweakers.safe_head:get() then
            local lp = entity.get_local_player()
            if lp == nil or not entity.is_alive(lp) then return end

            local weapon = entity.get_player_weapon(lp)
            if weapon == nil then return end

            local lp_threat = client.current_threat()

            local threat_origin = libs.vector(entity.get_prop(lp_threat, "m_vecOrigin"))
            local lp_origin = libs.vector(entity.get_prop(lp, "m_vecOrigin"))

            local is_knife = entity.get_classname(weapon) == "CKnife"
            local knife_state = aa_move_state == "Air Crouch" and is_knife
            -- local is_defensive = builder.defensive()

            if knife_state then
                data.pitch.type = "Down"
                data.pitch.amount = 0
                data.yaw.base = "At targets"
                data.yaw.type = "180"
                data.yaw.degree = 0
                data.yaw.jitter.amount = 0
                data.body_yaw.type = "Static"
                data.body_yaw.amount = 0

                cmd.force_defensive = false
                return true
            end
        end
        return false
    end

    builder.fast_ladder = function(cmd)
        if menu.antiaim.other.fast_ladder.enabled:get() then
            local local_player = entity.get_local_player()
            local pitch, yaw = client.camera_angles()
            if entity.get_prop(local_player, "m_MoveType") ~= 9 then return end
            cmd.yaw = math.floor(cmd.yaw + 0.5)
            cmd.roll = 0

            if menu.antiaim.other.fast_ladder.types:get("Ascending") then
                if cmd.forwardmove > 0 then
                    if pitch < 45 then
                        cmd.pitch = 89
                        cmd.in_moveright = 1
                        cmd.in_moveleft = 0
                        cmd.in_forward = 0
                        cmd.in_back = 1
                        if cmd.sidemove == 0 then
                            cmd.yaw = cmd.yaw + 90
                        end
                        if cmd.sidemove < 0 then
                            cmd.yaw = cmd.yaw + 150
                        end
                        if cmd.sidemove > 0 then
                            cmd.yaw = cmd.yaw + 30
                        end
                    end 
                end
            end
            
            if menu.antiaim.other.fast_ladder.types:get("Descending") then
                if cmd.forwardmove < 0 then
                    cmd.pitch = 89
                    cmd.in_moveleft = 1
                    cmd.in_moveright = 0
                    cmd.in_forward = 1
                    cmd.in_back = 0
                    if cmd.sidemove == 0 then
                        cmd.yaw = cmd.yaw + 90
                    end
                    if cmd.sidemove > 0 then
                        cmd.yaw = cmd.yaw + 150
                    end
                    if cmd.sidemove < 0 then
                        cmd.yaw = cmd.yaw + 30
                    end
                end
            end
        end
    end


    builder.manual = function()
        if not menu.antiaim.other.manuals.enabled:get() then return end

        if data.manual_direction == 0 then
            return
        end

        data.freestanding = false
        data.yaw.base = "Local view"
        data.yaw.type = "180"

        if stateid == 11 then
            data.yaw.degree = data.manual_direction + (data.yaw.degree or 0)
            if menu.antiaim.other.manuals.manual_static:get() then
                data.body_yaw.type = "Static"
                data.body_yaw.amount = 0
                data.yaw.jitter.type = "Off"
            end
            return
        end

        if menu.antiaim.other.manuals.manual_static:get() then
            data.body_yaw.type = "Static"
            data.body_yaw.amount = 0
        end

        data.is_inverted = false
        data.yaw.degree = data.manual_direction
        data.pitch.type = "Down"
        data.yaw.jitter.type = "Off"
    end


    builder.static_fakelag = function(cmd, fakelag_active)
        if not fakelag_active then return end
        if (ui.get(reference.rage.aimbot.dt[2]) and ui.get(reference.rage.aimbot.dt[1])) or (ui.get(reference.aa.other.hs[2]) and ui.get(reference.aa.other.hs[1])) then return end

        data.pitch.type = "Down"
        data.pitch.amount = 0
        data.yaw.base = "At targets"
        data.yaw.type = "180"
        data.yaw.degree = 0
        data.yaw.jitter.amount = 0
        data.body_yaw.type = "Static"
        data.body_yaw.amount = 0
    end



    builder.reset_antibrute = function()
        builder.antibrute_until = nil
        builder.antibrute_side = false
        builder.antibrute_yaw_shift = 0
        builder.antibrute_count = 0
    end

    builder.antibrute_active = function()
        return builder.antibrute_until ~= nil and globals.realtime() < builder.antibrute_until
    end

    builder.expire_antibrute = function(now)
        if builder.antibrute_until and now >= builder.antibrute_until then
            builder.reset_antibrute()
            if aimbot_screen_logs and aimbot_screen_logs.antibrute then
                aimbot_screen_logs.antibrute(nil)
            end
        end
    end

    builder.on_antibrute_evade = function(shooter)
        local settings = menu.antiaim.helpers.other
        if not settings.antibrute:get() then return end

        local now = globals.realtime()
        builder.expire_antibrute(now)
        local method = settings.antibrute_method:get()
        local shift = settings.antibrute_shift:get()
        builder.antibrute_count = builder.antibrute_count + 1

        if method == "Invert" then
            builder.antibrute_side = not builder.antibrute_side
            builder.antibrute_yaw_shift = 0
        elseif method == "Shift" then
            builder.antibrute_yaw_shift = builder.antibrute_count % 2 == 1 and shift or -shift
            builder.antibrute_side = false
        else
            builder.antibrute_side = math.random(0, 1) == 1
            builder.antibrute_yaw_shift = math.random(-shift, shift)
        end

        local duration = settings.antibrute_duration:get()
        builder.antibrute_until = duration > 0 and (now + duration) or math.huge
        if aimbot_screen_logs and aimbot_screen_logs.antibrute then
            aimbot_screen_logs.antibrute(shooter)
        end
    end

    menu.antiaim.helpers.other.antibrute:set_callback(function()
        if not menu.antiaim.helpers.other.antibrute:get() then
            builder.reset_antibrute()
        end
    end)

    local defensive_tracker = {
        max_tickbase = 0,
        defensive_ticks = 0,
        last_run_cmd = nil,
        last_defensive_seen_tick = -999,
        sim_last = 0,
        sim_until = 0,
    }

    builder.reset_defensive = function()
        defensive_tracker.max_tickbase = 0
        defensive_tracker.defensive_ticks = 0
        defensive_tracker.last_run_cmd = nil
        defensive_tracker.last_defensive_seen_tick = -999
        defensive_tracker.sim_last = 0
        defensive_tracker.sim_until = 0
        untils = 0
        ticks = 0
        lastsimtime = 0
        data.was_defensive = false
    end

    builder.run_command = function(cmd)
        if cmd and cmd.command_number then
            defensive_tracker.last_run_cmd = cmd.command_number
        end
    end

    builder.predict_command = function(cmd)
        if not cmd then return end
        local lp = entity.get_local_player()
        if not lp or not entity.is_alive(lp) then
            defensive_tracker.defensive_ticks = 0
            return
        end
        if defensive_tracker.last_run_cmd ~= cmd.command_number then
            return
        end

        local tickbase = entity.get_prop(lp, "m_nTickBase") or 0
        if type(tickbase) ~= "number" or tickbase <= 0 then
            return
        end
        if math.abs(tickbase - defensive_tracker.max_tickbase) > 64 then
            defensive_tracker.max_tickbase = 0
        end
        if tickbase > defensive_tracker.max_tickbase then
            defensive_tracker.max_tickbase = tickbase
        end

        defensive_tracker.defensive_ticks = math.max(0, math.min(14, defensive_tracker.max_tickbase - tickbase - 1))
        if defensive_tracker.defensive_ticks > 0 then
            defensive_tracker.last_defensive_seen_tick = globals.tickcount()
        end
    end

    local function is_exploit_active()
        local dt_active = ui.get(reference.rage.aimbot.dt[1]) and ui.get(reference.rage.aimbot.dt[2])
        local hs_active = ui.get(reference.aa.other.hs[1]) and ui.get(reference.aa.other.hs[2])
        return dt_active == true, hs_active == true
    end

    local function sample_flick_defensive_ticks(lp)
        local dt_active, hs_active = is_exploit_active()
        if not dt_active and not hs_active then
            defensive_tracker.defensive_ticks = 0
            defensive_tracker.sim_until = 0
            defensive_tracker.sim_last = 0
            defensive_tracker.max_tickbase = 0
            defensive_tracker.last_defensive_seen_tick = -999
            return 0
        end

        local sim_remaining = 0
        local sim_prop = entity.get_prop(lp, "m_flSimulationTime")
        if type(sim_prop) == "number" then
            local cursimtime = time2tick(sim_prop)
            local simdif = cursimtime - defensive_tracker.sim_last
            if defensive_tracker.sim_last ~= 0 and simdif < 0 then
                defensive_tracker.sim_until = globals.tickcount() + math.min(14, math.abs(simdif))
            end
            defensive_tracker.sim_last = cursimtime
            if defensive_tracker.sim_until > globals.tickcount() then
                sim_remaining = math.max(1, math.min(14, defensive_tracker.sim_until - globals.tickcount()))
            end
        end

        if defensive_tracker.defensive_ticks > 0 then
            defensive_tracker.last_defensive_seen_tick = globals.tickcount()
            return defensive_tracker.defensive_ticks
        end
        if sim_remaining > 0 then
            defensive_tracker.last_defensive_seen_tick = globals.tickcount()
            return sim_remaining
        end
        return 0
    end

    local function resolve_fake_flick_auto_side(lp)
        local ex, ey, ez = client.eye_position()
        local _, cam_yaw = client.camera_angles()
        if not ex or not cam_yaw then return nil end
        local right_sum, left_sum = 0, 0
        for angle = -120, 120, 60 do
            if angle ~= 0 then
                local rad = math.rad(cam_yaw + 180 + angle)
                local dx, dy = math.cos(rad), math.sin(rad)
                local sx, sy, sz = ex + dx * 11, ey + dy * 11, ez
                local tx, ty, tz = sx + dx * 1337, sy + dy * 1337, sz
                local frac = client.trace_line(lp, sx, sy, sz, tx, ty, tz) or 0
                if angle > 0 then
                    right_sum = right_sum + frac
                else
                    left_sum = left_sum + frac
                end
            end
        end
        if right_sum == left_sum then
            return nil
        end
        return right_sum > left_sum and 90.0 or -90.0
    end

    builder.apply_amnesia_tweaks = function(cmd, aa_suppressed, out)
        local settings = menu.antiaim.helpers.other
        local local_player = entity.get_local_player()

        if settings.antibrute:get() and builder.antibrute_until ~= nil
            and globals.realtime() < builder.antibrute_until and builder.antibrute_yaw_shift ~= 0 then
            out.yaw_degree = (out.yaw_degree or 0) + builder.antibrute_yaw_shift
        end

        if aa_suppressed or not local_player or not entity.is_alive(local_player) or not cmd then
            return
        end

        local defensive_ticks = sample_flick_defensive_ticks(local_player)
        local dt_active, hs_active = is_exploit_active()
        local fake_flick_active = settings.fake_flick:get() and settings.fake_flick_key:get() == true

        if not fake_flick_active then
            return
        end

        local flick_duration = math.max(1, settings.fake_flick_duration:get())
        local side = settings.fake_flick_side:get()
        local flick_yaw
        if side == "Left" then
            flick_yaw = -90.0
        elseif side == "Right" then
            flick_yaw = 90.0
        else
            flick_yaw = resolve_fake_flick_auto_side(local_player)
            if flick_yaw == nil then
                flick_yaw = settings.fake_flick_default_side:get() == "Left" and -90.0 or 90.0
            end
        end

        local use_defensive_flick = false
        if dt_active or hs_active then
            cmd.force_defensive = true
            if defensive_ticks > 0 or (globals.tickcount() - defensive_tracker.last_defensive_seen_tick) <= 20 then
                use_defensive_flick = true
            end
        end

        local should_flick = false
        if use_defensive_flick then
            should_flick = defensive_ticks > 0 and defensive_ticks <= flick_duration
        else
            local cycle = math.max(14, flick_duration + 13)
            local phase = (cmd.command_number or globals.tickcount()) % cycle
            should_flick = phase < flick_duration
        end

        if should_flick then
            out.freestanding = false
            out.disable_fsbody = true
            out.disable_edge = true
            out.yaw_type = "180"
            out.yaw_degree = math.floor((flick_yaw + 180) % 360 - 180 + 0.5)
            out.jitter_type = "Off"
            out.jitter_amount = 0
            out.body_type = "Static"
            out.body_amount = flick_yaw < 0 and 60 or -60
        end
    end

    builder.setup_command = function(cmd)
        local lp = entity.get_local_player()
        if lp == nil or not entity.is_alive(lp) then
            if builder.antibrute_until ~= nil then
                builder.reset_antibrute()
            end
            builder.reset_defensive()
            return
        end

        debug_state = aa_state
        if not aa_builder[stateid] then
            stateid = 1
        end

        local now = globals.realtime()
        if builder.antibrute_until ~= nil then
            if not menu.antiaim.helpers.other.antibrute:get() then
                builder.reset_antibrute()
            else
                builder.expire_antibrute(now)
            end
        end

        data.is_inverted = builder.get_desync_side(cmd)
        local stage_count = math.max(1, aa_builder[stateid].stages_delay:get())
        local stage_interval = math.max(1, aa_builder[stateid].body_yaw_delay:get())
        local add_delay = math.floor(globals.tickcount() / stage_interval) % stage_count + 1

        if cmd.chokedcommands == 0 then
            if aa_builder[stateid].yaw_type:get() == "L&R" and aa_builder[stateid].delayed:get() then
                data.lr_ticks = (data.lr_ticks or 0) + 1
                local delay_type = aa_builder[stateid].delay_type:get()
                local delay = aa_builder[stateid].body_yaw_delay:get()

                if delay_type == "Custom" then
                    local delay_control = aa_builder[stateid]["delay_" .. add_delay]
                    delay = delay_control and delay_control:get() or delay
                elseif delay_type == "Random" then
                    if not data.delay_target or data.delay_target <= 0 then
                        local min_delay = aa_builder[stateid].delay_random_min:get()
                        local max_delay = aa_builder[stateid].delay_random_max:get()
                        data.delay_target = client.random_int(math.min(min_delay, max_delay), math.max(min_delay, max_delay))
                    end
                    delay = data.delay_target
                end

                if data.lr_ticks >= delay then
                    data.lr_ticks = 0
                    data.switch = not data.switch
                    data.delay_target = nil
                end
                data.is_inverted = data.switch
            else
                data.lr_ticks = 0
                data.delay_target = nil
            end
        end

        if builder.antibrute_side then
            data.is_inverted = not data.is_inverted
        end

        builder.gamesense_add()

        local dt_active_now, hs_active_now = is_exploit_active()
        local exploit_active_now = dt_active_now or hs_active_now
        local defensive_wanted = exploit_active_now and aa_builder[stateid].force_defensive:get() or false
        local defensive_tick_active = builder.defensive()
        local is_defensive_active = defensive_wanted and defensive_tick_active
        local force_rebuild_aa = (cmd.chokedcommands == 0) or (data.was_defensive and not is_defensive_active)

        if force_rebuild_aa then
            local pitch_mode = aa_builder[stateid].pitch:get()
            local yaw_mode = aa_builder[stateid].yaw:get()
            local yaw_type = aa_builder[stateid].yaw_type:get()
            data.pitch.type = pitch_mode
            data.pitch.amount = 0
            if pitch_mode == "Custom" then
                data.pitch.type = "Custom"
                data.pitch.amount = aa_builder[stateid].pitch_custom:get()
            elseif pitch_mode == "Zero" then
                data.pitch.type = "Custom"
                data.pitch.amount = 0
            elseif pitch_mode == "Random" then
                local min_pitch = aa_builder[stateid].pitch_random_min:get()
                local max_pitch = aa_builder[stateid].pitch_random_max:get()
                data.pitch.type = "Custom"
                data.pitch.amount = math.random(math.min(min_pitch, max_pitch), math.max(min_pitch, max_pitch))
            end

            if yaw_mode == "Backward" or yaw_mode == "At targets" then
                data.yaw.base = "At targets"
            elseif yaw_mode == "Static " or yaw_mode == "Local view" then
                data.yaw.base = "Local view"
            end

            data.yaw.type = "180"

            data.yaw.lr.left_yaw = aa_builder[stateid].left_yaw:get()
            data.yaw.lr.right_yaw = aa_builder[stateid].right_yaw:get()

            data.yaw.lr.yaw = aa_builder[stateid].angle_yaw:get()

            local jitter_mode = aa_builder[stateid].yaw_jitter:get()
            data.yaw.jitter.type = "Off"
            data.yaw.jitter.degree = aa_builder[stateid].yaw_jitter_degree:get()
            data.yaw.jitter.amount = 0
            local jitter_degree = data.yaw.jitter.degree

            if force_rebuild_aa then
                if yaw_type == "L&R" then
                    data.yaw.degree = ((data.is_inverted and data.yaw.lr.left_yaw or data.yaw.lr.right_yaw) + data.yaw.lr.yaw) + client.random_float(-aa_builder[stateid].lr_randomization:get() / 5, aa_builder[stateid].lr_randomization:get() / 5)
                elseif yaw_type == "Spin" then
                    data.yaw.type = "Spin"
                    data.yaw.degree = aa_builder[stateid].yaw_spin_speed:get() * 6
                elseif yaw_type == "Random" then
                    local min_yaw = aa_builder[stateid].yaw_random_min:get()
                    local max_yaw = aa_builder[stateid].yaw_random_max:get()
                    data.yaw.degree = client.random_int(math.min(min_yaw, max_yaw), math.max(min_yaw, max_yaw))
                elseif yaw_type == "X-Way" then
                    local ways = math.max(2, aa_builder[stateid].yaw_way_count:get())
                    local delay = math.max(1, aa_builder[stateid].yaw_way_delay:get())
                    if aa_builder[stateid].yaw_way_manual:get() then
                        ways = math.min(7, ways)
                        local index = math.floor(globals.tickcount() / delay) % ways + 1
                        data.yaw.degree = data.yaw.lr.yaw + aa_builder[stateid]["yaw_way_" .. index]:get()
                    else
                        local way = math.floor(globals.tickcount() / delay) % ways
                        data.yaw.degree = data.yaw.lr.yaw + way * aa_builder[stateid].yaw_way_step:get()
                    end
                else
                    data.yaw.degree = data.yaw.lr.yaw
                end
            end

            if jitter_mode == "Center" then
                local random_min = aa_builder[stateid].yaw_jitter_randomization:get()
                local random_max = aa_builder[stateid].yaw_jitter_randomization_degree:get()
                data.yaw.jitter.type = "Center"
                data.yaw.jitter.amount = jitter_degree + client.random_float(math.min(random_min, random_max), math.max(random_min, random_max))
            elseif jitter_mode == "Offset" or jitter_mode == "Random" or jitter_mode == "Skitter" then
                data.yaw.jitter.type = jitter_mode
                data.yaw.jitter.amount = jitter_degree
            elseif jitter_mode ~= "Off" then
                local low = aa_builder[stateid].yaw_jitter_min:get()
                local high = aa_builder[stateid].yaw_jitter_max:get()
                if high < low then low, high = high, low end
                local side = data.is_inverted and 1 or -1
                local modifier = 0

                if jitter_mode == "Jitter" then
                    modifier = data.is_inverted and low or high
                elseif jitter_mode == "Spin" then
                    modifier = helps.lerp(high, low, globals.tickcount() % 5 / 5)
                elseif jitter_mode == "Sway" then
                    modifier = helps.lerp(low, high, math.sin(globals.curtime() * 2.5) * 0.5 + 0.5)
                elseif jitter_mode == "Rotate" then
                    modifier = helps.lerp(high, low, globals.tickcount() % 5 / 5)
                elseif jitter_mode == "X Way" then
                    local ways = math.max(2, aa_builder[stateid].yaw_way_count:get())
                    local delay = math.max(1, aa_builder[stateid].yaw_way_delay:get())
                    if aa_builder[stateid].yaw_way_manual:get() then
                        ways = math.min(7, ways)
                        local index = math.floor(globals.tickcount() / delay) % ways + 1
                        modifier = aa_builder[stateid]["yaw_way_" .. index]:get()
                    else
                        local index = math.floor(globals.tickcount() / delay) % ways
                        local progress = ways > 1 and index / (ways - 1) or 0
                        modifier = helps.lerp(low, high, progress)
                    end
                end

                if aa_builder[stateid].yaw_jitter_add:get() then
                    modifier = modifier + (data.is_inverted and aa_builder[stateid].yaw_jitter_add_right:get() or aa_builder[stateid].yaw_jitter_add_left:get())
                end
                data.yaw.degree = data.yaw.degree + modifier
            end

            if aa_builder[stateid].yaw_jitter_add:get() and (jitter_mode == "Center" or jitter_mode == "Offset" or jitter_mode == "Random" or jitter_mode == "Skitter") then
                data.yaw.degree = data.yaw.degree + (data.is_inverted and aa_builder[stateid].yaw_jitter_add_right:get() or aa_builder[stateid].yaw_jitter_add_left:get())
            end

            local body_mode = aa_builder[stateid].body_yaw:get()
            local body_amount = aa_builder[stateid].body_yaw_amount:get()
            if body_mode ~= "Ticks" and body_mode ~= "Random Ticks" then
                data.body_ticks = 0
                data.body_delay_target = nil
            end
            if body_mode == "Ticks" or body_mode == "Random Ticks" then
                data.body_ticks = (data.body_ticks or 0) + 1
                local body_delay = aa_builder[stateid].body_yaw_delay:get()
                if body_mode == "Random Ticks" then
                    if not data.body_delay_target or data.body_delay_target <= 0 then
                        local min_delay = aa_builder[stateid].delay_random_min:get()
                        local max_delay = aa_builder[stateid].delay_random_max:get()
                        data.body_delay_target = client.random_int(math.min(min_delay, max_delay), math.max(min_delay, max_delay))
                    end
                    body_delay = data.body_delay_target
                end
                if data.body_ticks >= body_delay then
                    data.body_ticks = 0
                    data.body_switch = not data.body_switch
                    data.body_delay_target = nil
                end
                data.body_yaw.type = "Static"
                data.body_yaw.amount = (data.body_switch and 1 or -1) * math.abs(body_amount)
            elseif body_mode == "Random" then
                data.body_yaw.type = "Static"
                data.body_yaw.amount = client.random_int(-math.abs(body_amount), math.abs(body_amount))
            elseif body_mode == "Sway" then
                data.body_yaw.type = "Static"
                data.body_yaw.amount = helps.lerp(-math.abs(body_amount), math.abs(body_amount), (math.sin(globals.curtime() * 2) + 1) * 0.5)
            elseif body_mode == "Static" then
                data.body_yaw.type = "Static"
                data.body_yaw.amount = body_amount
            elseif body_mode == "Side Based" then
                data.body_yaw.type = "Static"
                data.body_yaw.amount = (data.is_inverted and -1 or 1) * math.abs(body_amount)
            elseif aa_builder[stateid].delayed:get() and body_mode == "Jitter" then
                data.body_yaw.type = "Static"
                data.body_yaw.amount = (data.is_inverted and -1 or 1) * math.max(1, math.abs(body_amount))
            else
                data.body_ticks = 0
                data.body_delay_target = nil
                data.body_yaw.type = body_mode
                data.body_yaw.amount = -1
            end
            if builder.antibrute_side and body_mode ~= "Side Based"
                and not (aa_builder[stateid].delayed:get() and body_mode == "Jitter") then
                if data.body_yaw.type == "Static" then
                    data.body_yaw.amount = -data.body_yaw.amount
                end
            end
        end
        
        if is_defensive_active then
            data.was_defensive = true
            do
                local defensive_pitch = aa_builder[stateid].defensive_pitch:get()
                if defensive_pitch ~= "Random Static" then
                    data.defensive_pitch_static = nil
                end

                if defensive_pitch == "Custom" then
                    data.pitch.type = "Custom"
                    data.pitch.amount = aa_builder[stateid].defensive_pitch_custom:get()
                elseif defensive_pitch == "Jitter" or defensive_pitch == "Switch" or defensive_pitch == "Swap" then
                    data.pitch_ticks = (data.pitch_ticks or 0) + 1
                    if data.pitch_ticks > aa_builder[stateid].defensive_pitch_jitter_delay:get() then
                        data.pitch_ticks = 0
                        data.pitch_jitter = not data.pitch_jitter
                    end
                    data.pitch.type = "Custom"
                    data.pitch.amount = data.pitch_jitter and aa_builder[stateid].defensive_pitch_jitter:get() or aa_builder[stateid].defensive_pitch_jitter_2:get()
                elseif defensive_pitch == "Spin" then
                    data.pitch.type = "Custom"
                    data.pitch.amount = helps.lerp(aa_builder[stateid].defensive_pitch_spin:get(), aa_builder[stateid].defensive_pitch_spin_2:get(), globals.curtime() * aa_builder[stateid].defensive_pitch_spin_speed:get() * 0.1 % 1)
                elseif defensive_pitch == "Sway" then
                    data.pitch.type = "Custom"
                    data.pitch.amount = helps.lerp(aa_builder[stateid].defensive_pitch_spin:get(), aa_builder[stateid].defensive_pitch_spin_2:get(), math.sin(globals.curtime() * 3) * 0.5 + 0.5)
                elseif defensive_pitch == "Random" or defensive_pitch == "Random Static" then
                    local min_pitch = aa_builder[stateid].defensive_pitch_random:get()
                    local max_pitch = aa_builder[stateid].defensive_pitch_random_2:get()
                    if defensive_pitch == "Random Static" then
                        if data.defensive_pitch_static == nil then
                            data.defensive_pitch_static = client.random_int(math.min(min_pitch, max_pitch), math.max(min_pitch, max_pitch))
                        end
                        data.pitch.amount = data.defensive_pitch_static
                    else
                        data.pitch.amount = client.random_int(math.min(min_pitch, max_pitch), math.max(min_pitch, max_pitch))
                    end
                    data.pitch.type = "Custom"
                elseif defensive_pitch == "Up" then
                    data.pitch.type = "Up"
                    data.pitch.amount = 0
                elseif defensive_pitch == "Down" then
                    data.pitch.type = "Down"
                    data.pitch.amount = 0
                elseif defensive_pitch == "Zero" then
                    data.pitch.type = "Custom"
                    data.pitch.amount = 0
                elseif defensive_pitch == "Selenic" then
                    data.pitch.type = "Custom"
                    data.pitch.amount = -89 + 178 * (math.abs(globals.realtime() % 0.3 - 0.15) / 0.15)
                elseif defensive_pitch == "Camera" or defensive_pitch == "At Target" then
                    local camera_pitch = select(1, client.camera_angles())
                    local pitch_value = camera_pitch
                    if defensive_pitch == "At Target" then
                        local threat = client.current_threat()
                        local eye_x, eye_y, eye_z = client.eye_position()
                        local target_x, target_y, target_z
                        if threat and not entity.is_dormant(threat) then
                            target_x, target_y, target_z = entity.get_origin(threat)
                        end
                        if eye_x and target_x then
                            local dx, dy = target_x - eye_x, target_y - eye_y
                            local dz = target_z + 64 - eye_z
                            pitch_value = math.deg(math.atan2(-dz, math.max(math.sqrt(dx * dx + dy * dy), 0.001)))
                        end
                    end
                    data.pitch.type = "Custom"
                    data.pitch.amount = math.max(-89, math.min(89, pitch_value + aa_builder[stateid].defensive_pitch_custom:get()))
                end
        
                local defensive_yaw = aa_builder[stateid].defensive_yaw:get()
                local defensive_yaw_angle = aa_builder[stateid].defensive_yaw_custom:get()

                if data.defensive_yaw_mode ~= defensive_yaw then
                    data.defensive_yaw_mode = defensive_yaw
                    data.defensive_yaw_next_tick = nil
                    data.defensive_yaw_side = nil
                    data.defensive_lr_ticks = 0
                    data.defensive_lr_delay_target = nil
                    data.defensive_flow_initialized = false
                end

                if defensive_yaw ~= "Flow" then
                    data.defensive_flow_initialized = false
                end

                if defensive_yaw == "Custom" or defensive_yaw == "Static" then
                    data.yaw.type = "180"
                    data.yaw.degree = defensive_yaw_angle
                elseif defensive_yaw == "Left/Right" then
                    if cmd.chokedcommands == 0 then
                        local lr_delay = 1
                        if aa_builder[stateid].defensive_yaw_lr_delay:get() then
                            if not data.defensive_lr_delay_target or data.defensive_lr_delay_target <= 0 then
                                local d1 = aa_builder[stateid].defensive_yaw_lr_delay_1:get()
                                local d2 = aa_builder[stateid].defensive_yaw_lr_delay_2:get()
                                data.defensive_lr_delay_target = math.max(1, client.random_int(math.min(d1, d2), math.max(d1, d2)))
                            end
                            lr_delay = data.defensive_lr_delay_target
                        else
                            data.defensive_lr_delay_target = nil
                        end
                        data.defensive_lr_ticks = (data.defensive_lr_ticks or 0) + 1
                        if data.defensive_lr_ticks >= lr_delay then
                            data.defensive_lr_ticks = 0
                            data.defensive_lr_side = not data.defensive_lr_side
                            data.defensive_lr_delay_target = nil
                        end
                    end
                    data.yaw.type = "180"
                    data.yaw.jitter.type = "Off"
                    data.yaw.jitter.amount = 0
                    data.yaw.degree = data.defensive_lr_side and aa_builder[stateid].defensive_yaw_lr_right:get() or aa_builder[stateid].defensive_yaw_lr_left:get()
                elseif defensive_yaw == "Jitter" then
                    data.ticks_yaw = data.ticks_yaw + 1.5
                    if data.ticks_yaw > aa_builder[stateid].defensive_yaw_jitter_delay:get() then
                        data.ticks_yaw = 0
                        data.yaw_jitter = not data.yaw_jitter
                    end
                    data.yaw.type = "180"
                    data.yaw.degree = data.yaw_jitter and aa_builder[stateid].defensive_yaw_jitter:get() or aa_builder[stateid].defensive_yaw_jitter_2:get()
                elseif defensive_yaw == "Spin" then
                    local speed = aa_builder[stateid].defensive_yaw_spin_speed:get()
                    data.yaw.type = "Spin"
                    data.yaw.degree = speed * 6
                elseif defensive_yaw == "Random" then
                    local min_yaw = aa_builder[stateid].defensive_yaw_random:get()
                    local max_yaw = aa_builder[stateid].defensive_yaw_random_2:get()
                    data.yaw.type = "180"
                    data.yaw.degree = math.random(math.min(min_yaw, max_yaw), math.max(min_yaw, max_yaw))
                elseif defensive_yaw == "Side Based" then
                    data.yaw.type = "180"
                    data.yaw.degree = (data.is_inverted and -1 or 1) * math.abs(defensive_yaw_angle)
                elseif defensive_yaw == "Switch" then
                    data.yaw.type = "180"
                    data.yaw.degree = (data.is_inverted and 1 or -1) * math.abs(defensive_yaw_angle) * 0.5
                elseif defensive_yaw == "Random Jitter" then
                    local roll = client.random_int(-100, 100)
                    data.yaw.type = "180"
                    data.yaw.degree = (data.is_inverted and 90 or -90) + roll / 100 * math.abs(defensive_yaw_angle) * 0.25
                elseif defensive_yaw == "Spin Jitter" then
                    local side = data.is_inverted and 1 or -1
                    local half = math.abs(defensive_yaw_angle) * 0.5
                    data.yaw.type = "180"
                    data.yaw.degree = side * 90 + helps.lerp(-half, half, globals.curtime() * aa_builder[stateid].defensive_yaw_spin_speed:get() * 0.1 % 1)
                elseif defensive_yaw == "Sway" then
                    data.yaw.type = "180"
                    data.yaw.degree = math.abs(defensive_yaw_angle) * 0.5 * math.sin(globals.curtime() * 3)
                elseif defensive_yaw == "Timed Side" then
                    local tick = globals.tickcount()
                    data.defensive_yaw_side = data.defensive_yaw_side or -1
                    if not data.defensive_yaw_next_tick or tick >= data.defensive_yaw_next_tick then
                        data.defensive_yaw_side = -data.defensive_yaw_side
                        local is_left = data.defensive_yaw_side < 0
                        local delay = is_left and aa_builder[stateid].defensive_yaw_left_delay:get() or aa_builder[stateid].defensive_yaw_right_delay:get()
                        local spread = is_left and aa_builder[stateid].defensive_yaw_left_random:get() or aa_builder[stateid].defensive_yaw_right_random:get()
                        local extra = spread > 0 and client.random_int(0, spread) or 0
                        data.defensive_yaw_next_tick = tick + math.max(1, delay + extra)
                    end
                    data.yaw.type = "180"
                    data.yaw.degree = math.abs(defensive_yaw_angle) * 0.5 * data.defensive_yaw_side
                elseif defensive_yaw == "Flow" then
                    local now = globals.realtime()
                    local flow_low = aa_builder[stateid].defensive_yaw_flow_min:get()
                    local flow_high = aa_builder[stateid].defensive_yaw_flow_max:get()
                    if flow_high < flow_low then flow_low, flow_high = flow_high, flow_low end
                    local flow_duration = math.max(aa_builder[stateid].defensive_yaw_flow_speed:get() * 0.1, 0.05)
                    if not data.defensive_flow_initialized or now - data.defensive_flow_start >= data.defensive_flow_duration then
                        data.defensive_flow_base = client.random_int(flow_low, flow_high)
                        local direction = client.random_int(0, 1) == 0 and -1 or 1
                        data.defensive_flow_target = helps.normalize_yaw(data.defensive_flow_base + aa_builder[stateid].defensive_yaw_flow_swing:get() * direction)
                        data.defensive_flow_start = now
                        data.defensive_flow_duration = flow_duration
                        data.defensive_flow_initialized = true
                    end
                    local progress = math.min((now - data.defensive_flow_start) / data.defensive_flow_duration, 1)
                    data.yaw.type = "180"
                    data.yaw.degree = helps.normalize_yaw(data.defensive_flow_base + (data.defensive_flow_target - data.defensive_flow_base) * progress)
                elseif defensive_yaw == "Camera" then
                    data.yaw.base = "Local view"
                    data.yaw.type = "180"
                    data.yaw.degree = defensive_yaw_angle
                elseif defensive_yaw == "At Target" then
                    data.yaw.base = "At targets"
                    data.yaw.type = "180"
                    data.yaw.degree = defensive_yaw_angle
                elseif defensive_yaw == "Peek Side" then
                    local local_player = entity.get_local_player()
                    local threat = client.current_threat()
                    local origin_x, origin_y = entity.get_origin(local_player)
                    local eye_x, eye_y, eye_z = client.eye_position()
                    local threat_x, threat_y
                    local hit_x, hit_y, hit_z
                    if threat and not entity.is_dormant(threat) then
                        threat_x, threat_y = entity.get_origin(threat)
                        hit_x, hit_y, hit_z = entity.hitbox_position(threat, 3)
                    end

                    if origin_x and threat_x and eye_x and hit_x then
                        local threat_yaw = math.deg(math.atan2(threat_y - origin_y, threat_x - origin_x))
                        local yaw_radians = math.rad(threat_yaw)
                        local _, left_damage = client.trace_bullet(local_player,
                            eye_x + math.cos(yaw_radians + math.rad(90)) * 31,
                            eye_y + math.sin(yaw_radians + math.rad(90)) * 31,
                            eye_z, hit_x, hit_y, hit_z, false)
                        local _, right_damage = client.trace_bullet(local_player,
                            eye_x + math.cos(yaw_radians - math.rad(90)) * 31,
                            eye_y + math.sin(yaw_radians - math.rad(90)) * 31,
                            eye_z, hit_x, hit_y, hit_z, false)
                        left_damage, right_damage = left_damage or 0, right_damage or 0
                        if left_damage ~= right_damage then
                            data.defensive_peek_side = left_damage > right_damage and -1 or 1
                        end
                    end

                    data.yaw.base = "At targets"
                    data.yaw.type = "180"
                    data.yaw.degree = (data.defensive_peek_side or 1) * math.abs(defensive_yaw_angle) * 0.5
                elseif defensive_yaw == "Swap" then
                    local interval = math.max(1, aa_builder[stateid].defensive_yaw_jitter_delay:get())
                    local side = math.floor(globals.tickcount() / interval) % 2 == 0 and 1 or -1
                    data.yaw.type = "180"
                    data.yaw.degree = side * defensive_yaw_angle
                end

                data.body_yaw.type = "Static"
                        
                if globals.chokedcommands() == 0 then
                    local should_invert = false
                    
                    if defensive_yaw == "Jitter" or defensive_yaw == "Switch" or defensive_yaw == "Swap" then
                        should_invert = data.yaw_jitter
                    elseif defensive_yaw == "Left/Right" then
                        should_invert = not data.defensive_lr_side
                    else
                        should_invert = data.is_inverted
                    end
                    
                    data.body_yaw.amount = should_invert and -1 or 1
                end

            end
        else
            data.was_defensive = false
            data.defensive_pitch_static = nil
            data.defensive_flow_initialized = false
            data.defensive_yaw_next_tick = nil
            data.defensive_yaw_side = nil
            data.defensive_lr_ticks = 0
            data.defensive_lr_delay_target = nil
        end

        cmd.force_defensive = defensive_wanted

        data.freestanding = menu.antiaim.other.freestanding.enabled:get() and true and (data.manual_direction == 0) or false
        helps.ui_set(reference.aa.angles.fs[1], data.freestanding)


        if data.freestanding == true then
            helps.ui_set(reference.aa.angles.fs[2], "Always on")
            if menu.antiaim.other.freestanding.freestand_static:get() then
                data.is_inverted = false
                data.yaw.type = "180"
                data.yaw.degree = 0
                data.pitch.type = "Down"
                data.yaw.jitter.type = "Off"
                data.body_yaw.type = "Static"
                data.body_yaw.amount = 0
            end
        else
            helps.ui_set(reference.aa.angles.fs[2], "On hotkey")
        end

        local aa_suppressed = builder.safe_head(cmd)
        if builder.avoid_backstab(cmd) then
            aa_suppressed = true
        end

        builder.fast_ladder(cmd)

        builder.manual()

        builder.static_fakelag(cmd, aa_builder[stateid].static_fakelag:get())

        local out = {
            pitch_type = data.pitch.type,
            pitch_amount = data.pitch.amount,
            yaw_type = data.yaw.type,
            yaw_degree = data.yaw.degree,
            yaw_base = data.yaw.base,
            jitter_type = data.yaw.jitter.type,
            jitter_amount = data.yaw.jitter.amount,
            body_type = data.body_yaw.type,
            body_amount = data.body_yaw.amount,
            freestanding = data.freestanding,
            disable_fsbody = false,
            disable_edge = false,
        }
        builder.apply_amnesia_tweaks(cmd, aa_suppressed, out)

        helps.ui_set(reference.aa.angles.fs[1], out.freestanding)
        helps.ui_set(reference.aa.angles.fs[2], out.freestanding and "Always on" or "On hotkey")
        if out.disable_fsbody then
            helps.ui_set(reference.aa.angles.fsbody, false)
        end
        if out.disable_edge then
            helps.ui_set(reference.aa.angles.edge, false)
        end
        helps.ui_set(reference.aa.angles.pitch[1], out.pitch_type)
        helps.ui_set(reference.aa.angles.pitch[2], out.pitch_amount)
        helps.ui_set(reference.aa.angles.yaw[1], out.yaw_type)
        helps.ui_set(reference.aa.angles.yaw[2], helps.normalize_yaw(out.yaw_degree))
        helps.ui_set(reference.aa.angles.base, out.yaw_base)
        helps.ui_set(reference.aa.angles.jitter[1], out.jitter_type)
        helps.ui_set(reference.aa.angles.jitter[2], out.jitter_amount)
        helps.ui_set(reference.aa.angles.body[1], out.body_type)
        helps.ui_set(reference.aa.angles.body[2], out.body_amount)
    end
end

--------------------------------------------------------------------------
--                               NOTIFICATIONS                          --
--------------------------------------------------------------------------


local notifications = { } do
    local max_notifs = 6
    local data = {}
    local icon_width = 64
    
    local embedded_icon_base64 = [[
        iVBORw0KGgoAAAANSUhEUgAAAIAAAAC7CAYAAACtg5alAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMA
        AA7DAcdvqGQAAHkmSURBVHhe7V0FeJRX1k67u21x4u4hSpDgDi2FogWKtUDRAsUlSIIECHF3d3f3hLgQRYK7u0Oh8N25//OeybCQ
        bbfd/Xfb7W7O83xPbGYy891zj7znPedKSXVIh3RIh3RIh3RIh3RIh3RIh3RIh3RIh3RIh3RIh3RIh3RIh3RIh3RIh3RIh3RIh3RI
        h3RIh3RIh3RIh3RIh3RIh/zXS2JiYtesrPy+ZSVlcyrLq3fX1dYHNRxuzG1qaKlsamgpO3a0NeXE8RMHSktLR7Z/bof8AcXKyurP
        RblF/Yvyi9YXFxQHlh4qz6gor8yoLK9KrCqvCq2pqvWuqap1aqhr8Giob0ptbjxy6daN2/zJ42f8ZOtJJykpqQ/av2aH/OfJX6Sk
        pHQ2rts4IzYqdlNSXJJzQlyCT1REVGh0VHRrfFzChaCgYDdLSyuz9k/8CfmgsLB407079/mF8xduSUlJfdT+AR3y+0n3AQMGjFzy
        7ZKNBw8cDA0KDDoUFhJxNCw0/ExUZPSLw7X1/MLZi/zKxSv82pXrdJ0/e4Gfaj0lnGg9db+5saWmoKDooJWV1eD2L/yu7N9vvaWy
        olpUkFfkZGVl9WH7v3fIbyzGvYwHf/PNAi9nZ7frOdm5/NyZ8/zB3Yf85YtX/PbNO7y5oYVfvnSVX7l0lZ0+eZadOH6CHW05xo4f
        OyGcbD0lnDxxSrh4/hJ/8ewHDrl37z5vamqq9vHxmdb+f0HsbOwOTJsyjZtv3d6QmJjYo/3fO+Q3kkGDhg+cM3tuipOjC6+pruNn
        T5/j9+8+EN27c5/dvnmHXbpwmbU0trDzZy6wu7fvsevXbrJrV2+w61dv0N9OnjjNjrYcZadOnBbOn73ALl+8Ity+eUf44fkrUoRX
        r17xlqaWHPMN5n3w/zjnHzo5uS52cnJxGTpkaO0XEyY0WUl1WIDfXNasWdN12rTpTls2m7PiokO8ufEor6qsYadPnGE1lXW0y7Hg
        NZW1LCYqlsXHJtKOv3PrLrtx7Sa7euU6KQG+v3zxMoMLOHv6PJ5DCgAFevniFSMt4Jw/fPDwx9zcfPM9e/aY29vbb9+6dWsXvI/J
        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
        hh2TuuEi1NXVf1WnMQRzCBztHL/Nysh5eKioTASLgnN70KyBI2IwiAoHWWNItLycwgtFBcWU7t27y7R/nQ75DUVFRe2ojIwMl5eT
        FzALEIUb4AFA7dCR1KuX/nErK6tfVZQaMGBADz9v/zs4fgWDpTAGDsfTIQ28ee0WDYMaPnwEKZaujt5DDQ0N6fav0SG/oairq6uo
        qqo9RybQs2dPmGVWU32YZg3iuFlwEvr07vvQ2NhYqf1zf05mz/562JrV657u23uAYgvxaehNNDPwycOnhAWgImhq2odra+v9s53M
        HfKvEC0trenKSiq8W7fuIhwrjwmkmOX7/NlLFk+nfW8XGegbcC0trV89fWP69NnGURGxr5A93Lh2izU3tOBsHhYfk8icHd1wDAwa
        OviA/gO4oaHJrPbP75DfUFRV1Z2VlZS5dE9pAb4fAaCamhoNm8YUUVPTPoKcnDzX19P/1YOVv5o1O8PBzoEH+gXS8axvfnzDnj16
        zmor69j0qTMExBm99PQv9e5t+kBXV3ds++d3yG8oKsoq5YCDZWXlBJwsjvQMQRparmfN/IqCtrmz5/ERw0fktX/uT0nnTzovhkVB
        5I+zDXFSCSaSA1p+/fI1+/zziULXLl25oqKir6qqqpqmpuavTS075N8hcjJyuzGODvMHMZsXR8JgJjAmhOKIOxoYmZDKt5tvvyIl
        JfWTQy3fkQ9WLP/uNI7GAVU9JzuPWeywYGoqalQCxgmimpraAvgHGuoaKe2f3CG/g8jJyQ2Qk5Pj8vLyHDEADpzCvP5PPx1PR7eg
        TDxwwCDRyBEj+aQJk/7uRE4zs4HWmF14/OhJmg8M5A/XsZZjNG0cZxIDBCKamIbWr7IoHfJvFllZWQMZGdk3MjKyHIUgnEJKp4Mp
        KjF5eUXxwZQ6umzi51/wcWPGVbR/vkSUlZVH6ujovjEyNBJhZAtwhLXfr6PTwZH/Y+w7ThDD6ykpKqI76V93NGuH/PMiKyurIi0t
        /UROVg6BIB1CjUOloQQ0pl1Dk+np9cJoVpBHLswx/snZxh8oKSlXY7IZTgzBWT9jRo5hM7+cRVM7unbpSiPd1qxZz3r2kGbycnLI
        Kt4OvOqQ31HQcCIvK38TbeJA5zAlFBQx8QnkckxRUZEuuAgdbZ1HxsbGfzOCTVpauoeCvMK9tpY0GmrVp3cfAWcOorSM7AIHPe7c
        uZspKSkxFRUVrq6u+TfzDTvk95EPZWTkTkEBJGcLIxOQuAFcGFGrrKzKMbrGyMgIk8jeE1lZ2ekIIhUVFUUqyiqCsrIKxtoKiCdw
        KDVei6yKnDy5ARSgVFVV35tv0CG/o0hLS7cgMsdOpSPmpWXohFDMKYQbUFZWRXDIdXV7PTcyMvqbLqUePXrsx7kGeCwdbKGGg6W0
        acYhFlxyliH+htKzWAE0J7V/nQ75naRr166WcrLyIgA+3bt3F6SlZQRFRSVBRUUFLebY0TSaXVtb56akpfxdkZaWtlFVVUVgR4ss
        VgJ1OroOAy+hTJhyLj72XguK8lpJSetvFKlDfkeRl5e3IAXo1p2DsYsdr6ZKE0vpwowBTU3t0z/VqSQtLW0NBcFUcxxugbIvXTjf
        iBRAATiAgCleGuqaXElJGXMB/qFm0w75DaRz586TO3fu7N6tW/c0mZ4yufLy8tkKcgpJ8vKKQYryijYKCgo/ecSqtLT0DiwslATT
        RzCPgJRHTR1DKUSKCopYdI5BlMrKytUff/zxr+4I7pA/gHTv3l1PTk4+TUlR6aqKiupzuA0VVTUaToHMQF4eR9jK31dSUopFO1r7
        53fIf4907tSpk1rXrl2NevTo0V9aWnpY9+7dB3fp0sUEyUL7B3dIh3RIh3RIh/zB5P8AIW74UJgbpLQAAAAASUVORK5CYII=
        ]]
    local icon_b64 = embedded_icon_base64:gsub("%s+", "")
    local icon_data = libs.base64.decode(icon_b64)

    if type(icon_data) ~= "string" or #icon_data == 0 then
        error("Failed to load embedded notification image data")
    end

    if #icon_data < 24 or icon_data:sub(1, 8) ~= "\137PNG\r\n\26\n" then
        error("Invalid embedded notification PNG")
    end

    local function read_png_u32(offset)
        local a, b, c, d = icon_data:byte(offset, offset + 3)
        return ((a * 256 + b) * 256 + c) * 256 + d
    end

    local icon_source_width = read_png_u32(17)
    local icon_source_height = read_png_u32(21)
    if icon_source_width < 1 or icon_source_height < 1
        or icon_source_width > 4096 or icon_source_height > 4096 then
        error("Invalid notification PNG dimensions")
    end

    local icon_height = icon_width * icon_source_height / icon_source_width
    local icon_texture = renderer.load_png(icon_data, icon_source_width, icon_source_height)
    if not icon_texture or icon_texture == 0 then
        error("Failed to load embedded notification image")
    end

    local rec = function(x, y, w, h, radius, color)
        radius = math.min(x/2, y/2, radius)
        local r, g, b, a = unpack(color)
        renderer.rectangle(x, y + radius, w, h - radius*2, r, g, b, a)
        renderer.rectangle(x + radius, y, w - radius*2, radius, r, g, b, a)
        renderer.rectangle(x + radius, y + h - radius, w - radius*2, radius, r, g, b, a)
        renderer.circle(x + radius, y + radius, r, g, b, a, radius, 180, 0.25)
        renderer.circle(x - radius + w, y + radius, r, g, b, a, radius, 90, 0.25)
        renderer.circle(x - radius + w, y - radius + h, r, g, b, a, radius, 0, 0.25)
        renderer.circle(x + radius, y - radius + h, r, g, b, a, radius, -90, 0.25)
    end

    local rec_outline = function(x, y, w, h, radius, thickness, color)
        radius = math.min(w/2, h/2, radius)
        local r, g, b, a = unpack(color)
        if radius == 1 then
            renderer.rectangle(x, y, w, thickness, r, g, b, a)
            renderer.rectangle(x, y + h - thickness, w , thickness, r, g, b, a)
        else
            renderer.rectangle(x + radius, y, w - radius*2, thickness, r, g, b, a)
            renderer.rectangle(x + radius, y + h - thickness, w - radius*2, thickness, r, g, b, a)
            renderer.rectangle(x, y + radius, thickness, h - radius*2, r, g, b, a)
            renderer.rectangle(x + w - thickness, y + radius, thickness, h - radius*2, r, g, b, a)
            renderer.circle_outline(x + radius, y + radius, r, g, b, a, radius, 180, 0.25, thickness)
            renderer.circle_outline(x + radius, y + h - radius, r, g, b, a, radius, 90, 0.25, thickness)
            renderer.circle_outline(x + w - radius, y + radius, r, g, b, a, radius, -90, 0.25, thickness)
            renderer.circle_outline(x + w - radius, y + h - radius, r, g, b, a, radius, 0, 0.25, thickness)
        end
    end

    local glow_module = function(x, y, w, h, width, rounding, accent, accent_inner)
        local thickness = 1
        local Offset = 1
        local r, g, b, a = unpack(accent)
        if accent_inner then
            rec(x, y, w, h + 1, rounding, accent_inner)
        end
        for k = 0, width do
            if a * (k/width)^(1) > 5 then
                local accent = {r, g, b, a * (k/width)^(2)}
                rec_outline(x + (k - width - Offset)*thickness, y + (k - width - Offset) * thickness, w - (k - width - Offset)*thickness*2, h + 1 - (k - width - Offset)*thickness*2, rounding + thickness * (width - k + Offset), thickness, accent)
            end
        end
    end

    local split = function(inputstr, sep)
        if sep == nil then
                sep = "%s"
        end
        local t={}
        for str in string.gmatch(inputstr, "([^"..sep.."]+)") do
                table.insert(t, str)
        end
        return t
    end

    local RGBAtoHEX = function(redArg, greenArg, blueArg, alphaArg)
        return string.format('%.2x%.2x%.2x%.2x', redArg, greenArg, blueArg, alphaArg)
    end

    local clamp = function(x, min, max)
        return x < min and min or x > max and max or x
    end

    local easeInOut = function(t)
        return (t > 0.5) and 4*((t-1)^3)+1 or 4*t^3;
    end

    local color_text = function(string, r, g, b, a)
        local accent = "\a" .. RGBAtoHEX(r, g, b, a)
        local white = "\a" .. RGBAtoHEX(255, 255, 255, a)
    
        local str = ""
        for i, s in ipairs(split(string, "$")) do
            str = str .. (i % 2 ==( string:sub(1, 1) == "$" and 0 or 1) and white or accent) .. s
        end
    
        return str
    end

    notifications.new = function(string, r, g, b)
        -- Добавляем новое уведомление с временем создания
        local current_time = globals.curtime()
        table.insert(data, {
            time = current_time,
            create_time = current_time, -- Время создания
            end_time = current_time + 3.5, -- 3.5 секунды жизни (0.25 появление + 3.0 видимость + 0.25 исчезновение)
            string = string,
            color = {r, g, b, 255},
            fraction = 0,
            use_icon = true
        })
        
        -- Удаляем устаревшие уведомления (те, у которых end_time прошло)
        for i = #data, 1, -1 do
            if data[i].end_time < current_time then
                table.remove(data, i)
            end
        end
        
        -- Если все еще превысили максимальное количество - удаляем самые старые
        while #data > max_notifs do
            -- Ищем самое старое уведомление
            local oldest_index = 1
            local oldest_time = data[1].create_time
            
            for i = 2, #data do
                if data[i].create_time < oldest_time then
                    oldest_time = data[i].create_time
                    oldest_index = i
                end
            end
            
            -- Удаляем самое старое
            table.remove(data, oldest_index)
        end
    end
    
    notifications.render = function()
        if #data == 0 then return end
        local x, y = client.screen_size()
        local current_time = globals.curtime()
        local Offset = 0
        
        -- Параметры времени
        local fade_in_time = .25        -- 0.25 сек на появление
        local fade_out_time = .25       -- 0.25 сек на исчезновение
        
        -- Временная копия для безопасного рендера
        local temp_data = {}
        
        for i = 1, #data do
            local notif = data[i]
            
            -- Рассчитываем прогресс анимации
            local time_passed = current_time - notif.create_time
            local time_remaining = notif.end_time - current_time
            
            -- Определяем состояние анимации
            if time_passed < fade_in_time then
                -- Анимация появления
                notif.fraction = time_passed / fade_in_time
            elseif time_remaining < fade_out_time then
                -- Анимация исчезновения
                notif.fraction = time_remaining / fade_out_time
            else
                -- Полная видимость
                notif.fraction = 1
            end
            
            -- Копируем только актуальные уведомления (те, которые еще не истекли)
            if current_time < notif.end_time then
                table.insert(temp_data, notif)
                
                -- Рендерим только если видимо
                if notif.fraction > 0 then
                    local fraction = easeInOut(notif.fraction)
                    local r, g, b, a = unpack(notif.color)
                    local string = color_text(notif.string, r, g, b, a * fraction)
    
                    -- Измеряем размер текста
                    local strw, strh = renderer.measure_text("", string)
                    local strw2 = renderer.measure_text("b", "")
    
                    -- Настройки размеров и отступов
                    local padding = 10
                    local icon_padding = 5
                    local offsetY = 100
    
                    -- Вычисляем размеры
                    local text_height = strh
                    local content_height = math.max(text_height, icon_height)
                    local total_height = content_height + padding * 2
                    
                    local icon_area_width = notif.use_icon and (icon_width + icon_padding) or 0
                    local text_width = strw + strw2
                    local total_width = text_width + padding * 2 + icon_area_width
                    
                    -- Позиционирование
                    Offset = Offset + (total_height + math.sqrt(20/10)*10 + 5) * fraction
                    
                    local bg_x = x/2 - total_width/2
                    local bg_y = y - offsetY - total_height/2 - Offset
                    
                    -- Рендерим фон
                    glow_module(bg_x, bg_y, total_width, total_height, 
                              10, 10, 
                              {r, g, b, 45 * fraction}, {10,10,10,100 * fraction})
                    
                    -- Рендерим иконку
                    if notif.use_icon and icon_texture then
                        local icon_x = bg_x + padding
                        local icon_y = bg_y + (total_height - icon_height)/2
                        
                        renderer.texture(icon_texture, icon_x, icon_y, 
                                       icon_width, icon_height, 
                                       255, 255, 255, 255 * fraction,
                                       "f", 0, 0, 1, 1)
                    end
                    
                    local text_x = bg_x + padding + icon_area_width + text_width/2
                    local text_y = y - offsetY - Offset
                    
                    renderer.text(text_x, text_y, 
                                 255, 255, 255, 255 * fraction, 
                                 "c", 0, string)
                end
            end
        end
        
        data = temp_data
    end


    notifications.clear = function()
        data = {}
    end
end

amnesia_ui = { } do
    local floor, max, min, sqrt, abs = math.floor, math.max, math.min, math.sqrt, math.abs
    local concat, format, char, byte, sub = table.concat, string.format, string.char, string.byte, string.sub

    local function clamp(v, lo, hi)
        return max(lo, min(hi, v))
    end

    local function smoothstep(t)
        t = clamp(t, 0, 1)
        return t * t * (3 - 2 * t)
    end
    amnesia_ui.clamp = clamp
    amnesia_ui.smoothstep = smoothstep

    function amnesia_ui.get_dpi_scale()
        local dpi_scale = ui.get(reference.misc.settings.dpi_scale)
        if type(dpi_scale) == "string" then
            local percent = tonumber(dpi_scale:match("(%d+%.?%d*)"))
            dpi_scale = percent and (percent > 10 and percent / 100 or percent) or 1
        elseif type(dpi_scale) == "number" and dpi_scale > 10 then
            dpi_scale = dpi_scale / 100
        end
        if type(dpi_scale) ~= "number" or dpi_scale <= 0 or dpi_scale ~= dpi_scale then
            dpi_scale = 1
        end
        return dpi_scale
    end

    local icon_defs = {
        ["ethernet"] = { 512, 512, 0, "M0 224L0 416c0 17.7 14.3 32 32 32l32 0 0-104c0-13.3 10.7-24 24-24s24 10.7 24 24l0 104 64 0 0-104c0-13.3 10.7-24 24-24s24 10.7 24 24l0 104 64 0 0-104c0-13.3 10.7-24 24-24s24 10.7 24 24l0 104 64 0 0-104c0-13.3 10.7-24 24-24s24 10.7 24 24l0 104 32 0c17.7 0 32-14.3 32-32l0-192c0-17.7-14.3-32-32-32l-32 0 0-32c0-17.7-14.3-32-32-32l-32 0 0-32c0-17.7-14.3-32-32-32L160 64c-17.7 0-32 14.3-32 32l0 32-32 0c-17.7 0-32 14.3-32 32l0 32-32 0c-17.7 0-32 14.3-32 32z" },
        ["wifi"] = { 576, 512, 0, "M288 96c-90.9 0-173.2 36-233.7 94.6-12.7 12.3-33 12-45.2-.7s-12-33 .7-45.2C81.7 74.9 179.9 32 288 32S494.3 74.9 566.3 144.7c12.7 12.3 13 32.6 .7 45.2s-32.6 13-45.2 .7C461.2 132 378.9 96 288 96zM240 432a48 48 0 1 1 96 0 48 48 0 1 1 -96 0zM168 326.2c-11.7 13.3-31.9 14.5-45.2 2.8s-14.5-31.9-2.8-45.2C161 237.4 221.1 208 288 208s127 29.4 168 75.8c11.7 13.3 10.4 33.5-2.8 45.2s-33.5 10.4-45.2-2.8C378.6 292.9 335.8 272 288 272s-90.6 20.9-120 54.2z" },
        ["bullseye"] = { 512, 512, 0, "M448 256a192 192 0 1 0 -384 0 192 192 0 1 0 384 0zM0 256a256 256 0 1 1 512 0 256 256 0 1 1 -512 0zm256 80a80 80 0 1 0 0-160 80 80 0 1 0 0 160zm0-224a144 144 0 1 1 0 288 144 144 0 1 1 0-288zM224 256a32 32 0 1 1 64 0 32 32 0 1 1 -64 0z" },
        ["cart-shopping"] = { 640, 528, -16, "M24-16C10.7-16 0-5.3 0 8S10.7 32 24 32l45.3 0c3.9 0 7.2 2.8 7.9 6.6l52.1 286.3c6.2 34.2 36 59.1 70.8 59.1L456 384c13.3 0 24-10.7 24-24s-10.7-24-24-24l-255.9 0c-11.6 0-21.5-8.3-23.6-19.7l-5.1-28.3 303.6 0c30.8 0 57.2-21.9 62.9-52.2L568.9 69.9C572.6 50.2 557.5 32 537.4 32l-412.7 0-.4-2c-4.8-26.6-28-46-55.1-46L24-16zM208 512a48 48 0 1 0 0-96 48 48 0 1 0 0 96zm224 0a48 48 0 1 0 0-96 48 48 0 1 0 0 96z" },
        ["circle-exclamation"] = { 512, 512, 0, "M256 512a256 256 0 1 1 0-512 256 256 0 1 1 0 512zm0-192a32 32 0 1 0 0 64 32 32 0 1 0 0-64zm0-192c-18.2 0-32.7 15.5-31.4 33.7l7.4 104c.9 12.6 11.4 22.3 23.9 22.3 12.6 0 23-9.7 23.9-22.3l7.4-104c1.3-18.2-13.1-33.7-31.4-33.7z" },
        ["droplet"] = { 384, 528, -16, "M192 512C86 512 0 426 0 320 0 228.8 130.2 45.9 166.6-3.5 172.5-11.5 181.8-16 191.8-16l.4 0c10 0 19.3 4.5 25.2 12.5 36.4 49.4 166.6 232.3 166.6 323.5 0 106-86 192-192 192zM112 312c0-13.3-10.7-24-24-24s-24 10.7-24 24c0 75.1 60.9 136 136 136 13.3 0 24-10.7 24-24s-10.7-24-24-24c-48.6 0-88-39.4-88-88z" },
        ["gauge-high"] = { 512, 512, 0, "M0 256a256 256 0 1 1 512 0 256 256 0 1 1 -512 0zM288 96a32 32 0 1 0 -64 0 32 32 0 1 0 64 0zM256 416c35.3 0 64-28.7 64-64 0-16.2-6-31.1-16-42.3l69.5-138.9c5.9-11.9 1.1-26.3-10.7-32.2s-26.3-1.1-32.2 10.7L261.1 288.2c-1.7-.1-3.4-.2-5.1-.2-35.3 0-64 28.7-64 64s28.7 64 64 64zM176 144a32 32 0 1 0 -64 0 32 32 0 1 0 64 0zM96 288a32 32 0 1 0 0-64 32 32 0 1 0 0 64zm352-32a32 32 0 1 0 -64 0 32 32 0 1 0 64 0z" },
        ["stopwatch"] = { 448, 512, 0, "M168.5 0c-13.3 0-24 10.7-24 24s10.7 24 24 24l32 0 0 25.3c-108 11.9-192 103.5-192 214.7 0 119.3 96.7 216 216 216s216-96.7 216-216c0-39.8-10.8-77.1-29.6-109.2l28.2-28.2c12.5-12.5 12.5-32.8 0-45.3s-32.8-12.5-45.3 0l-23.4 23.4c-32.9-30.2-75.2-50.3-122-55.5l0-25.3 32 0c13.3 0 24-10.7 24-24s-10.7-24-24-24l-112 0zm80 184l0 104c0 13.3-10.7 24-24 24s-24-10.7-24-24l0-104c0-13.3 10.7-24 24-24s24 10.7 24 24z" },
        ["folder-open"] = { 576, 512, 0, "M56 225.6L32.4 296.2 32.4 96c0-35.3 28.7-64 64-64l138.7 0c13.8 0 27.3 4.5 38.4 12.8l38.4 28.8c5.5 4.2 12.3 6.4 19.2 6.4l117.3 0c35.3 0 64 28.7 64 64l0 16-365.4 0c-41.3 0-78 26.4-91.1 65.6zM477.8 448L99 448c-32.8 0-55.9-32.1-45.5-63.2l48-144C108 221.2 126.4 208 147 208l378.8 0c32.8 0 55.9 32.1 45.5 63.2l-48 144c-6.5 19.6-24.9 32.8-45.5 32.8z" },
        ["shield-halved"] = { 512, 512, 0, "M256 0c4.6 0 9.2 1 13.4 2.9L457.8 82.8c22 9.3 38.4 31 38.3 57.2-.5 99.2-41.3 280.7-213.6 363.2-16.7 8-36.1 8-52.8 0-172.4-82.5-213.1-264-213.6-363.2-.1-26.2 16.3-47.9 38.3-57.2L242.7 2.9C246.9 1 251.4 0 256 0zm0 66.8l0 378.1c138-66.8 175.1-214.8 176-303.4l-176-74.6 0 0z" },
        ["shuffle"] = { 512, 512, 0, "M403.8 34.4c12-5 25.7-2.2 34.9 6.9l64 64c6 6 9.4 14.1 9.4 22.6s-3.4 16.6-9.4 22.6l-64 64c-9.2 9.2-22.9 11.9-34.9 6.9S384 204.9 384 192l0-32-32 0c-10.1 0-19.6 4.7-25.6 12.8l-32.4 43.2-40-53.3 21.2-28.3C293.3 110.2 321.8 96 352 96l32 0 0-32c0-12.9 7.8-24.6 19.8-29.6zM154 296l40 53.3-21.2 28.3C154.7 401.8 126.2 416 96 416l-64 0c-17.7 0-32-14.3-32-32s14.3-32 32-32l64 0c10.1 0 19.6-4.7 25.6-12.8L154 296zM438.6 470.6c-9.2 9.2-22.9 11.9-34.9 6.9S384 460.9 384 448l0-32-32 0c-30.2 0-58.7-14.2-76.8-38.4L121.6 172.8c-6-8.1-15.5-12.8-25.6-12.8l-64 0c-17.7 0-32-14.3-32-32S14.3 96 32 96l64 0c30.2 0 58.7 14.2 76.8 38.4L326.4 339.2c6 8.1 15.5 12.8 25.6 12.8l32 0 0-32c0-12.9 7.8-24.6 19.8-29.6s25.7-2.2 34.9 6.9l64 64c6 6 9.4 14.1 9.4 22.6s-3.4 16.6-9.4 22.6l-64 64z" },
        ["clock"] = { 512, 512, 0, "M256 0a256 256 0 1 1 0 512 256 256 0 1 1 0-512zM232 120l0 136c0 8 4 15.5 10.7 20l96 64c11 7.4 25.9 4.4 33.3-6.7s4.4-25.9-6.7-33.3L280 243.2 280 120c0-13.3-10.7-24-24-24s-24 10.7-24 24z" },
        ["user"] = { 448, 512, 0, "M224 248a120 120 0 1 0 0-240 120 120 0 1 0 0 240zm-29.7 56C95.8 304 16 383.8 16 482.3 16 498.7 29.3 512 45.7 512l356.6 0c16.4 0 29.7-13.3 29.7-29.7 0-98.5-79.8-178.3-178.3-178.3l-59.4 0z" },
    }
    local icon_cache = {}
    function amnesia_ui.icon_texture(name, height)
        if type(height) ~= "number" or height <= 0 or height >= math.huge then
            return nil
        end
        local def = icon_defs[name]
        if not def then return nil end
        local h = max(1, floor(height + 0.5))
        local key = name .. ":" .. h
        local cached = icon_cache[key]
        if cached ~= nil then
            return cached or nil
        end
        local vw, vh, vy, path = def[1], def[2], def[3], def[4]
        local w = max(1, floor(h * vw / vh + 0.5))
        local svg = format(
            '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 %d %d %d"><path fill="#ffffff" d="%s"/></svg>',
            w, h, vy, vw, vh, path
        )
        local ok, id = pcall(renderer.load_svg, svg, w, h)
        id = ok and tonumber(id) or nil
        if not id or id == 0 then
            icon_cache[key] = false
            return nil
        end
        cached = { id = id, width = w, height = h }
        icon_cache[key] = cached
        return cached
    end

    local function make_rounded_texture(width, height, radius, crop_x, crop_width, crop_y, crop_height)
        local parts = {}
        local cx = crop_x or 0
        local cw = crop_width or width
        local cy = crop_y or 0
        local ch = crop_height or height
        for y = cy, cy + ch - 1 do
            local py = y + 0.5
            local dy = max(0, radius - py, py - (height - radius))
            local shade_grad = 1 - y / height
            for x = cx, cx + cw - 1 do
                local px = x + 0.5
                local dx = max(0, radius - px, px - (width - radius))
                local edge = min(px, width - px, py, height - py, radius - sqrt(dx * dx + dy * dy))
                local cov = clamp(edge + 0.5, 0, 1)
                local rim = clamp(1.5 - edge, 0, 1)
                local shade = floor(23 + 4 * shade_grad + 42 * rim)
                parts[#parts + 1] = char(shade, shade, shade, floor(cov * 255 + 0.5))
            end
        end
        local ok, tex = pcall(renderer.load_rgba, concat(parts), cw, ch)
        return (ok and tonumber(tex)) or 0
    end
    amnesia_ui.make_rounded_texture = make_rounded_texture

    local rounded_cache = {}
    function amnesia_ui.draw_rounded_rect(x, y, width, height, radius, alpha)
        if width <= 0 or height <= 0 or alpha <= 0 then return end
        local by_radius = rounded_cache[radius]
        if not by_radius then
            by_radius = {}
            rounded_cache[radius] = by_radius
        end
        local entry = by_radius[height]
        if entry == nil then
            local total_w = 2 * radius + 1
            local left = make_rounded_texture(total_w, height, radius, 0, radius)
            local mid = make_rounded_texture(total_w, height, radius, radius, 1)
            local right = make_rounded_texture(total_w, height, radius, radius + 1, radius)
            if left > 0 and mid > 0 and right > 0 then
                entry = { left, mid, right }
            else
                entry = false
            end
            by_radius[height] = entry
        end
        if entry and 2 * radius < width then
            renderer.texture(entry[1], x, y, radius, height, 255, 255, 255, alpha, "f")
            renderer.texture(entry[2], x + radius, y, width - 2 * radius, height, 255, 255, 255, alpha, "f")
            renderer.texture(entry[3], x + width - radius, y, radius, height, 255, 255, 255, alpha, "f")
        else
            renderer.rectangle(x, y, width, height, 25, 25, 25, alpha)
        end
    end

    local images_lib = nil
    local steam_avatar_cache = {}
    local function normalize_steam_id(steam_id)
        local t = type(steam_id)
        if t == "number" then
            if steam_id > 0 and steam_id <= 4294967295 and steam_id % 1 == 0 then
                return tostring(steam_id)
            end
            return nil
        end
        if t == "cdata" then
            steam_id = tostring(steam_id):match("^(%d+)U?LL$")
        end
        if type(steam_id) == "string" and steam_id:match("^[1-9]%d*$") then
            if #steam_id == 17 or (#steam_id <= 10 and tonumber(steam_id) <= 4294967295) then
                return steam_id
            end
        end
        return nil
    end
    amnesia_ui.normalize_steam_id = normalize_steam_id

    function amnesia_ui.get_steam_avatar_texture(steam_id_raw, now)
        local steam_id = normalize_steam_id(steam_id_raw)
        if not steam_id then return nil end
        if images_lib == nil then
            local ok, mod = pcall(require, "gamesense/images")
            images_lib = ok and type(mod) == "table" and type(mod.get_steam_avatar) == "function" and mod or false
        end
        if not images_lib then return nil end
        local cached = steam_avatar_cache[steam_id]
        if cached and (cached.texture or now < cached.retry) then
            return cached.texture
        end
        cached = cached or {}
        cached.retry = now + 2
        steam_avatar_cache[steam_id] = cached

        local id_arg = #steam_id <= 10 and tonumber(steam_id) or steam_id
        local ok, img = pcall(images_lib.get_steam_avatar, id_arg, 32)
        if not ok or type(img) ~= "table" then return nil end
        local w = tonumber(img.width)
        local contents = img.contents
        if not w or w < 8 or w > 64 or w % 1 ~= 0 or tonumber(img.height) ~= w
            or type(contents) ~= "string" or #contents ~= w * w * 4 then
            return nil
        end
        local parts = {}
        local radius = w / 2
        for y = 0, w - 1 do
            local dy = y + 0.5 - radius
            for x = 0, w - 1 do
                local dx = x + 0.5 - radius
                local idx = (y * w + x) * 4 + 1
                local cov = clamp(radius - sqrt(dx * dx + dy * dy) + 0.5, 0, 1)
                parts[#parts + 1] = sub(contents, idx, idx + 2)
                    .. char(floor((byte(contents, idx + 3) or 0) * cov + 0.5))
            end
        end
        local loaded, tex = pcall(renderer.load_rgba, concat(parts), w, w)
        tex = loaded and tonumber(tex) or nil
        if tex and tex > 0 then
            cached.texture = tex
        end
        return cached.texture
    end

    -- Panorama backdrop blur layer (1:1 amnesia_deobf.lua)
    local backdrop = {} do
        local capable = type(panorama) == "table" and type(panorama.loadstring) == "function"
            and type(globals.mapname) == "function"
        local contexts = { "CSGOHud", "CSGOMainMenu", "CSGOLoadingScreen" }
        local panels = {}
        local last_map = nil
        local geometry = nil
        local geometry_json = nil
        local active = false
        local dirty = false
        local visible_mask = 0
        local next_refresh = 0
        local mark_opacity = 255
        local row_opacities = {}
        local row_opacities_json = "[]"

        local js_source = [=[
const rootID = "SeleneAmnesiaBackdrop";
const layout = "<root><styles><include src='file://{resources}/styles/csgostyles.css' /><include src='file://{resources}/styles/hud/hud.css' /></styles><CSGOBlurTarget style='-s2-mix-blend-mode:normal;'><CSGOBackbufferImagePanel class='full-width full-height' /></CSGOBlurTarget></root>";
let context = $.GetContextPanel();
let root = null, blurLayer = null;
let slots = [];
let clipAlphaPayload = '[]', clipAlphas = [];

function ready() {
    if (!root || !root.IsValid()) context = $.GetContextPanel();
    if (!context || !context.IsValid() || context.contentwidth <= 0 || context.contentheight <= 0
        || context.actuallayoutwidth <= 0 || context.actuallayoutheight <= 0) return false;
    if (root && root.IsValid() && blurLayer && blurLayer.IsValid()) return true;
    for (let i = context.GetChildCount() - 1; i >= 0; i--) {
        const child = context.GetChild(i);
        if (child && child.IsValid() && child.id === rootID) {
            child.visible = false;
            child.DeleteAsync(0);
        }
    }
    root = $.CreatePanel("Panel", context, rootID);
    root.style.width = "100%";
    root.style.height = "100%";
    root.hittest = false;
    root.hittestchildren = false;
    blurLayer = $.CreatePanel("Panel", root, "");
    blurLayer.style.width = "100%";
    blurLayer.style.height = "100%";
    blurLayer.hittest = false;
    blurLayer.hittestchildren = false;
    slots = [];
    return true;
}

function place(index, x, y, width, height, contextWidth, contextHeight, radius, opacity) {
    let slot = slots[index];
    if (opacity === undefined) opacity = 255;
    if (width <= 0 || height <= 0 || opacity <= 0) {
        if (slot && slot.panel.IsValid()) slot.panel.visible = false;
        return false;
    }
    if (!slot || !slot.panel.IsValid() || !slot.target.IsValid()) {
        if (slot && slot.panel.IsValid()) {
            slot.panel.visible = false;
            slot.panel.DeleteAsync(0);
        }
        const panel = $.CreatePanel("Panel", blurLayer, "");
        panel.hittest = false;
        panel.hittestchildren = false;
        panel.style.overflow = "clip clip";
        panel.BLoadLayoutFromString(layout, false, false);
        const target = panel.GetChild(0);
        if (!target || !target.IsValid()) {
            panel.DeleteAsync(0);
            slots[index] = null;
            return false;
        }
        target.style.blur = index === 0 || index === 2 ? "fastgaussian(2.5,2.5,2.5)" : "fastgaussian(3,3,1)";
        target.style.opacity = "1.0000";
        target.hittest = false;
        target.hittestchildren = false;
        slot = slots[index] = {panel: panel, target: target, key: ""};
    }
    const key = [x, y, width, height, contextWidth, contextHeight, radius].join(":");
    if (key !== slot.key) {
        slot.panel.style.position = (x / contextWidth * 100) + "% " + (y / contextHeight * 100) + "% 0px";
        slot.panel.style.width = (width / contextWidth * 100) + "%";
        slot.panel.style.height = (height / contextHeight * 100) + "%";
        slot.panel.style.borderRadius = radius > 0
            ? (radius / width * 100) + "% / " + (radius / height * 100) + "%"
            : "0px";
        slot.target.style.width = (contextWidth / width * 100) + "%";
        slot.target.style.height = (contextHeight / height * 100) + "%";
        slot.target.style.position = (-x / width * 100) + "% " + (-y / height * 100) + "% 0px";
        slot.key = key;
    }
    if (opacity !== slot.opacity) {
        slot.panel.style.opacity = (opacity / 255).toFixed(4);
        slot.opacity = opacity;
    }
    slot.panel.visible = true;
    return slot.panel.actuallayoutwidth > 0 && slot.panel.actuallayoutheight > 0;
}

return {
    render: function(payload, watermarkOnly, markOpacity = 255, clipOpacity = '[]') {
        const geometry = JSON.parse(payload);
        if (clipOpacity !== clipAlphaPayload) {
            clipAlphas = JSON.parse(clipOpacity);
            clipAlphaPayload = clipOpacity;
        }
        const [sw, sh, nx, ny, nw, nh, radius, bx, by, bw, bh] = geometry;
        if (sw <= 0 || sh <= 0 || !ready()) return -1;
        const width = context.contentwidth, height = context.contentheight;
        root.visible = nw > 0 || bw > 0 || (!watermarkOnly && geometry.length > 11);
        const info = place(0, nx, ny, nw, nh, width, height, radius, markOpacity);
        const brand = place(2, bx, by, bw, bh, width, height, radius, markOpacity);
        let mask = (info ? 1 : 0) + (brand ? 4 : 0);
        for (let i = 0; i < 9; i++) {
            const offset = 11 + i * 5;
            const cardWidth = !watermarkOnly && geometry.length > offset ? geometry[offset + 2] : 0;
            if (place(9 + i, geometry[offset], geometry[offset + 1], cardWidth,
                geometry[offset + 3] || 0, width, height, geometry[offset + 4], clipAlphas[i])) mask += 512 << i;
        }
        return mask;
    },
    hide: function() {
        if (root && root.IsValid()) root.visible = false;
    },
    release: function() {
        if (root && root.IsValid()) {
            root.visible = false;
            root.DeleteAsync(0);
        }
        slots = [];
        root = blurLayer = null;
    }
};
]=]

        function backdrop.hide()
            if not active then return end
            visible_mask = 0
            dirty = true
            active = false
            for _, state in pairs(panels) do
                if state.panel then
                    pcall(function() state.panel.hide() end)
                end
                state.mask = 0
            end
        end

        function backdrop.release()
            for _, state in pairs(panels) do
                if state.panel then
                    pcall(function() state.panel.release() end)
                end
            end
            panels = {}
            dirty = true
            visible_mask = 0
            active = false
        end

        local function ensure_panel(ctx, now)
            local state = panels[ctx]
            if not state then
                state = { retry_at = 0, mask = 0 }
                panels[ctx] = state
            end
            if state.panel or now < state.retry_at then
                return state
            end
            local ok, res = pcall(function()
                return panorama.loadstring(js_source, ctx)()
            end)
            state.panel = ok and res or nil
            state.retry_at = state.panel and 0 or (now + 1)
            return state
        end

        function backdrop.position(sw, sh, info_x, info_y, info_w, info_h, radius, brand_x, brand_y, brand_w, brand_h, event_layout, wm_alpha)
            if not capable then
                return false, false, 0
            end
            local row_count = event_layout and min(9, #event_layout.rows) or 0
            if info_w == 0 and brand_w == 0 and row_count == 0 then
                backdrop.hide()
                return false, false, 0
            end
            local geom_changed = not geometry or #geometry ~= 11 + row_count * 5
                or geometry[1] ~= sw or geometry[2] ~= sh
                or geometry[3] ~= info_x or geometry[4] ~= info_y or geometry[5] ~= info_w or geometry[6] ~= info_h
                or geometry[7] ~= radius
                or geometry[8] ~= brand_x or geometry[9] ~= brand_y or geometry[10] ~= brand_w or geometry[11] ~= brand_h
            if not geom_changed then
                for i = 1, row_count do
                    local row = event_layout.rows[i]
                    local base = 11 + (i - 1) * 5
                    if geometry[base + 1] ~= event_layout.x + row.dx
                        or geometry[base + 2] ~= event_layout.y + row.dy
                        or geometry[base + 3] ~= row.width
                        or geometry[base + 4] ~= row.height
                        or geometry[base + 5] ~= row.radius then
                        geom_changed = true
                        break
                    end
                end
            end
            if geom_changed then
                geometry = { sw, sh, info_x, info_y, info_w, info_h, radius, brand_x, brand_y, brand_w, brand_h }
                for i = 1, row_count do
                    local row = event_layout.rows[i]
                    geometry[#geometry + 1] = event_layout.x + row.dx
                    geometry[#geometry + 1] = event_layout.y + row.dy
                    geometry[#geometry + 1] = row.width
                    geometry[#geometry + 1] = row.height
                    geometry[#geometry + 1] = row.radius
                end
                geometry_json = nil
                dirty = true
            end

            local next_mark_opacity = wm_alpha or 255
            if next_mark_opacity ~= mark_opacity then
                mark_opacity = next_mark_opacity
                dirty = true
            end

            local rows_changed = #row_opacities ~= row_count
            for i = 1, row_count do
                local op = floor(255 * (event_layout.rows[i].amount or 1) + 0.5)
                if row_opacities[i] ~= op then
                    rows_changed = true
                    row_opacities[i] = op
                end
            end
            for i = #row_opacities, row_count + 1, -1 do
                row_opacities[i] = nil
            end
            if rows_changed then
                row_opacities_json = "[" .. concat(row_opacities, ",") .. "]"
                dirty = true
            end

            active = true
            local info_vis = info_w > 0 and info_h > 0 and (visible_mask % 2 == 1)
            local brand_vis = brand_w > 0 and brand_h > 0 and (visible_mask % 8 >= 4)
            local rows_mask = row_count > 0 and floor(visible_mask / 512) or 0
            return info_vis, brand_vis, rows_mask
        end

        function backdrop.update(now)
            if not active or not capable or not geometry then return end
            local map = globals.mapname()
            local in_map = type(map) == "string" and map ~= ""
            if not in_map then map = "" end
            if map ~= last_map then
                backdrop.release()
                next_refresh = 0
                last_map = map
                active = true
            end
            local target_ctx = in_map and "CSGOHud" or "CSGOMainMenu"
            local has_wm = (geometry[5] > 0 and geometry[6] > 0) or (geometry[10] > 0 and geometry[11] > 0)
            if not has_wm and not dirty and now < next_refresh then
                return
            end
            if not geometry_json then
                geometry_json = "[" .. concat(geometry, ",") .. "]"
            end
            local combined_mask = 0
            for _, ctx in ipairs(contexts) do
                local state = panels[ctx]
                if ctx ~= target_ctx and not has_wm then
                    if state and state.panel and state.mask ~= 0 then
                        pcall(function() state.panel.hide() end)
                        state.mask = 0
                    end
                else
                    state = ensure_panel(ctx, now)
                    if state.panel and state.retry_at <= now then
                        local ok, mask = pcall(function()
                            return state.panel.render(geometry_json, ctx ~= target_ctx, mark_opacity, row_opacities_json)
                        end)
                        if ok and type(mask) == "number" and mask >= 0 and mask <= 262143 then
                            state.mask = mask
                        else
                            state.retry_at = now + 0.12
                            state.mask = 0
                        end
                    end
                    combined_mask = bit.bor(combined_mask, state.mask)
                end
            end
            local n_rows = (#geometry - 11) / 5
            next_refresh = now + (floor(combined_mask / 512) ~= (2 ^ n_rows - 1) and 0.12 or 1)
            dirty = false
            visible_mask = combined_mask
        end

        backdrop.capable = capable
    end
    amnesia_ui.backdrop = backdrop

    function amnesia_ui.shutdown()
        backdrop.release()
        icon_cache = {}
        rounded_cache = {}
        steam_avatar_cache = {}
    end
end

aimbot_screen_logs = { } do
    local floor, max, min, abs = math.floor, math.max, math.min, math.abs
    local concat, insert, remove = table.concat, table.insert, table.remove

    local entries = {}
    local preview_cache = {}
    local preview_rows = {}
    local icon_size_cache = {}
    local last_icon_scale = nil
    local bot_avatar_cache = {}
    local images_lib = nil
    local layout_buf = { rows = {} }
    local row_pool = {}
    local preview_amount = 0
    local last_paint_time = nil
    local max_entries = 6
    local lifetime = 3.8

    local event_order = { "Hit", "Miss", "Hurt", "Purchase", "Evade", "Presets", "Anti-bruteforce" }
    local event_icons = {
        Hit = "bullseye",
        Miss = "circle-exclamation",
        Hurt = "droplet",
        Purchase = "cart-shopping",
        Evade = "shield-halved",
        Presets = "folder-open",
        ["Anti-bruteforce"] = "shuffle",
    }
    local bot_avatar_paths = {
        [0] = "hud/teamcounter/teamcounter_botavatar.png",
        [2] = "icons/scoreboard/avatar-terrorist.png",
        [3] = "icons/scoreboard/avatar-ct.png",
    }

    local function screen_enabled()
        return menu.misc.ragebot.aimbot_logs.enabled:get()
            and menu.misc.ragebot.aimbot_logs.input:get("Screen")
    end

    local function console_enabled()
        return menu.misc.ragebot.aimbot_logs.enabled:get()
            and menu.misc.ragebot.aimbot_logs.input:get("Console")
    end

    local function event_enabled(kind)
        return menu.misc.ragebot.aimbot_logs.enabled:get()
            and menu.misc.ragebot.aimbot_logs.events:get(kind)
    end

    local function accent_color()
        local r, g, b = helps.get_accent_rgb()
        return r or 226, g or 160, b or 190
    end

    local function sanitize_name(player)
        local ok, name = pcall(entity.get_player_name, player)
        if not ok or type(name) ~= "string" or #name > 128 then
            return "Player"
        end
        name = name:gsub("%c", " "):match("^%s*(.-)%s*$") or ""
        if name == "" then return "Player" end

        local count, cutoff = 0, nil
        for pos in name:gmatch("()[%z\001-\127\194-\244][\128-\191]*") do
            count = count + 1
            if count == 16 then
                cutoff = pos - 1
            elseif count > 16 then
                return name:sub(1, cutoff) .. "..."
            end
        end
        return name
    end

    local function log_to_console(parts)
        if not console_enabled() or type(client.color_log) ~= "function" then return end
        local ar, ag, ab = accent_color()
        client.color_log(ar, ag, ab, script_info.name:lower() .. "\0")
        client.color_log(145, 145, 155, " \194\183 \0")
        local n = #parts
        while n > 1 and parts[n] == "" do
            n = n - 1
        end
        for i = 1, n do
            local entry = tostring(parts[i])
            if entry ~= "" then
                local suffix = i < n and "\0" or ""
                if i % 2 == 0 then
                    client.color_log(ar, ag, ab, entry .. suffix)
                else
                    client.color_log(215, 215, 222, entry .. suffix)
                end
            end
        end
    end

    local function get_bot_avatar(team_key)
        if images_lib == nil then
            local ok, mod = pcall(require, "gamesense/images")
            images_lib = ok and type(mod) == "table" and type(mod.get_panorama_image) == "function" and mod or false
        end
        if not images_lib then return nil end
        local path = bot_avatar_paths[team_key] or bot_avatar_paths[0]
        if bot_avatar_cache[path] == nil then
            bot_avatar_cache[path] = false
            local ok, img = pcall(images_lib.get_panorama_image, path)
            if ok and type(img) == "table" and type(img.contents) == "string"
                and #img.contents <= 16384 and img.contents:sub(1, 8) == "\137PNG\013\010\026\010" then
                local w, h = tonumber(img.width), tonumber(img.height)
                if w and h and w >= 8 and w <= 64 and w == h then
                    local loaded, tex = pcall(renderer.load_png, img.contents, w, h)
                    tex = loaded and tonumber(tex) or nil
                    if tex and tex > 0 then
                        bot_avatar_cache[path] = tex
                    end
                end
            end
        end
        return bot_avatar_cache[path] or nil
    end

    function aimbot_screen_logs.add(kind, parts, player)
        if not event_enabled(kind) then return end
        local show_screen = screen_enabled()
        local show_console = console_enabled()
        if not show_screen and not show_console then return end

        local text = concat(parts)
        if text == "" then return end

        local now = globals.realtime()
        local top = entries[1]
        if top and top.kind == kind and top.text == text and top.player == player
            and top.at <= now and (now - top.at) < 0.22 then
            return
        end

        local steam_id, bot_team = nil, nil
        if player and type(entity.get_steam64) == "function" then
            local ok, raw_id = pcall(entity.get_steam64, player)
            if ok then
                steam_id = amnesia_ui.normalize_steam_id(raw_id)
                if not steam_id then
                    local is_bot = tonumber(raw_id) == 0 or (type(parts[2]) == "string" and parts[2]:match("^BOT ") ~= nil)
                    if is_bot then
                        bot_team = 0
                        if type(entity.get_prop) == "function" then
                            local tok, team = pcall(entity.get_prop, player, "m_iTeamNum")
                            if tok and bot_avatar_paths[team] then
                                bot_team = team
                            end
                        end
                    end
                end
            end
        end

        if show_screen then
            insert(entries, 1, {
                kind = kind,
                text = text,
                parts = parts,
                player = player,
                steam_id = steam_id,
                bot_team = bot_team,
                at = now,
                next_avatar = now,
            })
            if #entries > max_entries then
                remove(entries)
            end
        end
        if show_console then
            log_to_console(parts)
        end
    end

    function aimbot_screen_logs.antibrute(shooter)
        if not event_enabled("Anti-bruteforce") then return end
        if not shooter then
            aimbot_screen_logs.add("Anti-bruteforce", { "Anti-aim ", "reset", " (timeout)" })
        else
            aimbot_screen_logs.add("Anti-bruteforce", {
                "Switched anti-aim after ", sanitize_name(shooter), "'s miss"
            }, shooter)
        end
    end

    aimbot_screen_logs.player_name = sanitize_name
    aimbot_screen_logs.is_enabled = function(kind)
        return event_enabled(kind) and (screen_enabled() or console_enabled())
    end
    aimbot_screen_logs.blur_enabled = function()
        return menu.misc.ragebot.aimbot_logs.blur:get() == true
    end
    aimbot_screen_logs.get_avatar_texture = function(player)
        if not player or type(entity.get_steam64) ~= "function" then return nil end
        local ok, val = pcall(entity.get_steam64, player)
        if not ok or val == nil then return nil end
        return amnesia_ui.get_steam_avatar_texture(val, globals.realtime())
    end
    aimbot_screen_logs.reset = function()
        entries = {}
        preview_amount = 0
    end

    local function format_preview_entry(kind, slot)
        if not kind then return nil end
        local key = kind .. slot
        if not preview_cache[key] then
            local who = slot == 1 and "svnhvh" or "BOT Allen"
            local parts
            if kind == "Hit" then
                if slot == 2 then
                    parts = { "Hit ", who, " in ", "chest", " for ", "48", " dmg (", "52", " hp, hc: ", "82%", ", bt: ", "3t", ", mismatched: ", "head/92", ")" }
                else
                    parts = { "Hit ", who, " in ", "head", " for ", "98", " dmg (", "2", " hp, hc: ", "86%", ", bt: ", "4t", ")" }
                end
            elseif kind == "Miss" then
                parts = { "Missed ", who, " due to ", "spread", " (", "head", ", dmg: ", "92", ", hc: ", "74%", ", bt: ", "3t", ")" }
            elseif kind == "Hurt" then
                parts = { "Hurt by ", who, " for ", "26", " damage (", "74", " remaining)" }
            elseif kind == "Purchase" then
                parts = { "", who, " bought ", slot == 1 and "awp" or "ak47" }
            elseif kind == "Evade" then
                parts = { "Evaded ", who, "'s shot" }
            elseif kind == "Anti-bruteforce" then
                parts = { "Switched anti-aim after ", who, "'s miss" }
            else
                parts = { slot == 1 and "Loaded " or "Saved ", slot == 1 and "Main" or "Practice" }
            end
            local rec = {
                kind = kind,
                parts = parts,
                text = concat(parts),
                next_avatar = 0,
            }
            if kind ~= "Presets" then
                rec.player = true
                if slot == 1 then
                    rec.steam_id = "76561199485957581"
                else
                    rec.bot_team = 3
                end
            end
            preview_cache[key] = rec
        end
        return preview_cache[key]
    end

    local function sync_preview_and_entries()
        local k1, k2 = nil, nil
        for _, kind in ipairs(event_order) do
            if event_enabled(kind) then
                if k1 then
                    k2 = kind
                    break
                end
                k1 = kind
            end
        end
        preview_rows[1] = format_preview_entry(k1, 1)
        preview_rows[2] = format_preview_entry(k2 or k1, 2)
        for i = #entries, 1, -1 do
            if not event_enabled(entries[i].kind) then
                remove(entries, i)
            end
        end
    end

    local function wrap_event_text(parts, full_text, max_width, avatar_width, avatar_height)
        local has_avatar = avatar_width > 0 and (#parts[1] + 1) or false
        local avatar_end = has_avatar and (has_avatar + #parts[2] - 1) or nil
        local keep_name_with_avatar = has_avatar and ((renderer.measure_text("d", parts[2]) + avatar_width) <= max_width)
        local function outside_name_span(pos)
            return not keep_name_with_avatar or pos <= has_avatar or pos > avatar_end
        end

        local function build_line(first, last, continued, hide_avatar)
            local line = { runs = {}, width = 0, height = 0 }
            local function append_run(txt, accent)
                local w, h = renderer.measure_text("d", txt)
                line.runs[#line.runs + 1] = { value = txt, x = line.width, height = h, accent = accent }
                line.width = line.width + w
                line.height = max(line.height, h)
            end
            if continued then
                append_run("\226\128\166 ", false)
            end
            local start_pos = full_text:find("%S", first) or (last + 1)
            while start_pos <= last do
                if not full_text:sub(last, last):match("%s") then break end
                last = last - 1
            end
            local cursor = 1
            for idx, part in ipairs(parts) do
                local seg_start = max(start_pos, cursor)
                local seg_end = min(last, cursor + #part - 1)
                if seg_start <= seg_end then
                    if idx == 2 and has_avatar and not hide_avatar then
                        line.runs[#line.runs + 1] = { x = line.width, avatar = true }
                        line.width = line.width + avatar_width
                        line.height = max(line.height, avatar_height)
                        line.has_avatar = true
                    end
                    append_run(full_text:sub(seg_start, seg_end), idx % 2 == 0)
                end
                cursor = cursor + #part
                if cursor > last then break end
            end
            return line
        end

        local single = build_line(1, #full_text)
        if single.width <= max_width then
            return { single }, single.width
        end

        local best_line1, split_pos = nil, nil
        for ws_start, ws_after in full_text:gmatch("()%s+()") do
            if outside_name_span(ws_after) then
                local cand = build_line(1, ws_start - 1)
                if cand.width > max_width then break end
                best_line1 = cand
                split_pos = ws_after
            end
        end
        if best_line1 then
            local line2 = build_line(split_pos, #full_text, false, best_line1.has_avatar)
            if line2.width <= max_width then
                return { best_line1, line2 }, max(best_line1.width, line2.width)
            end
        end

        local char_starts = { 1 }
        for next_pos in full_text:gmatch("[%z\001-\127\194-\244][\128-\191]*()") do
            char_starts[#char_starts + 1] = next_pos
        end
        local best_idx, line1 = nil, nil
        for i = 2, #char_starts do
            local cand = build_line(1, char_starts[i] - 1)
            if cand.width > max_width then break end
            best_idx = i
            line1 = cand
        end
        if not line1 then return nil end
        local line2 = build_line(char_starts[best_idx], #full_text, false, line1.has_avatar)
        if line2.width <= max_width then
            return { line1, line2 }, max(line1.width, line2.width)
        end
        for i = best_idx + 1, #char_starts do
            local trimmed = build_line(char_starts[i], #full_text, true, line1.has_avatar)
            if trimmed.width <= max_width then
                return { line1, trimmed }, max(line1.width, trimmed.width)
            end
        end
        return nil
    end

    local function draw_avatar(item, layout_data, x, y, alpha, can_load)
        if (item.steam_id or item.bot_team) and not item.face then
            local now = layout_data.now
            if item.next_avatar <= now and can_load then
                if item.steam_id then
                    item.face = amnesia_ui.get_steam_avatar_texture(item.steam_id, now)
                else
                    item.face = get_bot_avatar(item.bot_team) or get_bot_avatar(0)
                end
                can_load = false
                item.next_avatar = now + 2
            end
        end
        local size = layout_data.avatar
        if item.face then
            renderer.texture(item.face, x, y, size, size, 255, 255, 255, alpha, "f")
        else
            local radius = size / 2
            renderer.circle(x + radius, y + radius, 112, 112, 112, floor(alpha * 0.28), radius, 0, 1)
            if icon_size_cache.user == nil then
                icon_size_cache.user = amnesia_ui.icon_texture("user", max(5, layout_data.icon_size - 2)) or false
            end
            local user_icon = icon_size_cache.user
            if user_icon then
                renderer.texture(
                    user_icon.id,
                    x + floor((size - user_icon.width) / 2),
                    y + floor((size - user_icon.height) / 2),
                    user_icon.width, user_icon.height, 166, 166, 166, alpha, "f"
                )
            end
        end
        return can_load
    end

    function aimbot_screen_logs.layout(now, dpi_scale, menu_open, sw, sh)
        if not screen_enabled() then
            entries = {}
            preview_amount = 0
            last_paint_time = nil
            return nil
        end
        sync_preview_and_entries()
        local dt = max(0, min(0.1, last_paint_time and (now - last_paint_time) or (1 / 60)))
        last_paint_time = now

        for i = #entries, 1, -1 do
            local age = now - entries[i].at
            if age < 0 or age >= lifetime then
                remove(entries, i)
            end
        end

        if #entries > 0 or not preview_rows[1] then
            preview_amount = 0
        elseif menu_open then
            preview_amount = min(1, preview_amount + dt * 5)
        else
            preview_amount = max(0, preview_amount - dt * 5)
        end

        local is_preview = preview_amount > 0
        local list = is_preview and preview_rows or entries
        if #list == 0 then return nil end

        local scale = max(0.8, min(1.35, (dpi_scale or 1) * sh / 1080))
        local function px(v) return floor(v * scale + 0.5) end
        local min_row_h = px(20)
        local radius = px(6)
        local pad = px(7)
        local gap = px(4)
        local avatar_size = px(12)
        local icon_size = px(9)
        if last_icon_scale ~= scale then
            icon_size_cache = {}
            last_icon_scale = scale
        end

        local avatars_on = menu.misc.ragebot.aimbot_logs.avatars:get()
        local y_cursor, row_count, max_w, max_h = 0, 0, 0, 0
        for _, item in ipairs(list) do
            local age = now - (item.at or now)
            local amt = amnesia_ui.smoothstep(
                is_preview and preview_amount or min(1, age / 0.18, (lifetime - age) / 0.32)
            )
            if amt > 0 then
                local icon_name = event_icons[item.kind]
                if icon_size_cache[icon_name] == nil then
                    icon_size_cache[icon_name] = amnesia_ui.icon_texture(icon_name, icon_size) or false
                end
                local icon = icon_size_cache[icon_name]
                local show_av = avatars_on and item.player ~= nil
                local icon_span = icon and (icon.width + gap) or 0
                local av_span = show_av and (avatar_size + gap) or 0
                local chrome_w = 2 * pad + icon_span + px(2)
                local line_limit = sw - 2 * px(8) - chrome_w
                if line_limit >= px(24) then
                    if item.line_limit ~= line_limit or item.avatar_width ~= av_span or item.avatar_size ~= avatar_size then
                        local lines, line_w = wrap_event_text(item.parts, item.text, line_limit, av_span, avatar_size)
                        item.lines = lines
                        item.line_width = line_w
                        item.line_limit = line_limit
                        item.avatar_width = av_span
                        item.avatar_size = avatar_size
                    end
                    if item.lines then
                        local text_h = item.lines[1].height
                        if item.lines[2] then
                            text_h = text_h + px(1) + item.lines[2].height
                        end
                        local row_h = max(min_row_h, text_h + 2 * px(3))
                        local row_w = chrome_w + item.line_width
                        local dy = floor(y_cursor + (1 - amt) * px(6) + 0.5)
                        if dy + row_h > sh then break end
                        row_count = row_count + 1
                        local row = row_pool[row_count] or {}
                        row_pool[row_count] = row
                        layout_buf.rows[row_count] = row
                        row.amount = amt
                        row.radius = radius
                        row.dy = dy
                        row.height = row_h
                        row.width = row_w
                        row.text_height = text_h
                        row.icon_width = icon_span
                        row.icon = icon
                        row.item = item
                        max_w = max(max_w, row_w)
                        max_h = max(max_h, dy + row_h)
                        y_cursor = y_cursor + (row_h + px(4)) * amt
                    end
                end
            end
        end
        if row_count == 0 then return nil end
        for i = #layout_buf.rows, row_count + 1, -1 do
            layout_buf.rows[i] = nil
        end
        for _, row in ipairs(layout_buf.rows) do
            row.dx = floor((max_w - row.width) / 2)
        end
        layout_buf.x = floor((sw - max_w) / 2)
        layout_buf.y = max(0, min(floor(sh * 0.62), sh - max_h))
        layout_buf.width = max_w
        layout_buf.height = max_h
        layout_buf.line_gap = px(1)
        layout_buf.icon_size = icon_size
        layout_buf.avatar = avatar_size
        layout_buf.pad = pad
        layout_buf.preview = is_preview
        layout_buf.dt = dt
        layout_buf.now = now
        return layout_buf
    end

    function aimbot_screen_logs.place(now, dpi_scale, menu_open, sw, sh, margin)
        local bounds = aimbot_screen_logs.layout(now, dpi_scale, menu_open, sw, sh)
        if not bounds then return nil end
        if menu_open then
            local mx, my = ui.menu_position()
            local mw, mh = ui.menu_size()
            if mx and my and mw and mh then
                local mr, mb = mx + mw, my + mh
                local m = margin or 12
                if bounds.x < mr and mx < bounds.x + bounds.width
                    and bounds.y < mb and my < bounds.y + bounds.height then
                    if mb + m + bounds.height <= sh - m then
                        bounds.y = mb + m
                    elseif m <= my - m - bounds.height then
                        bounds.y = my - m - bounds.height
                    elseif mr + m + bounds.width <= sw - m then
                        bounds.x = mr + m
                    elseif m <= mx - m - bounds.width then
                        bounds.x = mx - m - bounds.width
                    end
                end
            end
        end
        return bounds
    end

    function aimbot_screen_logs.draw(bounds, blur_mask)
        if not bounds then return end
        local ar, ag, ab = accent_color()
        local can_load_avatar = true
        local pad = bounds.pad
        local blend_step = min(1, bounds.dt * 12)
        for idx, row in ipairs(bounds.rows) do
            local item = row.item
            local icon = row.icon
            local rx = bounds.x + row.dx
            local ry = bounds.y + row.dy
            local rw = row.width
            local rh = row.height
            local amt = row.amount
            local alpha = floor(255 * amt + 0.5)
            local blurred = (bit.band(blur_mask or 0, bit.lshift(1, idx - 1)) ~= 0) and 1 or 0
            item.blur_blend = (item.blur_blend or 0) * (1 - blend_step) + blurred * blend_step
            amnesia_ui.draw_rounded_rect(rx, ry, rw, rh, row.radius, floor((210 - 77 * item.blur_blend) * amt + 0.5))

            local cx = rx + pad
            if icon then
                renderer.texture(icon.id, cx, ry + floor((rh - icon.height) / 2), icon.width, icon.height, ar, ag, ab, alpha, "f")
                cx = cx + row.icon_width
            end
            local ty = ry + floor((rh - row.text_height) / 2)
            for _, line in ipairs(item.lines) do
                for _, run in ipairs(line.runs) do
                    if run.avatar then
                        local ay = ty + floor((line.height - bounds.avatar) / 2)
                        can_load_avatar = draw_avatar(item, bounds, cx + run.x, ay, alpha, can_load_avatar)
                    else
                        local r, g, b = 225, 225, 225
                        if run.accent then r, g, b = ar, ag, ab end
                        local text_y = ty + floor((line.height - run.height) / 2)
                        renderer.text(cx + run.x, text_y, r, g, b, alpha, "d", 0, run.value)
                    end
                end
                ty = ty + line.height + bounds.line_gap
            end
        end
    end

    function aimbot_screen_logs.shutdown()
        entries = {}
        preview_cache = {}
        preview_rows = {}
        icon_size_cache = {}
        bot_avatar_cache = {}
        preview_amount = 0
        last_paint_time = nil
        last_icon_scale = nil
    end
end
--------------------------------------------------------------------------
--                            RAGEBOT TWEAKS                            --
--------------------------------------------------------------------------

local event_logger_evades = { } do
    local hurt_tick = { }
    local last_impact = { }
    local pending = { }
    local epoch = 0

    local function evade_tracking_active()
        return menu.antiaim.helpers.other.antibrute:get()
            or aimbot_screen_logs.is_enabled("Evade")
    end

    function event_logger_evades.reset()
        epoch = epoch + 1
        hurt_tick = { }
        last_impact = { }
        pending = { }
    end

    function event_logger_evades.player_hurt(event)
        if not evade_tracking_active() or type(event) ~= "table"
            or type(event.userid) ~= "number" or type(event.attacker) ~= "number" then
            return
        end
        local local_player = entity.get_local_player()
        if type(local_player) ~= "number" or local_player < 1 then return end
        local victim = client.userid_to_entindex(event.userid)
        local shooter = client.userid_to_entindex(event.attacker)
        if victim ~= local_player or type(shooter) ~= "number" or shooter <= 0 or shooter == local_player then
            return
        end
        local tick = globals.tickcount()
        if type(tick) ~= "number" then return end
        hurt_tick[shooter] = tick
        local by_tick = pending[shooter]
        if not by_tick then return end
        for shot_tick = tick - 1, tick + 1 do
            if by_tick[shot_tick] then
                by_tick[shot_tick].hurt = true
            end
        end
    end

    local function is_shot_near_local_eye(impact, shooter)
        if type(impact.x) ~= "number" or type(impact.y) ~= "number" or type(impact.z) ~= "number" then
            return false
        end
        local ex, ey, ez = client.eye_position()
        local sx, sy, sz = entity.get_origin(shooter)
        local vx, vy, vz = entity.get_prop(shooter, "m_vecViewOffset")
        if not ex or not ey or not ez or not sx or not sy or not sz or not vx or not vy or not vz then
            return false
        end
        local ox, oy, oz = sx + vx, sy + vy, sz + vz
        local dx, dy, dz = impact.x - ox, impact.y - oy, impact.z - oz
        local len_sq = dx * dx + dy * dy + dz * dz
        if len_sq <= 0 then return false end
        local rx, ry, rz = ex - ox, ey - oy, ez - oz
        local proj = (rx * dx + ry * dy + rz * dz) / len_sq
        if proj <= 0 then return false end
        local t = math.min(1, proj)
        local nx, ny, nz = rx - dx * t, ry - dy * t, rz - dz * t
        return (nx * nx + ny * ny + nz * nz) < 8100
    end

    function event_logger_evades.bullet_impact(event)
        if not evade_tracking_active() or type(event) ~= "table" or type(event.userid) ~= "number" then
            return
        end
        local local_player = entity.get_local_player()
        local shooter = client.userid_to_entindex(event.userid)
        if not local_player or not entity.is_alive(local_player)
            or type(shooter) ~= "number" or shooter < 1 or shooter == local_player
            or not entity.is_enemy(shooter) or entity.is_dormant(shooter) then
            return
        end
        local tick = globals.tickcount()
        local tick_interval = globals.tickinterval()
        if type(tick) ~= "number" or type(tick_interval) ~= "number"
            or tick_interval <= 0 or tick_interval > 1
            or last_impact[shooter] == tick or not is_shot_near_local_eye(event, shooter) then
            return
        end
        last_impact[shooter] = tick
        local last_hurt = hurt_tick[shooter]
        if last_hurt and math.abs(last_hurt - tick) <= 1 then return end

        local by_tick = pending[shooter] or { }
        local record = { }
        by_tick[tick] = record
        pending[shooter] = by_tick

        local saved_epoch = epoch
        local userid = event.userid
        local ok = pcall(client.delay_call, tick_interval, function()
            by_tick[tick] = nil
            if saved_epoch ~= epoch or not evade_tracking_active()
                or entity.get_local_player() ~= local_player
                or not entity.is_alive(local_player)
                or record.hurt
                or client.userid_to_entindex(userid) ~= shooter then
                return
            end
            builder.on_antibrute_evade(shooter)
            if aimbot_screen_logs.is_enabled("Evade") then
                aimbot_screen_logs.add("Evade", {
                    "Evaded ", aimbot_screen_logs.player_name(shooter), "'s shot"
                }, shooter)
            end
        end)
        if not ok then
            by_tick[tick] = nil
        end
    end
end

local ragebot = { } do

    aim_logs = {}
    local function aimbot_log_event_enabled(kind)
        return menu.misc.ragebot.aimbot_logs.enabled:get()
            and menu.misc.ragebot.aimbot_logs.events:get(kind)
    end

    local screen_hitgroup_names = {
        [1] = "head", [2] = "chest", [3] = "stomach", [4] = "left arm",
        [5] = "right arm", [6] = "left leg", [7] = "right leg", [8] = "neck"
    }

    local ragebot_shots = {}
    local ragebot_pending_target = {}
    local ragebot_pending_hurt = {}
    local non_bullet_weapons = {
        hegrenade = true,
        inferno = true,
        molotov = true,
        incgrenade = true,
        knife = true,
        bayonet = true,
        taser = true,
        flashbang = true,
        smokegrenade = true,
        decoy = true,
    }

    local function clear_pending_target_if_unused(target)
        if not target then return end
        for _, rec in pairs(ragebot_shots) do
            if rec.target == target then
                return
            end
        end
        ragebot_pending_target[target] = nil
    end

    ragebot.reset_shot_logs = function()
        ragebot_shots = {}
        ragebot_pending_target = {}
        ragebot_pending_hurt = {}
    end

    ragebot.aim_fire = function(e)
        if type(e) ~= "table" or type(e.id) ~= "number" or type(e.target) ~= "number" then
            return
        end
        local now = globals.realtime()
        local count = 0
        for id, rec in pairs(ragebot_shots) do
            if (now - rec.at) > 5.0 then
                ragebot_shots[id] = nil
            else
                count = count + 1
            end
        end
        if count > 64 then
            ragebot_shots = {}
            ragebot_pending_target = {}
        end

        local bt = 0
        if type(e.tick) == "number" then
            bt = math.max(0, math.floor((globals.tickcount() - e.tick) + 0.5))
        end

        ragebot_shots[e.id] = {
            target = e.target,
            damage = math.max(0, math.floor((tonumber(e.damage) or 0) + 0.5)),
            hit_chance = math.max(0, math.min(100, math.floor((tonumber(e.hit_chance) or 0) + 0.5))),
            backtrack = bt,
            hitgroup = e.hitgroup,
            at = now,
        }
        ragebot_pending_target[e.target] = now
    end

    ragebot.aim_hit = function(e)
        if type(e) ~= "table" or type(e.target) ~= "number" or e.target < 1 then
            return
        end

        local shot = type(e.id) == "number" and ragebot_shots[e.id] or nil
        if type(e.id) == "number" then
            ragebot_shots[e.id] = nil
        end
        clear_pending_target_if_unused(e.target)

        local hurt = ragebot_pending_hurt[e.target]
        ragebot_pending_hurt[e.target] = nil
        if hurt and (globals.realtime() - hurt.at) > 0.25 then
            hurt = nil
        end

        if not aimbot_log_event_enabled("Hit") then
            return
        end

        local target_name = aimbot_screen_logs.player_name(e.target)
        local hitgroup = screen_hitgroup_names[e.hitgroup] or (hurt and screen_hitgroup_names[hurt.hitgroup]) or "body"
        local dmg = math.max(0, math.floor((tonumber(e.damage) or (hurt and hurt.dmg) or (shot and shot.damage) or 0) + 0.5))
        local remaining = hurt and hurt.health or math.max(0, tonumber(entity.get_prop(e.target, "m_iHealth")) or 0)
        local hc = math.max(0, math.min(100, math.floor((tonumber(e.hit_chance) or (shot and shot.hit_chance) or 0) + 0.5)))
        local bt = shot and shot.backtrack or 0

        local parts = {
            "Hit ", target_name, " in ", hitgroup,
            " for ", tostring(dmg),
            " dmg (", tostring(remaining),
            " hp, hc: ", tostring(hc) .. "%",
            ", bt: ", tostring(bt) .. "t",
        }

        if shot then
            local hg_mismatch = shot.hitgroup ~= nil and e.hitgroup ~= nil and shot.hitgroup ~= e.hitgroup
            local dmg_mismatch = shot.damage ~= nil and shot.damage ~= dmg
            if hg_mismatch or dmg_mismatch then
                local pred_hg = screen_hitgroup_names[shot.hitgroup] or "body"
                local mm_text
                if hg_mismatch and dmg_mismatch then
                    mm_text = pred_hg .. "/" .. tostring(shot.damage)
                elseif hg_mismatch then
                    mm_text = pred_hg
                else
                    mm_text = tostring(shot.damage) .. " dmg"
                end
                parts[#parts + 1] = ", mismatched: "
                parts[#parts + 1] = mm_text
            end
        end
        parts[#parts + 1] = ")"

        aimbot_screen_logs.add("Hit", parts, e.target)
    end

    ragebot.aim_miss = function(e)
        if type(e) ~= "table" or type(e.target) ~= "number" or e.target < 1 then
            return
        end

        local shot = type(e.id) == "number" and ragebot_shots[e.id] or nil
        if type(e.id) == "number" then
            ragebot_shots[e.id] = nil
        end
        clear_pending_target_if_unused(e.target)

        if not aimbot_log_event_enabled("Miss") then
            return
        end

        local reason = type(e.reason) == "string" and #e.reason <= 32
            and e.reason:gsub("%c", " ") or "unknown"
        if reason == "" or reason == "?" then reason = "unknown" end
        local target_name = aimbot_screen_logs.player_name(e.target)
        local hitgroup = screen_hitgroup_names[e.hitgroup] or (shot and screen_hitgroup_names[shot.hitgroup]) or "body"
        local hit_chance = math.max(0, math.min(100, math.floor((tonumber(e.hit_chance) or (shot and shot.hit_chance) or 0) + 0.5)))
        local pred_dmg = shot and shot.damage or 0
        local bt = shot and shot.backtrack or 0

        aimbot_screen_logs.add("Miss", {
            "Missed ", target_name, " due to ", reason, " (",
            hitgroup, ", dmg: ", tostring(pred_dmg),
            ", hc: ", tostring(hit_chance) .. "%",
            ", bt: ", tostring(bt) .. "t", ")"
        }, e.target)
    end

    ragebot.item_purchase = function(e)
        if not aimbot_screen_logs.is_enabled("Purchase")
            or type(e) ~= "table" or type(e.userid) ~= "number"
            or type(e.weapon) ~= "string" then
            return
        end

        local local_player = entity.get_local_player()
        local player = client.userid_to_entindex(e.userid)
        if type(local_player) ~= "number" or local_player < 1
            or not player or player < 1 or player == local_player then
            return
        end

        local weapon = e.weapon:gsub("^weapon_", ""):gsub("^item_", "")
        if weapon == "unknown" or #weapon > 32 or not weapon:match("^[%w_]+$") then return end
        aimbot_screen_logs.add("Purchase", {
            "", aimbot_screen_logs.player_name(player), " bought ", weapon
        }, player)
    end

    ragebot.player_hurt = function(e)
        if not menu.misc.ragebot.aimbot_logs.enabled:get()
            or type(e) ~= "table" or type(e.userid) ~= "number"
            or type(e.attacker) ~= "number" then
            return
        end

        local local_player = entity.get_local_player()
        if type(local_player) ~= "number" or local_player < 1 then return end

        local attacker = client.userid_to_entindex(e.attacker)
        local user_id = client.userid_to_entindex(e.userid)
        if user_id == local_player then
            if attacker and attacker > 0 and attacker ~= local_player then
                aimbot_screen_logs.add("Hurt", {
                    "Hurt by ", aimbot_screen_logs.player_name(attacker),
                    " for ", tostring(e.dmg_health or 0),
                    " dmg (", tostring(e.health or 0), " hp)"
                }, attacker)
            end
            return
        end

        if attacker ~= local_player or not user_id or user_id < 1 then
            return
        end

        local weapon = type(e.weapon) == "string" and e.weapon:gsub("^weapon_", ""):gsub("^item_", "") or ""
        local is_non_bullet = non_bullet_weapons[weapon] == true or weapon:find("knife", 1, true) ~= nil
        local now = globals.realtime()
        local pending_at = ragebot_pending_target[user_id]
        if not is_non_bullet and pending_at ~= nil and (now - pending_at) <= 0.45 then
            ragebot_pending_hurt[user_id] = {
                dmg = tonumber(e.dmg_health) or 0,
                health = math.max(0, tonumber(e.health) or 0),
                hitgroup = e.hitgroup,
                at = now,
            }
            return
        end

        local name = aimbot_screen_logs.player_name(user_id)
        local hitgroup = screen_hitgroup_names[e.hitgroup] or "body"
        aimbot_screen_logs.add("Hit", {
            "Hit ", name, " in ", hitgroup,
            " for ", tostring(e.dmg_health or 0),
            " dmg (", tostring(e.health or 0), " hp)"
        }, user_id)
    end

    local dt_disabled_aimbot = false
    ragebot.restore_aimbot = function()
        if dt_disabled_aimbot then
            ui.set(reference.rage.aimbot.enabled, true)
            dt_disabled_aimbot = false
        end
        if callback_reg then
            client.unset_event_callback('run_command', helps.check_charge)
            callback_reg = false
        end
    end

    ragebot.setup_command = function()
        if menu.misc.ragebot.doubletap_improve.enabled:get() then
            local dt_on = ui.get(reference.rage.aimbot.dt[1]) and ui.get(reference.rage.aimbot.dt[2])
            local hs_on = ui.get(reference.aa.other.hs[1]) and ui.get(reference.aa.other.hs[2])
            local lp = entity.get_local_player()
            if (not dt_on and not hs_on) or not lp or not entity.is_alive(lp) then
                ragebot.restore_aimbot()
            else
                if not callback_reg then
                    client.set_event_callback('run_command', helps.check_charge)
                    callback_reg = true
                end

                local threat = client.current_threat()
                local flags = entity.get_prop(lp, 'm_fFlags') or 1
                local esp_data = threat and entity.get_esp_data(threat) or nil
                local esp_flags = (type(esp_data) == "table" and type(esp_data.flags) == "number") and esp_data.flags or 0

                if dt_charged == false
                and threat
                and bit.band(flags, 1) == 0
                and bit.band(esp_flags, bit.lshift(1, 11)) == 2048 then
                    if not dt_disabled_aimbot then
                        ui.set(reference.rage.aimbot.enabled, false)
                        dt_disabled_aimbot = true
                    end
                elseif dt_disabled_aimbot then
                    ui.set(reference.rage.aimbot.enabled, true)
                    dt_disabled_aimbot = false
                end
            end
        elseif dt_disabled_aimbot or callback_reg then
            ragebot.restore_aimbot()
        end

        if menu.misc.ragebot.on_shot_fix.enabled:get() then
            ui.set(reference.aa.fakelag.enabled[1], not menu.antiaim.helpers.other.on_shot_aa.hotkey:get())
        end
    end
end

--------------------------------------------------------------------------
--                               VISUALS                                --
--------------------------------------------------------------------------

local visuals = { } do
    screen_x, screen_y = client.screen_size()
    screen_size = client.screen_size()
    screen_center =  screen_size * 0.5
    local watermark_alpha = 0
    local crosshair_indicator_alpha = 0
    local crosshair_item_alpha = {}
    local crosshair_pixel_desync = 0
    local crosshair_original_status_alpha = {}
    local crosshair_original_name_reveal = 0
    local crosshair_original_state_reveal = 0
    local crosshair_original_scope = 0
    local crosshair_original_stack_y = 0
    local crosshair_original_state_slot = {current = nil, previous = nil, progress = 1}
    local crosshair_kaomoji = {
    ":3", "^_^", ">_<", "uwu", "owo", ":)", ":D", "<3",
    ";w;", "xD", "._.", "-_-", "T_T", "QwQ", "OwO", "o_o",
    "O_O", ":P", ";3", ">:3", "^w^", "^-^", ">:)", ":>",
    "c:", ">:D", "D:", "x_x", "0_0", "e_e", "v_v", "n_n",
    "q_q", "u_u", "m_m", "=_=", "TnT", "selenic-yaw:3", ":'3", "8D",
    "B)", "._o", "o_O", "O_o", "<_<", ">_>", "^^", "^^;",
    ":]", ":[", ":-)", ":-D", ":-P", ":-3", "=3", "=w=",
    "uwu", "UwU", "OwO", "ovo", "uvu", "qwq", "TWT",
    "QAQ", "QQ", "XP", "XP", ">:(", ">:]", "._.?", 
    "(^_^)", "(o_o)", "(>_<)", "(^-^)", "(;_;)",
    "(T_T)", "(UwU)", "(OwO)", "(x_x)", "(._.)", "спаси и сохрани"
}
    local crosshair_kaomoji_index = 1
    client.set_event_callback("weapon_fire", function(event)
        local local_player = entity.get_local_player()
        if local_player and event and event.userid
        and client.userid_to_entindex(event.userid) == local_player then
            crosshair_kaomoji_index = math.random(1, #crosshair_kaomoji)
        end
    end)
    add_y = {0,0}
    space = 25

    -- bullet tracer
    impacts = {}
    last_impact_time = 0
    
    -- hitrate
    hitrate = {
        total_shots = 0,
        hits = 0,
        color = {
            default = {200, 200, 200, 255},
            bad = {194, 50, 21, 255},
            half = {194, 139, 21, 255},
            good = {143, 194, 21, 255}
        }
    }


    local manual_arrows_anim = {
        master = 0,
        left = 0,
        right = 0,
        up = 0,
        bar_left = 0,
        bar_right = 0,
    }

    local function draw_arrow_shape(style, dir, cx, cy, dist, sz, r, g, b, a)
        if a < 2 then return end
        local sh_a = math.floor(a * 0.45)
        if style == "Minimal" then
            local tex_sz = math.floor(sz * 2 + 0.5)
            local half = tex_sz * 0.5
            if dir == "left" then
                renderer.texture(arrow_left, cx - dist - half, cy - half, tex_sz, tex_sz, r, g, b, a)
            elseif dir == "right" then
                renderer.texture(arrow_right, cx + dist - half, cy - half, tex_sz, tex_sz, r, g, b, a)
            elseif dir == "up" then
                renderer.texture(arrow_up, cx - half, cy - dist - half, tex_sz, tex_sz, r, g, b, a)
            end
        elseif style == "Chevron" then
            local h = sz * 0.65
            local w = sz * 0.55
            if dir == "left" then
                local tx = cx - dist - w
                local bx = cx - dist
                renderer.line(bx, cy - h + 1, tx, cy + 1, 0, 0, 0, sh_a)
                renderer.line(bx, cy + h + 1, tx, cy + 1, 0, 0, 0, sh_a)
                renderer.line(bx, cy - h, tx, cy, r, g, b, a)
                renderer.line(bx, cy + h, tx, cy, r, g, b, a)
                renderer.line(bx + 1, cy - h, tx + 1, cy, r, g, b, a)
                renderer.line(bx + 1, cy + h, tx + 1, cy, r, g, b, a)
            elseif dir == "right" then
                local tx = cx + dist + w
                local bx = cx + dist
                renderer.line(bx, cy - h + 1, tx, cy + 1, 0, 0, 0, sh_a)
                renderer.line(bx, cy + h + 1, tx, cy + 1, 0, 0, 0, sh_a)
                renderer.line(bx, cy - h, tx, cy, r, g, b, a)
                renderer.line(bx, cy + h, tx, cy, r, g, b, a)
                renderer.line(bx - 1, cy - h, tx - 1, cy, r, g, b, a)
                renderer.line(bx - 1, cy + h, tx - 1, cy, r, g, b, a)
            elseif dir == "up" then
                local ty = cy - dist - w
                local by = cy - dist
                renderer.line(cx - h, by + 2, cx, ty + 2, 0, 0, 0, sh_a)
                renderer.line(cx + h, by + 2, cx, ty + 2, 0, 0, 0, sh_a)
                renderer.line(cx - h, by, cx, ty, r, g, b, a)
                renderer.line(cx + h, by, cx, ty, r, g, b, a)
                renderer.line(cx - h, by + 1, cx, ty + 1, r, g, b, a)
                renderer.line(cx + h, by + 1, cx, ty + 1, r, g, b, a)
            end
        elseif style == "Triangle" then
            local len = sz * 1.15
            local half_h = sz * 0.58
            local notch = sz * 0.28
            if dir == "left" then
                local tip_x = cx - dist - len
                local base_x = cx - dist
                local mid_x = base_x - notch
                renderer.triangle(tip_x - 1, cy + 1, base_x + 1, cy - half_h + 1, mid_x, cy + 1, 0, 0, 0, sh_a)
                renderer.triangle(tip_x - 1, cy + 1, mid_x, cy + 1, base_x + 1, cy + half_h + 1, 0, 0, 0, sh_a)
                renderer.triangle(tip_x, cy, base_x, cy - half_h, mid_x, cy, r, g, b, a)
                renderer.triangle(tip_x, cy, mid_x, cy, base_x, cy + half_h, r, g, b, a)
            elseif dir == "right" then
                local tip_x = cx + dist + len
                local base_x = cx + dist
                local mid_x = base_x + notch
                renderer.triangle(tip_x + 1, cy + 1, base_x - 1, cy - half_h + 1, mid_x, cy + 1, 0, 0, 0, sh_a)
                renderer.triangle(tip_x + 1, cy + 1, mid_x, cy + 1, base_x - 1, cy + half_h + 1, 0, 0, 0, sh_a)
                renderer.triangle(tip_x, cy, base_x, cy - half_h, mid_x, cy, r, g, b, a)
                renderer.triangle(tip_x, cy, mid_x, cy, base_x, cy + half_h, r, g, b, a)
            elseif dir == "up" then
                local tip_y = cy - dist - len
                local base_y = cy - dist
                local mid_y = base_y - notch
                renderer.triangle(cx, tip_y - 1, cx - half_h, base_y + 1, cx, mid_y + 1, 0, 0, 0, sh_a)
                renderer.triangle(cx, tip_y - 1, cx, mid_y + 1, cx + half_h, base_y + 1, 0, 0, 0, sh_a)
                renderer.triangle(cx, tip_y, cx - half_h, base_y, cx, mid_y, r, g, b, a)
                renderer.triangle(cx, tip_y, cx, mid_y, cx + half_h, base_y, r, g, b, a)
            end
        else
            -- TeamSkeet classic crisp filled triangle
            local w = sz * 0.95
            local h = sz * 0.68
            if dir == "left" then
                local bx = cx - dist
                local tx = bx - w
                renderer.triangle(tx - 1, cy + 1, bx + 1, cy - h - 1, bx + 1, cy + h + 1, 0, 0, 0, sh_a)
                renderer.triangle(tx, cy, bx, cy - h, bx, cy + h, r, g, b, a)
            elseif dir == "right" then
                local bx = cx + dist
                local tx = bx + w
                renderer.triangle(tx + 1, cy + 1, bx - 1, cy - h - 1, bx - 1, cy + h + 1, 0, 0, 0, sh_a)
                renderer.triangle(tx, cy, bx, cy - h, bx, cy + h, r, g, b, a)
            elseif dir == "up" then
                local by = cy - dist
                local ty = by - w
                renderer.triangle(cx, ty - 1, cx - h - 1, by + 1, cx + h + 1, by + 1, 0, 0, 0, sh_a)
                renderer.triangle(cx, ty, cx - h, by, cx + h, by, r, g, b, a)
            end
        end
    end

    local function draw_manual_arrows(sw, sh, ft, local_player_alive, scoreboard_open)
        local cfg_ma = menu.misc.visuals.manual_arrows
        local enabled = cfg_ma.enabled:get() and local_player_alive and not scoreboard_open
        local speed = math.min(ft * 12, 1)
        manual_arrows_anim.master = helps.lerp(manual_arrows_anim.master, enabled and 1 or 0, speed)
        if manual_arrows_anim.master < 0.02 then return end

        local manuals_on = menu.antiaim.other.manuals.enabled:get()
        local dir = manuals_on and (data.manual_direction or 0) or 0
        local show_inact = cfg_ma.show_inactive:get()
        local style = cfg_ma.style:get()
        local base_dist = cfg_ma.distance:get()
        local sz = cfg_ma.size:get()
        local ar, ag, ab, aa = cfg_ma.enabled.color:get()
        if helps.is_xmas_theme() then ar, ag, ab = 110, 195, 255 end
        local ir, ig, ib, ia = cfg_ma.show_inactive.color:get()

        local want_left = dir == -90
        local want_right = dir == 90
        local want_up = dir == 180

        manual_arrows_anim.left = helps.lerp(manual_arrows_anim.left, want_left and 1 or 0, speed)
        manual_arrows_anim.right = helps.lerp(manual_arrows_anim.right, want_right and 1 or 0, speed)
        manual_arrows_anim.up = helps.lerp(manual_arrows_anim.up, want_up and 1 or 0, speed)

        local cx, cy = sw * 0.5, sh * 0.5
        local m = manual_arrows_anim.master

        local function render_side(side, t, allow_inactive)
            if not allow_inactive and t < 0.02 then return end
            local r = math.floor(helps.lerp(ir, ar, t) + 0.5)
            local g = math.floor(helps.lerp(ig, ag, t) + 0.5)
            local b = math.floor(helps.lerp(ib, ab, t) + 0.5)
            local base_a = allow_inactive and helps.lerp(ia, aa, t) or (aa * t)
            local final_a = math.floor(base_a * m + 0.5)
            local dist = base_dist + t * 4
            draw_arrow_shape(style, side, cx, cy, dist, sz, r, g, b, final_a)
        end

        render_side("left", manual_arrows_anim.left, show_inact)
        render_side("right", manual_arrows_anim.right, show_inact)
        render_side("up", manual_arrows_anim.up, false)

        if cfg_ma.desync_bar:get() then
            local inv = data.is_inverted == true
            manual_arrows_anim.bar_left = helps.lerp(manual_arrows_anim.bar_left, (dir == 0 and not inv) and 1 or 0, speed)
            manual_arrows_anim.bar_right = helps.lerp(manual_arrows_anim.bar_right, (dir == 0 and inv) and 1 or 0, speed)

            local br, bg, bb, ba = cfg_ma.desync_bar.color:get()
            local bar_h = math.floor(sz * 1.35 + 0.5)
            local bar_y = math.floor(cy - bar_h * 0.5 + 0.5)
            local bar_off = base_dist - 6

            local function draw_bar(bx, bt)
                if not show_inact and bt < 0.02 then return end
                local cr = math.floor(helps.lerp(ir, br, bt) + 0.5)
                local cg = math.floor(helps.lerp(ig, bg, bt) + 0.5)
                local cb = math.floor(helps.lerp(ib, bb, bt) + 0.5)
                local ca = math.floor((show_inact and helps.lerp(ia, ba, bt) or (ba * bt)) * m + 0.5)
                if ca > 2 then
                    renderer.rectangle(bx - 1, bar_y - 1, 4, bar_h + 2, 0, 0, 0, math.floor(ca * 0.45))
                    renderer.rectangle(bx, bar_y, 2, bar_h, cr, cg, cb, ca)
                end
            end

            draw_bar(math.floor(cx - bar_off - 2), manual_arrows_anim.bar_left)
            draw_bar(math.floor(cx + bar_off), manual_arrows_anim.bar_right)
        end
    end

    arrow_left = renderer.load_svg([[
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M15 18L9 12L15 6" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
    ]], 24, 24)
    
    -- SVG стрелка вправо
    arrow_right = renderer.load_svg([[
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M9 6L15 12L9 18" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
    ]], 24, 24)
    
    -- SVG стрелка вверх
    arrow_up = renderer.load_svg([[
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M18 15L12 9L6 15" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
    ]], 24, 24)
    

    -- console modulation
    UPDATE_COOLDOWN = 0
    MAX_RETRIES = 3
    last_update = 0
    last_color = {255, 255, 255, 255}
    error_count = 0
    cache_valid = false

    material_cache = {}
    materials_to_change = {
        'vgui_white',
        'vgui/hud/800corner1', 
        'vgui/hud/800corner2', 
        'vgui/hud/800corner3', 
        'vgui/hud/800corner4'
    }

    current_damage = 0
    text_alpha = 0
    transition_speed = 10
    WEAPON_IN_HANDLE = {
        ["CWeaponGlock"] = true, ["CWeaponHKP2000"] = true, ["CWeaponUSP"] = true,
        ["CWeaponP250"] = true, ["CWeaponFiveSeven"] = true, ["CWeaponTec9"] = true,
        ["CWeaponElite"] = true, ["CWeaponCZ75A"] = true, ["CDEagle"] = true,
        ["CWeaponMP9"] = true, ["CWeaponMP7"] = true, ["CWeaponMP5Navy"] = true,
        ["CWeaponUMP45"] = true, ["CWeaponP90"] = true, ["CWeaponBizon"] = true,
        ["CWeaponMac10"] = true, ["CWeaponAK47"] = true, ["CWeaponM4A1"] = true,
        ["CWeaponM4A1_Silencer"] = true, ["CWeaponGalilAR"] = true, ["CWeaponFamas"] = true,
        ["CWeaponSSG08"] = true, ["CWeaponAUG"] = true, ["CWeaponSG556"] = true,
        ["CWeaponAWP"] = true, ["CWeaponG3SG1"] = true, ["CWeaponSCAR20"] = true,
        ["CWeaponNova"] = true, ["CWeaponXM1014"] = true, ["CWeaponSawedoff"] = true,
        ["CWeaponMag7"] = true, ["CWeaponM249"] = true, ["CWeaponNegev"] = true,
        ["CWeaponTaser"] = true
    }

    visuals.damage_data = {}

    get_eye_position = function(player)
        if not entity.is_alive(player) then return nil end
        
        local origin = {entity.get_prop(player, "m_vecOrigin")}
        local view_offset = {entity.get_prop(player, "m_vecViewOffset")}
        
        return {
            origin[1] + view_offset[1],
            origin[2] + view_offset[2],
            origin[3] + view_offset[3]
        }
    end

    safe_world_to_screen = function(x, y, z)
        if not x or not y or not z then return nil, nil end
        local sx, sy = renderer.world_to_screen(x, y, z)
        return sx or nil, sy or nil
    end

    build_material_cache = function()
        material_cache = {}
        
        if first_material == nil or next_material == nil or invalid_material == nil or find_material == nil then
            return false
        end

        local i = first_material(matsys)
        while i ~= invalid_material(matsys) do
            local mat_ptr = find_material(matsys, i)
            if mat_ptr ~= nil then
                local mat = libs.ffi.cast("void***", mat_ptr)
                local get_name = get_vfunc(mat, 0, 'const char*(__thiscall*)(void*)')
                
                if get_name ~= nil then
                    local name = libs.ffi.string(get_name(mat))
                    for _, material in ipairs(materials_to_change) do
                        if name == material then
                            material_cache[material] = {
                                ptr = mat,
                                alpha_mod = get_vfunc(mat, 27, "void(__thiscall*)(void*, float)"),
                                color_mod = get_vfunc(mat, 28, "void(__thiscall*)(void*, float, float, float)")
                            }
                            break
                        end
                    end
                end
            end
            i = next_material(matsys, i)
        end
        
        cache_valid = true
        return true
    end

    update_cached_materials = function(color)
        if not cache_valid then
            if not build_material_cache() then
                return false
            end
        end

        for name, mat_data in pairs(material_cache) do
            if mat_data.alpha_mod ~= nil then
                mat_data.alpha_mod(mat_data.ptr, color[4] / 255)
            end
            if mat_data.color_mod ~= nil then
                mat_data.color_mod(mat_data.ptr, color[1] / 255, color[2] / 255, color[3] / 255)
            end
        end
        
        return true
    end

    get_interface = function(dll, name)
        local ptr = client.create_interface(dll, name)
        if ptr == nil then
            error("Не удалось получить интерфейс "..name.." из "..dll)
        end
        return libs.ffi.cast("void***", ptr)
    end

    get_vfunc = function(interface, index, signature)
        if interface == nil or interface[0] == nil then return nil end
        return libs.ffi.cast(signature, interface[0][index])
    end

    matsys = get_interface("materialsystem.dll", "VMaterialSystem080")
    engine = get_interface("engine.dll", "VEngineClient014")
    first_material = get_vfunc(matsys, 86, "int(__thiscall*)(void*)")
    next_material = get_vfunc(matsys, 87, "int(__thiscall*)(void*, int)")
    invalid_material = get_vfunc(matsys, 88, "int(__thiscall*)(void*)")
    find_material = get_vfunc(matsys, 89, "void*(__thiscall*)(void*, int)")
    is_console_visible = get_vfunc(engine, 11, "bool(__thiscall*)(void*)")

    visuals.add_tracer = function(e)

        if menu.misc.visuals.bullet_tracer.enabled:get() then
    
            local local_player = entity.get_local_player()
            if not local_player then return end
            
            -- Correct player identification
            local shooter = client.userid_to_entindex(e.userid)
            if shooter ~= local_player then return end
            
            -- Double impact protection
            local current_time = globals.curtime()
            if current_time - last_impact_time < 0.05 then return end
            last_impact_time = current_time
            
            local eye_pos = get_eye_position(local_player)
            if not eye_pos then return end
            
            table.insert(impacts, {
                start_pos = eye_pos,
                end_pos = {e.x, e.y, e.z},
                color = {menu.misc.visuals.bullet_tracer.enabled.color:get()},
                start_time = current_time,
                end_time = current_time + (menu.misc.visuals.bullet_tracer.duration:get() / 1000),
                width = menu.misc.visuals.bullet_tracer.width:get()
            })
        end
    end

    draw_tracer = function(impact)
        local x1, y1 = safe_world_to_screen(impact.start_pos[1], impact.start_pos[2], impact.start_pos[3])
        local x2, y2 = safe_world_to_screen(impact.end_pos[1], impact.end_pos[2], impact.end_pos[3])
        
        if not x1 or not x2 then return false end
        
        local progress = (globals.curtime() - impact.start_time) / (impact.end_time - impact.start_time)
        if progress >= 1 then return false end
        
        local alpha = impact.color[4] * (1 - progress)
        
        -- Main line
        renderer.line(x1, y1, x2, y2, impact.color[1], impact.color[2], impact.color[3], alpha)
        
        -- Side lines for width effect
        for i = 1, impact.width do
            local offset = (i - impact.width/2) * 0.5
            renderer.line(
                x1 + offset, y1 + offset,
                x2 + offset, y2 + offset,
                impact.color[1], impact.color[2], impact.color[3], alpha * 0.6
            )
        end
        
        return true
    end

    visuals.healthshot = function(cmd)
        if menu.misc.visuals.healthshot.enabled:get() then
            local local_player = entity.get_local_player()
            local victim = client.userid_to_entindex(cmd.userid)
            local attacker = client.userid_to_entindex(cmd.attacker)
            if attacker == local_player and entity.is_enemy(victim) then
                entity.set_prop(local_player, "m_flHealthShotBoostExpirationTime", globals.curtime() + 1)
            end
        end
    end

    visuals.player_hurt = function(cmd)
        if menu.misc.visuals.enemy_dmg_print.enabled:get() then
            local attacker = client.userid_to_entindex(cmd.attacker)
            if attacker ~= entity.get_local_player() then return end

            local victim = client.userid_to_entindex(cmd.userid)
            if not entity.is_alive(victim) then return end

            local pos = { entity.hitbox_position(victim, 0) }
            if not pos[1] then return end

            local dir_x = math.random(-25, 25)
            local dir_y = math.random(-15, 15)

            table.insert(visuals.damage_data, {
                x = pos[1],
                y = pos[2],
                z = pos[3] + 10,
                dx = dir_x,
                dy = dir_y,
                damage = cmd.dmg_health,
                fatal = cmd.health == 0,
                time = globals.curtime(),
                expire = globals.curtime() + 2
            })
        end
    end
    
    local embedded_watermark_png = {
        crescent = [=[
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
]=],
        user = [=[
iVBORw0KGgoAAAANSUhEUgAAAA0AAAANCAYAAABy6+R8AAAAtUlEQVR4nJ2Obw3CMBQH33OwKWA4GA6GgzlAAqCEIQEHOGAOmIShgDko15I2bcefwCWX3z68y6ryB7PIGFOJyAFrHHCvqqNEvIquTI2egWjFBpKIwB7bKGep0d/yqGDumFMSTawjiSyEHbNFz5FgxwZmkYWwZlo8EwxsQhJxvGFaLNAzoY1PrEPRQdAx8bNywjPjyDCfmIhK9hlx34jIBb+xVtXeR5WI9CKywHfcsCEalY+feQAShToOlYHgHQAAAABJRU5ErkJggg==
]=],
        build = [=[
iVBORw0KGgoAAAANSUhEUgAAAA0AAAANCAYAAABy6+R8AAAAvUlEQVR4nJ2QAQ3CMBBF/zmoAyQADiYBFMAUEBRgAQfUARIIDjoHkzAH47Vh0G4wEl7y85vLvaSt6Q8Kqe97Ry1JpDGzjp4wls7UgURaSVvEQBckiWVHnVg4cvaSdiQSmK3pgkHaUFfiJd3JhSSQjCpIA6RK0o1MwEk7OWmA5KhAFmRMbWZeGUmKIK4or/fv5dSWiS9pANmx0NF7ZW+D2p7iRMr5IK4Rw6wUycSGVEjdTymCGN/bRoGev943HpcDQQ6QrlafAAAAAElFTkSuQmCC
]=],
        time = [=[
iVBORw0KGgoAAAANSUhEUgAAAA0AAAANCAYAAABy6+R8AAAA3ElEQVR4nJ2Q0W3CMAAF35ugHoFuwAZNJ+gILRO0GzRs0E5QRugGOBuwAbCBmSCcMY5CBB9w0ulZmFOUWA9wEfV9H5hPbFSMKv7aTuyJISKYM2sMOCXhq+0NWyKCwGwxb2WBf1hJ+GyeaA45aiV94wCX5vee45il7bZGUdILDnB5LepsNzWaXtZoJekdK3vbM3PIUdTkSbDiDwvu/jm/Yabz6EmtJu90JgcJP1RYevROgdlJesJbHHBGVL5ehnDORF0Pc9AQbFgNUYYwMF/YqLxjh1HSD0FiTxjv5gg0JlMO0JrGmwAAAABJRU5ErkJggg==
]=],
        weekday = [=[
iVBORw0KGgoAAAANSUhEUgAAAA0AAAANCAYAAABy6+R8AAAAz0lEQVR4nJ2PARGCQBBF/zUwAhGMgAmEBNJATCANqIIJPBoQgQiYAN+ecoMoMw5v5s/f4fYB57SBn9I4jolzrtcKUbJFSTuWO+aKrug9zwbmXjOiZLDkWUjplPZ0w+OCeaAjQeIwozpi1CQjXlJOjBSxoQOTtKcyYlzJxIV4AVJHBYJkvMWSnEhLvLgPsS9b54he4IgJlV4HXlIlqZd0JnNax30FQZrDC2qqJEsGcnD8ZpRYTiQlku5kjRtS5hg+QG6oI1nyIAVS8yX9wybpCctVTQ5jq7EoAAAAAElFTkSuQmCC
]=],
        ping = [=[
iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAABGUlEQVR42p2TQU4CQRREq0Fi4gU4gMYT6GYu4cYQQlixccHCndxg7qNcg7BhQUIMx5hMHPG5qSZt0xjjTyrTU1018/v/31IWQF9norQXMkEvhPAFDCTdS7r21rukVQihi5rS13t+ToANp7EBJqn2JDWgTgwHoDUOCV//OE5iHlnwCrx4/Wxg7s3r0dELBOAS2AEdsACGFj4YmFtYs7MnxCyq7Lwffj4aKRejkqRYjBtJSHqSNJc08HswMDe3Bnt0UWp3Yu6Sdke+OCBVoW1L4MpYFvaraI5F3LtAjQWz5Aczc401+2MRkzaOLWqBT2AN3Bprc60143OzUGdpNklG5UEqTOMU2BbOvAWmufm3y3QXW/Wny/Tf6/wNez8LbxDFELQAAAAASUVORK5CYII=
]=],
        girl = [=[
iVBORw0KGgoAAAANSUhEUgAAALQAAAB4CAYAAABb59j9AAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMA
AA7DAcdvqGQAAJc+SURBVHhe7b0HVFV5ljXuv6e/np6aKqvKKrOSM5hzqqBlKkOZcwBzwJxAQUXMCAKKgCCSgxIk55yzKCJmUBEE
c+b9DnX/a5/7nlpMT/i+6Z6pnvGuddcjvUfa99x99tnnnDZtPh2fjk/Hp+PT8en4dPxtjz+MGTPm6xOnT+iePXt2aIhfyMzEmMTV
8fGJVklJKQeTk1IPx8cnHkyMT96blZFlmZqcah4SGDLdzs6xv66u7jetX+zT8en4LzvWrVv3rZubW5/w8+EzEhNTLVKSUvwz07Nz
c7JybxUVljwtL60QVZevSjev3ZJqbt+Vamvu8ePtGzXSrRt35I/duSvduVUj3bp5+1X11err6emZwfZH7ae1/l6fjk/HX/WYNMns
81OnTvUO8g9ZkBCTcDw1JT05KyO7Lj+3QKquuibduVkj1QCY129J169el6quVEuXL1ZK5aUXpbKSMqm8tFy6dLFSqr56Xbp1/bZ0
68Zt6drVG/gYXSy/9O5q1bV39+89aGlp+VV69uy5lJKSmjxlyhSD1j/Hp+PT8f90DBo06M8nT57uFRoSuio6KjY4ISH5WlpqpqK4
qFQqK70o5eYUNOfm5F/PTM/KTE1JP5+UkOoaGx23LzQkdP25oHOLz4ecn+l9xnvKqVOnxri5uf3g6ek5MiAgYOKF8AtmMVFx1mmp
aaeyM7NTiwqKH1+9Ui1VXroiyorLX125fPX1uzfvmiVJkrKysq8PHTq0c+uf7dPx6fgPHdevX++alpw2LzUp1TUtNa00LSXjRXpa
hpSWnPYsKT65ODEh+XRcXOLG0NCIX4KDg43N9+z5ovVr/N8eJ096aMdExW/Ny8uvrbxUReWll17cuV37uqWl5V1LS4tkf8RuV+vn
fDr+dx8AnfZ3Q78bPHXqjBmrlq/ZvGXDloPrNmx03rx5q8fG9Ru9VqxY5bVi2YoLltstbx+3P06n3U9Lp909r/j6+x+MCI2YWJBe
0LX1i/61jz179hhnpGeVXK+++e5a9Y2Xr16+fNtCv0p2dvYnWn/tp+N/9vGHNm3afNamTZuvoBKMHz++o0Y3je+6d+1uOWrkqAvb
tm6vdnc7/Sw2Jk5RVFgsXbp4Waq6XCVdA5e9cUu6ef0mv11RfklKT82QLkRENvv7+je7ubk/PHL4SOE68w3+v/wydUPbtt/0bdOm
zT+0/ub/2UOSpPdvn/U8O6Oi7NKTqivVr+ru1b29eeOWNHvGvFmtv+7T8T/j+FPXrl119LT1Jvft23/DyO9+cBo/bnzo9CnTM36Z
POXS9Kkzby5fvqpm/boN97dv3SG5ubpL6SkZ0tXKaqnmdi0Dt7rqGl2trBY4qyurRVXlVXHt6nXF9Ws3FLdv3lHcv1unqK+rVzxq
fKR49uRZy8vnL6VHjY+lK5erpPDQCMUJJ5eyLRu3HRs0aNBPyovoP3WoQLpnz55/cHV1X719y3b/tNT02ju3a57X36+X3F1PF7Vp
0+YfWz/v0/F3eAwaNOjrYcOGfT9w4JAtP/wwMnjihMkXzUyXPN1tZS15enhK8fEJEhSGyxcvS1cuX5WqKq9K1VXVUklRqVRx8ZJU
VVktCvOLRX5uoSguKBblJeWiovySuITz4mVxuaJSXK7A48dnpaLy0hVFVeVVxdUr1eJ69Q1Rd++BePnipRDNouVX8av0/OlzqbSk
TPL3D6zauHHLsR49+oxo06bN/9f65/+3DgBZdeKYOnXqH86cOXvc1vaAwuP0mefVVddfhASdf6XRXQMXThupzafo/Pd6/J+ffvxp
0oSfJ5yfPGlK7eJFptLBg4ek4MAQKT01Xbp65ar04N6Dlsb6xpaH9U3U8OAh3b9bR7W371LNrVoqL71I2Vm5lJuTJ0qLy+ja1et0
tfIqA7m0uFwUF5Xwxy9dvExXLl+hK5VVorLyirhSeYWj9ZXLVaKST/l9nNVXronbN++IhgcPxZNHT8WLZy8FiZYWqBAKhZCys3Mk
h+POxUuWLN/Spk2bL1v/Qn/paA1oHIcPHJ598uTJsJkzZryZPnXGGx9v/6cxMXFBri7ue9YuWNvuNy/w6fh9HwMGDNAdP36SxaSJ
v5TOmzNf2mezXwoLDZcK8gtbbly/Ke7V3Kf6ugY+6+49oLraB1R3r/43H8vPLaC4mARKTUqji2UVdP/eAz7v3a2j+3cf0L3a+3T7
5h26WlVNFeWXCMDGBXDlchUhGuNEVL8CYFdW8Vl1pVpUX6kGLZFBXQ9QPxFPmh6LZ0+ei3fvmgnAxnH79h3Jw92zesa02UtwYbb+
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
VmG+eq00acJESVNTc35rvPy3HP3792+XEJ+QJ/0qSZDuPNw88j3cPVbs3Lmnl6Wlpf7+/fsHOdo7TgsODHYO8Au8HR+bAOO3wuWE
mwL9f1AiMJoLm6gg+UC8R+lWW0uXwcBz4opKydc7gAL9z4tAvxBMC+XObi9Pb04EEaFhCYVDDVH5rKc3UxF5VUUi+Xj508YNW2nY
8O9p1sy57PvAbR3/mMQEeYwYEi18Lb4n6AgSQhWoedd3SgaoCevAshpzngEsd47nc+RDJEUU5LnUKelsAy0tLOWLDADHx/EIwINa
uJxwE2gxw10C5qoVy1bSCceT/Dth9jUSXNkwVUI5mTlUWFDElgDL7ZYsQULdSE/PpvKyy8yhMYqgHM2uRaVc7ob/AxEd1OTK5ass
88XFJtCG9Ru51xC20M8+/5y++vIr7kr5/PMvaP68hXTc3pGtoPPnzaexY8bKI30xTMfAiD3PWOsBuoa52uvWroPCIbp1UxPaWjoM
aI7SGlp8AQDUALSWlhasrjwcBzNFxo8dL36Z9ItiQP+BLVqaWi+//fbbXq2x9d92fPbZZ+0C/QPPVFVWvX7z6o307s1b6c7tGqn6
arV0teqqVFpSKsVExbzx8w1sTk/LFB7uXgq3Ux6QxDCzjosjp1zcaMigoVxi1Uf5VluPzBYved9qj2TG3dUT0ZYtoejwRlTHcBce
eo7IlJLO6gVmP4OC4ESCCCpjZrqM5s9fTLNnzyPvs36cLOL2npKI6mIyBfiFkL9PoLKZNp7VEQAJoIbeXFJUhv5GHucLSoDeRCRo
kLzAXXOywEthQS1mPi73P2a+f5ubepVTnBCxkbBCdoQ2XFFeSYH+58j+iD0tM1vGPz9K9OhthPqCr8eFxqPPUjIoO11uO9trbUMz
ps/mtc6HDhwlt1MenDugwJSVlcvn+XMRdOSQHS1asJhHh3322WcckT//HBy4O0fmr79ux1sAoEx4up+lOTPnsClp9uw5tHLFKu5M
GTd2HDcSoLN72JARrC7BroA7105LK0xsEiiLw+33UYRmYMtJohy58XldXT2hra2DRFLRpXMXqV27b4+2xtTv4hg9eoKxy4kT5hFh
Ee5JiSlxkZHR4b7e/k7e3t6m48dP2ud6yqMZlTc3l9OK4/bOwv6YI4/tcnR0pmVLV3CbEHsRtPWoh3FPGj70O44oiNK/tvxKCfHQ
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
]=],
    }

    local function load_watermark_texture(name, width, height)
        local encoded = embedded_watermark_png[name]
        if type(encoded) ~= "string" or #encoded == 0 then
            client.color_log(255, 80, 80, "[Selene] Missing embedded watermark asset: " .. name)
            return nil
        end

        local normalized = encoded:gsub("%s+", "")
        local ok, data = pcall(function()
            return libs.base64.decode(normalized)
        end)
        embedded_watermark_png[name] = nil
        if not ok then
            client.color_log(255, 80, 80,
                "[Selene] Failed to decode embedded watermark asset: " .. name .. " (" .. tostring(data) .. ")")
            return nil
        end
        if type(data) ~= "string" or #data == 0 then
            client.color_log(255, 80, 80,
                "[Selene] Base64 decoder returned invalid data for watermark asset: " .. name)
            return nil
        end

        local texture = renderer.load_png(data, width, height)
        if not texture or texture == 0 then
            client.color_log(255, 80, 80, "[Selene] Failed to load embedded watermark asset: " .. name)
            return nil
        end
        return texture
    end

    embedded_watermark_png.snowflake = [=[
iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAACXBIWXMAACxLAAAsSwGlPZapAAAD60lEQVR42u1bTUhVQRR+/vVvJZlJBGmagpv+EIJQxIraREIF0sJd4SLSZf5k2a5WtQlrFcXz6VMicNMiiKiWlUVUQmikEUS9gspalLdz4EiXaeb+nJn3utd7D3z4ZGbOzPnu3Pk559xEIpZY/otYlpUPqCXkR814NPqp9Vfwd22Unrzd+HkZB+RF5emrpCYKBDQ5ENAUExATEBOwoIxdA0gBZgDDgHVuBFCdNGAakEQdYSYgKRj4CtDqQEAr1bFLMswETEmM/OpAgKxsKswEpCx9SQbdyLWAK4AHgC5Aga2sDPBSw3hsW2bTVwDoBTykPktzYWAJYAdgpaL8jjDoHqG8nEkCtikXdPUJdW4rxrSKxlyiazx2+IM6w7+X7azD70WAOWFQkxI9fkn4x3jFmvJbmHE4GwdsY54FdHONP6wYXAbQASiieh8kdao0SFAZXy2p+57KigCdgM8KnS0cAkZcBvoCsA8wJClrV+h0I0FqPLVtly2QgP0eiE1xCEh7nK6yGTDqoLfZQVezQ7tRj33LZJBDwCGN1fuT/d0U9DY4tGtQtCkgnVw5yF0HTtNCw5F6gwTUM8fwi70I2jrfBrjH6LzfIAH9jP7vAraYPA8cwC3O5yDGAJVcAuD/DYDrkq3WSfAS1ZYV9xooXUqvxXcfA8K9+BxguVcCsC61mfXRzzc8hAGWZOtEuAlwgRyac4wpiU/mKKDRoU4j1Zlm6J8jx+p5QIVp4/EQ8sUyI2+YZX4kI756ugScscIn3SYJ6HTpDD0+1wCXAD+zaBTqvkh9vXOpe8IkAXi7eiI4LnCFPwmok7wut7Jg/E1ch4S+6uheMiY4Ux6pbq86JBQCdgF2zl+EXOrvATw3YPgzwG4P/RXR2HCMhUEKg7X5OLOLx+mOwBijMWuOMwnIBIqASL8CIV0Ei00S0BH1bTDyB6FoH4WJhErNy9BbCn015eAytDFbOwHnOox1zwKWeYgOB/o6zHWIVPgIjwfPIaLhEutj5AcExyWGDFJkiOsU3W6QAB2naA+XgCMaq/BHVfIjkwBdt3hLrgMjww5694YlMJLWCI0dU+hcL8kACWxoTCc4Wskw3i04WpXT4Cgp7rHtxbOS8PhiyRb1WmH8hIHw+CQjPH7KRIIEboUrPCZIdGka75Qg0esxQaIYsBWwOhd+AkyDuQq4j2zbV38Kh09YZlNkuqmvgZykyGiSM2LpSyqRCK9LbMbST5ObDDMBacmU9psoeSPMBJTSXo33/EFaL7ykyg4tiFTZOFs8JiAmICZAQkCNAwHVUflsblxi/ONIfDZn+3TOTgJGnTYnEtH6ejSPXoeayDz5WAIofwDmKoBgYXZEtQAAAABJRU5ErkJggg==
]=]

    local watermark_textures = {
        logo = load_watermark_texture("crescent", 599, 417),
        snowflake = load_watermark_texture("snowflake", 64, 64),
        user = load_watermark_texture("user", 13, 13),
        build = load_watermark_texture("build", 13, 13),
        time = load_watermark_texture("time", 13, 13),
        weekday = load_watermark_texture("weekday", 13, 13),
        ping = load_watermark_texture("ping", 16, 16),
    }
    helps.xmas_snowflake_tex = watermark_textures.snowflake

    local selene_girl_tex = nil
    local selene_girl_bounds = { width = 180, height = 120, grip = 1 }
    local function get_selene_girl_texture()
        if selene_girl_tex == nil then
            local tex = load_watermark_texture("girl", selene_girl_bounds.width, selene_girl_bounds.height)
            selene_girl_tex = (tex and tex > 0) and tex or false
        end
        if not selene_girl_tex then return nil end
        return selene_girl_tex, selene_girl_bounds
    end


    -- Classic Watermark (1:1 amnesia_latest_best_lua.lua)
    local classic_wm_mod = {} do
        local floor, min, max, abs = math.floor, math.min, math.max, math.abs
        local WM_WEEKDAYS = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" }
        local WM_DASH = " \226\128\148 "

        local function create_widget_font_module()

local ffi = require("ffi")

local math_abs, math_floor, math_ceil = math.abs, math.floor, math.ceil
local math_min, math_max, math_sqrt, math_pow = math.min, math.max, math.sqrt, math.pow
local math_huge = math.huge
local bit_band = bit.band
local table_insert, table_remove, table_concat = table.insert, table.remove, table.concat
local string_format, string_sub, string_gsub = string.format, string.sub, string.gsub
local string_find, string_lower, string_upper = string.find, string.lower, string.upper

local function round(x)
    return math_floor(x + 0.5)
end

local utils = {}
function utils.from_hex(hex)
    hex = string_gsub(hex or "", "#", "")
    local r = tonumber(string_sub(hex, 1, 2), 16) or 230
    local g = tonumber(string_sub(hex, 3, 4), 16) or 230
    local b = tonumber(string_sub(hex, 5, 6), 16) or 230
    local a = tonumber(string_sub(hex, 7, 8), 16)
    return r, g, b, a or 255
end
function utils.lerp(a, b, t)
    return a + t * (b - a)
end

local color = ffi.typeof([[
    struct {
        unsigned char r;
        unsigned char g;
        unsigned char b;
        unsigned char a;
    }
]])
do
    local M = { __index = {} }
    function M:__tostring()
        return string_format("%i, %i, %i, %i", self.r, self.g, self.b, self.a)
    end
    pcall(ffi.metatype, color, M)
end

local text_fmt = {}
do
    local function decompose(str)
        local result, len = {}, #str
        local i, j = str:find("\a", 1)

        if i == nil then
            table_insert(result, { str, nil })
        end

        if i ~= nil and i > 1 then
            table_insert(result, { str:sub(1, i - 1), nil })
        end

        while i ~= nil do
            local hex = nil

            if str:sub(j + 1, j + 7) == "DEFAULT" then
                j = j + 8
            else
                hex = str:sub(j + 1, j + 8)
                j = j + 9
            end

            local m, n = str:find("\a", j)

            if m == nil then
                if j <= len then
                    table_insert(result, { str:sub(j), hex })
                end
                break
            end

            table_insert(result, { str:sub(j, m - 1), hex })
            i, j = m, n
        end

        return result
    end

    function text_fmt.color(str)
        local list = decompose(str)
        return list, #list
    end
end

local ilocalize = {}
do
    local convert
    local ok = pcall(function()
        convert = vtable_bind(
            "localize.dll",
            "Localize_001",
            15,
            "int(__thiscall*)(void*, const char *ansi, wchar_t *unicode, int buffer_size)"
        )
    end)
    if ok and convert then
        function ilocalize.ansi_to_unicode(ansi, unicode, buffer_size)
            return convert(ansi, unicode, buffer_size)
        end
    else
        function ilocalize.ansi_to_unicode(ansi, unicode, buffer_size)
            ansi = tostring(ansi or "")
            local i, n, o = 1, #ansi, 0
            buffer_size = buffer_size or 2048
            while i <= n and o < buffer_size - 1 do
                local c = string.byte(ansi, i)
                local cp, adv = c, 1
                if c >= 0xF0 then
                    cp = (c - 0xF0) * 0x40000
                        + (string.byte(ansi, i + 1, i + 1) - 0x80) * 0x1000
                        + (string.byte(ansi, i + 2, i + 2) - 0x80) * 0x40
                        + (string.byte(ansi, i + 3, i + 3) - 0x80)
                    adv = 4
                elseif c >= 0xE0 then
                    cp = (c - 0xE0) * 0x1000
                        + (string.byte(ansi, i + 1, i + 1) - 0x80) * 0x40
                        + (string.byte(ansi, i + 2, i + 2) - 0x80)
                    adv = 3
                elseif c >= 0xC0 then
                    cp = (c - 0xC0) * 0x40 + (string.byte(ansi, i + 1, i + 1) - 0x80)
                    adv = 2
                end
                unicode[o] = cp
                o = o + 1
                i = i + adv
            end
            unicode[o] = 0
            return o
        end
    end
end

local preview_menu_open = false
local preview_user = "user"
local preview_hex = "C9A4A4FF"

return (function()
        local DEFAULT_TEXT_HEX = 'FFFFFFC8'
        local GAMESENSE_ERROR_HEX = 'FF2D18FF'
        local ANTI_SPAM_HEX = 'ABABABFF'
        local DETAIL_SEPARATOR = '\aABABABFF \194\183 \aDEFAULT'

        local DEVELOPER_LOG_DURATION = 8.0
        local GAMESENSE_LOG_DURATION = 2.5
        local LOG_ANIMATION = {
            ENTER_DURATION = 0.52,
            EXIT_DURATION = 0.42,
            ENTER_SCALE = 0.93,
            EXIT_SCALE = 0.965,
            ENTER_SLIDE = 34.0,
            EXIT_SLIDE = 18.0,
            ENTER_LIFT = 6.0,
            EXIT_LIFT = -8.0,
            GLYPH_STAGGER = 0.20,
            GAMESENSE_ENTER_DURATION = 0.24,
            GAMESENSE_EXIT_DURATION = 0.18,
            GAMESENSE_ENTER_SCALE = 1.0,
            GAMESENSE_EXIT_SCALE = 1.0,
            GAMESENSE_ENTER_SLIDE = 0.0,
            GAMESENSE_ENTER_LIFT = -4.0,
            GAMESENSE_EXIT_LIFT = -3.0,
            GAMESENSE_GLYPH_STAGGER = 0.0,
            GAMESENSE_BACKGROUND_START = 0.78,
            GAMESENSE_GLYPH_CACHE_BUDGET = 1,
            GAMESENSE_PLAYER_GLYPH_SCAN_INTERVAL = 1.0,
            HIDDEN = 0,
            ENTERING = 1,
            VISIBLE = 2,
            LEAVING = 3
        }
        local LOG_BACKGROUND_ALPHA = 80
        local TOP_LEFT_PADDING = 8
        local LOG_LINE_GAP = 0
        local GAMESENSE_ORIGIN_Y = 6.0
        local GAMESENSE_PADDING_TOP = 2.0
        local GAMESENSE_PADDING_BOTTOM = 3.0
        local GAMESENSE_STACK_GAP = 8.0
        local GAMESENSE_SIDE_PADDING = 16.0
        local GAMESENSE_BACKGROUND_CENTER = 0.9
        local FONT_FACE = 'Segoe UI Semibold'
        local FONT_SIZE = 12
        local FONT_WIDTH = 0
        local FONT_WEIGHT = 600
        local FONT_RASTER_SCALE = 4
        local FONT_MSDF_RANGE = 4.0
        local FONT_MSDF_GAMMA = 1.0 / 2.2
        local FONT_MSDF_SUPERSAMPLE = 2
        local FONT_MSDF_FLATNESS = 0.35
        local FONT_MSDF_CORNER_COSINE = 0.75
        local FONT_OUTLINE_WIDTH = 1.25
        local FONT_GAMESENSE_OUTLINE_WIDTH = 0.9

        local jmp_ecx = assert(
            client.find_signature(
                'engine.dll',
                '\xFF\xE1'
            ),
            'Unable to resolve the WinAPI call trampoline'
        )
        local get_proc_address_signature = assert(
            client.find_signature(
                'engine.dll',
                '\xFF\x15\xCC\xCC\xCC\xCC\xA3\xCC\xCC\xCC\xCC\xEB\x05'
            ),
            'Unable to resolve GetProcAddress'
        )
        local get_module_handle_signature = assert(
            client.find_signature(
                'engine.dll',
                '\xFF\x15\xCC\xCC\xCC\xCC\x85\xC0\x74\x0B'
            ),
            'Unable to resolve GetModuleHandleA'
        )
        local call_get_module_handle = ffi.cast(
            'void*(__fastcall*)(void*, void*, const char*)',
            jmp_ecx
        )
        local call_get_proc_address = ffi.cast(
            'void*(__fastcall*)(void*, void*, void*, const char*)',
            jmp_ecx
        )
        local get_proc_address_ptr = ffi.cast(
            'void***',
            ffi.cast(
                'uint32_t',
                get_proc_address_signature
            ) + 2
        )[0][0]
        local get_module_handle_ptr = ffi.cast(
            'void***',
            ffi.cast(
                'uint32_t',
                get_module_handle_signature
            ) + 2
        )[0][0]
        local gdi32 = assert(
            call_get_module_handle(
                get_module_handle_ptr,
                nil,
                'gdi32.dll'
            ),
            'Unable to resolve gdi32.dll'
        )
        local mat2_t = ffi.typeof [[
            struct {
                struct { unsigned short fract; short value; } eM11;
                struct { unsigned short fract; short value; } eM12;
                struct { unsigned short fract; short value; } eM21;
                struct { unsigned short fract; short value; } eM22;
            }
        ]]
        local glyph_metrics_t = ffi.typeof [[
            struct {
                unsigned int black_box_x;
                unsigned int black_box_y;
                struct { long x; long y; } origin;
                short advance_x;
                short advance_y;
            }
        ]]
        local text_metrics_t = ffi.typeof [[
            struct {
                long height;
                long ascent;
                long descent;
                long internal_leading;
                long external_leading;
                long average_char_width;
                long maximum_char_width;
                long weight;
                long overhang;
                long digitized_aspect_x;
                long digitized_aspect_y;
                unsigned char first_char;
                unsigned char last_char;
                unsigned char default_char;
                unsigned char break_char;
                unsigned char italic;
                unsigned char underlined;
                unsigned char struck_out;
                unsigned char pitch_and_family;
                unsigned char char_set;
            }
        ]]

        local function bind_gdi(name, signature)
            local pointer = assert(
                call_get_proc_address(
                    get_proc_address_ptr,
                    nil,
                    gdi32,
                    name
                ),
                string_format('Unable to resolve %s', name)
            )
            local thunk = ffi.cast(signature, jmp_ecx)

            return function(...)
                return thunk(pointer, nil, ...)
            end
        end

        local create_compatible_dc = bind_gdi(
            'CreateCompatibleDC',
            'void*(__fastcall*)(void*, void*, void*)'
        )
        local create_font_a = bind_gdi(
            'CreateFontA',
            'void*(__fastcall*)(void*, void*, int, int, int, int, int, unsigned long, unsigned long, unsigned long, unsigned long, unsigned long, unsigned long, unsigned long, unsigned long, const char*)'
        )
        local select_object = bind_gdi(
            'SelectObject',
            'void*(__fastcall*)(void*, void*, void*, void*)'
        )
        local get_text_metrics_a = bind_gdi(
            'GetTextMetricsA',
            'int(__fastcall*)(void*, void*, void*, void*)'
        )
        local get_glyph_outline_w = bind_gdi(
            'GetGlyphOutlineW',
            'unsigned long(__fastcall*)(void*, void*, void*, unsigned int, unsigned int, void*, unsigned long, void*, void*)'
        )
        local delete_object = bind_gdi(
            'DeleteObject',
            'int(__fastcall*)(void*, void*, void*)'
        )
        local delete_dc = bind_gdi(
            'DeleteDC',
            'int(__fastcall*)(void*, void*, void*)'
        )

        local font_dc = assert(
            create_compatible_dc(nil),
            'Unable to create the logging font DC'
        )
        local function make_font(face, weight)
            return create_font_a(
                FONT_SIZE * FONT_RASTER_SCALE,
                FONT_WIDTH * FONT_RASTER_SCALE,
                0,
                0,
                weight,
                0,
                0,
                0,
                1,
                4,
                0,
                4,
                0x22,
                face
            )
        end
        local font_handle = make_font(FONT_FACE, FONT_WEIGHT)
            or make_font('Segoe UI', FONT_WEIGHT)
        assert(font_handle, 'Unable to create the widget font handle')
        local previous_font = assert(
            select_object(font_dc, font_handle),
            'Unable to select the logging font'
        )
        local font_metrics = ffi.new(text_metrics_t)

        assert(
            get_text_metrics_a(font_dc, font_metrics) ~= 0,
            'Unable to measure the logging font'
        )

        local raster_font_tall = tonumber(font_metrics.height)
        local raster_font_ascent = tonumber(font_metrics.ascent)
        local font_tall = round(
            raster_font_tall / FONT_RASTER_SCALE
        )

        assert(
            raster_font_tall > 0
                and raster_font_ascent > 0
                and font_tall > 0,
            'Unable to measure Segoe UI widget font'
        )

        local msdf_font = (function()

        local GGO_NATIVE = 2
        local GGO_UNHINTED = 0x100
        local GDI_ERROR = 0xffffffff
        local TT_POLYGON_TYPE = 24
        local TT_PRIM_LINE = 1
        local TT_PRIM_QSPLINE = 2
        local TT_PRIM_CSPLINE = 3
        local MSDF_TEXTURE_PADDING = math_ceil(
            FONT_MSDF_RANGE + FONT_OUTLINE_WIDTH + 1.0
        )
        local glyph_matrix = ffi.new(mat2_t)
        local glyph_cache = { }
        local unicode_buffer = ffi.new('wchar_t[2048]')

        glyph_matrix.eM11.value = 1
        glyph_matrix.eM22.value = 1

        local function clamp_unit(value)
            return math_max(0.0, math_min(value, 1.0))
        end

        local function read_u16(pointer, offset)
            return tonumber(
                ffi.cast(
                    'const uint16_t*',
                    pointer + offset
                )[0]
            )
        end

        local function read_i16(pointer, offset)
            return tonumber(
                ffi.cast(
                    'const int16_t*',
                    pointer + offset
                )[0]
            )
        end

        local function read_u32(pointer, offset)
            return tonumber(
                ffi.cast(
                    'const uint32_t*',
                    pointer + offset
                )[0]
            )
        end

        local function read_fixed(pointer, offset)
            local fraction = read_u16(pointer, offset)
            local value = read_i16(pointer, offset + 2)

            return value + fraction / 65536.0
        end

        local function read_outline_point(pointer, offset)
            return {
                x = read_fixed(pointer, offset)
                    / FONT_RASTER_SCALE,
                y = (
                    raster_font_ascent
                    - read_fixed(pointer, offset + 4)
                ) / FONT_RASTER_SCALE
            }
        end

        local function add_line(segments, from, to)
            segments[#segments + 1] = {
                kind = TT_PRIM_LINE,
                from = from,
                to = to
            }
        end

        local function add_quadratic(
            segments,
            from,
            control,
            to
        )
            segments[#segments + 1] = {
                kind = TT_PRIM_QSPLINE,
                from = from,
                control = control,
                to = to
            }
        end

        local function add_cubic(
            segments,
            from,
            control1,
            control2,
            to
        )
            segments[#segments + 1] = {
                kind = TT_PRIM_CSPLINE,
                from = from,
                control1 = control1,
                control2 = control2,
                to = to
            }
        end

        local function parse_native_outline(
            pointer,
            byte_count,
            code_unit
        )
            local contours = { }
            local polygon_offset = 0

            while polygon_offset < byte_count do
                local polygon_size = read_u32(
                    pointer,
                    polygon_offset
                )
                local polygon_end =
                    polygon_offset + polygon_size

                assert(
                    polygon_size >= 16
                        and polygon_end <= byte_count,
                    string_format(
                        'Invalid MSDF polygon for U+%04X',
                        code_unit
                    )
                )
                assert(
                    read_u32(pointer, polygon_offset + 4)
                        == TT_POLYGON_TYPE,
                    string_format(
                        'Unsupported MSDF polygon for U+%04X',
                        code_unit
                    )
                )

                local start = read_outline_point(
                    pointer,
                    polygon_offset + 8
                )
                local cursor = start
                local segments = { }
                local curve_offset = polygon_offset + 16

                while curve_offset < polygon_end do
                    local curve_type = read_u16(
                        pointer,
                        curve_offset
                    )
                    local point_count = read_u16(
                        pointer,
                        curve_offset + 2
                    )
                    local curve_size = 4 + point_count * 8

                    assert(
                        point_count > 0
                            and curve_offset + curve_size
                                <= polygon_end,
                        string_format(
                            'Invalid MSDF curve for U+%04X',
                            code_unit
                        )
                    )

                    local function curve_point(index)
                        return read_outline_point(
                            pointer,
                            curve_offset
                                + 4
                                + (index - 1) * 8
                        )
                    end

                    if curve_type == TT_PRIM_LINE then
                        for i = 1, point_count do
                            local endpoint = curve_point(i)

                            add_line(
                                segments,
                                cursor,
                                endpoint
                            )
                            cursor = endpoint
                        end
                    elseif curve_type == TT_PRIM_QSPLINE then
                        assert(
                            point_count >= 2,
                            string_format(
                                'Invalid quadratic MSDF curve for U+%04X',
                                code_unit
                            )
                        )

                        for i = 1, point_count - 1 do
                            local control = curve_point(i)
                            local following = curve_point(i + 1)
                            local endpoint = following

                            if i < point_count - 1 then
                                endpoint = {
                                    x = (
                                        control.x
                                        + following.x
                                    ) * 0.5,
                                    y = (
                                        control.y
                                        + following.y
                                    ) * 0.5
                                }
                            end

                            add_quadratic(
                                segments,
                                cursor,
                                control,
                                endpoint
                            )
                            cursor = endpoint
                        end
                    elseif curve_type == TT_PRIM_CSPLINE then
                        assert(
                            point_count % 3 == 0,
                            string_format(
                                'Invalid cubic MSDF curve for U+%04X',
                                code_unit
                            )
                        )

                        for i = 1, point_count, 3 do
                            local control1 = curve_point(i)
                            local control2 = curve_point(i + 1)
                            local endpoint = curve_point(i + 2)

                            add_cubic(
                                segments,
                                cursor,
                                control1,
                                control2,
                                endpoint
                            )
                            cursor = endpoint
                        end
                    else
                        error(string_format(
                            'Unsupported MSDF curve %d for U+%04X',
                            curve_type,
                            code_unit
                        ))
                    end

                    curve_offset = curve_offset + curve_size
                end

                local close_x = cursor.x - start.x
                local close_y = cursor.y - start.y

                if close_x * close_x + close_y * close_y
                    > 0.000001 then
                    add_line(segments, cursor, start)
                end

                assert(
                    #segments > 0,
                    string_format(
                        'Empty MSDF contour for U+%04X',
                        code_unit
                    )
                )

                contours[#contours + 1] = segments
                polygon_offset = polygon_end
            end

            assert(
                polygon_offset == byte_count
                    and #contours > 0,
                string_format(
                    'Invalid MSDF outline for U+%04X',
                    code_unit
                )
            )

            return contours
        end

        local function point_distance(a, b)
            local dx = b.x - a.x
            local dy = b.y - a.y

            return math_sqrt(dx * dx + dy * dy)
        end

        local function segment_tangent(segment, at_end)
            local dx
            local dy

            if segment.kind == TT_PRIM_LINE then
                dx = segment.to.x - segment.from.x
                dy = segment.to.y - segment.from.y
            elseif segment.kind == TT_PRIM_QSPLINE then
                if at_end then
                    dx = segment.to.x - segment.control.x
                    dy = segment.to.y - segment.control.y
                else
                    dx = segment.control.x - segment.from.x
                    dy = segment.control.y - segment.from.y
                end
            else
                if at_end then
                    dx = segment.to.x - segment.control2.x
                    dy = segment.to.y - segment.control2.y
                else
                    dx = segment.control1.x - segment.from.x
                    dy = segment.control1.y - segment.from.y
                end
            end

            if dx * dx + dy * dy <= 0.000001 then
                dx = segment.to.x - segment.from.x
                dy = segment.to.y - segment.from.y
            end

            return dx, dy
        end

        local function color_contour(segments)
            local segment_count = #segments
            local corners = { }
            local corner_count = 0

            for i = 1, segment_count do
                local previous = segments[
                    i == 1 and segment_count or i - 1
                ]
                local current = segments[i]
                local ax, ay = segment_tangent(
                    previous,
                    true
                )
                local bx, by = segment_tangent(
                    current,
                    false
                )
                local a_length = math_sqrt(ax * ax + ay * ay)
                local b_length = math_sqrt(bx * bx + by * by)
                local corner = a_length <= 0.000001
                    or b_length <= 0.000001
                    or (
                        ax * bx + ay * by
                    ) / (a_length * b_length)
                        < FONT_MSDF_CORNER_COSINE

                corners[i] = corner

                if corner then
                    corner_count = corner_count + 1
                end
            end

            if corner_count < 2 then
                for i = 1, segment_count do
                    segments[i].color = 7
                end

                return
            end

            local first_corner = 1

            while not corners[first_corner] do
                first_corner = first_corner + 1
            end

            local group = 1

            for step = 0, segment_count - 1 do
                local index = (
                    (first_corner - 1 + step)
                    % segment_count
                ) + 1

                if step > 0 and corners[index] then
                    group = group + 1
                end

                if corner_count % 2 == 1
                    and group == corner_count then
                    segments[index].color = 3
                else
                    segments[index].color =
                        group % 2 == 1 and 6 or 5
                end
            end
        end

        local function evaluate_segment(segment, t)
            local inverse = 1.0 - t

            if segment.kind == TT_PRIM_LINE then
                return
                    inverse * segment.from.x
                        + t * segment.to.x,
                    inverse * segment.from.y
                        + t * segment.to.y
            end

            if segment.kind == TT_PRIM_QSPLINE then
                return
                    inverse * inverse * segment.from.x
                        + 2.0 * inverse * t
                            * segment.control.x
                        + t * t * segment.to.x,
                    inverse * inverse * segment.from.y
                        + 2.0 * inverse * t
                            * segment.control.y
                        + t * t * segment.to.y
            end

            return
                inverse * inverse * inverse
                    * segment.from.x
                    + 3.0 * inverse * inverse * t
                        * segment.control1.x
                    + 3.0 * inverse * t * t
                        * segment.control2.x
                    + t * t * t * segment.to.x,
                inverse * inverse * inverse
                    * segment.from.y
                    + 3.0 * inverse * inverse * t
                        * segment.control1.y
                    + 3.0 * inverse * t * t
                        * segment.control2.y
                    + t * t * t * segment.to.y
        end

        local function flatten_outline(contours, code_unit)
            local edges = { }
            local has_red = false
            local has_green = false
            local has_blue = false

            for contour_index = 1, #contours do
                local segments = contours[contour_index]

                color_contour(segments)

                for segment_index = 1, #segments do
                    local segment = segments[segment_index]
                    local length

                    if segment.kind == TT_PRIM_LINE then
                        length = point_distance(
                            segment.from,
                            segment.to
                        )
                    elseif segment.kind
                        == TT_PRIM_QSPLINE then
                        length = point_distance(
                            segment.from,
                            segment.control
                        ) + point_distance(
                            segment.control,
                            segment.to
                        )
                    else
                        length = point_distance(
                            segment.from,
                            segment.control1
                        ) + point_distance(
                            segment.control1,
                            segment.control2
                        ) + point_distance(
                            segment.control2,
                            segment.to
                        )
                    end

                    local steps = segment.kind
                        == TT_PRIM_LINE
                        and 1
                        or math_max(
                            2,
                            math_min(
                                math_ceil(
                                    length
                                    / FONT_MSDF_FLATNESS
                                ),
                                48
                            )
                        )
                    local previous_x = segment.from.x
                    local previous_y = segment.from.y

                    for step = 1, steps do
                        local x, y = evaluate_segment(
                            segment,
                            step / steps
                        )
                        local dx = x - previous_x
                        local dy = y - previous_y

                        if dx * dx + dy * dy > 0.000001 then
                            edges[#edges + 1] = {
                                x0 = previous_x,
                                y0 = previous_y,
                                x1 = x,
                                y1 = y,
                                color = segment.color
                            }
                        end

                        previous_x = x
                        previous_y = y
                    end

                    has_red = has_red
                        or bit_band(segment.color, 1) ~= 0
                    has_green = has_green
                        or bit_band(segment.color, 2) ~= 0
                    has_blue = has_blue
                        or bit_band(segment.color, 4) ~= 0
                end
            end

            assert(
                #edges > 0
                    and has_red
                    and has_green
                    and has_blue,
                string_format(
                    'Incomplete MSDF edges for U+%04X',
                    code_unit
                )
            )

            return edges
        end

        local function edge_distance(edge, x, y)
            local dx = edge.x1 - edge.x0
            local dy = edge.y1 - edge.y0
            local length_squared = dx * dx + dy * dy
            local t = (
                (x - edge.x0) * dx
                + (y - edge.y0) * dy
            ) / length_squared

            t = math_max(0.0, math_min(t, 1.0))

            local nearest_x = edge.x0 + dx * t
            local nearest_y = edge.y0 + dy * t
            local offset_x = x - nearest_x
            local offset_y = y - nearest_y

            return math_sqrt(
                offset_x * offset_x
                + offset_y * offset_y
            )
        end

        local function median3(a, b, c)
            return a + b + c
                - math_min(a, b, c)
                - math_max(a, b, c)
        end

        local function sample_signed_distance(edges, x, y)
            local red_distance = math_huge
            local green_distance = math_huge
            local blue_distance = math_huge
            local inside = false

            for i = 1, #edges do
                local edge = edges[i]
                local distance = edge_distance(edge, x, y)

                if bit_band(edge.color, 1) ~= 0 then
                    red_distance = math_min(
                        red_distance,
                        distance
                    )
                end

                if bit_band(edge.color, 2) ~= 0 then
                    green_distance = math_min(
                        green_distance,
                        distance
                    )
                end

                if bit_band(edge.color, 4) ~= 0 then
                    blue_distance = math_min(
                        blue_distance,
                        distance
                    )
                end

                if (edge.y0 > y) ~= (edge.y1 > y)
                    and x < (
                        edge.x1 - edge.x0
                    ) * (y - edge.y0)
                        / (edge.y1 - edge.y0)
                        + edge.x0 then
                    inside = not inside
                end
            end

            local sign = inside and 1.0 or -1.0
            local red = clamp_unit(
                0.5
                + sign * red_distance / FONT_MSDF_RANGE
            )
            local green = clamp_unit(
                0.5
                + sign * green_distance / FONT_MSDF_RANGE
            )
            local blue = clamp_unit(
                0.5
                + sign * blue_distance / FONT_MSDF_RANGE
            )

            return (
                median3(red, green, blue) - 0.5
            ) * FONT_MSDF_RANGE
        end

        local function create_glyph(code_unit)
            local metrics = ffi.new(glyph_metrics_t)
            local outline_format =
                GGO_NATIVE + GGO_UNHINTED
            local byte_count = tonumber(get_glyph_outline_w(
                font_dc,
                code_unit,
                outline_format,
                metrics,
                0,
                nil,
                glyph_matrix
            ))

            assert(
                byte_count ~= GDI_ERROR,
                string_format(
                    'Unable to measure MSDF glyph U+%04X',
                    code_unit
                )
            )

            local origin_x =
                tonumber(metrics.origin.x)
                / FONT_RASTER_SCALE
            local origin_y = (
                raster_font_ascent
                - tonumber(metrics.origin.y)
            ) / FONT_RASTER_SCALE
            local black_box_width =
                tonumber(metrics.black_box_x)
                / FONT_RASTER_SCALE
            local black_box_height =
                tonumber(metrics.black_box_y)
                / FONT_RASTER_SCALE
            local logical_left = math_floor(origin_x)
            local logical_top = math_floor(origin_y)
            local glyph = {
                advance = round(
                    tonumber(metrics.advance_x)
                    / FONT_RASTER_SCALE
                ),
                offset_x = logical_left,
                offset_y = logical_top,
                width = math_max(
                    math_ceil(
                        origin_x + black_box_width
                    ) - logical_left,
                    0
                ),
                height = math_max(
                    math_ceil(
                        origin_y + black_box_height
                    ) - logical_top,
                    0
                )
            }

            if byte_count > 0 then
                local source = ffi.new(
                    'uint8_t[?]',
                    byte_count
                )
                local loaded_bytes = tonumber(get_glyph_outline_w(
                    font_dc,
                    code_unit,
                    outline_format,
                    metrics,
                    byte_count,
                    source,
                    glyph_matrix
                ))

                assert(
                    loaded_bytes == byte_count,
                    string_format(
                        'Unable to load MSDF outline U+%04X',
                        code_unit
                    )
                )

                local source_pointer = ffi.cast(
                    'const uint8_t*',
                    source
                )
                local contours = parse_native_outline(
                    source_pointer,
                    byte_count,
                    code_unit
                )
                local edges = flatten_outline(
                    contours,
                    code_unit
                )
                local texture_left =
                    math_floor(origin_x)
                    - MSDF_TEXTURE_PADDING
                local texture_top =
                    math_floor(origin_y)
                    - MSDF_TEXTURE_PADDING
                local texture_right = math_ceil(
                    origin_x + black_box_width
                ) + MSDF_TEXTURE_PADDING
                local texture_bottom = math_ceil(
                    origin_y + black_box_height
                ) + MSDF_TEXTURE_PADDING
                local draw_width =
                    texture_right - texture_left
                local draw_height =
                    texture_bottom - texture_top
                local texture_size =
                    draw_width * draw_height * 4
                local fill_rgba = ffi.new(
                    'uint8_t[?]',
                    texture_size
                )
                local outline_rgba = ffi.new(
                    'uint8_t[?]',
                    texture_size
                )
                local gamesense_outline_rgba = ffi.new(
                    'uint8_t[?]',
                    texture_size
                )

                assert(
                    draw_width > 0 and draw_height > 0,
                    string_format(
                        'Invalid MSDF texture U+%04X',
                        code_unit
                    )
                )

                local sample_count =
                    FONT_MSDF_SUPERSAMPLE
                    * FONT_MSDF_SUPERSAMPLE

                for y = 0, draw_height - 1 do
                    for x = 0, draw_width - 1 do
                        local fill_coverage_sum = 0.0
                        local outline_coverage_sum = 0.0
                        local gamesense_outline_coverage_sum = 0.0

                        for subpixel_y = 0,
                            FONT_MSDF_SUPERSAMPLE - 1 do
                            for subpixel_x = 0,
                                FONT_MSDF_SUPERSAMPLE - 1 do
                                local sample_x =
                                    texture_left
                                    + x
                                    + (
                                        subpixel_x + 0.5
                                    ) / FONT_MSDF_SUPERSAMPLE
                                local sample_y =
                                    texture_top
                                    + y
                                    + (
                                        subpixel_y + 0.5
                                    ) / FONT_MSDF_SUPERSAMPLE
                                local signed_distance =
                                    sample_signed_distance(
                                        edges,
                                        sample_x,
                                        sample_y
                                    )
                                local fill_coverage =
                                    clamp_unit(
                                        signed_distance + 0.5
                                    )
                                local outer_coverage =
                                    clamp_unit(
                                        signed_distance
                                        + FONT_OUTLINE_WIDTH
                                        + 0.5
                                    )
                                local gamesense_outer_coverage =
                                    clamp_unit(
                                        signed_distance
                                        + FONT_GAMESENSE_OUTLINE_WIDTH
                                        + 0.22
                                        + 0.5
                                    )
                                local gamesense_inner_coverage =
                                    clamp_unit(
                                        signed_distance
                                        + 0.22
                                        + 0.5
                                    )

                                fill_coverage_sum =
                                    fill_coverage_sum
                                    + fill_coverage

                                outline_coverage_sum =
                                    outline_coverage_sum
                                    + clamp_unit(
                                        outer_coverage
                                        - fill_coverage
                                    )
                                gamesense_outline_coverage_sum =
                                    gamesense_outline_coverage_sum
                                    + clamp_unit(
                                        gamesense_outer_coverage
                                        - gamesense_inner_coverage
                                    )
                            end
                        end

                        local fill_coverage =
                            fill_coverage_sum / sample_count
                        local outline_coverage =
                            outline_coverage_sum / sample_count
                        local gamesense_outline_coverage =
                            gamesense_outline_coverage_sum
                            / sample_count
                        local fill_alpha = round(
                            math_pow(
                                fill_coverage,
                                FONT_MSDF_GAMMA
                            ) * 255
                        )
                        local outline_alpha = round(
                            math_pow(
                                outline_coverage,
                                FONT_MSDF_GAMMA
                            ) * 255
                        )
                        local gamesense_outline_alpha = round(
                            math_pow(
                                gamesense_outline_coverage,
                                FONT_MSDF_GAMMA
                            ) * 255
                        )
                        local index =
                            (y * draw_width + x) * 4

                        fill_rgba[index] = 255
                        fill_rgba[index + 1] = 255
                        fill_rgba[index + 2] = 255
                        fill_rgba[index + 3] = fill_alpha

                        outline_rgba[index] = 255
                        outline_rgba[index + 1] = 255
                        outline_rgba[index + 2] = 255
                        outline_rgba[index + 3] =
                            outline_alpha

                        gamesense_outline_rgba[index] = 255
                        gamesense_outline_rgba[index + 1] = 255
                        gamesense_outline_rgba[index + 2] = 255
                        gamesense_outline_rgba[index + 3] =
                            gamesense_outline_alpha
                    end
                end

                glyph.texture = renderer.load_rgba(
                    ffi.string(
                        fill_rgba,
                        texture_size
                    ),
                    draw_width,
                    draw_height
                )
                glyph.outline_texture = renderer.load_rgba(
                    ffi.string(
                        outline_rgba,
                        texture_size
                    ),
                    draw_width,
                    draw_height
                )
                glyph.gamesense_outline_texture = renderer.load_rgba(
                    ffi.string(
                        gamesense_outline_rgba,
                        texture_size
                    ),
                    draw_width,
                    draw_height
                )

                assert(
                    glyph.texture ~= nil
                        and glyph.texture ~= 0
                        and glyph.outline_texture ~= nil
                        and glyph.outline_texture ~= 0
                        and glyph.gamesense_outline_texture ~= nil
                        and glyph.gamesense_outline_texture ~= 0,
                    string_format(
                        'Unable to upload MSDF glyph U+%04X',
                        code_unit
                    )
                )

                glyph.texture_width = draw_width
                glyph.texture_height = draw_height
                glyph.texture_offset_x = texture_left
                glyph.texture_offset_y = texture_top
            end

            glyph_cache[code_unit] = glyph

            return glyph
        end

        local function get_glyph(code_unit)
            return glyph_cache[code_unit]
                or create_glyph(code_unit)
        end

        local function is_glyph_cached(code_unit)
            return glyph_cache[code_unit] ~= nil
        end

        local function convert_msdf_text(text)
            local converted = ilocalize.ansi_to_unicode(
                text,
                unicode_buffer,
                2048
            )

            assert(
                converted > 0,
                'Unable to convert logging text to Unicode'
            )

            return unicode_buffer
        end

        local function append_missing_text_glyphs(
            text,
            glyphs,
            seen
        )
            local buffer = convert_msdf_text(text)
            local index = 0

            while index < 2047 and buffer[index] ~= 0 do
                local code_unit = tonumber(buffer[index])

                if not is_glyph_cached(code_unit)
                    and not seen[code_unit] then
                    seen[code_unit] = true
                    glyphs[#glyphs + 1] = code_unit
                end

                index = index + 1
            end
        end

        local function collect_missing_log_glyphs(text)
            local source_segments, count = text_fmt.color(text)
            local glyphs = { }
            local seen = { }

            for i = 1, count do
                append_missing_text_glyphs(
                    source_segments[i][1],
                    glyphs,
                    seen
                )
            end

            return glyphs
        end

        local function build_warmup_glyphs()
            local glyphs = { }
            local seen = { }

            append_missing_text_glyphs(
                'Hit Missed shot due to in the for damage health remaining Knifed Burnt Naded hurt bought Dormant accuracy resolver spread prediction death player target stomach head chest arms legs neck gear weapon',
                glyphs,
                seen
            )

            for code_unit = 32, 126 do
                if not is_glyph_cached(code_unit)
                    and not seen[code_unit] then
                    seen[code_unit] = true
                    glyphs[#glyphs + 1] = code_unit
                end
            end

            return glyphs, seen
        end

        return {
            get_glyph = get_glyph,
            is_glyph_cached = is_glyph_cached,
            convert_text = convert_msdf_text,
            append_missing_text_glyphs =
                append_missing_text_glyphs,
            collect_missing_log_glyphs =
                collect_missing_log_glyphs,
            build_warmup_glyphs = build_warmup_glyphs
        }
        end)()

        local get_glyph = msdf_font.get_glyph
        local convert_log_text = msdf_font.convert_text

        local warmed = false
        local warm_list, warm_index
        local function warmup()
            if warmed then
                return
            end
            warmed = true
            local glyphs = warm_list or msdf_font.build_warmup_glyphs()
            for i = warm_index or 1, #glyphs do
                get_glyph(glyphs[i])
            end
        end

        local function warm_step(budget)
            if warmed then
                return true
            end
            if not warm_list then
                warm_list = msdf_font.build_warmup_glyphs()
                warm_index = 1
            end
            while budget > 0 and warm_index <= #warm_list do
                get_glyph(warm_list[warm_index])
                warm_index = warm_index + 1
                budget = budget - 1
            end
            if warm_index > #warm_list then
                warmed = true
            end
            return warmed
        end

        local function measure_msdf(text, scale)
            warmup()
            scale = scale or 1
            local buffer = convert_log_text(text)
            local cursor = 0
            local width = 0
            local index = 0

            while index < 2047 and buffer[index] ~= 0 do
                local glyph = get_glyph(tonumber(buffer[index]))
                width = math_max(width, cursor + glyph.offset_x + glyph.width)
                cursor = cursor + glyph.advance
                index = index + 1
            end

            return math_max(width, cursor) * scale, font_tall * scale
        end

        local function draw_msdf(x, y, r, g, b, a, text, scale, outline)
            warmup()
            scale = scale or 1
            local buffer = convert_log_text(text)
            local cursor = x
            local index = 0
            local draw_alpha = round(a)

            while index < 2047 and buffer[index] ~= 0 do
                local glyph = get_glyph(tonumber(buffer[index]))
                local texture = outline
                    and glyph.gamesense_outline_texture
                    or glyph.texture
                if texture ~= nil and draw_alpha > 0 then
                    renderer.texture(
                        texture,
                        round(cursor + glyph.texture_offset_x * scale),
                        round(y + glyph.texture_offset_y * scale),
                        math_max(round(glyph.texture_width * scale), 1),
                        math_max(round(glyph.texture_height * scale), 1),
                        r, g, b, draw_alpha,
                        'f'
                    )
                end

                cursor = cursor + glyph.advance * scale
                index = index + 1
            end
        end

        local function strip_codes(text)
            text = tostring(text or "")
            text = string_gsub(text, "\aDEFAULT", "")
            text = string_gsub(text, "\a%x%x%x%x%x%x%x%x", "")
            text = string_gsub(text, "\a%x%x%x%x%x%x", "")
            return text
        end

        local function draw_colored(x, y, r, g, b, a, flags, max_width, text, scale, outline)
            flags = flags or ""
            scale = scale or 1
            text = tostring(text or "")
            if text == "" or a <= 0 then
                return
            end

            local centered = string_find(flags, "c", 1, true)
            local right_aligned = not centered and string_find(flags, "r", 1, true)
            if not string_find(text, "\a", 1, true) then
                if centered then
                    x = x - measure_msdf(text, scale) * 0.5
                elseif right_aligned then
                    x = x - measure_msdf(text, scale)
                end
                if outline then
                    draw_msdf(x, y, 0, 0, 0, a, text, scale, true)
                end
                draw_msdf(x, y, r, g, b, a, text, scale, false)
                return
            end

            local segs, n = text_fmt.color(text)
            local total_w = 0
            local pieces = {}

            for i = 1, n do
                local t = segs[i][1]
                local hex = segs[i][2]
                local sr, sg, sb, sa = r, g, b, 255
                if hex and #hex >= 6 then
                    sr, sg, sb, sa = utils.from_hex(hex)
                end
                local w = measure_msdf(t, scale)
                pieces[i] = { t, sr, sg, sb, sa, w }
                total_w = total_w + w
            end

            local ox = x
            if centered then
                ox = x - total_w * 0.5
            elseif right_aligned then
                ox = x - total_w
            end

            local cursor = ox
            for i = 1, n do
                local p = pieces[i]
                if max_width and max_width > 0 and (cursor - ox) >= max_width then
                    break
                end
                local hex = segs[i][2]
                local da = a
                if hex and #hex >= 8 then
                    da = p[5]
                end
                if outline then
                    draw_msdf(cursor, y, 0, 0, 0, da, p[1], scale, true)
                end
                draw_msdf(cursor, y, p[2], p[3], p[4], da, p[1], scale, false)
                cursor = cursor + p[6]
            end
        end

        return {
            warm_step = warm_step,
            ready = function() return warmed end,
            height = function()
                warmup()
                return font_tall
            end,
            measure = function(text, scale)
                return measure_msdf(strip_codes(text), scale)
            end,
            draw = function(x, y, r, g, b, a, flags, max_width, text, scale, outline)
                draw_colored(x, y, r, g, b, a, flags, max_width, text, scale, outline)
            end
        }
end)()
        end

        local classic_wf = nil
        local function get_widget_font()
            if classic_wf == nil then
                local ok, mod = pcall(create_widget_font_module)
                classic_wf = (ok and type(mod) == "table" and type(mod.draw) == "function") and mod or false
            end
            if classic_wf and type(classic_wf.ready) == "function" then
                if classic_wf.ready() then return classic_wf end
                local frame = globals.framecount()
                if classic_wf._warm_frame ~= frame then
                    classic_wf._warm_frame = frame
                    pcall(classic_wf.warm_step, 1)
                end
                if classic_wf.ready() then return classic_wf end
                return false
            end
            return classic_wf
        end

        local function rgba(r, g, b, a)
            if g == nil then g, b, a = r, r, 255
            elseif b == nil then a, g, b = g, r, r
            elseif a == nil then a = 255 end
            return { r = r, g = g, b = b, a = a }
        end
        local function alphen(c, a)
            return { r = c.r, g = c.g, b = c.b, a = a }
        end

        local colors = {
            text = rgba(232),
            white = rgba(255),
            black = rgba(0),
            accent = rgba(201, 164, 164),
            panel_l1 = rgba(5, 7, 18, 110),
        }

        local anim_store = setmetatable({}, { __mode = "kv" })
        local frame_delta = 1 / 60
        local function anim_ease(index, t, e)
            e = e or 3
            if index == 1 then
                return 1 - (1 - t) ^ e
            elseif index == 2 then
                return t ^ e
            else
                if t < 0.5 then return 4 * (t ^ e) end
                return 1 - ((-2 * t + 2) ^ e) * 0.5
            end
        end
        local function anim_condition(key, state, speed)
            local cell = key[1] and key or anim_store[key]
            if not cell then
                cell = { state and 1 or 0, state }
                anim_store[key] = cell
            end
            local step = speed or 4
            if type(step) == "table" then step = state and step[1] or step[2] end
            cell[1] = max(0, min(1, cell[1] + frame_delta * abs(step) * (state and 1 or -1)))
            if cell[1] % 1 == 0 or step < 0 then
                return cell[1]
            end
            return anim_ease(state and 1 or 3, cell[1], 3)
        end

        local hud = { card_radius = 6, rail_w = 22 }
        local scale = 1
        local text_flag = ""
        local alpha = 1
        local alpha_stack = {}
        local blur_queue = {}
        local measure_cache = {}
        local measure_count = 0

        function hud.set_dpi(next_scale)
            if next_scale ~= scale then
                measure_cache = {}
                measure_count = 0
            end
            scale = next_scale
            text_flag = scale ~= 1 and "d" or ""
        end
        function hud.get_scale() return scale end
        function hud.push_alpha(v)
            local n = #alpha_stack
            if n >= 255 then return end
            alpha_stack[n + 1] = (alpha_stack[n] or 1) * (tonumber(v) or 1)
            alpha = alpha_stack[n + 1]
        end
        function hud.pop_alpha()
            local n = #alpha_stack
            if n <= 0 then alpha = 1; return end
            alpha_stack[n] = nil
            n = n - 1
            alpha = n == 0 and 1 or alpha_stack[n] or 1
        end
        function hud.begin_frame()
            alpha = 1
            alpha_stack = {}
            for i = 1, #blur_queue do
                local b = blur_queue[i]
                if b and renderer.blur then
                    renderer.blur(b[1], b[2], b[3], b[4])
                end
            end
            blur_queue = {}
        end
        function hud.blur(x, y, w, h, strength)
            local lp = entity.get_local_player()
            if not lp or lp <= 0 then return end
            if (strength or 1) * alpha <= 0.25 then return end
            blur_queue[#blur_queue + 1] = { floor(x * scale), floor(y * scale), floor(w * scale), floor(h * scale) }
        end
        function hud.rectangle(x, y, w, h, color, radius)
            x, y = floor(x * scale), floor(y * scale)
            w, h = floor(w * scale), floor(h * scale)
            radius = radius and floor(radius * scale) or 0
            local r, g, b, a = color.r, color.g, color.b, color.a * alpha
            if w <= 0 or h <= 0 or a <= 0 then return end
            radius = max(0, min(radius, floor(w * 0.5), floor(h * 0.5)))
            if radius == 0 then
                renderer.rectangle(x, y, w, h, r, g, b, a)
                return
            end
            renderer.circle(x + radius, y + radius, r, g, b, a, radius, 180, 0.25)
            renderer.rectangle(x + radius, y, w - radius * 2, radius, r, g, b, a)
            renderer.circle(x + w - radius, y + radius, r, g, b, a, radius, 90, 0.25)
            renderer.rectangle(x, y + radius, w, h - radius * 2, r, g, b, a)
            renderer.circle(x + radius, y + h - radius, r, g, b, a, radius, 270, 0.25)
            renderer.rectangle(x + radius, y + h - radius, w - radius * 2, radius, r, g, b, a)
            renderer.circle(x + w - radius, y + h - radius, r, g, b, a, radius, 0, 0.25)
        end
        function hud.rect_outline(x, y, w, h, color, radius, thickness)
            x, y = floor(x * scale), floor(y * scale)
            w, h = floor(w * scale), floor(h * scale)
            radius = radius and floor(radius * scale) or 0
            local t = thickness and floor(thickness * scale) or 1
            local r, g, b, a = color.r, color.g, color.b, color.a * alpha
            if w <= 0 or h <= 0 or a <= 0 then return end
            if radius == 0 then
                renderer.rectangle(x, y, w - t, t, r, g, b, a)
                renderer.rectangle(x, y + t, t, h - t, r, g, b, a)
                renderer.rectangle(x + w - t, y, t, h - t, r, g, b, a)
                renderer.rectangle(x + t, y + h - t, w - t, t, r, g, b, a)
                return
            end
            renderer.circle_outline(x + radius, y + radius, r, g, b, a, radius, 180, 0.25, t)
            renderer.rectangle(x + radius, y, w - radius * 2, t, r, g, b, a)
            renderer.circle_outline(x + w - radius, y + radius, r, g, b, a, radius, 270, 0.25, t)
            renderer.rectangle(x, y + radius, t, h - radius * 2, r, g, b, a)
            renderer.circle_outline(x + radius, y + h - radius, r, g, b, a, radius, 90, 0.25, t)
            renderer.rectangle(x + radius, y + h - t, w - radius * 2, t, r, g, b, a)
            renderer.circle_outline(x + w - radius, y + h - radius, r, g, b, a, radius, 0, 0.25, t)
            renderer.rectangle(x + w - t, y + radius, t, h - radius * 2, r, g, b, a)
        end
        function hud.line(x1, y1, x2, y2, color)
            renderer.line(floor(x1 * scale), floor(y1 * scale), floor(x2 * scale), floor(y2 * scale),
                color.r, color.g, color.b, color.a * alpha)
        end
        function hud.texture(tex, x, y, w, h, color, mode)
            if not tex then return end
            renderer.texture(tex, floor(x * scale), floor(y * scale), floor(w * scale), floor(h * scale),
                color.r, color.g, color.b, color.a * alpha, mode or "f")
        end
        function hud.text(x, y, color, flags, max_width, text)
            flags = flags or ""
            local wf = not flags:find("-", 1, true) and get_widget_font()
            if wf then
                wf.draw(x * scale, y * scale, color.r, color.g, color.b, color.a * alpha, flags, max_width or 0, tostring(text or ""))
                return
            end
            renderer.text(x * scale, y * scale, color.r, color.g, color.b, color.a * alpha, flags .. text_flag, max_width or 0, tostring(text or ""))
        end
        function hud.measure_text(flags, text)
            if not text or text == "" then return 0, 0 end
            flags = flags or ""
            local wf = not flags:find("-", 1, true) and get_widget_font()
            local key = (wf and "w:" or "n:") .. flags .. ":" .. text
            local entry = measure_cache[key]
            if not entry then
                local plain = text:gsub("\a%x%x%x%x%x%x%x%x", ""):gsub("\a%x%x%x%x%x%x", "")
                local w, h
                if wf then w, h = wf.measure(plain) else w, h = renderer.measure_text(flags, plain) end
                if w == 0 then return w, h end
                if measure_count >= 256 then
                    measure_cache = {}
                    measure_count = 0
                end
                entry = { w, h }
                measure_cache[key] = entry
                measure_count = measure_count + 1
            end
            return entry[1], entry[2]
        end
        function hud.row_text_y(y, h)
            h = h or 22
            local font_h = 12
            local wf = get_widget_font()
            if wf and wf.height then font_h = wf.height() or 12 end
            return y + max(0, floor((h - font_h) * 0.5 + 0.5))
        end
        function hud.classic_card(x, y, w, h, options)
            options = options or {}
            local radius = options.radius or hud.card_radius
            local inset = min(3, max(0, radius * 0.35))
            local rail = tonumber(options.rail) or 0
            if options.glow ~= false then
                hud.rectangle(x + 1, y + 2, w, h, alphen(colors.black, 20), radius)
                hud.rectangle(x - 2, y - 1, w + 4, h + 6, alphen(colors.black, 10), radius + 2)
                hud.rectangle(x - 5, y - 3, w + 10, h + 11, alphen(colors.black, 5), radius + 4)
            end
            hud.blur(x + inset, y + inset, w - inset * 2, h - inset * 2, 1)
            hud.rectangle(x, y, w, h, options.bg or colors.panel_l1, radius)
            if rail > 0 and rail + 8 < w then
                local rx, ry, rh = x + 1, y + 1, h - 2
                local rail_radius = max(0, radius - 1)
                hud.rectangle(rx, ry, rail, rh, alphen(colors.black, 48), rail_radius)
                hud.rect_outline(rx, ry, rail, rh, alphen(colors.white, 28), rail_radius, 1)
                if options.icon then
                    local iw = options.icon_w or 12
                    local ih = options.icon_h or iw
                    hud.texture(options.icon, rx + (rail - iw) * 0.5, ry + (rh - ih) * 0.5, iw, ih, options.icon_color or colors.accent)
                end
            end
            hud.rect_outline(x, y, w, h, alphen(colors.white, 38), radius, 1)
        end

        local function get_weekday()
            local os_lib = rawget(_G, "os")
            if os_lib and os_lib.date then
                local ok, day = pcall(os_lib.date, "%A")
                if ok and type(day) == "string" and day ~= "" then return day end
                if type(client.unix_time) == "function" then
                    ok, day = pcall(os_lib.date, "%A", client.unix_time())
                    if ok and type(day) == "string" and day ~= "" then return day end
                end
            end
            if type(client.unix_time) == "function" then
                local now = client.unix_time()
                if type(now) == "number" then
                    return WM_WEEKDAYS[(floor(now / 86400) + 4) % 7 + 1] or ""
                end
            end
            return ""
        end

        local wm = {
            progress = { 0 }, align = 2, x = 0, y = 24, w = 160, h = 24, alpha = 0,
            logo = 0, logop = { 0 }, logo_layout = 0, logo_layoutp = { 0 },
            logo_text = 0, logo_textp = { 0 }, logo_text_layout = 0, logo_text_layoutp = { 0 },
            items = { { 0, {}, {} }, { 0, {}, {} }, { 0, {}, {} }, { 0, {}, {} } },
        }
        local logo_label = script_info.name:lower() .. " " .. script_info.version:lower()

        local function has_el(settings, name)
            return settings.elements:get(name) == true
        end
        local function has_any_elements(settings)
            return has_el(settings, "Username") or has_el(settings, "Build") or has_el(settings, "Time") or has_el(settings, "Ping")
        end
        local function logo_icon_size()
            local iw = 18
            local ih = max(1, floor(18 * 417 / 599 + 0.5))
            return iw, ih, max(hud.rail_w, iw + 4)
        end
        local function push_slot(slots, kind, cw, mix, extra)
            extra = extra or {}
            local layout = extra.layout_mix or mix or 0
            if (not mix or mix <= 0.001) and layout <= 0.001 then return end
            cw = cw or 0
            if cw <= 0 and kind ~= "logo" then return end
            local pad = extra.seg_pad ~= nil and extra.seg_pad or (extra.logo_only and 0 or 3)
            local icon_span = kind ~= "logo" and (13 + 4) or 0
            local sw = icon_span + pad * 2 + cw
            local reveal = sw > 0 and (cw + pad) / sw or 1
            local t = amnesia_ui.clamp((layout - reveal) / max(0.001, 1 - reveal), 0, 1)
            local paint_mix = extra.logo_only and mix or min(mix or 0, t)
            slots[#slots + 1] = {
                kind = kind, cw = cw, icon_span = icon_span, sw = sw,
                mix = mix, layout_mix = layout, paint_mix = paint_mix, extra = extra,
            }
        end
        local function separator_layout(slots, i)
            if not slots[i] or not slots[i + 1] then return 0 end
            local total = 0
            for a = 1, i do
                for b = i + 1, #slots do
                    local weight = min(slots[a].layout_mix, slots[b].layout_mix)
                    for k = a + 1, b - 1 do
                        weight = weight * (1 - slots[k].layout_mix)
                    end
                    total = total + weight / (b - a)
                end
            end
            return amnesia_ui.clamp(total, 0, 1)
        end
        local function slot_icon(kind)
            if kind == "username" then return watermark_textures.user
            elseif kind == "build" then return watermark_textures.build
            elseif kind == "time" then return watermark_textures.time
            elseif kind == "day" then return watermark_textures.weekday
            elseif kind == "ping" then return watermark_textures.ping end
            return nil
        end

        function classic_wm_mod.render(settings, enabled, sw)
            local abs_ft = globals.absoluteframetime()
            frame_delta = (type(abs_ft) == "number" and abs_ft > 0 and abs_ft == abs_ft) and min(abs_ft, 0.1) or (1 / 60)
            local dpi = amnesia_ui.get_dpi_scale()
            hud.set_dpi(dpi)
            hud.begin_frame()

            local ar, ag, ab = helps.get_accent_rgb()
            colors.accent = rgba(ar or 201, ag or 164, ab or 164, 255)

            local has = has_any_elements(settings)
            local hide_logo = settings.hide_logo:get() == true
            local show_logo = not (hide_logo and has)
            wm.logo = anim_condition(wm.logop, show_logo)
            wm.logo_layout = anim_condition(wm.logo_layoutp, show_logo or wm.logo > 0)
            local show_text = show_logo and has and not (hide_logo and not has)
            wm.logo_text = anim_condition(wm.logo_textp, show_text)
            wm.logo_text_layout = anim_condition(wm.logo_text_layoutp, show_text or wm.logo_text > 0)

            local slots = {}
            if wm.logo > 0 or wm.logo_layout > 0 then
                local text_w = hud.measure_text("", logo_label)
                local layout = wm.logo_text_layout or 0
                local threshold = text_w > 0 and max(0, 1 - 3 / text_w) or 1
                local reveal = amnesia_ui.clamp((layout - threshold) / max(0.001, 1 - threshold), 0, 1)
                local text_mix = min(wm.logo_text or 0, reveal)
                push_slot(slots, "logo", text_w * layout, wm.logo, {
                    layout_mix = wm.logo_layout, logo_only = layout <= 0.001,
                    text_mix = text_mix, seg_pad = 3 * layout,
                })
            end

            local items = wm.items
            local user_shown = has_el(settings, "Username")
            local uname = script_info.user
            local user_w = hud.measure_text("", uname)
            local build_shown = has_el(settings, "Build")
            local build_name = script_info.version
            local build_w = hud.measure_text("", build_name)

            items[1][1] = anim_condition(items[1][3], user_shown)
            items[2][1] = anim_condition(items[2][3], build_shown)
            local user_layout = anim_condition(items[1][2], user_shown or items[1][1] > 0)
            local build_layout = anim_condition(items[2][2], build_shown or items[2][1] > 0)

            local combined = (user_shown or items[1][1] > 0) and (build_shown or items[2][1] > 0)
            if combined then
                user_w = user_w + (hud.measure_text("", WM_DASH) + build_w) * build_layout
            end
            push_slot(slots, "username", user_w, items[1][1], {
                layout_mix = user_layout, uname = uname,
                build = combined and build_name or nil, dash = WM_DASH, build_mix = items[2][1],
            })
            if not combined then
                push_slot(slots, "build", build_w, items[2][1], { layout_mix = build_layout, text = build_name })
            end

            local hours, minutes = client.system_time()
            hours, minutes = hours or 0, minutes or 0
            local time_text
            if settings.time_format:get() == "12h" then
                local suffix = hours >= 12 and "PM" or "AM"
                local h12 = hours % 12
                if h12 == 0 then h12 = 12 end
                time_text = string.format("%02d:%02d %s", h12, minutes, suffix)
            else
                time_text = string.format("%02d:%02d", hours, minutes)
            end
            local day = get_weekday()
            local time_shown = has_el(settings, "Time")
            items[3][1] = anim_condition(items[3][3], time_shown)
            local time_layout = anim_condition(items[3][2], time_shown or items[3][1] > 0)
            push_slot(slots, "time", hud.measure_text("", time_text), items[3][1], { layout_mix = time_layout, text = time_text })
            if day ~= "" then
                push_slot(slots, "day", hud.measure_text("", day), items[3][1], { layout_mix = time_layout, text = day })
            end

            local ms = (client.latency() or 0) * 1000
            local ping_text = string.format("%dms", ms)
            local ping_shown = ms > 5 and has_el(settings, "Ping")
            items[4][1] = anim_condition(items[4][3], ping_shown)
            local ping_layout = anim_condition(items[4][2], ping_shown or items[4][1] > 0)
            push_slot(slots, "ping", hud.measure_text("", ping_text), items[4][1], { layout_mix = ping_layout, text = ping_text })

            local rail = 0
            if (wm.logo_layout or 0) > 0.001 then
                local _, _, r_w = logo_icon_size()
                rail = r_w
            end
            local width = rail + 4
            for i = 1, #slots do
                width = width + slots[i].sw * slots[i].layout_mix
                if i < #slots then
                    width = width + 12 * separator_layout(slots, i)
                end
            end
            width = width + 4
            if rail > 0 then width = max(width, rail + 14) end
            wm.w = width
            wm.h = 24
            wm.alpha = anim_condition(wm.progress, enabled, 3)
            if wm.alpha <= 0.001 then return end

            local anchor = (sw / scale) - 24
            local x = anchor - wm.w * wm.alpha
            local right = anchor + wm.w * (1 - wm.alpha)
            local left_px, right_px = floor(x * scale + 0.5), floor(right * scale + 0.5)
            x = left_px / scale
            local w = max(0, right_px - left_px) / scale
            local card_y, card_h = wm.y + 1, wm.h - 2

            hud.push_alpha(wm.alpha)
            if settings.girl:get() and wm.w > 0 then
                local girl_tex, girl_info = get_selene_girl_texture()
                if girl_tex then
                    local k = 30 / max(girl_info.height, 1)
                    local dw, dh = girl_info.width * k, girl_info.height * k
                    hud.texture(girl_tex, floor(x + w - dw - 3 + 0.5), floor(card_y - dh + 1 + 0.5), dw, dh, colors.white, "f")
                end
            end
            if w > 0.5 then
                local opts = { rail = rail }
                if rail > 0 then
                    local iw, ih = logo_icon_size()
                    if helps.is_xmas_theme() and watermark_textures.snowflake then
                        local sf_sz = math.min(iw, ih)
                        opts.icon, opts.icon_w, opts.icon_h, opts.icon_color = watermark_textures.snowflake, sf_sz, sf_sz, rgba(160, 224, 255, 255)
                    else
                        opts.icon, opts.icon_w, opts.icon_h, opts.icon_color = watermark_textures.logo, iw, ih, colors.white
                    end
                end
                hud.classic_card(x, card_y, w, card_h, opts)
            end

            local function paint_one(slot, sx)
                if slot.paint_mix <= 0.001 then return end
                hud.push_alpha(slot.paint_mix)
                if slot.kind ~= "logo" then
                    local ic = slot_icon(slot.kind)
                    if ic then
                        hud.texture(ic, sx, card_y + (card_h - 13) * 0.5, 13, 13, colors.accent)
                    end
                end
                local tx = sx + (slot.icon_span or 0)
                local ty = hud.row_text_y(card_y, 22)
                local mix = slot.paint_mix or slot.mix
                local extra = slot.extra or {}
                if slot.kind == "logo" then
                    if mix > 0.001 and not extra.logo_only and (extra.text_mix or 0) > 0.001 then
                        hud.push_alpha(extra.text_mix)
                        hud.text(tx, ty, alphen(colors.text, floor(235 * mix)), "", 0, logo_label)
                        hud.pop_alpha()
                    end
                elseif slot.kind == "username" then
                    hud.text(tx, ty, alphen(colors.text, floor(235 * mix)), "", 0, extra.uname)
                    if extra.build and extra.build ~= "" then
                        local name_w = hud.measure_text("", extra.uname)
                        hud.text(tx + name_w, ty, alphen(colors.text, floor(128 * (extra.build_mix or mix))), "", 0, (extra.dash or WM_DASH) .. extra.build)
                    end
                elseif slot.kind == "build" or slot.kind == "day" then
                    hud.text(tx, ty, alphen(colors.text, floor(128 * mix)), "", 0, extra.text)
                else
                    hud.text(tx, ty, alphen(colors.text, floor(235 * mix)), "", 0, extra.text)
                end
                hud.pop_alpha()
            end

            local function paint_sep(i, sx)
                local mix = min(slots[i].paint_mix, slots[i + 1].paint_mix)
                if mix <= 0.001 then return end
                hud.push_alpha(mix)
                hud.line(sx + 3, card_y + 5, sx - 3, card_y + 22 - 5, alphen(colors.white, 52))
                hud.pop_alpha()
            end

            local sx = x + w - 4
            for i = #slots, 1, -1 do
                local slot = slots[i]
                if slot.layout_mix > 0.001 then
                    sx = sx - slot.sw * slot.layout_mix
                    paint_one(slot, sx)
                    if i > 1 and slots[i - 1].layout_mix > 0.001 then
                        local share = separator_layout(slots, i - 1)
                        sx = sx - 12 * share
                        paint_sep(i - 1, sx + 6)
                    end
                end
            end
            hud.pop_alpha()
        end
    end

    -- Modern Watermark (1:1 amnesia_deobf.lua)
    local modern_wm_mod = {} do
        local floor, min, max, abs = math.floor, math.min, math.max, math.abs
        local brand_text = script_info.name:lower() .. ".secret"
        local shrink_order = { 2, 1, 6, 5, 4, 3 }

        local state = {
            name = script_info.user,
            name_ready = false,
            next_name = 0,
            build = script_info.version,
            next_sample = 0,
            next_clock = 0,
            dirty = true,
            next_avatar = 0,
            next_persona = 0,
            avatar_mix = 0,
            avatar_opacity = 0,
            avatar = nil,
            avatar_steam_id = nil,
            avatar_enabled = false,
            brand_phase = nil,
            channel_checked = false,
            channel = nil,
            loopback = nil,
            in_game = nil,
            show_build = nil,
            clock_12h = nil,
            progress = 0,
            smoothed_ft = nil,
            brand_blur_blend = 0,
            info_blur_blend = 0,
            brand_tex = nil,
            geom = nil,
            fields = {
                { icon = "user", persona = true },
                { build = true },
                { icon = "gauge-high" },
                { icon = "stopwatch" },
                { icon = "wifi", local_icon = "ethernet" },
                { icon = "clock" },
            },
        }

        local function animate_field(field, text, suffix)
            local old = field.value
            local prev = field.old
            if field.phase == nil or (old and old.text or nil) ~= text or (old and old.suffix or nil) ~= suffix then
                if field.phase and field.phase < 1 and (prev and prev.text or nil) == text and (prev and prev.suffix or nil) == suffix then
                    field.value = prev
                    field.old = old
                    field.phase = 1 - field.phase
                else
                    field.old = old
                    field.phase = field.phase == nil and 1 or 0
                    field.value = nil
                    if text then
                        local w = renderer.measure_text("d", text)
                        local sw = suffix and renderer.measure_text("d", suffix) or 0
                        field.value = { text = text, text_width = w, suffix = suffix, width = w + sw }
                    end
                end
                state.dirty = true
            end
        end

        local function is_loopback_channel()
            if not state.channel_checked then
                state.channel_checked = true
                if type(vtable_bind) == "function" and type(vtable_thunk) == "function" then
                    local ok1, ch = pcall(vtable_bind, "engine.dll", "VEngineClient014", 78, "void*(__thiscall*)(void*)")
                    local ok2, lb = pcall(vtable_thunk, 6, "bool(__thiscall*)(void*)")
                    if ok1 and ok2 then
                        state.channel = ch
                        state.loopback = lb
                    end
                end
            end
            if not state.channel or not state.loopback then return false end
            local ok, ptr = pcall(state.channel)
            if not ok or not ptr or ptr == libs.ffi.NULL then return false end
            local ok2, res = pcall(state.loopback, ptr)
            return ok2 and res == true
        end

        local function get_layout(sw, sh, dpi)
            if state.geom and state.geom.sw == sw and state.geom.sh == sh and state.geom.dpi == dpi then
                return state.geom
            end
            local scale = max(0.8, min(1.6, dpi, sh / 740))
            local function px(v) return floor(v * scale + 0.5) end
            local brand_w, label_h = renderer.measure_text("d", brand_text)
            local brand_pad = px(10)
            local logo_size = px(34)
            local logo_inset = px(6)
            local logo_advance = logo_size - 2 * logo_inset + px(4)
            local mark = {
                sw = sw,
                sh = sh,
                dpi = dpi,
                mark_h = px(28),
                gap = px(5),
                radius = px(8),
                margin = px(12),
                brand_pad = brand_pad,
                brand_full_width = logo_advance + 2 * brand_pad + brand_w,
                info_pad = px(9),
                info_gap = px(10),
                icon_size = px(10),
                icon_gap = px(4),
                avatar_size = px(12),
                label_height = (type(label_h) == "number" and label_h > 0) and label_h or px(12),
                dash_width = max(px(14), renderer.measure_text("d", "\226\128\148") + px(4)),
                dash_gap = px(6),
                dash_h = px(1),
                name_min = px(34),
                metric_min = px(21),
                logo_size = logo_size,
                logo_inset = logo_inset,
                logo_advance = logo_advance,
                font_shift = px(5),
                girl_h = px(28),
                girl_overhang = px(2),
                girl_inset = px(3),
            }
            if state.geom and (state.geom.mark_h ~= mark.mark_h or state.geom.radius ~= mark.radius
                or state.geom.brand_full_width ~= mark.brand_full_width) then
                state.brand_tex = nil
            end
            state.dirty = true
            state.geom = mark
            return mark
        end

        function modern_wm_mod.prepare(settings, now, dt, abs_ft, dpi, sw, sh)
            local enabled = settings.enabled:get() and settings.style:get() == "Modern"
            state.smoothed_ft = state.smoothed_ft
                and (state.smoothed_ft + (min(abs_ft, 1) - state.smoothed_ft) * min(1, dt * 6))
                or min(abs_ft, 1)
            if enabled then
                state.progress = min(1, state.progress + dt * 5)
            else
                state.progress = max(0, state.progress - dt * 5)
            end
            if state.progress <= 0 then
                return nil, 0
            end

            local has_logo = settings.gs_elements:get("Logo") == true
            local has_user = settings.gs_elements:get("Username") == true
            local has_build = settings.gs_elements:get("Build") == true
            local has_fps = settings.gs_elements:get("FPS") == true
            local has_tick = settings.gs_elements:get("Tickrate") == true
            local has_ping = settings.gs_elements:get("Ping") == true
            local has_time = settings.gs_elements:get("Time") == true
            local in_game = (entity.get_local_player() or 0) > 0

            -- Persona name
            if has_user and not state.name_ready and state.next_name <= now then
                state.next_name = now + 2
                local ok, name = pcall(function() return panorama.open().MyPersonaAPI.GetName() end)
                if ok and type(name) == "string" then
                    local clean = name:gsub("%c", " "):match("^%s*(%S.-)%s*$")
                    if clean then
                        state.name_ready = true
                        state.name = clean
                    end
                end
            end

            local fields = state.fields
            local username_val = has_user and state.name or nil
            if fields[1].phase == nil or (fields[1].value and fields[1].value.text or nil) ~= username_val then
                animate_field(fields[1], username_val)
            end
            if state.show_build ~= has_build then
                state.show_build = has_build
                animate_field(fields[2], has_build and state.build or nil)
            end

            local clock_12h = settings.time_format:get() == "12h"
            if not has_time then
                if fields[6].phase == nil or fields[6].value then
                    animate_field(fields[6], nil)
                end
            elseif state.next_clock <= now or clock_12h ~= state.clock_12h then
                state.clock_12h = clock_12h
                state.next_clock = now + 1
                local h, m = client.system_time()
                local t_txt, t_suf = nil, nil
                if type(h) == "number" and h >= 0 and h < 24 and h % 1 == 0
                    and type(m) == "number" and m >= 0 and m < 60 and m % 1 == 0 then
                    if clock_12h then
                        t_txt = string.format("%d:%02d", (h + 11) % 12 + 1, m)
                        t_suf = h < 12 and " AM" or " PM"
                    else
                        t_txt = string.format("%02d:%02d", h, m)
                    end
                end
                animate_field(fields[6], t_txt, t_suf)
            end

            if now >= state.next_sample or in_game ~= state.in_game then
                state.in_game = in_game
                state.next_sample = now + 0.25
                local fps_txt = has_fps and state.smoothed_ft > 0
                    and tostring(floor(min(9999, 1 / state.smoothed_ft + 0.5))) or nil
                local tick_txt, ping_txt = nil, nil
                if in_game and has_tick then
                    local ti = globals.tickinterval()
                    if type(ti) == "number" and ti > 0 and ti <= 1 then
                        tick_txt = tostring(floor(min(1024, 1 / ti + 0.5)))
                    end
                end
                if in_game and has_ping then
                    if is_loopback_channel() then
                        ping_txt = "Local"
                    else
                        local lat = client.latency()
                        if type(lat) == "number" and lat >= 0 and lat < math.huge then
                            ping_txt = floor(min(9999, lat * 1000 + 0.5)) .. " ms"
                        end
                    end
                end
                animate_field(fields[3], fps_txt, fps_txt and " FPS" or nil)
                animate_field(fields[4], tick_txt, tick_txt and " tick" or nil)
                animate_field(fields[5], ping_txt)
            end

            -- Steam avatar crossfade
            local av_wanted = has_user and settings.steam_avatar:get() == true
            if av_wanted and (not state.avatar_enabled or state.next_avatar <= now) then
                if not state.avatar_enabled or state.next_persona <= now then
                    local ok, xuid = pcall(function() return panorama.open().MyPersonaAPI.GetXuid() end)
                    local valid = ok and type(xuid) == "string" and #xuid == 17 and xuid:match("^[1-9]%d+$")
                    state.next_persona = now + (valid and 15 or 2)
                    if valid and xuid ~= state.avatar_steam_id then
                        state.avatar = nil
                        state.avatar_steam_id = xuid
                        state.avatar_opacity = 0
                        state.avatar_mix = 0
                    end
                end
                if state.avatar_steam_id and not state.avatar then
                    state.avatar = amnesia_ui.get_steam_avatar_texture(state.avatar_steam_id, now)
                end
                state.next_avatar = state.avatar and state.next_persona or (now + 2)
            end
            state.avatar_enabled = av_wanted
            local av_target = (av_wanted and state.avatar) and 1 or 0
            if state.avatar_mix ~= av_target then
                state.avatar_mix = av_target == 1 and min(1, state.avatar_mix + dt * 7) or max(0, state.avatar_mix - dt * 7)
                state.avatar_opacity = amnesia_ui.smoothstep(state.avatar_mix)
            end

            local mark = get_layout(sw, sh, dpi)
            local target_logo = has_logo and 1 or 0
            local bp = state.brand_phase
            if bp == nil then bp = target_logo end
            if bp ~= target_logo then
                state.dirty = true
            end
            if state.dirty then
                if bp < target_logo then bp = min(target_logo, bp + dt * 7)
                elseif bp > target_logo then bp = max(target_logo, bp - dt * 7) end
                state.brand_phase = bp
                mark.brand_alpha = amnesia_ui.smoothstep(bp)
                local min_pill_w = mark.radius * 2 + 1
                mark.brand_width = bp > 0 and max(min_pill_w, floor(mark.brand_full_width * mark.brand_alpha + 0.5)) or 0
                local pill_gap = mark.brand_width > 0 and mark.gap or 0
                local max_info_inner = max(0, mark.sw - 2 * mark.margin - mark.brand_width - pill_gap - 2 * mark.info_pad)

                local last_vis = 0
                for i = #fields, 1, -1 do
                    local f = fields[i]
                    if f.value or (f.old and (f.phase or 1) + dt * 7 < 1) then
                        last_vis = i
                        break
                    end
                end
                local user_vis = fields[1].value or (fields[1].old and (fields[1].phase or 1) + dt * 7 < 1)
                local build_vis = fields[2].value or (fields[2].old and (fields[2].phase or 1) + dt * 7 < 1)
                local both_ub = (user_vis ~= nil and user_vis ~= false) and (build_vis ~= nil and build_vis ~= false)

                local total_w = 0
                local still_dirty = bp ~= target_logo
                local w_step = min(1, dt * 23)
                for idx, f in ipairs(fields) do
                    local val, old = f.value, f.old
                    if (val or old) and f.icon_geom ~= mark then
                        f.icon_geom = mark
                        f.texture = f.icon and amnesia_ui.icon_texture(f.icon, mark.icon_size) or nil
                        local iw = f.texture and f.texture.width or 0
                        if f.local_icon then
                            f.local_texture = amnesia_ui.icon_texture(f.local_icon, mark.icon_size)
                            iw = max(mark.icon_size, iw, f.local_texture and f.local_texture.width or 0)
                        elseif f.persona then
                            iw = max(iw, mark.avatar_size)
                        end
                        f.icon_width = iw > 0 and (iw + mark.icon_gap) or 0
                    end
                    f.dash_space = (f.build and both_ub) and (mark.dash_width + mark.dash_gap) or 0
                    f.decoration = (f.icon_width or 0) + f.dash_space
                    local trail = 0
                    if idx < last_vis then
                        trail = (idx == 1 and both_ub) and mark.dash_gap or mark.info_gap
                    end
                    f.trailing = trail
                    local base_w = f.decoration + trail
                    local target_w = val and (base_w + val.width) or 0
                    local cur_w = f.width or target_w
                    f.width = abs(cur_w - target_w) < 0.5 and target_w or (cur_w + (target_w - cur_w) * w_step)
                    f.phase = min(1, (f.phase or 1) + dt * 7)
                    local s = amnesia_ui.smoothstep(f.phase)
                    if not val and old and f.phase < 1 then
                        f.width = max(f.width, base_w + old.width * (1 - s))
                    end
                    f.draw_width = floor(f.width + 0.5)
                    if f.phase == 1 then
                        old = nil
                        f.old = nil
                    end
                    if not old or not val then
                        f.label = val or old
                        f.alpha = val and s or (1 - s)
                        f.icon_alpha = f.alpha
                    else
                        f.label = s < 0.5 and old or val
                        f.alpha = 0.42 + abs(s * 2 - 1) * 0.58
                        f.icon_alpha = 1
                    end
                    still_dirty = still_dirty or f.phase < 1 or f.width ~= target_w
                    total_w = total_w + f.draw_width
                end

                if total_w > max_info_inner then
                    for _, idx in ipairs(shrink_order) do
                        local f = fields[idx]
                        local min_w = idx == 2 and 0 or ((f.decoration or 0) + f.trailing + (idx == 1 and mark.name_min or mark.metric_min))
                        local cut = min(total_w - max_info_inner, max(0, f.draw_width - min_w))
                        f.draw_width = f.draw_width - cut
                        total_w = total_w - cut
                    end
                    for i = #fields, 1, -1 do
                        if total_w == max_info_inner then break end
                        local f = fields[i]
                        local cut = min(total_w - max_info_inner, f.draw_width)
                        f.draw_width = f.draw_width - cut
                        total_w = total_w - cut
                    end
                end

                local info_alpha = 0
                for _, f in ipairs(fields) do
                    if f.label and f.draw_width > f.decoration + f.trailing then
                        info_alpha = max(info_alpha, f.icon_alpha)
                    end
                end
                local info_w = total_w > 0 and max(min_pill_w, 2 * mark.info_pad + total_w) or 0
                mark.info_alpha = info_alpha
                mark.info_width = info_alpha > 0 and info_w or 0
                mark.info_offset = mark.brand_width + (info_w > 0 and pill_gap or 0)
                mark.width = mark.info_offset + info_w
                state.dirty = still_dirty
            end

            if mark.brand_width == 0 and mark.info_width == 0 then
                return nil, 0
            end
            local show_girl = settings.girl:get() and mark.brand_width > 0
            local top_y = show_girl and (mark.margin + mark.girl_h - mark.girl_overhang) or mark.margin
            mark.x = max(mark.margin, mark.sw - mark.margin - mark.width)
            mark.y = top_y
            mark.info_x = mark.x + mark.info_offset
            return mark, amnesia_ui.smoothstep(state.progress)
        end

        function modern_wm_mod.draw(settings, mark, alpha, info_blurred, brand_blurred, dt)
            if not mark or alpha <= 0 then return end
            local blend_step = min(1, dt * 12)
            state.brand_blur_blend = state.brand_blur_blend + ((brand_blurred and 1 or 0) - state.brand_blur_blend) * blend_step
            state.info_blur_blend = state.info_blur_blend + ((info_blurred and 1 or 0) - state.info_blur_blend) * blend_step

            local ar, ag, ab = helps.get_accent_rgb()
            ar, ag, ab = ar or 226, ag or 160, ab or 190
            local mark_h = mark.mark_h
            local radius = mark.radius
            local alpha_u8 = floor(255 * alpha + 0.5)
            local brand_a = floor(alpha_u8 * (mark.brand_alpha or 0) + 0.5)

            if brand_a > 0 and settings.girl:get() then
                local girl_tex, girl_info = get_selene_girl_texture()
                if girl_tex then
                    local anchor_y = mark.y + mark.girl_overhang
                    local gh = min(floor(anchor_y / girl_info.grip), mark.girl_h)
                    local gw = floor(gh * girl_info.width / girl_info.height + 0.5)
                    renderer.texture(girl_tex, mark.x + mark.width - gw - mark.girl_inset,
                        anchor_y - floor(gh * girl_info.grip + 0.5), gw, gh, 255, 255, 255, brand_a, "f")
                end
            end

            local mid_y = mark.y + floor(mark_h / 2)
            local text_y = mid_y - mark.font_shift + floor((1 - alpha) * 4 + 0.5)

            if brand_a > 0 then
                local bw = mark.brand_width
                local bg_a = floor((182 - 36 * state.brand_blur_blend) * alpha * mark.brand_alpha + 0.5)
                if bw == mark.brand_full_width then
                    if state.brand_tex == nil then
                        state.brand_tex = amnesia_ui.make_rounded_texture(bw, mark_h, radius)
                    end
                    if state.brand_tex ~= 0 then
                        renderer.texture(state.brand_tex, mark.x, mark.y, bw, mark_h, 255, 255, 255, bg_a, "f")
                    else
                        renderer.rectangle(mark.x, mark.y, bw, mark_h, 25, 25, 25, bg_a)
                    end
                else
                    amnesia_ui.draw_rounded_rect(mark.x, mark.y, bw, mark_h, radius, bg_a)
                end

                local cx = mark.x + mark.brand_pad
                local use_xmas_sf = helps.is_xmas_theme() and watermark_textures.snowflake
                if use_xmas_sf or watermark_textures.logo then
                    if mark.brand_pad - mark.logo_inset + mark.logo_size <= bw then
                        if use_xmas_sf then
                            local ssz = floor(mark.mark_h * 0.62 + 0.5)
                            local sx0 = cx - mark.logo_inset + floor((mark.logo_size - ssz) / 2)
                            renderer.texture(watermark_textures.snowflake, sx0,
                                mid_y - floor(ssz / 2), ssz, ssz, 155, 222, 255, brand_a, "f")
                        else
                            local lh = floor(mark.logo_size * 417 / 599 + 0.5)
                            renderer.texture(watermark_textures.logo, cx - mark.logo_inset,
                                mid_y - floor(lh / 2), mark.logo_size, lh, 255, 255, 255, brand_a, "f")
                        end
                    end
                    cx = cx + mark.logo_advance
                end
                local avail = mark.x + bw - mark.brand_pad - cx
                if avail > 0 then
                    renderer.text(cx, text_y, 255, 255, 255, brand_a, "d",
                        bw < mark.brand_full_width and avail or 0, brand_text)
                end
            end

            if mark.info_width > 0 then
                local bg_a = floor((182 - 36 * state.info_blur_blend) * alpha * mark.info_alpha + 0.5)
                amnesia_ui.draw_rounded_rect(mark.info_x, mark.y, mark.info_width, mark_h, radius, bg_a)
                local cx = mark.info_x + mark.info_pad
                for _, f in ipairs(state.fields) do
                    local label = f.label
                    local avail = f.draw_width - (f.decoration or 0) - f.trailing
                    if label and avail > 0 then
                        local fx = cx
                        local r, g, b = 255, 255, 255
                        local fa = floor(alpha_u8 * f.alpha + 0.5)
                        if f.build then
                            r, g, b = ar, ag, ab
                            if f.dash_space > 0 then
                                local dy = text_y + floor((mark.label_height - mark.dash_h) / 2)
                                local da = floor(fa * (state.fields[1].alpha or 1) + 0.5)
                                renderer.rectangle(fx, dy, mark.dash_width, mark.dash_h, r, g, b, da)
                                fx = fx + f.dash_space
                            end
                        end
                        local tex = f.texture
                        local av_op = f.persona and state.avatar_opacity or 0
                        local icon_a = alpha_u8 * f.icon_alpha
                        if f.local_icon and label.text == "Local" then
                            tex = f.local_texture
                        end
                        local ir, ig, ib = r, g, b
                        if helps.is_xmas_theme() or (menu.misc.visuals.theme and menu.misc.visuals.theme.mode:get() == "Custom") then
                            ir, ig, ib = ar, ag, ab
                        end
                        if tex and av_op < 1 then
                            local ix = fx + floor((f.icon_width - mark.icon_gap - tex.width) / 2)
                            local iy = text_y + floor((mark.label_height - tex.height) / 2)
                            renderer.texture(tex.id, ix, iy, tex.width, tex.height, ir, ig, ib, floor(icon_a * (1 - av_op) + 0.5), "f")
                        elseif f.local_icon and not tex then
                            local isz = mark.icon_size
                            local bw = max(1, floor(isz / 4))
                            local bx = fx + floor((f.icon_width - mark.icon_gap - bw * 3 - 2) / 2)
                            local by = text_y + floor((mark.label_height + isz) / 2)
                            for bar = 1, 3 do
                                local bh = floor(isz * (bar + 1) / 4 + 0.5)
                                renderer.rectangle(bx + (bar - 1) * (bw + 1), by - bh, bw, bh, r, g, b, floor(icon_a + 0.5))
                            end
                        end
                        if av_op > 0 and state.avatar then
                            local asz = mark.avatar_size
                            local ax = fx + floor((f.icon_width - mark.icon_gap - asz) / 2)
                            local ay = text_y + floor((mark.label_height - asz) / 2)
                            renderer.texture(state.avatar, ax, ay, asz, asz, 255, 255, 255, floor(icon_a * av_op + 0.5), "f")
                        end
                        local tx = fx + (f.icon_width or 0)
                        renderer.text(tx, text_y, r, g, b, fa, "d", avail < label.text_width and avail or 0, label.text)
                        if label.suffix and avail > label.text_width then
                            renderer.text(tx + label.text_width, text_y, 176, 176, 176, fa, "d",
                                avail < label.width and (avail - label.text_width) or 0, label.suffix)
                        end
                    end
                    cx = cx + f.draw_width
                end
            end
        end
    end

    local function render_hud_ui()
        local now = globals.realtime()
        local abs_ft = globals.absoluteframetime()
        local dt = (type(abs_ft) == "number" and abs_ft > 0 and abs_ft == abs_ft) and math.min(abs_ft, 0.1) or (1 / 60)
        local sw, sh = client.screen_size()
        if type(sw) ~= "number" or type(sh) ~= "number" or sw < 220 or sh < 140 then
            amnesia_ui.backdrop.hide()
            return
        end

        local dpi = amnesia_ui.get_dpi_scale()
        local menu_open = ui.is_menu_open()
        local wm_settings = menu.misc.visuals.watermark
        local style = wm_settings.style:get()
        local wm_enabled = wm_settings.enabled:get()

        local modern_mark, modern_alpha = modern_wm_mod.prepare(wm_settings, now, dt, abs_ft > 0 and abs_ft or dt, dpi, sw, sh)
        local ev_margin = modern_mark and modern_mark.margin or math.floor(12 * math.max(0.8, math.min(1.6, dpi, sh / 740)) + 0.5)
        local ev_layout = aimbot_screen_logs.place(now, dpi, menu_open, sw, sh, ev_margin)
        local ev_blur_layout = (ev_layout and aimbot_screen_logs.blur_enabled()) and ev_layout or nil

        local wm_blur_on = modern_mark ~= nil and modern_alpha > 0 and wm_settings.blur:get() == true
        local wm_alpha_u8 = math.floor(modern_alpha * 255 + 0.5)
        local info_blurred, brand_blurred, rows_blur_mask = amnesia_ui.backdrop.position(
            sw, sh,
            modern_mark and modern_mark.info_x or 0,
            modern_mark and modern_mark.y or 0,
            wm_blur_on and modern_mark.info_width or 0,
            modern_mark and modern_mark.mark_h or 0,
            modern_mark and modern_mark.radius or 8,
            modern_mark and modern_mark.x or 0,
            modern_mark and modern_mark.y or 0,
            wm_blur_on and modern_mark.brand_width or 0,
            modern_mark and modern_mark.mark_h or 0,
            ev_blur_layout,
            wm_alpha_u8
        )
        amnesia_ui.backdrop.update(now)

        if modern_mark and modern_alpha > 0 then
            modern_wm_mod.draw(wm_settings, modern_mark, modern_alpha, info_blurred, brand_blurred, dt)
        end
        classic_wm_mod.render(wm_settings, wm_enabled and style == "Classic", sw)
        if ev_layout then
            aimbot_screen_logs.draw(ev_layout, ev_blur_layout and rows_blur_mask or 0)
        end
    end

    local indicator_state_names = {
        Standing = "stand", Running = "run", Walking = "walk",
        Crouching = "crouch", Sneaking = "sneak",
        Air = "air", ["Air Crouch"] = "airc", Shared = "shared",
        ["Fake Duck"] = "fduck", Fakelag = "fl", Manual = "manual",
        Freestanding = "fs", Backstab = "bstab", Height = "height",
        ["High Distance"] = "dist", Legit = "legit",
    }
    local indicator_charging_palette = {
        left = {r = 255, g = 95, b = 95},
        middle = {r = 255, g = 255, b = 255},
        right = {r = 255, g = 155, b = 155},
    }
    local indicator_name_palette = {
        left = {r = 0, g = 0, b = 0},
        middle = {r = 255, g = 255, b = 255},
        right = {r = 0, g = 0, b = 0},
    }
    local indicator_build_palette = {
        left = {r = 255, g = 255, b = 255},
        middle = {r = 255, g = 255, b = 255},
        right = {r = 0, g = 0, b = 0},
    }
    local gradient_char_width_cache = {}
    local awall_weapon_ignored = {
        CKnife = true, CWeaponTaser = true, CC4 = true,
        CHEGrenade = true, CSmokeGrenade = true, CMolotovGrenade = true,
        CSensorGrenade = true, CFlashbang = true, CDecoyGrenade = true,
        CIncendiaryGrenade = true,
    }
    local awall_cache = { tick = -1, pitch = 0, yaw = 0, dmg = 0 }

    local function draw_gradient_text_fast(text, font, anchor_x, y, text_alpha, palette, sweep, scope, padding)
        if text == "" or text_alpha <= 0 then
            return 0
        end
        local font_cache = gradient_char_width_cache[font]
        if not font_cache then
            font_cache = {}
            gradient_char_width_cache[font] = font_cache
        end
        local width = font_cache[text]
        if not width then
            width = renderer.measure_text(font, text)
            font_cache[text] = width
        end
        local char_x = anchor_x - width * 0.5 + (width * 0.5 + padding) * scope
        local count = #text
        local denom = count > 1 and (count - 1) or 1
        for i = 1, count do
            local ch = text:sub(i, i)
            local position = (i - 1) / denom
            local phase = (position + sweep) % 1
            local first, second, mix
            if phase <= 0.25 then
                first, second, mix = palette.left, palette.middle, phase * 4
            elseif phase <= 0.5 then
                first, second, mix = palette.middle, palette.right, (phase - 0.25) * 4
            elseif phase <= 0.75 then
                first, second, mix = palette.right, palette.middle, (phase - 0.5) * 4
            else
                first, second, mix = palette.middle, palette.left, (phase - 0.75) * 4
            end
            local r = math.floor(first.r + (second.r - first.r) * mix + 0.5)
            local g = math.floor(first.g + (second.g - first.g) * mix + 0.5)
            local b = math.floor(first.b + (second.b - first.b) * mix + 0.5)
            renderer.text(math.floor(char_x + 0.5), y, r, g, b, text_alpha, font, 0, ch)
            local cw = font_cache[ch]
            if not cw then
                cw = renderer.measure_text(font, ch)
                font_cache[ch] = cw
            end
            char_x = char_x + cw
        end
        return width
    end

    local console_was_visible = false
    local _mt_cache = {}
    local function measure_cached(flags, text)
        local fc = _mt_cache[flags]
        if not fc then
            fc = {}
            _mt_cache[flags] = fc
        end
        local e = fc[text]
        if not e then
            local w, h = renderer.measure_text(flags, text)
            e = { w or 0, h or 0 }
            fc[text] = e
        end
        return e[1], e[2]
    end
    local _pretty_items = {
        {text = "", active = true, r = 255, g = 255, b = 255},
        {text = "", active = true, r = 255, g = 255, b = 255},
        {text = "dmg", active = false, r = 255, g = 255, b = 255},
        {text = "dt", active = false, r = 255, g = 255, b = 255},
        {text = "os", active = false, r = 255, g = 255, b = 255},
    }

    visuals.render = function()
        local lp = entity.get_local_player()
        local local_player_alive = lp ~= nil and entity.is_alive(lp)
        local scoreboard_open = helps.is_scoreboard_open()
        local sw, sh = client.screen_size()
        local ft = globals.frametime()
        local rt = globals.realtime()

        if menu.misc.visuals.bullet_tracer.enabled:get() then
            for i = #impacts, 1, -1 do
                if not draw_tracer(impacts[i]) then
                    table.remove(impacts, i)
                end
            end
        end

        if menu.misc.visuals.console_modulation.enabled:get() and is_console_visible(engine) then
            local cr, cg, cb, ca = menu.misc.visuals.console_modulation.enabled.color:get()
            local color_changed = cr ~= last_color[1] or cg ~= last_color[2] or
                                cb ~= last_color[3] or ca ~= last_color[4]

            if (color_changed or not console_was_visible or not cache_valid) and (rt - last_update) > UPDATE_COOLDOWN then
                local color = {cr, cg, cb, ca}
                local success = pcall(update_cached_materials, color)
                if success then
                    last_color = color
                    last_update = rt
                    console_was_visible = true
                    error_count = 0
                else
                    error_count = error_count + 1
                    if error_count >= MAX_RETRIES then
                        cache_valid = false
                        error_count = 0
                    end
                end
            end
        else
            console_was_visible = false
            if last_color[1] ~= 255 or last_color[2] ~= 255 or last_color[3] ~= 255 or last_color[4] ~= 255 then
                local reset_col = {255, 255, 255, 255}
                if pcall(update_cached_materials, reset_col) then
                    last_color = reset_col
                end
            end
        end

        if menu.misc.visuals.dmg_indicator.enabled:get() and not scoreboard_open and local_player_alive then
            local weapon_entindex = entity.get_player_weapon(lp)
            local weapon_classname = weapon_entindex and entity.get_classname(weapon_entindex) or nil
            local weapon_name = weapon_classname and WEAPON_IN_HANDLE[weapon_classname] or nil

            local r, g, b, a = menu.misc.visuals.dmg_indicator.enabled.color:get()
            local target_dmg

            if ui.get(reference.rage.aimbot.min_dmg[2]) then
                target_dmg = ui.get(reference.rage.aimbot.min_dmg[3])
                text_alpha = helps.lerp(text_alpha, weapon_name and a or 0, ft * transition_speed)
            else
                target_dmg = ui.get(reference.rage.aimbot.dmg)
                text_alpha = helps.lerp(text_alpha, weapon_name and 100 or 0, ft * transition_speed)
            end

            if text_alpha > 0.09 then
                current_damage = helps.lerp(current_damage, weapon_name and target_dmg or 0, ft * transition_speed)
                renderer.text(
                    sw * 0.5 + 20,
                    sh * 0.5 - 20,
                    r, g, b,
                    math.floor(text_alpha),
                    "с", 0,
                    string.format("%.0f", current_damage)
                )
            end
        end

        if menu.misc.visuals.enemy_dmg_print.enabled:get() and not scoreboard_open and #visuals.damage_data > 0 then
            local now = globals.curtime()

            for i = #visuals.damage_data, 1, -1 do
                local dmg_entry = visuals.damage_data[i]
                if now > dmg_entry.expire then
                    table.remove(visuals.damage_data, i)
                else
                    local elapsed = now - dmg_entry.time
                    local duration = dmg_entry.expire - dmg_entry.time
                    local progress = elapsed / duration
                    local alpha = math.floor(200 * (1 - progress))
                    local lift = 50 * progress

                    local sx, sy = renderer.world_to_screen(
                        dmg_entry.x + dmg_entry.dx * progress,
                        dmg_entry.y + dmg_entry.dy * progress,
                        dmg_entry.z + lift
                    )

                    if sx and sy then
                        local g_col = dmg_entry.fatal and 0 or 255
                        renderer.text(sx, sy, 255, g_col, g_col, alpha, "+", 0, tostring(dmg_entry.damage))
                    end
                end
            end
        end

        local indicator_settings = menu.misc.visuals.screen_indicators
        local indicators_enabled = indicator_settings.enabled:get()
            and not scoreboard_open and local_player_alive
        local frame_lerp = math.min(ft * 8, 1)
        crosshair_indicator_alpha = helps.lerp(crosshair_indicator_alpha,
            indicators_enabled and 255 or 0, frame_lerp)

        if local_player_alive and not scoreboard_open and crosshair_indicator_alpha > 1 then
            local style = indicator_settings.style:get()
            local scoped = entity.get_prop(lp, "m_bIsScoped") == 1
            local center_x = sw * 0.5 + (scoped and 8 or 0)
            local base_y = sh * 0.5 + (style == "Pixel" and 30 or 14)
            local alpha = math.floor(crosshair_indicator_alpha + 0.5)
            if style ~= "Original" then
                crosshair_original_name_reveal = helps.lerp(crosshair_original_name_reveal, 0, frame_lerp)
                crosshair_original_state_reveal = helps.lerp(crosshair_original_state_reveal, 0, frame_lerp)
                crosshair_original_scope = helps.lerp(crosshair_original_scope, 0, frame_lerp)
                crosshair_original_stack_y = helps.lerp(crosshair_original_stack_y, 0, frame_lerp)
                for key, value in pairs(crosshair_original_status_alpha) do
                    crosshair_original_status_alpha[key] = helps.lerp(value, 0, frame_lerp)
                end
            end
            local accent_r, accent_g, accent_b = helps.get_accent_rgb()
            if style == "Pretty" and not helps.is_xmas_theme() then
                accent_r, accent_g, accent_b = indicator_settings.pretty_color:get()
            end

            local dt_active = ui.get(reference.rage.aimbot.dt[1]) and ui.get(reference.rage.aimbot.dt[2])
            local hide_active = ui.get(reference.aa.other.hs[1]) and ui.get(reference.aa.other.hs[2])
            local damage_active = reference.rage.aimbot.min_dmg[2]
                and ui.get(reference.rage.aimbot.min_dmg[2])
            local safe_active = ui.get(reference.rage.aimbot.sp)
            local body_active = ui.get(reference.rage.aimbot.baim)
            local exploit_ready = libs.anti_aim.get_double_tap()
            local state_text = indicator_state_names[aa_state] or "shared"
            local manual_direction = data.manual_direction or 0
            local manual_arrows_active = menu.antiaim.other.manuals.enabled:get()
                and manual_direction ~= 0

            if style == "Pretty" then
                local p1 = _pretty_items[1]
                p1.text = crosshair_kaomoji[crosshair_kaomoji_index]
                p1.r, p1.g, p1.b = accent_r, accent_g, accent_b
                _pretty_items[2].text = state_text
                _pretty_items[3].active = damage_active
                _pretty_items[4].active = dt_active
                _pretty_items[5].active = hide_active and not dt_active
                local y = base_y
                for i = 1, 5 do
                    local item = _pretty_items[i]
                    local target = item.active and 1 or 0
                    crosshair_item_alpha[i] = helps.lerp(crosshair_item_alpha[i] or 0, target, frame_lerp)
                    local item_alpha = math.floor(alpha * crosshair_item_alpha[i] + 0.5)
                    if item_alpha > 1 then
                        local text_width, text_height = measure_cached("", item.text)
                        renderer.text(center_x - text_width * 0.5 + 1, y + 1, 0, 0, 0,
                            math.floor(item_alpha * 0.45), "", 0, item.text)
                        renderer.text(center_x - text_width * 0.5, y, item.r, item.g, item.b,
                            item_alpha, "", 0, item.text)
                        y = y + text_height * crosshair_item_alpha[i]
                    end
                end
            elseif style == "Pixel" then
                local pixel_name = script_info.name:lower()
                local pixel_name_width = measure_cached("cb", pixel_name)
                local pixel_x = center_x + pixel_name_width * 0.5 + 2
                local pixel_y = sh * 0.5 + (manual_arrows_active and 60 or 30)
                local pixel_bar_width = math.max(0, pixel_name_width - 2)
                local pose = entity.get_prop(lp, "m_flPoseParameter", 11)
                local desync = pose and math.min(math.abs(pose * 120 - 60) / 58, 1) or 0
                crosshair_pixel_desync = helps.lerp(crosshair_pixel_desync, desync, frame_lerp)
                renderer.text(pixel_x, pixel_y, accent_r, accent_g, accent_b,
                    alpha, "cb", 0, pixel_name)

                local bar_x, bar_y = center_x + 3, pixel_y + 8
                if pixel_bar_width > 0 then
                    renderer.rectangle(bar_x - 1, bar_y - 1, pixel_bar_width + 2, 5,
                        0, 0, 0, alpha)
                    renderer.rectangle(bar_x, bar_y, pixel_bar_width, 3,
                        0, 0, 0, alpha)
                    local fill_width = math.floor(pixel_bar_width * crosshair_pixel_desync + 0.5)
                    if fill_width > 0 then
                        renderer.gradient(bar_x, bar_y, fill_width, 3,
                            accent_r, accent_g, accent_b, alpha,
                            accent_r, accent_g, accent_b, 0, true)
                    end
                end

                local dt_r, dt_g, dt_b = 255, 60, 60
                if exploit_ready and not hide_active then
                    dt_r, dt_g, dt_b = accent_r, accent_g, accent_b
                end
                renderer.text(center_x + 5, pixel_y + 18, dt_r, dt_g, dt_b, math.floor(alpha * (dt_active and 1 or 0.4)), "c-", 0, "DT")
                renderer.text(center_x + 18, pixel_y + 18, 255, 255, 255, math.floor(alpha * (hide_active and 1 or 0.4)), "c-", 0, "HS")
                renderer.text(center_x + 31, pixel_y + 18, 255, 255, 255, math.floor(alpha * (body_active and 1 or 0.4)), "c-", 0, "BA")

                local fake_width = measure_cached("c-", "FAKE")
                local fake_side = data.is_inverted and "R" or "L"
                renderer.text(center_x + fake_width * 0.5 + 1, pixel_y + 28,
                    255, 255, 255, math.floor(alpha * 0.78), "c-", 0, "FAKE")
                renderer.text(center_x + fake_width + 5, pixel_y + 28,
                    accent_r, accent_g, accent_b, alpha, "c-", 0, fake_side)
                local state_upper = type(aa_state) == "string" and aa_state:upper() or "SHARED"
                local state_width = measure_cached("c-", state_upper)
                renderer.text(center_x + state_width * 0.5 + 1, pixel_y + 38,
                    255, 255, 255, alpha, "c-", 0, state_upper)
            else
                local frame_speed = math.min(frame_lerp * 1.4, 1)
                crosshair_original_name_reveal = helps.lerp(crosshair_original_name_reveal, 1, frame_speed)
                crosshair_original_state_reveal = helps.lerp(crosshair_original_state_reveal, 1, frame_speed)
                crosshair_original_scope = helps.lerp(crosshair_original_scope, scoped and 1 or 0, frame_speed)
                crosshair_original_stack_y = helps.lerp(crosshair_original_stack_y,
                    manual_arrows_active and 50 or 20, frame_speed)
                local original_y = sh * 0.5 + crosshair_original_stack_y
                local original_center_x = sw * 0.5
                local original_scope = crosshair_original_scope
                local original_state = type(aa_state) == "string" and aa_state:lower() or state_text
                local brand = script_info.name:lower()
                local sweep = rt * 0.18 % 1
                local version = script_info.version:upper()
                indicator_name_palette.left.r = accent_r * 0.68
                indicator_name_palette.left.g = accent_g * 0.68
                indicator_name_palette.left.b = accent_b * 0.68
                indicator_name_palette.right.r = accent_r
                indicator_name_palette.right.g = accent_g
                indicator_name_palette.right.b = accent_b
                indicator_build_palette.middle.r = math.min(255, accent_r + 68)
                indicator_build_palette.middle.g = math.min(255, accent_g + 68)
                indicator_build_palette.middle.b = math.min(255, accent_b + 68)
                indicator_build_palette.right.r = accent_r
                indicator_build_palette.right.g = accent_g
                indicator_build_palette.right.b = accent_b

                draw_gradient_text_fast(brand, "b", original_center_x, original_y,
                    math.floor(alpha * crosshair_original_name_reveal), indicator_name_palette, sweep, original_scope, 5)
                draw_gradient_text_fast(version, "-", original_center_x, original_y - 10,
                    math.floor(alpha * crosshair_original_name_reveal * 40 / 255),
                    indicator_build_palette, sweep, original_scope, 4)

                local state_slot = crosshair_original_state_slot
                if state_slot.current == nil then
                    state_slot.current = original_state
                    state_slot.progress = 1
                elseif state_slot.current ~= original_state then
                    state_slot.previous = state_slot.current
                    state_slot.current = original_state
                    state_slot.progress = 0
                end
                if state_slot.previous ~= nil then
                    state_slot.progress = helps.lerp(state_slot.progress, 1, frame_speed)
                    if state_slot.progress >= 0.999 then
                        state_slot.previous = nil
                        state_slot.progress = 1
                    end
                end
                if state_slot.previous ~= nil then
                    local prev_line = "(" .. state_slot.previous .. ")"
                    local prev_w = renderer.measure_text("b", prev_line)
                    renderer.text(original_center_x + (prev_w * 0.5 + 5) * original_scope,
                        original_y + 16 - state_slot.progress * 3, 255, 255, 255,
                        math.floor(alpha * crosshair_original_state_reveal * (1 - state_slot.progress)), "cb", 0, prev_line)
                    local cur_line = "(" .. state_slot.current .. ")"
                    local cur_w = renderer.measure_text("b", cur_line)
                    renderer.text(original_center_x + (cur_w * 0.5 + 5) * original_scope,
                        original_y + 16 + (1 - state_slot.progress) * 3, 255, 255, 255,
                        math.floor(alpha * crosshair_original_state_reveal * state_slot.progress), "cb", 0, cur_line)
                else
                    local cur_line = "(" .. state_slot.current .. ")"
                    local cur_w = renderer.measure_text("b", cur_line)
                    renderer.text(original_center_x + (cur_w * 0.5 + 5) * original_scope,
                        original_y + 16, 255, 255, 255,
                        math.floor(alpha * crosshair_original_state_reveal), "cb", 0, cur_line)
                end

                local quickpeek_active = false
                local quickpeek = reference.rage.other.quickpeek
                if quickpeek and quickpeek[1] then
                    quickpeek_active = ui.get(quickpeek[1])
                    if quickpeek_active and quickpeek[2] then
                        quickpeek_active = ui.get(quickpeek[2])
                    end
                end
                local exploit_visible = (dt_active or hide_active) and not quickpeek_active
                local exp_r, exp_g, exp_b = 255, 255, 255
                local exploit_state_text = ""
                local es_r, es_g, es_b = 255, 255, 255
                if exploit_visible and not exploit_ready then
                    exploit_state_text = "charging"
                elseif exploit_visible and dt_active and hide_active then
                    exploit_state_text = "[!!!]"
                    es_r, es_g, es_b = 217, 148, 128
                    exp_r, exp_g, exp_b = 217, 148, 128
                elseif exploit_ready then
                    exp_r, exp_g, exp_b = 192, 230, 106
                end
                local status_items = {
                    {key = "exploit", text = "exploit", active = exploit_visible, r = exp_r, g = exp_g, b = exp_b},
                    {key = "exploit_state", text = exploit_state_text, active = exploit_visible and exploit_state_text ~= "",
                        r = es_r, g = es_g, b = es_b, gap = 3,
                        gradient = exploit_state_text == "charging" and indicator_charging_palette or nil, no_separator = true},
                    {key = "duck", text = "duck", active = quickpeek_active, r = 255, g = 255, b = 255},
                    {key = "safe", text = "safe", active = safe_active, r = 255, g = 255, b = 255},
                    {key = "body", text = "body", active = body_active, r = 255, g = 255, b = 255},
                }
                local visible_items, total_width, max_reveal = {}, 0, 0
                for i = 1, 5 do
                    local item = status_items[i]
                    local reveal = helps.lerp(crosshair_original_status_alpha[item.key] or 0,
                        item.active and 1 or 0, frame_lerp)
                    crosshair_original_status_alpha[item.key] = reveal
                    item.reveal = reveal
                    if item.text ~= "" and reveal > 0.001 then
                        item.width = renderer.measure_text("b", item.text)
                        item.layout_width = item.width * reveal
                        item.gap_reveal = #visible_items == 0 and 0 or math.min(max_reveal, reveal)
                        item.gap_before = item.gap_reveal * (item.gap or 8)
                        visible_items[#visible_items + 1] = item
                        total_width = total_width + item.layout_width + item.gap_before
                    end
                    max_reveal = math.max(max_reveal, reveal)
                end
                if #visible_items > 0 then
                    local row_y = original_y + 23
                    local x = original_center_x - total_width * 0.5 + (total_width * 0.5 + 4) * original_scope
                    local charge_sweep = rt * 0.72 % 1.4 - 0.2
                    for i = 1, #visible_items do
                        local item = visible_items[i]
                        if item.gap_before > 0.5 and not item.no_separator then
                            renderer.rectangle(x + item.gap_before * 0.5, row_y + 4, 1, 1,
                                accent_r, accent_g, accent_b, math.floor(alpha * item.gap_reveal))
                        end
                        x = x + item.gap_before
                        local text_x = x + (item.layout_width - item.width) * 0.5
                        if item.gradient then
                            draw_gradient_text_fast(item.text, "b", text_x + item.width * 0.5, row_y,
                                math.floor(alpha * item.reveal), item.gradient, charge_sweep, 0, 0)
                        else
                            renderer.text(math.floor(text_x + 0.5), row_y, item.r, item.g, item.b,
                                math.floor(alpha * item.reveal), "b", 0, item.text)
                        end
                        x = x + item.layout_width
                    end
                end
            end
        else
            for i = 1, #crosshair_item_alpha do
                crosshair_item_alpha[i] = helps.lerp(crosshair_item_alpha[i], 0, frame_lerp)
            end
        end

        draw_manual_arrows(sw, sh, ft, local_player_alive, scoreboard_open)

        if menu.misc.visuals.awall_crosshair.enabled:get() and not scoreboard_open and local_player_alive then
            local weapon = entity.get_player_weapon(lp)
            local cls = weapon and entity.get_classname(weapon) or nil
            if weapon ~= nil and not awall_weapon_ignored[cls] then
                local cur_tick = globals.tickcount()
                local pitch, yaw = client.camera_angles()
                if pitch and yaw then
                    if awall_cache.tick ~= cur_tick or math.abs(pitch - awall_cache.pitch) > 0.25 or math.abs(yaw - awall_cache.yaw) > 0.25 then
                        awall_cache.tick = cur_tick
                        awall_cache.pitch = pitch
                        awall_cache.yaw = yaw
                        awall_cache.dmg = 0
                        local ex, ey, ez = client.eye_position()
                        if ex then
                            local sp, cp = math.sin(math.rad(pitch)), math.cos(math.rad(pitch))
                            local sy, cy = math.sin(math.rad(yaw)), math.cos(math.rad(yaw))
                            local fx, fy, fz = cp * cy, cp * sy, -sp
                            local fraction = client.trace_line(lp, ex, ey, ez, ex + fx * 8192, ey + fy * 8192, ez + fz * 8192)
                            if fraction and fraction < 1 then
                                local dist = 8192 * fraction + 128
                                local _, dmg = client.trace_bullet(lp, ex, ey, ez, ex + fx * dist, ey + fy * dist, ez + fz * dist)
                                awall_cache.dmg = dmg or 0
                            end
                        end
                    end
                    if awall_cache.dmg > 0 then
                        local r, g, b, a = helps.get_accent_rgb()
                        if not rainbow then
                            renderer.text(sw * 0.5, sh * 0.5 - 30, r, g, b, a, 'cbd', 0, awall_cache.dmg)
                        else
                            local r2, g2, b2 = rgb_rainbow(ui.get(speed) / 100, 1)
                            renderer.text(sw * 0.5, sh * 0.5 - 30, r2, g2, b2, a, 'cbd', 0, awall_cache.dmg)
                        end
                    end
                end
            end
        end

        if menu.misc.visuals.hitrate.enabled:get() then
            local pct = hitrate.total_shots ~= 0 and (hitrate.hits / hitrate.total_shots * 100) or 0
            local col = hitrate.total_shots == 0 and hitrate.color.default
                or (pct < 40 and hitrate.color.bad or (pct < 70 and hitrate.color.half or hitrate.color.good))
            renderer.indicator(col[1], col[2], col[3], col[4], string.format("%i%%", pct))
        end

        if menu.misc.visuals.custom_scope.enabled:get() then
            ui.set(reference.visual.effects.remove_scope, false)

            if not scoreboard_open then
                local visible = false
                if local_player_alive then
                    local wep = entity.get_player_weapon(lp)
                    local zoom = wep and entity.get_prop(wep, "m_zoomLevel") or 0
                    visible = (zoom ~= nil and zoom > 0)
                        and (entity.get_prop(lp, "m_bIsScoped") == 1)
                        and (entity.get_prop(lp, "m_bResumeZoom") ~= 1)
                end

                local target_len = visible and menu.misc.visuals.custom_scope.scopeLength:get() or 0
                local target_gap = visible and menu.misc.visuals.custom_scope.scopeGap:get() or 0
                local position = helps.anim_old("lenght", target_len, 12)
                local offset = helps.anim_old("gap", target_gap, 12)
                local scope_alpha = helps.anim_old("scope_alpha", visible and 1 or 0, 12)

                local pos = math.floor(position + 0.5)
                local off = math.floor(offset + 0.5)
                if pos >= 1 and scope_alpha > 0.01 then
                    local r, g, b, a = menu.misc.visuals.custom_scope.scopeColor:get()
                    r, g, b, a = r or 255, g or 255, b or 255, math.floor((a or 255) * math.min(1, math.max(0, scope_alpha)) + 0.5)
                    local cx, cy = math.floor(sw * 0.5), math.floor(sh * 0.5)
                    if menu.misc.visuals.custom_scope.scopetype:get() == "Inverted" then
                        renderer.gradient(cx, cy + off, 1, pos, r, g, b, 0, r, g, b, a, false)
                        renderer.gradient(cx, cy - off - pos, 1, pos, r, g, b, a, r, g, b, 0, false)
                        renderer.gradient(cx + off, cy, pos, 1, r, g, b, 0, r, g, b, a, true)
                        renderer.gradient(cx - off - pos, cy, pos, 1, r, g, b, a, r, g, b, 0, true)
                    else
                        renderer.gradient(cx, cy + off, 1, pos, r, g, b, a, r, g, b, 0, false)
                        renderer.gradient(cx, cy - off - pos, 1, pos, r, g, b, 0, r, g, b, a, false)
                        renderer.gradient(cx + off, cy, pos, 1, r, g, b, a, r, g, b, 0, true)
                        renderer.gradient(cx - off - pos, cy, pos, 1, r, g, b, 0, r, g, b, a, true)
                    end
                end
            end
        end
    end

    visuals.render_ui = function()
        render_hud_ui()
    end
end


--------------------------------------------------------------------------
--                                MISC                                  --
--------------------------------------------------------------------------

local misc = { } do 
    aspect_ratio_lerp = {smooth = 0}

    leetifyTable = {A = "4", B = "6", C = "<", D = "d", E = "3", F = "f", G = "&", H = "#", I = "!", J = "j", K = "k", L = "1", M = "m", N = "|\\|", O = "0", P = "p", Q = "q", R = "r", S = "5", T = "7", U = "u", V = "\\/", W = "w", X = "x", Y = "y", Z = "z"}
    previousTag = ''
    tagSpeed = 5
    ground_ticks, end_time = 1, 0


    -- edge stop
    max_distance = 70
    step_distance = 2
    safe_step_height = 40
    drop_depth = 40
    outer_distance = 80
    coyote_allowance = 20
    blocked_directions = {}


    check_direction_dual = function(player, yaw, offset)
        local ox, oy, oz = entity.get_prop(player, "m_vecOrigin")
        local rad = math.rad(yaw + offset)
        local dx, dy = math.cos(rad), math.sin(rad)

        local safe_dist = 0
        local edge_point = nil
        local outer_safe = false

        for dist = step_distance, max_distance, step_distance do
            local fx = ox + dx * dist
            local fy = oy + dy * dist
            local fz = oz + 5

            local frac_down = select(1, client.trace_line(player, fx, fy, fz, fx, fy, fz - drop_depth))

            if frac_down == 1.0 or (frac_down * drop_depth) > safe_step_height then
                edge_point = {fx, fy, fz}
                break
            end

            safe_dist = dist
        end

        local ox2 = ox + dx * outer_distance
        local oy2 = oy + dy * outer_distance
        local oz2 = oz + 5
        local frac_outer = select(1, client.trace_line(player, ox2, oy2, oz2, ox2, oy2, oz2 - drop_depth))
        outer_safe = not (frac_outer == 1.0 or (frac_outer * drop_depth) > safe_step_height)

        return safe_dist, edge_point, outer_safe
    end



    local edge_stop_dirs = { forward = 0, back = 180, left = 90, right = -90 }
    local edge_stop_blocked = {}

    misc.edge_stop = function(cmd)
        if not menu.misc.features.edge_stop.enabled:get() then return end
        if not menu.misc.features.edge_stop.enabled.hotkey:get(true) then return end
        
        local lp = entity.get_local_player()
        if not lp or not entity.is_alive(lp) then return end
        local flags = entity.get_prop(lp, "m_fFlags") or 0
        if bit.band(flags, 1) == 0 then return end

        local _, yaw = client.camera_angles()
        if not yaw then return end

        for name, ang in pairs(edge_stop_dirs) do
            local safe_dist, _, outer_safe = check_direction_dual(lp, yaw, ang)
            if safe_dist < max_distance then
                edge_stop_blocked[name] = outer_safe and (safe_dist + coyote_allowance) or safe_dist
            else
                edge_stop_blocked[name] = nil
            end
        end

        if cmd.forwardmove ~= 0 then
            local key = cmd.forwardmove > 0 and "forward" or "back"
            local safe = edge_stop_blocked[key]
            if safe and safe < max_distance then
                cmd.forwardmove = cmd.forwardmove * (safe / max_distance)
            end
        end
        if cmd.sidemove ~= 0 then
            local key = cmd.sidemove > 0 and "right" or "left"
            local safe = edge_stop_blocked[key]
            if safe and safe < max_distance then
                cmd.sidemove = cmd.sidemove * (safe / max_distance)
            end
        end
    end

    local warmup_aa_original, warmup_aa_forced
    misc.round_end_active = false
    misc.round_end = function()
        misc.round_end_active = true
        misc.autobuy_reset()
    end
    misc.round_prestart = function()
        misc.round_end_active = false
        misc.autobuy_reset()
        misc.autobuy_try()
    end

    local function warmup_are_enemies_dead()
        local lp = entity.get_local_player()
        if not lp then return false end
        local my_team = entity.get_prop(lp, "m_iTeamNum")
        local pr = entity.get_player_resource()
        if not pr or not my_team then return false end
        local has_enemy = false
        for i = 1, globals.maxplayers() do
            if i ~= lp and entity.get_prop(pr, "m_bConnected", i) == 1 then
                local team = entity.get_prop(pr, "m_iTeam", i)
                if team and team >= 2 and team ~= my_team then
                    has_enemy = true
                    if entity.get_prop(pr, "m_bAlive", i) == 1 then
                        return false
                    end
                end
            end
        end
        return has_enemy
    end

    misc.warmup_aa = function(cmd)
        local settings = menu.antiaim.other.warmup_aa
        if not settings.enabled:get() then
            if warmup_aa_forced then
                helps.ui_set(reference.aa.angles.enabled, warmup_aa_original)
                warmup_aa_original = nil
                warmup_aa_forced = false
            end
            return
        end

        local lp = entity.get_local_player()
        if not lp or not entity.is_alive(lp) then return end

        local selected = settings.force_on:get()
        local force_warmup, force_round_end = false, false
        if type(selected) == "table" then
            for i = 1, #selected do
                local v = selected[i]
                if v == "On Warmup" then force_warmup = true
                elseif v == "On Round End" then force_round_end = true end
            end
        end

        local in_warmup = false
        if force_warmup and type(entity.get_game_rules) == "function" then
            local game_rules = entity.get_game_rules()
            if game_rules then
                in_warmup = entity.get_prop(game_rules, "m_bWarmupPeriod") == 1
            end
        end

        local in_round_end = force_round_end and (misc.round_end_active or warmup_are_enemies_dead())
        local active = (force_warmup and in_warmup) or in_round_end

        if active then
            if not warmup_aa_forced then
                warmup_aa_original = ui.get(reference.aa.angles.enabled)
                warmup_aa_forced = true
            end
            if cmd then
                cmd.force_defensive = false
            end
            helps.ui_set(reference.aa.angles.enabled, true)
            helps.ui_set(reference.aa.angles.pitch[1], "Custom")
            helps.ui_set(reference.aa.angles.pitch[2], 0)
            helps.ui_set(reference.aa.angles.base, "Local view")
            helps.ui_set(reference.aa.angles.yaw[1], "Spin")
            helps.ui_set(reference.aa.angles.yaw[2], 100)
            helps.ui_set(reference.aa.angles.jitter[1], "Off")
            helps.ui_set(reference.aa.angles.jitter[2], 0)
            helps.ui_set(reference.aa.angles.body[1], "Static")
            helps.ui_set(reference.aa.angles.body[2], 1)
            helps.ui_set(reference.aa.angles.fs[1], false)
            helps.ui_set(reference.aa.angles.fs[2], "On hotkey")
            helps.ui_set(reference.aa.angles.fsbody, false)
            helps.ui_set(reference.aa.angles.edge, false)
        elseif warmup_aa_forced then
            helps.ui_set(reference.aa.angles.enabled, warmup_aa_original)
            warmup_aa_original = nil
            warmup_aa_forced = false
        end
    end
    misc.restore_warmup_aa = function()
        if warmup_aa_forced then
            helps.ui_set(reference.aa.angles.enabled, warmup_aa_original)
            warmup_aa_original = nil
            warmup_aa_forced = false
        end
    end

    local ssg08_override_hitchance = {ref = reference.rage.aimbot.hc, previous = nil, applied = nil}
    local ssg08_override_damage = {ref = reference.rage.aimbot.dmg, previous = nil, applied = nil}
    local ssg08_last_command_time = nil
    local ssg08_next_step_check = 0

    local function ssg08_apply_ui_override(override, value)
        if not override or override.applied == value then return end
        local ok, previous = pcall(ui.get, override.ref)
        if not ok or previous == nil then return end
        if override.applied ~= nil and previous ~= override.applied then
            override.previous = nil
        end
        if value == nil then
            if override.previous == nil or pcall(ui.set, override.ref, override.previous) then
                override.previous = nil
                override.applied = nil
            end
        elseif previous == value then
            override.applied = value
        elseif pcall(ui.set, override.ref, value) then
            if override.previous == nil then
                override.previous = previous
            end
            override.applied = value
        end
    end

    local function ssg08_is_true_or_one(v)
        return v == true or v == 1
    end

    local function ssg08_scale_movement(cmd, vx, vy, fx, fy, speed, strength)
        if speed < 5 then return end
        local scale = math.min(450 / speed, strength)
        cmd.forwardmove = -(vx * fx + vy * fy) * scale
        cmd.sidemove = (vy * fx - vx * fy) * scale
    end

    misc.restore_ssg08_air = function()
        ssg08_apply_ui_override(ssg08_override_hitchance, nil)
        ssg08_apply_ui_override(ssg08_override_damage, nil)
    end

    misc.step_ssg08_air = function(now)
        if now < ssg08_next_step_check then return end
        ssg08_next_step_check = now + 0.1
        if ssg08_last_command_time and (now - ssg08_last_command_time) >= 0.2 then
            misc.restore_ssg08_air()
            ssg08_last_command_time = nil
        end
    end

    misc.ssg08_air_stop = function(cmd)
        local settings = menu.misc.ragebot.ssg08_air
        if not settings.enabled:get() then
            misc.restore_ssg08_air()
            return
        end

        local player = type(entity) == "table" and type(entity.get_local_player) == "function"
            and entity.get_local_player()
        if not player or player <= 0 or type(entity.is_alive) ~= "function"
            or not entity.is_alive(player) then
            misc.restore_ssg08_air()
            return
        end

        local flags = entity.get_prop(player, "m_fFlags")
        if type(flags) ~= "number" then
            misc.restore_ssg08_air()
            return
        end
        local move_type = entity.get_prop(player, "m_MoveType")
        if move_type and move_type ~= 2 then
            misc.restore_ssg08_air()
            return
        end

        local on_ground = bit.band(flags, 1) ~= 0
        if on_ground then
            misc.restore_ssg08_air()
            return
        end

        local vx, vy, vz = entity.get_prop(player, "m_vecVelocity")
        if type(vx) ~= "number" or type(vy) ~= "number" or type(vz) ~= "number" then
            misc.restore_ssg08_air()
            return
        end

        local timing = settings.timing:get() or "Near apex"
        local timing_ok = timing ~= "Off"
            and not (timing == "Near apex" and math.abs(vz) > 32)
            and not (timing == "Descending" and vz >= 0)
        if timing_ok then
            local weapon = entity.get_player_weapon(player)
            local def_index = weapon and weapon > 0 and entity.get_prop(weapon, "m_iItemDefinitionIndex")
            timing_ok = type(def_index) == "number" and bit.band(def_index, 65535) == 40
        end

        ssg08_last_command_time = globals.realtime()
        if not timing_ok or not settings.override_air_settings:get() then
            misc.restore_ssg08_air()
        else
            ssg08_apply_ui_override(ssg08_override_hitchance, settings.hit_chance:get() or 70)
            ssg08_apply_ui_override(ssg08_override_damage, settings.minimum_damage:get() or 1)
        end

        if not timing_ok then return end
        if ssg08_is_true_or_one(cmd.in_use) or ssg08_is_true_or_one(cmd.quick_stop) then
            return
        end
        if settings.respect_movement:get() ~= false then
            if ssg08_is_true_or_one(cmd.in_forward) or ssg08_is_true_or_one(cmd.in_back)
                or ssg08_is_true_or_one(cmd.in_moveleft) or ssg08_is_true_or_one(cmd.in_moveright) then
                return
            end
        end

        local move_yaw = cmd.move_yaw or cmd.yaw
        if type(move_yaw) ~= "number" then return end
        local yaw = math.rad(move_yaw)
        local speed = math.sqrt(vx * vx + vy * vy)
        local fx, fy = math.cos(yaw), math.sin(yaw)
        ssg08_scale_movement(cmd, vx, vy, fx, fy, speed, (settings.strength:get() or 100) * 0.015)
    end
    

    anim_in_air = function()
        local lp = entity.get_local_player()
        if not lp then return end
        local flags = entity.get_prop(lp, "m_fFlags")
        ground_ticks = bit.band(flags, 1) == 1 and ground_ticks + 1 or 0
        
        return ground_ticks > 20 and ground_ticks < 150
    end


    libs.ffi.cdef[[
        typedef void*(__thiscall* get_client_entity_t)(void*, int);
        typedef struct {
            char  pad_0000[20];
            int m_nOrder; //0x0014
            int m_nSequence; //0x0018
            float m_flPrevCycle; //0x001C
            float m_flWeight; //0x0020
            float m_flWeightDeltaRate; //0x0024
            float m_flPlaybackRate; //0x0028
            float m_flCycle; //0x002C
            void *m_pOwner; //0x0030
            char  pad_0038[4]; //0x0034
        } animstate_layer_t;
    ]]
    
    uintptr_t = libs.ffi.typeof("uintptr_t**")
    get_entity_address = vtable_bind("client.dll", "VClientEntityList003", 3, "void*(__thiscall*)(void*, int)")
    animslsg = nil


    local last_aspect_ratio_val = nil
    local last_thirdperson_dist = nil
    local plist_baim_cache = {}
    local plist_safe_cache = {}
    local plist_prio_cache = {}
    local clantag_cached_type = nil
    local clantag_cached_len = 0
    local clantag_cached_idx = -1

    misc.reset_caches = function()
        plist_baim_cache = {}
        plist_safe_cache = {}
        plist_prio_cache = {}
    end

    misc.render = function()
        local lp = entity.get_local_player()
        if lp == nil then return end

        local want_aspect = 0
        if menu.misc.features.aspect_ratio.enabled:get() then
            local target_ratio = menu.misc.features.aspect_ratio.ratio:get() or 177
            aspect_ratio_lerp.smooth = helps.lerp(aspect_ratio_lerp.smooth, target_ratio, helps.frametime())
            want_aspect = target_ratio > 0.40 and (aspect_ratio_lerp.smooth * 0.01) or 0
        end
        if last_aspect_ratio_val == nil or math.abs(want_aspect - last_aspect_ratio_val) > 0.0005 then
            client.set_cvar("r_aspectratio", want_aspect)
            last_aspect_ratio_val = want_aspect
        end

        if menu.misc.features.thirdperson.enabled:get() then
            local dist = menu.misc.features.thirdperson.distance:get()
            if dist ~= last_thirdperson_dist then
                cvar.cam_idealdist:set_int(dist)
                last_thirdperson_dist = dist
            end
        end

        if menu.misc.features.edge_stop.enabled:get() and menu.misc.features.edge_stop.enabled.hotkey:get(true) then
            renderer.indicator(255, 255, 255, 200, "EDGE STOP")
        end
    end

    misc.run_command = function(cmd)
        if menu.misc.features.auto_delay.enabled:get() then
            local dw = menu.misc.features.auto_delay.weapon:get()
            if #dw > 0 then
                local cur_wt = ui.get(reference.rage.weapon_type)
                local matched = false
                for i = 1, #dw do
                    if dw[i] == cur_wt then
                        matched = true
                        break
                    end
                end
                local want_delay = matched and not (menu.misc.features.auto_delay.disable_on_crouch:get() and (aa_move_state == "Crouching" or aa_move_state == "Sneaking"))
                helps.ui_set(reference.rage.other.delay, want_delay)
            end
        end

        if menu.misc.features.baim_and_safe.enabled:get() then
            local lp = entity.get_local_player()
            local weapon = lp and entity.get_player_weapon(lp) or nil
            if weapon == nil then return end

            local players = entity.get_players(true)
            local val_baim = menu.misc.features.baim_and_safe.value_baim:get()
            local val_safe = menu.misc.features.baim_and_safe.value_safe:get()
            local use_prio = menu.misc.features.baim_and_safe.priority:get()

            for i = 1, #players do
                local pid = players[i]
                local target_health = entity.get_prop(pid, "m_iHealth")
                if target_health and target_health > 0 then
                    local want_baim = target_health <= val_baim and "Force" or "-"
                    local want_safe = target_health <= val_safe and "On" or "-"
                    local want_prio = use_prio and (target_health <= val_baim or target_health <= val_safe)

                    if plist_baim_cache[pid] ~= want_baim then
                        plist.set(pid, "Override prefer body aim", want_baim)
                        plist_baim_cache[pid] = want_baim
                    end
                    if plist_safe_cache[pid] ~= want_safe then
                        plist.set(pid, "Override safe point", want_safe)
                        plist_safe_cache[pid] = want_safe
                    end
                    if plist_prio_cache[pid] ~= want_prio then
                        plist.set(pid, "High priority", want_prio)
                        plist_prio_cache[pid] = want_prio
                    end
                end
            end
        end
    end

    misc.net_update_end = function()
        if not menu.misc.features.clantag.enabled:get() then return end
        if ui.get(reference.misc.misc.clan_tag_spammer) then return end

        local tag_type = menu.misc.features.clantag.type:get()
        if tag_type == "None" then
            if previousTag ~= "" then
                client.set_clan_tag('')
                previousTag = ""
                clantag_cached_type = "None"
                clantag_cached_idx = -1
            end
            return
        end

        local tag_str = tag_type .. "          "
        if clantag_cached_type ~= tag_type then
            local len = 0
            for i = 1, #tag_str do
                local tmpChar = string.sub(tag_str, i, i)
                local leetChar = leetifyTable[string.upper(tmpChar)]
                if leetChar ~= nil and leetChar ~= tmpChar then
                    len = len + #leetChar + 1
                else
                    len = len + 1
                end
            end
            clantag_cached_len = len * 2
            clantag_cached_type = tag_type
            clantag_cached_idx = -1
        end

        local tagLength = clantag_cached_len
        if tagLength <= 0 then return end
        local tagIndex = math.floor(globals.curtime() * tagSpeed % tagLength + 1)
        if tagIndex == clantag_cached_idx then return end
        clantag_cached_idx = tagIndex

        local power = tagIndex > (tagLength * 0.5) and (tagLength - tagIndex) or tagIndex
        local out_parts = {}
        local half_len = tagLength * 0.5
        for i = 1, half_len do
            local iChar = string.sub(tag_str, i, i)
            local leetChar = leetifyTable[string.upper(iChar)]
            if leetChar == nil or string.lower(iChar) == leetChar then
                if power > 0 then
                    out_parts[#out_parts + 1] = iChar
                    power = power - 1
                end
            else
                local tmp_count = 0
                for j = 1, #leetChar do
                    if power > 0 then
                        tmp_count = j
                        power = power - 1
                    else
                        break
                    end
                end
                if power > 0 then
                    out_parts[#out_parts + 1] = iChar
                    power = power - 1
                elseif tmp_count > 0 then
                    out_parts[#out_parts + 1] = string.sub(leetChar, 1, tmp_count)
                end
            end
        end

        local setTag = table.concat(out_parts)
        if previousTag ~= setTag then
            client.set_clan_tag(setTag)
            previousTag = setTag
        end
    end

    local autobuy_state = {
        bought = false,
        gen = 0,
        primary = {
            Auto = "buy scar20; buy g3sg1;",
            Scout = "buy ssg08;",
            AWP = "buy awp;",
        },
        secondary = {
            ["Deagle | R8"] = "buy deagle; buy revolver;",
            Dualies = "buy elite;",
            P250 = "buy p250;",
            ["CZ | FN57 | Tec9"] = "buy tec9; buy fn57;",
        },
        nades = {
            Molotov = "buy molotov; buy incgrenade;",
            Hegrenade = "buy hegrenade;",
            Smokegrenade = "buy smokegrenade;",
        },
        other = {
            Vesthelm = "buy vesthelm;",
            Vest = "buy vest;",
            Taser = "buy taser;",
            Defuser = "buy defuser;",
        },
    }

    misc.autobuy_reset = function()
        autobuy_state.bought = false
        autobuy_state.gen = autobuy_state.gen + 1
    end

    misc.autobuy_try = function()
        local cfg = menu.misc.features.autobuy
        if not cfg.enabled:get() then return false end
        if autobuy_state.bought then return true end

        local lp = entity.get_local_player()
        local min_balance = tonumber(cfg.balance:get()) or 0
        if min_balance > 0 then
            if not lp then return false end
            local money = entity.get_prop(lp, "m_iAccount")
            if type(money) ~= "number" or money < min_balance then
                return false
            end
        end

        local primary = cfg.primary:get()
        local second = cfg.second:get()
        local nades = cfg.nades:get()
        local other = cfg.other:get()
        local fast_buy = cfg.fast_buy:get()

        local parts = {}
        local function push(cmd_str)
            if cmd_str and cmd_str ~= "" then
                parts[#parts + 1] = cmd_str
            end
        end

        if fast_buy then
            push(autobuy_state.primary[primary])
        end

        if type(other) == "table" then
            for i = 1, #other do
                local item = other[i]
                push(autobuy_state.other[item] or ("buy " .. tostring(item):lower() .. ";"))
            end
        end

        if not fast_buy then
            push(autobuy_state.primary[primary])
        end

        push(autobuy_state.secondary[second])

        if type(nades) == "table" then
            for i = 1, #nades do
                local nade = nades[i]
                push(autobuy_state.nades[nade] or ("buy " .. tostring(nade):lower() .. ";"))
            end
        end

        if #parts == 0 then
            return false
        end

        client.exec(table.concat(parts, " "))
        autobuy_state.bought = true
        return true
    end

    misc.player_spawn = function(e)
        if type(e) ~= "table" or type(e.userid) ~= "number" then return end
        local lp = entity.get_local_player()
        if not lp or client.userid_to_entindex(e.userid) ~= lp then return end
        if autobuy_state.bought or not menu.misc.features.autobuy.enabled:get() then return end

        if not misc.autobuy_try() then
            local gen = autobuy_state.gen
            client.delay_call(0.15, function()
                if gen == autobuy_state.gen and not autobuy_state.bought then
                    misc.autobuy_try()
                end
            end)
        end
    end

    misc.pre_render = function()
        local ab = menu.antiaim.other.anim_breaker
        if not ab.enabled:get() then return end

        local lp = entity.get_local_player()
        if not lp or not entity.is_alive(lp) then return end

        local a_ground = ab.a_ground:get()
        local a_air = ab.a_air:get()
        local other_pitch = ab.a_other:get("Pitch 0 on Land")
        local other_lean = ab.a_other:get("Move Lean")
        local other_quake = ab.a_other:get("Earthquake")

        local jump = bit.band(entity.get_prop(lp, 'm_fFlags') or 0, 1) == 0
        local layers_ptr = nil

        if a_ground == "Walking" then
            entity.set_prop(lp, "m_flPoseParameter", 1, 7)
            helps.ui_set(reference.aa.other.leg_move[1], "Never Slide")
        end

        if a_air == "Static" then
            entity.set_prop(lp, "m_flPoseParameter", 1, 6)
        elseif a_air == "Walking" and jump then
            local vx, vy = entity.get_prop(lp, 'm_vecVelocity')
            vx, vy = vx or 0, vy or 0
            if (vx * vx + vy * vy) > 25 then
                animslsg = get_entity_address(lp)
                if animslsg ~= nil then
                    layers_ptr = libs.ffi.cast('animstate_layer_t**', libs.ffi.cast('uintptr_t', animslsg) + 0x2990)[0]
                    if layers_ptr ~= nil then
                        layers_ptr[6].m_flWeight = 1
                    end
                end
            end
        end

        if other_pitch and anim_in_air() then
            entity.set_prop(lp, "m_flPoseParameter", 0.5, 12)
        end

        if other_lean and jump then
            if layers_ptr == nil then
                animslsg = get_entity_address(lp)
                if animslsg ~= nil then
                    layers_ptr = libs.ffi.cast('animstate_layer_t**', libs.ffi.cast('uintptr_t', animslsg) + 0x2990)[0]
                end
            end
            if layers_ptr ~= nil then
                layers_ptr[12].m_flWeight = ab.a_move_lean:get() * 0.01
            end
            entity.set_prop(lp, "m_flModelScale", 1)
            entity.set_prop(lp, "m_ScaleType", 0)
        end

        if other_quake then
            entity.set_prop(lp, "m_flPoseParameter", math.random(0, 10) * 0.1, 3)
            entity.set_prop(lp, "m_flPoseParameter", math.random(0, 10) * 0.1, 7)
            entity.set_prop(lp, "m_flPoseParameter", math.random(0, 10) * 0.1, 6)
        end
    end

    menu.misc.features.console.filter:set_callback(function(el) 
        if el:get() and menu.misc.features.console.enabled:get() then
            cvar.con_filter_text:set_string("cool text")
            cvar.con_filter_enable:set_int(1)
            helps.print_log("Console filter", "[enable]")
        else
            cvar.con_filter_enable:set_int(0)
            cvar.con_filter_text:set_int(0)
            helps.print_log("Console filter", "[disable]")
        end

        client.exec("play ui\\beepclear")
    end)

    menu.misc.features.console.disabled_chat:set_callback(function(el) 
        if el:get() and menu.misc.features.console.enabled:get() then
            client.exec('cl_chatfilters 0')
            helps.print_log("Disabled chat", "[enable]")
        else
            client.exec('cl_chatfilters 1')
            helps.print_log("Disabled chat", "[disable]")
        end

        client.exec("play ui\\beepclear")
    end)

    menu.misc.features.console.enemy_mute:set_callback(function(el) 
        if el:get() and menu.misc.features.console.enabled:get() then
            client.exec('cl_mute_enemy_team 1')
            helps.print_log("Mute enemy", "[enable]")
        else
            client.exec('cl_mute_enemy_team 0')
            helps.print_log("Mute enemy", "[disable]")
        end
    
        client.exec("play ui\\beepclear")
    end)

    menu.misc.features.clantag.enabled:set_callback(function(el) if not el:get() then client.set_clan_tag("\0") end end)
end

---------------------------------------------------------------------------
--                            CFG SYSTEM                                 --
---------------------------------------------------------------------------

local configs_system = { } do
    configs_system.db = "_selene"

    local function log_preset(action, name)
        if type(name) == "string" then
            name = name:gsub("%c", " "):sub(1, 96)
        end
        local parts = { action }
        if name and name ~= "" then
            parts[2] = name
        end
        aimbot_screen_logs.add("Presets", parts)
    end

    cfg_package = libs.pui.setup({menu.antiaim, menu.misc})

    local function save_full_cfg()
        local pkg = cfg_package:save()
        return { pkg[1], menu_elements.export_aa_states(), pkg[2] }
    end

    local function load_full_cfg(parsed)
        if type(parsed) ~= "table" then return end
        if parsed[3] ~= nil then
            cfg_package:load({ parsed[1], parsed[3] })
            if type(parsed[2]) == "table" then
                menu_elements.import_aa_states(parsed[2])
            end
        else
            cfg_package:load(parsed)
        end
    end

    configs_db = database.read(configs_system.db) or { }
    configs_db.cfg_list = configs_db.cfg_list or {"Default"}
    configs_db.menu_list = configs_db.menu_list or {"Default"}
    local default_config =
        "selene_W3siYnVpbGRlciI6eyJjb25kaXRpb25fbGlzdCI6IkFpciBDcm91Y2gifSwiaGVscGVycyI6eyJvdGhlciI6eyJvbl9zaG90X2FhIjp0cnVlLCJsZ" ..
        "WdfbW92ZW1lbnQiOiJBbHdheXMgU2xpZGUiLCJzbG93X21vdGlvbiI6dHJ1ZSwic2xvd19tb3Rpb25faCI6WzEsMTYsIn4iXSwib25fc2hvdF9hYV9oIjpbM" ..
        "iw4NCwifiJdfSwiZmFrZWxhZyI6eyJhbW91bnQiOiJNYXhpbXVtIiwibGltaXQiOjE1LCJlbmFibGVkIjp0cnVlLCJlbmFibGVkX2giOlswLDAsIn4iXSwid" ..
        "mFyaWFuY2UiOjB9fSwib3RoZXIiOnsid2FybXVwX2FhIjp7ImZvcmNlX29uIjpbIn4iXSwiZW5hYmxlZCI6ZmFsc2V9LCJhbmltX2JyZWFrZXIiOnsiYV9vd" ..
        "GhlciI6WyJ+Il0sImFfbW92ZV9sZWFuIjowLCJlbmFibGVkIjpmYWxzZSwiYV9haXIiOiJEaXNhYmxlZCIsImFfZ3JvdW5kIjoiRGlzYWJsZWQifSwiZmFzd" ..
        "F9sYWRkZXIiOnsidHlwZXMiOlsiQXNjZW5kaW5nIiwiRGVzY2VuZGluZyIsIn4iXSwiZW5hYmxlZCI6dHJ1ZX0sImFhX3R3ZWFrZXJzIjp7InNhZmVfaGVhZ" ..
        "CI6dHJ1ZSwiYXZvaWRfYmFja3N0YWIiOnRydWUsImF2b2lkX2Rpc3RhbmNlIjoyMDB9LCJmcmVlc3RhbmRpbmciOnsiZnJlZXN0YW5kX3N0YXRpYyI6ZmFsc" ..
        "2UsImVuYWJsZWQiOlsxLDUsIn4iXX0sIm1hbnVhbHMiOnsibWFudWFsX3N0YXRpYyI6ZmFsc2UsIm1hbnVhbF9sZWZ0IjpbMSw5MCwifiJdLCJtYW51YWxfc" ..
        "mVzZXQiOlsxLDAsIn4iXSwiZW5hYmxlZCI6dHJ1ZSwibWFudWFsX3JpZ2h0IjpbMSw2NywifiJdLCJtYW51YWxfZm9yd2FyZCI6WzEsMCwifiJdfX19LFt7I" ..
        "mRlZmVuc2l2ZV9waXRjaF9zcGluXzIiOjAsInlhd19qaXR0ZXJfYWRkX2xlZnQiOjAsImRlbGF5XzUiOjEsImJvZHlfeWF3IjoiT2ZmIiwiZGVmZW5zaXZlX" ..
        "3BpdGNoX3NwaW5fc3BlZWQiOjEsInlhd193YXlfZGVsYXkiOjIsImRlbGF5XzkiOjEsInlhd193YXlfbWFudWFsIjpmYWxzZSwiZGVsYXlfMyI6MSwieWF3X" ..
        "2ppdHRlcl9kZWdyZWUiOjAsInBpdGNoX2N1c3RvbSI6MCwieWF3IjoiQmFja3dhcmQiLCJwaXRjaF9yYW5kb21fbWluIjotNDUsInlhd193YXlfY291bnQiO" ..
        "jMsImRlZmVuc2l2ZV9waXRjaF9qaXR0ZXIiOjAsImRlZmVuc2l2ZV95YXdfbGVmdF9yYW5kb20iOjAsInlhd19qaXR0ZXJfbWluIjotMzAsInlhd193YXlfN" ..
        "CI6LTYwLCJkZWxheV80IjoxLCJwaXRjaCI6Ik9mZiIsInlhd19yYW5kb21fbWluIjotOTAsInlhd193YXlfNyI6MCwiZGVmZW5zaXZlX3BpdGNoX2ppdHRlc" ..
        "l9kZWxheSI6MiwiZGVmZW5zaXZlX3BpdGNoX3NwaW4iOjAsInlhd193YXlfNiI6NjAsImRlZmVuc2l2ZV95YXdfaml0dGVyX2RlbGF5IjoyLCJkZWxheWVkI" ..
        "jpmYWxzZSwicGl0Y2hfcmFuZG9tX21heCI6NDUsInN0YWdlc19kZWxheSI6MywiZGVmZW5zaXZlX3lhdyI6IkRpc2FibGVkIiwiZGVmZW5zaXZlX3lhd19mb" ..
        "G93X21heCI6NTUsImRlbGF5XzciOjEsImRlZmVuc2l2ZV95YXdfbGVmdF9kZWxheSI6MiwiZGVmZW5zaXZlX3BpdGNoX3JhbmRvbV8yIjowLCJkZWZlbnNpd" ..
        "mVfcGl0Y2hfaml0dGVyXzIiOjAsImRlZmVuc2l2ZV9waXRjaF9yYW5kb20iOjAsImVuYWJsZSI6ZmFsc2UsInlhd190eXBlIjoiU3RhdGljICIsImRlZmVuc" ..
        "2l2ZV95YXdfcmlnaHRfZGVsYXkiOjIsInlhd193YXlfMyI6NjAsImRlZmVuc2l2ZV95YXdfcmFuZG9tIjowLCJsZWZ0X3lhdyI6MCwieWF3X3dheV8yIjowL" ..
        "CJkZWZlbnNpdmVfeWF3X2Zsb3dfc3dpbmciOjQyLCJ5YXdfaml0dGVyX2FkZCI6ZmFsc2UsInlhd19qaXR0ZXJfcmFuZG9taXphdGlvbiI6MCwiZGVsYXlfM" ..
        "SI6MSwiYm9keV95YXdfZGVsYXkiOjIsImFuZ2xlX3lhdyI6MCwiZGVsYXlfcmFuZG9tX21pbiI6MiwieWF3X2ppdHRlcl9tYXgiOjMwLCJ5YXdfaml0dGVyX" ..
        "3JhbmRvbWl6YXRpb25fZGVncmVlIjowLCJkZWZlbnNpdmVfeWF3X2Zsb3dfbWluIjotNTUsImRlbGF5XzIiOjEsImRlZmVuc2l2ZV95YXdfcmFuZG9tXzIiO" ..
        "jAsImRlZmVuc2l2ZV9waXRjaCI6IkRpc2FibGVkIiwiZGVmZW5zaXZlX3lhd19yaWdodF9yYW5kb20iOjAsImRlbGF5XzYiOjEsImRlbGF5X3R5cGUiOiJEZ" ..
        "WZhdWx0IiwiZGVmZW5zaXZlX3BpdGNoX2N1c3RvbSI6MCwiZGVmZW5zaXZlX3lhd19qaXR0ZXJfMiI6MCwiZGVmZW5zaXZlX3lhd19mbG93X3NwZWVkIjo4L" ..
        "CJ5YXdfd2F5X3N0ZXAiOjYwLCJ5YXdfd2F5XzEiOi02MCwiZGVmZW5zaXZlX3lhd19qaXR0ZXIiOjAsImRlZmVuc2l2ZV95YXdfY3VzdG9tIjowLCJmb3JjZ" ..
        "V9kZWZlbnNpdmUiOmZhbHNlLCJ5YXdfaml0dGVyX2FkZF9yaWdodCI6MCwieWF3X3dheV81IjowLCJ5YXdfc3Bpbl9zcGVlZCI6MTAsImxyX3JhbmRvbWl6Y" ..
        "XRpb24iOjAsImRlbGF5XzgiOjEsImRlbGF5XzEwIjoxLCJkZWxheV9yYW5kb21fbWF4Ijo4LCJkZWZlbnNpdmVfeWF3X3NwaW5fc3BlZWQiOjEsImJvZHlfe" ..
        "WF3X2Ftb3VudCI6MzAsInJpZ2h0X3lhdyI6MCwieWF3X2ppdHRlciI6Ik9mZiIsInlhd19yYW5kb21fbWF4Ijo5MCwic3RhdGljX2Zha2VsYWciOmZhbHNlf" ..
        "Sx7ImRlZmVuc2l2ZV9waXRjaF9zcGluXzIiOjAsInlhd19qaXR0ZXJfYWRkX2xlZnQiOjAsImRlbGF5XzUiOjEsImJvZHlfeWF3IjoiT2ZmIiwiZGVmZW5za" ..
        "XZlX3BpdGNoX3NwaW5fc3BlZWQiOjEsInlhd193YXlfZGVsYXkiOjIsImRlbGF5XzkiOjEsInlhd193YXlfbWFudWFsIjpmYWxzZSwiZGVsYXlfMyI6MSwie" ..
        "WF3X2ppdHRlcl9kZWdyZWUiOjAsInBpdGNoX2N1c3RvbSI6MCwieWF3IjoiQXQgdGFyZ2V0cyIsInBpdGNoX3JhbmRvbV9taW4iOi00NSwieWF3X3dheV9jb" ..
        "3VudCI6MywiZGVmZW5zaXZlX3BpdGNoX2ppdHRlciI6MCwiZGVmZW5zaXZlX3lhd19sZWZ0X3JhbmRvbSI6MCwieWF3X2ppdHRlcl9taW4iOi0zMCwieWF3X" ..
        "3dheV80IjotNjAsImRlbGF5XzQiOjEsInBpdGNoIjoiRG93biIsInlhd19yYW5kb21fbWluIjotOTAsInlhd193YXlfNyI6MCwiZGVmZW5zaXZlX3BpdGNoX" ..
        "2ppdHRlcl9kZWxheSI6MiwiZGVmZW5zaXZlX3BpdGNoX3NwaW4iOjAsInlhd193YXlfNiI6NjAsImRlZmVuc2l2ZV95YXdfaml0dGVyX2RlbGF5IjoyLCJkZ" ..
        "WxheWVkIjp0cnVlLCJwaXRjaF9yYW5kb21fbWF4Ijo0NSwic3RhZ2VzX2RlbGF5IjozLCJkZWZlbnNpdmVfeWF3IjoiRGlzYWJsZWQiLCJkZWZlbnNpdmVfe" ..
        "WF3X2Zsb3dfbWF4Ijo1NSwiZGVsYXlfNyI6MSwiZGVmZW5zaXZlX3lhd19sZWZ0X2RlbGF5IjoyLCJkZWZlbnNpdmVfcGl0Y2hfcmFuZG9tXzIiOjAsImRlZ" ..
        "mVuc2l2ZV9waXRjaF9qaXR0ZXJfMiI6MCwiZGVmZW5zaXZlX3BpdGNoX3JhbmRvbSI6MCwiZW5hYmxlIjp0cnVlLCJ5YXdfdHlwZSI6IkwmUiIsImRlZmVuc" ..
        "2l2ZV95YXdfcmlnaHRfZGVsYXkiOjIsInlhd193YXlfMyI6NjAsImRlZmVuc2l2ZV95YXdfcmFuZG9tIjowLCJsZWZ0X3lhdyI6LTI1LCJ5YXdfd2F5XzIiO" ..
        "jAsImRlZmVuc2l2ZV95YXdfZmxvd19zd2luZyI6NDIsInlhd19qaXR0ZXJfYWRkIjpmYWxzZSwieWF3X2ppdHRlcl9yYW5kb21pemF0aW9uIjowLCJkZWxhe" ..
        "V8xIjoxLCJib2R5X3lhd19kZWxheSI6NCwiYW5nbGVfeWF3IjowLCJkZWxheV9yYW5kb21fbWluIjoyLCJ5YXdfaml0dGVyX21heCI6MzAsInlhd19qaXR0Z" ..
        "XJfcmFuZG9taXphdGlvbl9kZWdyZWUiOjAsImRlZmVuc2l2ZV95YXdfZmxvd19taW4iOi01NSwiZGVsYXlfMiI6MSwiZGVmZW5zaXZlX3lhd19yYW5kb21fM" ..
        "iI6MCwiZGVmZW5zaXZlX3BpdGNoIjoiRGlzYWJsZWQiLCJkZWZlbnNpdmVfeWF3X3JpZ2h0X3JhbmRvbSI6MCwiZGVsYXlfNiI6MSwiZGVsYXlfdHlwZSI6I" ..
        "kRlZmF1bHQiLCJkZWZlbnNpdmVfcGl0Y2hfY3VzdG9tIjowLCJkZWZlbnNpdmVfeWF3X2ppdHRlcl8yIjowLCJkZWZlbnNpdmVfeWF3X2Zsb3dfc3BlZWQiO" ..
        "jgsInlhd193YXlfc3RlcCI6NjAsInlhd193YXlfMSI6LTYwLCJkZWZlbnNpdmVfeWF3X2ppdHRlciI6MCwiZGVmZW5zaXZlX3lhd19jdXN0b20iOjAsImZvc" ..
        "mNlX2RlZmVuc2l2ZSI6ZmFsc2UsInlhd19qaXR0ZXJfYWRkX3JpZ2h0IjowLCJ5YXdfd2F5XzUiOjAsInlhd19zcGluX3NwZWVkIjoxMCwibHJfcmFuZG9ta" ..
        "XphdGlvbiI6NDMsImRlbGF5XzgiOjEsImRlbGF5XzEwIjoxLCJkZWxheV9yYW5kb21fbWF4Ijo4LCJkZWZlbnNpdmVfeWF3X3NwaW5fc3BlZWQiOjEsImJvZ" ..
        "HlfeWF3X2Ftb3VudCI6MzAsInJpZ2h0X3lhdyI6MzYsInlhd19qaXR0ZXIiOiJPZmYiLCJ5YXdfcmFuZG9tX21heCI6OTAsInN0YXRpY19mYWtlbGFnIjpmY" ..
        "WxzZX0seyJkZWZlbnNpdmVfcGl0Y2hfc3Bpbl8yIjowLCJ5YXdfaml0dGVyX2FkZF9sZWZ0IjowLCJkZWxheV81IjoxLCJib2R5X3lhdyI6IlJhbmRvbSBUa" ..
        "WNrcyIsImRlZmVuc2l2ZV9waXRjaF9zcGluX3NwZWVkIjoxLCJ5YXdfd2F5X2RlbGF5IjoyLCJkZWxheV85IjoxLCJ5YXdfd2F5X21hbnVhbCI6ZmFsc2UsI" ..
        "mRlbGF5XzMiOjEsInlhd19qaXR0ZXJfZGVncmVlIjoxNiwicGl0Y2hfY3VzdG9tIjowLCJ5YXciOiJBdCB0YXJnZXRzIiwicGl0Y2hfcmFuZG9tX21pbiI6L" ..
        "TQ1LCJ5YXdfd2F5X2NvdW50IjozLCJkZWZlbnNpdmVfcGl0Y2hfaml0dGVyIjo4OSwiZGVmZW5zaXZlX3lhd19sZWZ0X3JhbmRvbSI6MCwieWF3X2ppdHRlc" ..
        "l9taW4iOi0zMCwieWF3X3dheV80IjotNjAsImRlbGF5XzQiOjEsInBpdGNoIjoiRG93biIsInlhd19yYW5kb21fbWluIjotOTAsInlhd193YXlfNyI6MCwiZ" ..
        "GVmZW5zaXZlX3BpdGNoX2ppdHRlcl9kZWxheSI6MiwiZGVmZW5zaXZlX3BpdGNoX3NwaW4iOjAsInlhd193YXlfNiI6NjAsImRlZmVuc2l2ZV95YXdfaml0d" ..
        "GVyX2RlbGF5IjoyLCJkZWxheWVkIjp0cnVlLCJwaXRjaF9yYW5kb21fbWF4Ijo0NSwic3RhZ2VzX2RlbGF5IjozLCJkZWZlbnNpdmVfeWF3IjoiSml0dGVyI" ..
        "iwiZGVmZW5zaXZlX3lhd19mbG93X21heCI6NTUsImRlbGF5XzciOjEsImRlZmVuc2l2ZV95YXdfbGVmdF9kZWxheSI6MiwiZGVmZW5zaXZlX3BpdGNoX3Jhb" ..
        "mRvbV8yIjowLCJkZWZlbnNpdmVfcGl0Y2hfaml0dGVyXzIiOjAsImRlZmVuc2l2ZV9waXRjaF9yYW5kb20iOjAsImVuYWJsZSI6dHJ1ZSwieWF3X3R5cGUiO" ..
        "iJMJlIiLCJkZWZlbnNpdmVfeWF3X3JpZ2h0X2RlbGF5IjoyLCJ5YXdfd2F5XzMiOjYwLCJkZWZlbnNpdmVfeWF3X3JhbmRvbSI6MCwibGVmdF95YXciOi0yN" ..
        "SwieWF3X3dheV8yIjowLCJkZWZlbnNpdmVfeWF3X2Zsb3dfc3dpbmciOjQyLCJ5YXdfaml0dGVyX2FkZCI6ZmFsc2UsInlhd19qaXR0ZXJfcmFuZG9taXphd" ..
        "GlvbiI6MCwiZGVsYXlfMSI6MSwiYm9keV95YXdfZGVsYXkiOjMsImFuZ2xlX3lhdyI6MCwiZGVsYXlfcmFuZG9tX21pbiI6MiwieWF3X2ppdHRlcl9tYXgiO" ..
        "jMwLCJ5YXdfaml0dGVyX3JhbmRvbWl6YXRpb25fZGVncmVlIjowLCJkZWZlbnNpdmVfeWF3X2Zsb3dfbWluIjotNTUsImRlbGF5XzIiOjEsImRlZmVuc2l2Z" ..
        "V95YXdfcmFuZG9tXzIiOjAsImRlZmVuc2l2ZV9waXRjaCI6IkN1c3RvbSIsImRlZmVuc2l2ZV95YXdfcmlnaHRfcmFuZG9tIjowLCJkZWxheV82IjoxLCJkZ" ..
        "WxheV90eXBlIjoiRGVmYXVsdCIsImRlZmVuc2l2ZV9waXRjaF9jdXN0b20iOjg5LCJkZWZlbnNpdmVfeWF3X2ppdHRlcl8yIjo0MywiZGVmZW5zaXZlX3lhd" ..
        "19mbG93X3NwZWVkIjo4LCJ5YXdfd2F5X3N0ZXAiOjYwLCJ5YXdfd2F5XzEiOi02MCwiZGVmZW5zaXZlX3lhd19qaXR0ZXIiOjAsImRlZmVuc2l2ZV95YXdfY" ..
        "3VzdG9tIjowLCJmb3JjZV9kZWZlbnNpdmUiOnRydWUsInlhd19qaXR0ZXJfYWRkX3JpZ2h0IjowLCJ5YXdfd2F5XzUiOjAsInlhd19zcGluX3NwZWVkIjoxM" ..
        "CwibHJfcmFuZG9taXphdGlvbiI6MjEsImRlbGF5XzgiOjEsImRlbGF5XzEwIjoxLCJkZWxheV9yYW5kb21fbWF4Ijo4LCJkZWZlbnNpdmVfeWF3X3NwaW5fc" ..
        "3BlZWQiOjEsImJvZHlfeWF3X2Ftb3VudCI6MzAsInJpZ2h0X3lhdyI6MjUsInlhd19qaXR0ZXIiOiJSYW5kb20iLCJ5YXdfcmFuZG9tX21heCI6OTAsInN0Y" ..
        "XRpY19mYWtlbGFnIjpmYWxzZX0seyJkZWZlbnNpdmVfcGl0Y2hfc3Bpbl8yIjowLCJ5YXdfaml0dGVyX2FkZF9sZWZ0IjowLCJkZWxheV81IjoxLCJib2R5X" ..
        "3lhdyI6Ik9mZiIsImRlZmVuc2l2ZV9waXRjaF9zcGluX3NwZWVkIjoxLCJ5YXdfd2F5X2RlbGF5IjoyLCJkZWxheV85IjoxLCJ5YXdfd2F5X21hbnVhbCI6Z" ..
        "mFsc2UsImRlbGF5XzMiOjEsInlhd19qaXR0ZXJfZGVncmVlIjowLCJwaXRjaF9jdXN0b20iOjAsInlhdyI6IkF0IHRhcmdldHMiLCJwaXRjaF9yYW5kb21fb" ..
        "WluIjotNDUsInlhd193YXlfY291bnQiOjMsImRlZmVuc2l2ZV9waXRjaF9qaXR0ZXIiOjAsImRlZmVuc2l2ZV95YXdfbGVmdF9yYW5kb20iOjAsInlhd19qa" ..
        "XR0ZXJfbWluIjotMzAsInlhd193YXlfNCI6LTYwLCJkZWxheV80IjoxLCJwaXRjaCI6IkRvd24iLCJ5YXdfcmFuZG9tX21pbiI6LTkwLCJ5YXdfd2F5XzciO" ..
        "jAsImRlZmVuc2l2ZV9waXRjaF9qaXR0ZXJfZGVsYXkiOjIsImRlZmVuc2l2ZV9waXRjaF9zcGluIjowLCJ5YXdfd2F5XzYiOjYwLCJkZWZlbnNpdmVfeWF3X" ..
        "2ppdHRlcl9kZWxheSI6MiwiZGVsYXllZCI6dHJ1ZSwicGl0Y2hfcmFuZG9tX21heCI6NDUsInN0YWdlc19kZWxheSI6MywiZGVmZW5zaXZlX3lhdyI6IkRpc" ..
        "2FibGVkIiwiZGVmZW5zaXZlX3lhd19mbG93X21heCI6NTUsImRlbGF5XzciOjEsImRlZmVuc2l2ZV95YXdfbGVmdF9kZWxheSI6MiwiZGVmZW5zaXZlX3Bpd" ..
        "GNoX3JhbmRvbV8yIjowLCJkZWZlbnNpdmVfcGl0Y2hfaml0dGVyXzIiOjAsImRlZmVuc2l2ZV9waXRjaF9yYW5kb20iOjAsImVuYWJsZSI6dHJ1ZSwieWF3X" ..
        "3R5cGUiOiJMJlIiLCJkZWZlbnNpdmVfeWF3X3JpZ2h0X2RlbGF5IjoyLCJ5YXdfd2F5XzMiOjYwLCJkZWZlbnNpdmVfeWF3X3JhbmRvbSI6MCwibGVmdF95Y" ..
        "XciOi0yNSwieWF3X3dheV8yIjowLCJkZWZlbnNpdmVfeWF3X2Zsb3dfc3dpbmciOjQyLCJ5YXdfaml0dGVyX2FkZCI6ZmFsc2UsInlhd19qaXR0ZXJfcmFuZ" ..
        "G9taXphdGlvbiI6MCwiZGVsYXlfMSI6MSwiYm9keV95YXdfZGVsYXkiOjIsImFuZ2xlX3lhdyI6MCwiZGVsYXlfcmFuZG9tX21pbiI6MiwieWF3X2ppdHRlc" ..
        "l9tYXgiOjMwLCJ5YXdfaml0dGVyX3JhbmRvbWl6YXRpb25fZGVncmVlIjowLCJkZWZlbnNpdmVfeWF3X2Zsb3dfbWluIjotNTUsImRlbGF5XzIiOjEsImRlZ" ..
        "mVuc2l2ZV95YXdfcmFuZG9tXzIiOjAsImRlZmVuc2l2ZV9waXRjaCI6IkRpc2FibGVkIiwiZGVmZW5zaXZlX3lhd19yaWdodF9yYW5kb20iOjAsImRlbGF5X" ..
        "zYiOjEsImRlbGF5X3R5cGUiOiJEZWZhdWx0IiwiZGVmZW5zaXZlX3BpdGNoX2N1c3RvbSI6MCwiZGVmZW5zaXZlX3lhd19qaXR0ZXJfMiI6MCwiZGVmZW5za" ..
        "XZlX3lhd19mbG93X3NwZWVkIjo4LCJ5YXdfd2F5X3N0ZXAiOjYwLCJ5YXdfd2F5XzEiOi02MCwiZGVmZW5zaXZlX3lhd19qaXR0ZXIiOjAsImRlZmVuc2l2Z" ..
        "V95YXdfY3VzdG9tIjowLCJmb3JjZV9kZWZlbnNpdmUiOmZhbHNlLCJ5YXdfaml0dGVyX2FkZF9yaWdodCI6MCwieWF3X3dheV81IjowLCJ5YXdfc3Bpbl9zc" ..
        "GVlZCI6MTAsImxyX3JhbmRvbWl6YXRpb24iOjE3LCJkZWxheV84IjoxLCJkZWxheV8xMCI6MSwiZGVsYXlfcmFuZG9tX21heCI6OCwiZGVmZW5zaXZlX3lhd" ..
        "19zcGluX3NwZWVkIjoxLCJib2R5X3lhd19hbW91bnQiOjMwLCJyaWdodF95YXciOjMwLCJ5YXdfaml0dGVyIjoiT2ZmIiwieWF3X3JhbmRvbV9tYXgiOjkwL" ..
        "CJzdGF0aWNfZmFrZWxhZyI6ZmFsc2V9LHsiZGVmZW5zaXZlX3BpdGNoX3NwaW5fMiI6MCwieWF3X2ppdHRlcl9hZGRfbGVmdCI6MCwiZGVsYXlfNSI6MSwiY" ..
        "m9keV95YXciOiJPZmYiLCJkZWZlbnNpdmVfcGl0Y2hfc3Bpbl9zcGVlZCI6MSwieWF3X3dheV9kZWxheSI6MiwiZGVsYXlfOSI6MSwieWF3X3dheV9tYW51Y" ..
        "WwiOmZhbHNlLCJkZWxheV8zIjoyLCJ5YXdfaml0dGVyX2RlZ3JlZSI6NCwicGl0Y2hfY3VzdG9tIjowLCJ5YXciOiJBdCB0YXJnZXRzIiwicGl0Y2hfcmFuZ" ..
        "G9tX21pbiI6LTQ1LCJ5YXdfd2F5X2NvdW50IjozLCJkZWZlbnNpdmVfcGl0Y2hfaml0dGVyIjowLCJkZWZlbnNpdmVfeWF3X2xlZnRfcmFuZG9tIjowLCJ5Y" ..
        "Xdfaml0dGVyX21pbiI6LTMwLCJ5YXdfd2F5XzQiOi02MCwiZGVsYXlfNCI6MSwicGl0Y2giOiJEb3duIiwieWF3X3JhbmRvbV9taW4iOi05MCwieWF3X3dhe" ..
        "V83IjowLCJkZWZlbnNpdmVfcGl0Y2hfaml0dGVyX2RlbGF5IjoyLCJkZWZlbnNpdmVfcGl0Y2hfc3BpbiI6MCwieWF3X3dheV82Ijo2MCwiZGVmZW5zaXZlX" ..
        "3lhd19qaXR0ZXJfZGVsYXkiOjIsImRlbGF5ZWQiOnRydWUsInBpdGNoX3JhbmRvbV9tYXgiOjQ1LCJzdGFnZXNfZGVsYXkiOjMsImRlZmVuc2l2ZV95YXciO" ..
        "iJTcGluIiwiZGVmZW5zaXZlX3lhd19mbG93X21heCI6NTUsImRlbGF5XzciOjEsImRlZmVuc2l2ZV95YXdfbGVmdF9kZWxheSI6MiwiZGVmZW5zaXZlX3Bpd" ..
        "GNoX3JhbmRvbV8yIjowLCJkZWZlbnNpdmVfcGl0Y2hfaml0dGVyXzIiOjAsImRlZmVuc2l2ZV9waXRjaF9yYW5kb20iOjAsImVuYWJsZSI6dHJ1ZSwieWF3X" ..
        "3R5cGUiOiJMJlIiLCJkZWZlbnNpdmVfeWF3X3JpZ2h0X2RlbGF5IjoyLCJ5YXdfd2F5XzMiOjYwLCJkZWZlbnNpdmVfeWF3X3JhbmRvbSI6MCwibGVmdF95Y" ..
        "XciOi0zMCwieWF3X3dheV8yIjowLCJkZWZlbnNpdmVfeWF3X2Zsb3dfc3dpbmciOjQyLCJ5YXdfaml0dGVyX2FkZCI6ZmFsc2UsInlhd19qaXR0ZXJfcmFuZ" ..
        "G9taXphdGlvbiI6MCwiZGVsYXlfMSI6MiwiYm9keV95YXdfZGVsYXkiOjIsImFuZ2xlX3lhdyI6MCwiZGVsYXlfcmFuZG9tX21pbiI6MiwieWF3X2ppdHRlc" ..
        "l9tYXgiOjMwLCJ5YXdfaml0dGVyX3JhbmRvbWl6YXRpb25fZGVncmVlIjowLCJkZWZlbnNpdmVfeWF3X2Zsb3dfbWluIjotNTUsImRlbGF5XzIiOjMsImRlZ" ..
        "mVuc2l2ZV95YXdfcmFuZG9tXzIiOjAsImRlZmVuc2l2ZV9waXRjaCI6IkN1c3RvbSIsImRlZmVuc2l2ZV95YXdfcmlnaHRfcmFuZG9tIjowLCJkZWxheV82I" ..
        "joxLCJkZWxheV90eXBlIjoiQ3VzdG9tIiwiZGVmZW5zaXZlX3BpdGNoX2N1c3RvbSI6ODksImRlZmVuc2l2ZV95YXdfaml0dGVyXzIiOjAsImRlZmVuc2l2Z" ..
        "V95YXdfZmxvd19zcGVlZCI6OCwieWF3X3dheV9zdGVwIjo2MCwieWF3X3dheV8xIjotNjAsImRlZmVuc2l2ZV95YXdfaml0dGVyIjowLCJkZWZlbnNpdmVfe" ..
        "WF3X2N1c3RvbSI6MCwiZm9yY2VfZGVmZW5zaXZlIjp0cnVlLCJ5YXdfaml0dGVyX2FkZF9yaWdodCI6MCwieWF3X3dheV81IjowLCJ5YXdfc3Bpbl9zcGVlZ" ..
        "CI6MTAsImxyX3JhbmRvbWl6YXRpb24iOjExLCJkZWxheV84IjoxLCJkZWxheV8xMCI6MSwiZGVsYXlfcmFuZG9tX21heCI6OCwiZGVmZW5zaXZlX3lhd19zc" ..
        "GluX3NwZWVkIjozMCwiYm9keV95YXdfYW1vdW50IjozMCwicmlnaHRfeWF3IjoxOSwieWF3X2ppdHRlciI6IlNraXR0ZXIiLCJ5YXdfcmFuZG9tX21heCI6O" ..
        "TAsInN0YXRpY19mYWtlbGFnIjpmYWxzZX0seyJkZWZlbnNpdmVfcGl0Y2hfc3Bpbl8yIjo0NCwieWF3X2ppdHRlcl9hZGRfbGVmdCI6MCwiZGVsYXlfNSI6M" ..
        "SwiYm9keV95YXciOiJPZmYiLCJkZWZlbnNpdmVfcGl0Y2hfc3Bpbl9zcGVlZCI6MTEsInlhd193YXlfZGVsYXkiOjIsImRlbGF5XzkiOjEsInlhd193YXlfb" ..
        "WFudWFsIjpmYWxzZSwiZGVsYXlfMyI6MSwieWF3X2ppdHRlcl9kZWdyZWUiOjAsInBpdGNoX2N1c3RvbSI6MCwieWF3IjoiQXQgdGFyZ2V0cyIsInBpdGNoX" ..
        "3JhbmRvbV9taW4iOi00NSwieWF3X3dheV9jb3VudCI6MywiZGVmZW5zaXZlX3BpdGNoX2ppdHRlciI6MCwiZGVmZW5zaXZlX3lhd19sZWZ0X3JhbmRvbSI6M" ..
        "CwieWF3X2ppdHRlcl9taW4iOi0zMCwieWF3X3dheV80IjotNjAsImRlbGF5XzQiOjEsInBpdGNoIjoiRG93biIsInlhd19yYW5kb21fbWluIjotOTAsInlhd" ..
        "193YXlfNyI6MCwiZGVmZW5zaXZlX3BpdGNoX2ppdHRlcl9kZWxheSI6MiwiZGVmZW5zaXZlX3BpdGNoX3NwaW4iOi04OSwieWF3X3dheV82Ijo2MCwiZGVmZ" ..
        "W5zaXZlX3lhd19qaXR0ZXJfZGVsYXkiOjIsImRlbGF5ZWQiOnRydWUsInBpdGNoX3JhbmRvbV9tYXgiOjQ1LCJzdGFnZXNfZGVsYXkiOjMsImRlZmVuc2l2Z" ..
        "V95YXciOiJEaXNhYmxlZCIsImRlZmVuc2l2ZV95YXdfZmxvd19tYXgiOjU1LCJkZWxheV83IjoxLCJkZWZlbnNpdmVfeWF3X2xlZnRfZGVsYXkiOjIsImRlZ" ..
        "mVuc2l2ZV9waXRjaF9yYW5kb21fMiI6MCwiZGVmZW5zaXZlX3BpdGNoX2ppdHRlcl8yIjowLCJkZWZlbnNpdmVfcGl0Y2hfcmFuZG9tIjowLCJlbmFibGUiO" ..
        "nRydWUsInlhd190eXBlIjoiTCZSIiwiZGVmZW5zaXZlX3lhd19yaWdodF9kZWxheSI6MiwieWF3X3dheV8zIjo2MCwiZGVmZW5zaXZlX3lhd19yYW5kb20iO" ..
        "jAsImxlZnRfeWF3Ijo5MSwieWF3X3dheV8yIjowLCJkZWZlbnNpdmVfeWF3X2Zsb3dfc3dpbmciOjQyLCJ5YXdfaml0dGVyX2FkZCI6ZmFsc2UsInlhd19qa" ..
        "XR0ZXJfcmFuZG9taXphdGlvbiI6MCwiZGVsYXlfMSI6MSwiYm9keV95YXdfZGVsYXkiOjQsImFuZ2xlX3lhdyI6MCwiZGVsYXlfcmFuZG9tX21pbiI6Miwie" ..
        "WF3X2ppdHRlcl9tYXgiOjMwLCJ5YXdfaml0dGVyX3JhbmRvbWl6YXRpb25fZGVncmVlIjowLCJkZWZlbnNpdmVfeWF3X2Zsb3dfbWluIjotNTUsImRlbGF5X" ..
        "zIiOjEsImRlZmVuc2l2ZV95YXdfcmFuZG9tXzIiOjAsImRlZmVuc2l2ZV9waXRjaCI6IlNwaW4iLCJkZWZlbnNpdmVfeWF3X3JpZ2h0X3JhbmRvbSI6MCwiZ" ..
        "GVsYXlfNiI6MSwiZGVsYXlfdHlwZSI6IkRlZmF1bHQiLCJkZWZlbnNpdmVfcGl0Y2hfY3VzdG9tIjowLCJkZWZlbnNpdmVfeWF3X2ppdHRlcl8yIjowLCJkZ" ..
        "WZlbnNpdmVfeWF3X2Zsb3dfc3BlZWQiOjgsInlhd193YXlfc3RlcCI6NjAsInlhd193YXlfMSI6LTYwLCJkZWZlbnNpdmVfeWF3X2ppdHRlciI6MCwiZGVmZ" ..
        "W5zaXZlX3lhd19jdXN0b20iOjAsImZvcmNlX2RlZmVuc2l2ZSI6dHJ1ZSwieWF3X2ppdHRlcl9hZGRfcmlnaHQiOjAsInlhd193YXlfNSI6MCwieWF3X3Nwa" ..
        "W5fc3BlZWQiOjEwLCJscl9yYW5kb21pemF0aW9uIjo0NCwiZGVsYXlfOCI6MSwiZGVsYXlfMTAiOjEsImRlbGF5X3JhbmRvbV9tYXgiOjgsImRlZmVuc2l2Z" ..
        "V95YXdfc3Bpbl9zcGVlZCI6MSwiYm9keV95YXdfYW1vdW50IjozMCwicmlnaHRfeWF3IjotOTAsInlhd19qaXR0ZXIiOiJPZmYiLCJ5YXdfcmFuZG9tX21he" ..
        "CI6OTAsInN0YXRpY19mYWtlbGFnIjpmYWxzZX0seyJkZWZlbnNpdmVfcGl0Y2hfc3Bpbl8yIjowLCJ5YXdfaml0dGVyX2FkZF9sZWZ0IjowLCJkZWxheV81I" ..
        "joxLCJib2R5X3lhdyI6Ik9mZiIsImRlZmVuc2l2ZV9waXRjaF9zcGluX3NwZWVkIjoxLCJ5YXdfd2F5X2RlbGF5IjoyLCJkZWxheV85IjoxLCJ5YXdfd2F5X" ..
        "21hbnVhbCI6ZmFsc2UsImRlbGF5XzMiOjEsInlhd19qaXR0ZXJfZGVncmVlIjowLCJwaXRjaF9jdXN0b20iOjAsInlhdyI6IkF0IHRhcmdldHMiLCJwaXRja" ..
        "F9yYW5kb21fbWluIjotNDUsInlhd193YXlfY291bnQiOjMsImRlZmVuc2l2ZV9waXRjaF9qaXR0ZXIiOi00NCwiZGVmZW5zaXZlX3lhd19sZWZ0X3JhbmRvb" ..
        "SI6MCwieWF3X2ppdHRlcl9taW4iOi0zMCwieWF3X3dheV80IjotNjAsImRlbGF5XzQiOjEsInBpdGNoIjoiRG93biIsInlhd19yYW5kb21fbWluIjotOTAsI" ..
        "nlhd193YXlfNyI6MCwiZGVmZW5zaXZlX3BpdGNoX2ppdHRlcl9kZWxheSI6NCwiZGVmZW5zaXZlX3BpdGNoX3NwaW4iOjAsInlhd193YXlfNiI6NjAsImRlZ" ..
        "mVuc2l2ZV95YXdfaml0dGVyX2RlbGF5IjoyLCJkZWxheWVkIjp0cnVlLCJwaXRjaF9yYW5kb21fbWF4Ijo0NSwic3RhZ2VzX2RlbGF5IjozLCJkZWZlbnNpd" ..
        "mVfeWF3IjoiU3BpbiIsImRlZmVuc2l2ZV95YXdfZmxvd19tYXgiOjU1LCJkZWxheV83IjoxLCJkZWZlbnNpdmVfeWF3X2xlZnRfZGVsYXkiOjIsImRlZmVuc" ..
        "2l2ZV9waXRjaF9yYW5kb21fMiI6MCwiZGVmZW5zaXZlX3BpdGNoX2ppdHRlcl8yIjoyMCwiZGVmZW5zaXZlX3BpdGNoX3JhbmRvbSI6MCwiZW5hYmxlIjp0c" ..
        "nVlLCJ5YXdfdHlwZSI6IkwmUiIsImRlZmVuc2l2ZV95YXdfcmlnaHRfZGVsYXkiOjIsInlhd193YXlfMyI6NjAsImRlZmVuc2l2ZV95YXdfcmFuZG9tIjowL" ..
        "CJsZWZ0X3lhdyI6LTM2LCJ5YXdfd2F5XzIiOjAsImRlZmVuc2l2ZV95YXdfZmxvd19zd2luZyI6NDIsInlhd19qaXR0ZXJfYWRkIjpmYWxzZSwieWF3X2ppd" ..
        "HRlcl9yYW5kb21pemF0aW9uIjowLCJkZWxheV8xIjoxLCJib2R5X3lhd19kZWxheSI6MiwiYW5nbGVfeWF3IjowLCJkZWxheV9yYW5kb21fbWluIjoyLCJ5Y" ..
        "Xdfaml0dGVyX21heCI6MzAsInlhd19qaXR0ZXJfcmFuZG9taXphdGlvbl9kZWdyZWUiOjAsImRlZmVuc2l2ZV95YXdfZmxvd19taW4iOi01NSwiZGVsYXlfM" ..
        "iI6MSwiZGVmZW5zaXZlX3lhd19yYW5kb21fMiI6MCwiZGVmZW5zaXZlX3BpdGNoIjoiU3dhcCIsImRlZmVuc2l2ZV95YXdfcmlnaHRfcmFuZG9tIjowLCJkZ" ..
        "WxheV82IjoxLCJkZWxheV90eXBlIjoiRGVmYXVsdCIsImRlZmVuc2l2ZV9waXRjaF9jdXN0b20iOi04OSwiZGVmZW5zaXZlX3lhd19qaXR0ZXJfMiI6MCwiZ" ..
        "GVmZW5zaXZlX3lhd19mbG93X3NwZWVkIjo4LCJ5YXdfd2F5X3N0ZXAiOjYwLCJ5YXdfd2F5XzEiOi02MCwiZGVmZW5zaXZlX3lhd19qaXR0ZXIiOjAsImRlZ" ..
        "mVuc2l2ZV95YXdfY3VzdG9tIjowLCJmb3JjZV9kZWZlbnNpdmUiOnRydWUsInlhd19qaXR0ZXJfYWRkX3JpZ2h0IjowLCJ5YXdfd2F5XzUiOjAsInlhd19zc" ..
        "GluX3NwZWVkIjoxMCwibHJfcmFuZG9taXphdGlvbiI6MjAsImRlbGF5XzgiOjEsImRlbGF5XzEwIjoxLCJkZWxheV9yYW5kb21fbWF4Ijo4LCJkZWZlbnNpd" ..
        "mVfeWF3X3NwaW5fc3BlZWQiOjgsImJvZHlfeWF3X2Ftb3VudCI6MzAsInJpZ2h0X3lhdyI6NDEsInlhd19qaXR0ZXIiOiJPZmYiLCJ5YXdfcmFuZG9tX21he" ..
        "CI6OTAsInN0YXRpY19mYWtlbGFnIjpmYWxzZX0seyJkZWZlbnNpdmVfcGl0Y2hfc3Bpbl8yIjowLCJ5YXdfaml0dGVyX2FkZF9sZWZ0IjowLCJkZWxheV81I" ..
        "joxLCJib2R5X3lhdyI6Ik9mZiIsImRlZmVuc2l2ZV9waXRjaF9zcGluX3NwZWVkIjoxLCJ5YXdfd2F5X2RlbGF5IjoyLCJkZWxheV85IjoxLCJ5YXdfd2F5X" ..
        "21hbnVhbCI6ZmFsc2UsImRlbGF5XzMiOjEsInlhd19qaXR0ZXJfZGVncmVlIjowLCJwaXRjaF9jdXN0b20iOjAsInlhdyI6IkF0IHRhcmdldHMiLCJwaXRja" ..
        "F9yYW5kb21fbWluIjotNDUsInlhd193YXlfY291bnQiOjMsImRlZmVuc2l2ZV9waXRjaF9qaXR0ZXIiOjAsImRlZmVuc2l2ZV95YXdfbGVmdF9yYW5kb20iO" ..
        "jAsInlhd19qaXR0ZXJfbWluIjotMzAsInlhd193YXlfNCI6LTYwLCJkZWxheV80IjoxLCJwaXRjaCI6IkRvd24iLCJ5YXdfcmFuZG9tX21pbiI6LTkwLCJ5Y" ..
        "Xdfd2F5XzciOjAsImRlZmVuc2l2ZV9waXRjaF9qaXR0ZXJfZGVsYXkiOjIsImRlZmVuc2l2ZV9waXRjaF9zcGluIjowLCJ5YXdfd2F5XzYiOjYwLCJkZWZlb" ..
        "nNpdmVfeWF3X2ppdHRlcl9kZWxheSI6MiwiZGVsYXllZCI6dHJ1ZSwicGl0Y2hfcmFuZG9tX21heCI6NDUsInN0YWdlc19kZWxheSI6MywiZGVmZW5zaXZlX" ..
        "3lhdyI6IlNwaW4iLCJkZWZlbnNpdmVfeWF3X2Zsb3dfbWF4Ijo1NSwiZGVsYXlfNyI6MSwiZGVmZW5zaXZlX3lhd19sZWZ0X2RlbGF5IjoyLCJkZWZlbnNpd" ..
        "mVfcGl0Y2hfcmFuZG9tXzIiOjAsImRlZmVuc2l2ZV9waXRjaF9qaXR0ZXJfMiI6MCwiZGVmZW5zaXZlX3BpdGNoX3JhbmRvbSI6MCwiZW5hYmxlIjp0cnVlL" ..
        "CJ5YXdfdHlwZSI6IkwmUiIsImRlZmVuc2l2ZV95YXdfcmlnaHRfZGVsYXkiOjIsInlhd193YXlfMyI6NjAsImRlZmVuc2l2ZV95YXdfcmFuZG9tIjowLCJsZ" ..
        "WZ0X3lhdyI6NDMsInlhd193YXlfMiI6MCwiZGVmZW5zaXZlX3lhd19mbG93X3N3aW5nIjo0MiwieWF3X2ppdHRlcl9hZGQiOmZhbHNlLCJ5YXdfaml0dGVyX" ..
        "3JhbmRvbWl6YXRpb24iOjAsImRlbGF5XzEiOjEsImJvZHlfeWF3X2RlbGF5IjoyLCJhbmdsZV95YXciOjAsImRlbGF5X3JhbmRvbV9taW4iOjIsInlhd19qa" ..
        "XR0ZXJfbWF4IjozMCwieWF3X2ppdHRlcl9yYW5kb21pemF0aW9uX2RlZ3JlZSI6MCwiZGVmZW5zaXZlX3lhd19mbG93X21pbiI6LTU1LCJkZWxheV8yIjoxL" ..
        "CJkZWZlbnNpdmVfeWF3X3JhbmRvbV8yIjowLCJkZWZlbnNpdmVfcGl0Y2giOiJTZWxlbmljIiwiZGVmZW5zaXZlX3lhd19yaWdodF9yYW5kb20iOjAsImRlb" ..
        "GF5XzYiOjEsImRlbGF5X3R5cGUiOiJEZWZhdWx0IiwiZGVmZW5zaXZlX3BpdGNoX2N1c3RvbSI6ODksImRlZmVuc2l2ZV95YXdfaml0dGVyXzIiOjAsImRlZ" ..
        "mVuc2l2ZV95YXdfZmxvd19zcGVlZCI6OCwieWF3X3dheV9zdGVwIjo2MCwieWF3X3dheV8xIjotNjAsImRlZmVuc2l2ZV95YXdfaml0dGVyIjowLCJkZWZlb" ..
        "nNpdmVfeWF3X2N1c3RvbSI6MCwiZm9yY2VfZGVmZW5zaXZlIjp0cnVlLCJ5YXdfaml0dGVyX2FkZF9yaWdodCI6MCwieWF3X3dheV81IjowLCJ5YXdfc3Bpb" ..
        "l9zcGVlZCI6MTAsImxyX3JhbmRvbWl6YXRpb24iOjMyLCJkZWxheV84IjoxLCJkZWxheV8xMCI6MSwiZGVsYXlfcmFuZG9tX21heCI6OCwiZGVmZW5zaXZlX" ..
        "3lhd19zcGluX3NwZWVkIjo5LCJib2R5X3lhd19hbW91bnQiOjMwLCJyaWdodF95YXciOi00MSwieWF3X2ppdHRlciI6Ik9mZiIsInlhd19yYW5kb21fbWF4I" ..
        "jo5MCwic3RhdGljX2Zha2VsYWciOmZhbHNlfV0seyJyYWdlYm90Ijp7ImRvcm1hbnRfYWltYm90Ijp7ImhvdGtleSI6WzEsMCwifiJdLCJtaW5pbXVtX2Rhb" ..
        "WFnZSI6MSwiYWNjdXJhY3kiOjcwLCJlbmFibGVkIjpmYWxzZSwiaW5kaWNhdG9yIjpmYWxzZSwiaGl0Ym94ZXMiOlsiSGVhZCIsIkNoZXN0IiwiU3RvbWFja" ..
        "CIsIkxlZ3MiLCJ+Il19LCJvbl9zaG90X2ZpeCI6eyJlbmFibGVkIjp0cnVlfSwiZG91YmxldGFwX2ltcHJvdmUiOnsiZW5hYmxlZCI6dHJ1ZX0sImFpbWJvd" ..
        "F9sb2dzIjp7ImlucHV0IjpbIkNvbnNvbGUiLCJTY3JlZW4iLCJ+Il0sImNvbG9yX3ByZWRfYyI6IiNGMDRBMzBGRiIsImNvbG9yX2hpdF9jIjoiIzlGQ0Y0N" ..
        "kZGIiwiY29sb3JfdW5yZWdfYyI6IiM1QzU2NTVGRiIsImNvbG9yX3NwcmVhZF9jIjoiI0YwRjAzMEZGIiwiZW5hYmxlZCI6dHJ1ZSwiY29sb3JfZGVhdGhfY" ..
        "yI6IiM1QzU2NTVGRiIsImNvbG9yX2NvcnJlY3Rpb25fYyI6IiNGRkEzMDBGRiJ9LCJzc2cwOF9haXIiOnsiaGl0X2NoYW5jZSI6NDYsImVuYWJsZWQiOnRyd" ..
        "WUsIm1pbmltdW1fZGFtYWdlIjoxNn19LCJmZWF0dXJlcyI6eyJhdXRvYnV5Ijp7Im5hZGVzIjpbIn4iXSwiYmFsYW5jZSI6ODAwMCwicHJpbWFyeSI6Ik5vb" ..
        "mUiLCJvdGhlciI6WyJ+Il0sImVuYWJsZWQiOmZhbHNlLCJzZWNvbmQiOiJOb25lIiwiZmFzdF9idXkiOmZhbHNlfSwiZWRnZV9zdG9wIjp7ImVuYWJsZWQiO" ..
        "mZhbHNlLCJlbmFibGVkX2giOlsxLDAsIn4iXX0sImFzcGVjdF9yYXRpbyI6eyJyYXRpbyI6MTI0LCJlbmFibGVkIjp0cnVlfSwidGhpcmRwZXJzb24iOnsiZ" ..
        "GlzdGFuY2UiOjE1MCwiZW5hYmxlZCI6ZmFsc2V9LCJhdXRvX2RlbGF5Ijp7ImVuYWJsZWQiOmZhbHNlLCJkaXNhYmxlX29uX2Nyb3VjaCI6ZmFsc2UsIndlY" ..
        "XBvbiI6WyJ+Il19LCJ0cmFzaF90YWxrIjp7InR5cGVzIjpbIn4iXSwiZW5hYmxlZCI6ZmFsc2V9LCJjb25zb2xlIjp7ImVuZW15X211dGUiOmZhbHNlLCJlb" ..
        "mFibGVkIjp0cnVlLCJkaXNhYmxlZF9jaGF0IjpmYWxzZSwiZmlsdGVyIjp0cnVlfSwiY2xhbnRhZyI6eyJ0eXBlIjoiQGRyZWFtZXJzIiwiZW5hYmxlZCI6d" ..
        "HJ1ZX0sImJhaW1fYW5kX3NhZmUiOnsiZXNwX2ZsYWdzIjpmYWxzZSwidmFsdWVfc2FmZSI6MCwiZW5hYmxlZCI6ZmFsc2UsInByaW9yaXR5IjpmYWxzZSwid" ..
        "mFsdWVfYmFpbSI6MH19LCJ2aXN1YWxzIjp7ImRtZ19pbmRpY2F0b3IiOnsiZW5hYmxlZCI6dHJ1ZSwiZW5hYmxlZF9jIjoiI0ZGRkZGRkZGIn0sImVuZW15X" ..
        "2RtZ19wcmludCI6eyJlbmFibGVkIjp0cnVlfSwiY3VzdG9tX3Njb3BlIjp7InNjb3BldHlwZSI6IkludmVydGVkIiwic2NvcGVMZW5ndGgiOjEyMCwic2Nvc" ..
        "GVHYXAiOjUsImVuYWJsZWQiOnRydWUsInNjb3BlQ29sb3IiOiIjRkZGRkZGRkYifSwiYnVsbGV0X3RyYWNlciI6eyJlbmFibGVkIjp0cnVlLCJ3aWR0aCI6M" ..
        "ywiZHVyYXRpb24iOjIwMDAsImVuYWJsZWRfYyI6IiNGRkZGRkZGRiJ9LCJ3YXRlcm1hcmsiOnsiZ3NfZWxlbWVudHMiOlsiTG9nbyIsIlVzZXJuYW1lIiwiR" ..
        "lBTIiwiUGluZyIsIlNwZWVkIiwiS1wvRCIsIlRpbWUiLCJ+Il0sImNvbG9yIjoiI0M5QTRBNEZGIiwiZW5hYmxlZCI6dHJ1ZSwic3R5bGUiOiJDbGFzc2ljI" ..
        "iwiZWxlbWVudHMiOlsiVXNlcm5hbWUiLCJCdWlsZCIsIlRpbWUiLCJ+Il19LCJhd2FsbF9jcm9zc2hhaXIiOnsiZW5hYmxlZCI6dHJ1ZX0sImhlYWx0aHNob" ..
        "3QiOnsiZW5hYmxlZCI6dHJ1ZX0sInNjcmVlbl9pbmRpY2F0b3JzIjp7ImVuYWJsZWQiOnRydWUsInN0eWxlIjoiUHJldHR5IiwicHJldHR5X2NvbG9yIjoiI" ..
        "0FDQTdEMUZGIn0sImNvbnNvbGVfbW9kdWxhdGlvbiI6eyJlbmFibGVkIjp0cnVlLCJlbmFibGVkX2MiOiIjMTQxOTFFOTYifSwiaGl0cmF0ZSI6eyJlbmFib" ..
        "GVkIjp0cnVlfSwibmV0Z3JhcGgiOnsib2Zmc2V0Ijo2NiwiY29sb3IiOiIjRTVFNUIyRkYiLCJlbmFibGVkIjp0cnVlLCJkaXNwbGF5IjpbIkZyYW1lcmF0Z" ..
        "SIsIkNvbm5lY3Rpb24iLCJTZXJ2ZXIgcmVzcG9uc2UiLCJ+Il0sImZvbnQiOiJCb2xkIn19fV0="
    configs_db.cfg_list[1] = default_config

    configs_system.create = function()
        c_input = menu.home.configs.input:get()
        if c_input == "" then print("Failed to create config: empty config name") client.exec("play resource\\warning.wav") return end
        for i, v in pairs(configs_db.menu_list) do if c_input == v then print("Failed to create config: config with this name already exists") client.exec("play resource\\warning.wav") return end end
    
        local data = save_full_cfg()
        local encrypted = "selene_"..libs.base64.encode(json.stringify(data))
    
        table.insert(configs_db.menu_list, c_input)
        table.insert(configs_db.cfg_list, encrypted)
        menu.home.configs.input:set("")
    
        database.write(configs_system.db, configs_db)
        
        menu.home.configs.list:update(configs_db.menu_list)
        log_preset("Created ", c_input)
        
        local r, g, b = helps.get_accent_rgb()
        notifications.new(string.format("Сonfig $%s$ create", c_input),  r, g, b)
        client.exec("play ui\\beepclear")
        
    end

    configs_system.save = function(id)
        if id == 1 then print("Failed to save config: you cant change default config") client.exec("play resource/warning.wav") return end

        
        local data = save_full_cfg()
        local encrypted = "selene_"..libs.base64.encode(json.stringify(data))
        configs_db.cfg_list[id] = encrypted

        database.write(configs_system.db, configs_db)
    
        menu.home.configs.list:update(configs_db.menu_list)
        log_preset("Saved ", configs_db.menu_list[id])
    
        local r, g, b = helps.get_accent_rgb()
        notifications.new(string.format("Сonfig $%s$ saved", configs_db.menu_list[id]),  r, g, b)
        client.exec("play ui\\beepclear")
    end

    configs_system.load = function(id)

        selected_config = string.gsub(configs_db.cfg_list[id], "selene_", "")
        local decrypted = json.parse(libs.base64.decode(selected_config))
        load_full_cfg(decrypted)
    
        menu.home.configs.input:set("")
    
        menu.home.configs.list:update(configs_db.menu_list)
        log_preset("Loaded ", configs_db.menu_list[id])
        
        local r, g, b = helps.get_accent_rgb()
        notifications.new(string.format("Сonfig $%s$ loaded", configs_db.menu_list[id]), r, g, b)
        client.exec("play ui\\beepclear")
    end

    configs_system.delete = function(id)
        if id == 1 then print("Failed to delete config: you cant delete default config") client.exec("play resource\\warning.wav") return end
        
        local cfg_name = configs_db.menu_list[id]

        for i = #configs_db.cfg_list, 1, -1 do
            if id == i then
                table.remove(configs_db.cfg_list, i)
                table.remove(configs_db.menu_list, i)
            end
        end
    
        database.write(configs_system.db, configs_db)
        menu.home.configs.list:update(configs_db.menu_list)
        log_preset("Deleted ", cfg_name)
        
        local r, g, b = helps.get_accent_rgb()
        notifications.new(string.format("Сonfig $%s$ deleted", cfg_name), r, g, b)
        client.exec("play ui\\beepclear")
    end

    configs_system.export = function()
        local data = save_full_cfg()
    
        local encrypted = libs.base64.encode(json.stringify(data))
        helps.clipboard_set("selene_"..encrypted)
        log_preset("Exported config")
    
        local r, g, b = helps.get_accent_rgb()
        notifications.new("Config exported", r, g, b)

        client.exec("play ui\\beepclear")
    end

    -- Wraith.lua config importer (supports [selene] ..._, [aesthetic] ..._, JSON v2 & legacy '_'-list)
    local WRAITH_AESTHETIC_ALPHABET = "bjW9MagJsut5xDz36Hvl74nC8Eoy0GIUVX2NLQepckFfrBYOhRZKAwmSqidP1T+/="
    local WRAITH_STANCE_MAP = {
        [1] = 1,   -- global -> Shared
        [2] = 2,   -- standing -> Standing
        [3] = 3,   -- moving -> Running
        [4] = 4,   -- slow motion -> Walking
        [5] = 7,   -- in air -> Air
        [6] = 8,   -- in air duck -> Air Crouch
        [7] = 5,   -- in duck -> Crouching
        [8] = 6,   -- in duck moving -> Sneaking
        [9] = 9,   -- in fake duck -> Fake Duck
        [10] = 10, -- fakelag -> Fakelag
        [11] = 11, -- manual -> Manual
        [12] = 12, -- freestanding -> Freestanding
        [13] = 13, -- backstab -> Backstab
        [14] = 14, -- height -> Height
        [15] = 15, -- high distance -> High Distance
        [16] = 16, -- legit -> Legit
    }
    local WRAITH_PITCH_MAP = {
        off = "Off", default = "Down", down = "Down", minimal = "Down",
        up = "Up", zero = "Zero", custom = "Custom", random = "Random",
        sway = "Random", switch = "Random",
    }
    local WRAITH_JITTER_MAP = {
        off = "Off", offset = "Offset", center = "Center", random = "Random",
        skitter = "Skitter", slow = "Jitter", jitter = "Jitter", delayed = "Jitter",
        ["3-way"] = "X Way", ["5-way"] = "X Way", ["7-way"] = "X Way", ["x way"] = "X Way",
        spin = "Spin", rotate = "Rotate", sway = "Sway",
        modern = "Center", demonic = "Random", adaptive = "Center", ["random-step"] = "Random", meta = "Skitter",
    }
    local WRAITH_BODY_MAP = {
        off = "Off", opposite = "Opposite", jitter = "Jitter", static = "Static",
        random = "Random", ["min/max"] = "Random", sway = "Sway", adaptive = "Side Based",
        ticks = "Ticks", ["random ticks"] = "Random Ticks", ["desync freeze"] = "Static",
    }
    local WRAITH_DEF_PITCH_MAP = {
        off = "Disabled", down = "Down", up = "Up", minimal = "Down", zero = "Zero",
        custom = "Custom", jitter = "Jitter", random = "Random", sway = "Sway",
        spin = "Spin", switch = "Switch", ["random static"] = "Random Static",
        fluctuate = "Jitter", ["cross switch"] = "Swap", ["3-way"] = "Swap",
        ["five point"] = "Jitter", ["edge sweep"] = "Spin", adaptive = "Selenic", demonic = "Selenic",
    }
    local WRAITH_DEF_YAW_MAP = {
        off = "Disabled", forward = "Static", spin = "Spin", jitter = "Jitter",
        opposite = "Side Based", ["opposite jitter"] = "Random Jitter", custom = "Custom",
        sideways = "Side Based", ["3-way"] = "Flow", ["5-way"] = "Flow",
        ["left/right"] = "Timed Side", ["side-based"] = "Side Based", random = "Random",
        distortion = "Flow", flick = "Switch", ["move-based"] = "Peek Side",
        sway = "Sway", ["snap jitter"] = "Jitter", ["cross switch"] = "Swap",
        ["adaptive snap"] = "Peek Side", freestanding = "Peek Side",
        ["spin jitter"] = "Spin Jitter", ["random jitter"] = "Random Jitter", delayed = "Timed Side",
    }

    local function clamp_num(v, lo, hi)
        local n = tonumber(v)
        if n == nil then return nil end
        if n < lo then return lo elseif n > hi then return hi end
        return n
    end

    local function decode_custom_b64(str, alphabet)
        local ok_lib, res_lib = pcall(libs.base64.decode, str, alphabet)
        if ok_lib and type(res_lib) == "string" and #res_lib > 0 then
            return res_lib
        end
        local map = {}
        for i = 1, 64 do map[alphabet:sub(i, i)] = i - 1 end
        local pad_ch = alphabet:sub(65, 65)
        local out = {}
        local buf, bits = 0, 0
        for i = 1, #str do
            local ch = str:sub(i, i)
            if ch == pad_ch then break end
            local v = map[ch]
            if v ~= nil then
                buf = buf * 64 + v
                bits = bits + 6
                if bits >= 8 then
                    bits = bits - 8
                    local byte = math.floor(buf / (2 ^ bits)) % 256
                    out[#out + 1] = string.char(byte)
                end
            end
        end
        return table.concat(out)
    end

    local function safe_pui_set(ctrl, val)
        if ctrl == nil or val == nil then return false end
        local ok = pcall(function() ctrl:set(val) end)
        return ok
    end

    local function apply_wraith_stance(builder_idx, st)
        local b = aa_builder[builder_idx]
        if not b or type(st) ~= "table" then return 0 end
        local applied = 0
        local function set_f(ctrl, val)
            if safe_pui_set(ctrl, val) then applied = applied + 1 end
        end

        if type(st[0]) == "boolean" then set_f(b.enable, st[0]) end
        if type(st[1]) == "string" then
            set_f(b.pitch, WRAITH_PITCH_MAP[st[1]:lower()] or "Down")
        end
        if st[2] ~= nil then set_f(b.pitch_custom, clamp_num(st[2], -89, 89)) end

        local yb = type(st[3]) == "string" and st[3]:lower() or nil
        local ym = type(st[4]) == "string" and st[4]:lower() or nil
        if yb == "at targets" then
            set_f(b.yaw, "At targets")
        elseif ym == "static" then
            set_f(b.yaw, "Static ")
        elseif yb == "local view" then
            set_f(b.yaw, ym == "180" and "Backward" or "Local view")
        elseif ym == "180" then
            set_f(b.yaw, "Backward")
        end

        if st[17] == true then
            set_f(b.yaw_type, "L&R")
            set_f(b.left_yaw, clamp_num(st[18], -180, 180))
            set_f(b.right_yaw, clamp_num(st[19], -180, 180))
        elseif ym == "spin" then
            set_f(b.yaw_type, "Spin")
        elseif st[6] == "3-way" or st[6] == "5-way" or st[6] == "7-way" or st[6] == "x way" then
            set_f(b.yaw_type, "X-Way")
            local wc = st[6] == "5-way" and 5 or (st[6] == "7-way" and 7 or 3)
            set_f(b.yaw_way_count, wc)
            if st[22] ~= nil then set_f(b.yaw_way_step, clamp_num(st[22], -180, 180)) end
            if st[31] == "custom" then
                set_f(b.yaw_way_manual, true)
                set_f(b.yaw_way_1, clamp_num(st[32], -180, 180))
                set_f(b.yaw_way_2, clamp_num(st[33], -180, 180))
                set_f(b.yaw_way_3, clamp_num(st[34], -180, 180))
                set_f(b.yaw_way_4, clamp_num(st[35], -180, 180))
                set_f(b.yaw_way_5, clamp_num(st[36], -180, 180))
            end
        else
            set_f(b.yaw_type, "Static ")
        end

        if st[5] ~= nil then set_f(b.angle_yaw, clamp_num(st[5], -180, 180)) end
        if type(st[6]) == "string" then
            set_f(b.yaw_jitter, WRAITH_JITTER_MAP[st[6]:lower()] or "Off")
        end
        if st[7] ~= nil then set_f(b.yaw_jitter_degree, clamp_num(st[7], -90, 90)) end
        if st[21] ~= nil then
            local jr = clamp_num(st[21], -90, 90)
            set_f(b.yaw_jitter_randomization, jr)
            set_f(b.yaw_jitter_randomization_degree, jr)
        end

        local j_del = clamp_num(st[20], 1, 16)
        local j_max = clamp_num(st[37], 1, 16)
        if j_del ~= nil and (j_del > 1 or st[6] == "delayed") then
            set_f(b.delayed, true)
            set_f(b.body_yaw_delay, clamp_num(j_del, 2, 16))
            if j_max ~= nil and j_max > j_del then
                set_f(b.delay_type, "Random")
                set_f(b.delay_random_min, j_del)
                set_f(b.delay_random_max, j_max)
            else
                set_f(b.delay_type, "Default")
            end
        elseif j_del == 1 then
            set_f(b.delayed, false)
        end

        if type(st[8]) == "string" then
            set_f(b.body_yaw, WRAITH_BODY_MAP[st[8]:lower()] or "Off")
        end
        if st[23] == true and st[24] ~= nil then
            set_f(b.body_yaw_amount, clamp_num(st[24], -60, 60))
        elseif st[9] ~= nil then
            set_f(b.body_yaw_amount, clamp_num(st[9], -60, 60))
        end
        if st[26] ~= nil then set_f(b.lr_randomization, clamp_num(st[26], 0, 100)) end

        if type(st[14]) == "boolean" then set_f(b.force_defensive, st[14]) end
        if type(st[15]) == "string" then
            set_f(b.defensive_pitch, WRAITH_DEF_PITCH_MAP[st[15]:lower()] or "Disabled")
        end
        if st[27] ~= nil then
            local dp1 = clamp_num(st[27], -89, 89)
            set_f(b.defensive_pitch_custom, dp1)
            set_f(b.defensive_pitch_jitter, dp1)
            set_f(b.defensive_pitch_spin, dp1)
            set_f(b.defensive_pitch_random, dp1)
        end
        if st[41] ~= nil then
            local dp2 = clamp_num(st[41], -89, 89)
            set_f(b.defensive_pitch_jitter_2, dp2)
            set_f(b.defensive_pitch_spin_2, dp2)
            set_f(b.defensive_pitch_random_2, dp2)
        end
        if type(st[16]) == "string" then
            set_f(b.defensive_yaw, WRAITH_DEF_YAW_MAP[st[16]:lower()] or "Disabled")
        end
        if st[28] ~= nil then
            local dy1 = clamp_num(st[28], -180, 180)
            set_f(b.defensive_yaw_custom, dy1)
            set_f(b.defensive_yaw_jitter, dy1)
            set_f(b.defensive_yaw_random, dy1)
        end
        if st[29] ~= nil then
            set_f(b.defensive_yaw_spin_speed, clamp_num(math.floor(tonumber(st[29]) * 0.33 + 0.5), 1, 30))
        end
        return applied
    end

    local function try_import_wraith(raw_text)
        if type(raw_text) ~= "string" then return false, 0 end
        local trimmed = raw_text:match("^%s*(.-)%s*$")
        if trimmed == "" then return false, 0 end

        local decoded_str = nil
        local sel_p = trimmed:match("%[selene%]%s*(.-)_$") or trimmed:match("%[selene%]%s*(.-)_")
        local aes_p = trimmed:match("%[aesthetic%]%s*(.-)_$") or trimmed:match("%[aesthetic%]%s*(.-)_")
        if sel_p then
            local ok_b, res_b = pcall(libs.base64.decode, sel_p)
            if ok_b and type(res_b) == "string" then decoded_str = res_b end
        elseif aes_p then
            decoded_str = decode_custom_b64(aes_p, WRAITH_AESTHETIC_ALPHABET)
        elseif trimmed:sub(1, 1) == "{" then
            decoded_str = trimmed
        else
            local ok_b, res_b = pcall(libs.base64.decode, trimmed)
            if ok_b and type(res_b) == "string" and (#res_b > 0) then
                decoded_str = res_b
            end
        end
        if not decoded_str or decoded_str == "" then return false, 0 end

        local ok_j, wdata = pcall(json.parse, decoded_str)
        local applied = 0

        if ok_j and type(wdata) == "table" then
            local stances = {}
            local aa2, rbot, vis, wm = {}, {}, {}, {}
            local found_wraith = false

            for enc_k, val_arr in pairs(wdata) do
                if type(enc_k) == "string" and type(val_arr) == "table" then
                    local cat, path = enc_k:match("^([^\31]+)\31(.+)$")
                    if cat and path then
                        found_wraith = true
                        local v1 = val_arr[1]
                        local s_idx, c_idx = path:match("^stances%.(%d+)%.(%d+)$")
                        if s_idx and c_idx then
                            local si, ci = tonumber(s_idx), tonumber(c_idx)
                            stances[si] = stances[si] or {}
                            stances[si][ci] = v1
                        elseif path:sub(1, 11) == "anti-aim 2." then
                            aa2[path:sub(12)] = val_arr
                        elseif path:sub(1, 8) == "ragebot." then
                            rbot[path:sub(9)] = val_arr
                        elseif path:sub(1, 8) == "visuals." then
                            vis[path:sub(9)] = val_arr
                        elseif path:sub(1, 5) == "misc." then
                            wm[path:sub(6)] = val_arr
                        end
                    end
                end
            end

            if not found_wraith then return false, 0 end

            for w_idx, r_idx in pairs(WRAITH_STANCE_MAP) do
                if stances[w_idx] then
                    applied = applied + apply_wraith_stance(r_idx, stances[w_idx])
                end
            end

            local function set_opt(ctrl, val)
                if safe_pui_set(ctrl, val) then applied = applied + 1 end
            end

            -- Anti-Aim 2
            if aa2["3"] then set_opt(menu.antiaim.other.manuals.enabled, aa2["3"][1] == true) end
            if aa2["safe_head_cb"] then set_opt(menu.antiaim.other.aa_tweakers.safe_head, aa2["safe_head_cb"][1] == true) end
            if aa2["anti_backstab_cb"] then set_opt(menu.antiaim.other.aa_tweakers.avoid_backstab, aa2["anti_backstab_cb"][1] == true) end
            if aa2["fast_ladder_cb"] then set_opt(menu.antiaim.other.fast_ladder.enabled, aa2["fast_ladder_cb"][1] == true) end
            if aa2["anti_brute_cb"] then set_opt(menu.antiaim.helpers.other.antibrute, aa2["anti_brute_cb"][1] == true) end
            if aa2["anti_brute_mode"] and type(aa2["anti_brute_mode"][1]) == "string" then
                local abm = aa2["anti_brute_mode"][1]:lower()
                set_opt(menu.antiaim.helpers.other.antibrute_method,
                    abm == "phase shift" and "Shift" or (abm == "random offset" and "Random" or "Invert"))
            end

            -- Ragebot
            if rbot["ssg08_air_stop"] then set_opt(menu.misc.ragebot.ssg08_air.enabled, rbot["ssg08_air_stop"][1] == true) end
            if rbot["ssg08_air_hc"] then set_opt(menu.misc.ragebot.ssg08_air.hit_chance, clamp_num(rbot["ssg08_air_hc"][1], 0, 100)) end

            -- Visuals
            if vis["ind_cb"] then set_opt(menu.misc.visuals.screen_indicators.enabled, vis["ind_cb"][1] == true) end
            if vis["2"] then set_opt(menu.misc.visuals.watermark.enabled, vis["2"][1] == true) end
            if vis["watermark_style"] and type(vis["watermark_style"][1]) == "string" then
                set_opt(menu.misc.visuals.watermark.style, vis["watermark_style"][1] == "modern" and "Modern" or "Classic")
            end
            if vis["9"] then set_opt(menu.misc.visuals.manual_arrows.enabled, vis["9"][1] == true) end
            if vis["aspect_ratio"] then set_opt(menu.misc.features.aspect_ratio.enabled, vis["aspect_ratio"][1] == true) end
            if vis["aspect_ratio_value"] then set_opt(menu.misc.features.aspect_ratio.ratio, clamp_num(vis["aspect_ratio_value"][1], 1, 200)) end
            if vis["event_logger_cb"] then set_opt(menu.misc.ragebot.aimbot_logs.enabled, vis["event_logger_cb"][1] == true) end

            -- Misc
            if wm["anim_cb"] then set_opt(menu.antiaim.other.anim_breaker.enabled, wm["anim_cb"][1] == true) end
            if wm["4"] then set_opt(menu.misc.features.trash_talk.enabled, wm["4"][1] == true) end
            if wm["9"] then set_opt(menu.misc.features.clantag.enabled, wm["9"][1] == true) end
            if wm["console_filter"] then
                set_opt(menu.misc.features.console.enabled, wm["console_filter"][1] == true)
                set_opt(menu.misc.features.console.filter, wm["console_filter"][1] == true)
            end

            return applied > 0, applied
        end

        -- Legacy Wraith flat '_'-separated config (17 controls per stance)
        if decoded_str:find("_", 1, true) then
            local vals = {}
            for tok in decoded_str:gmatch("([^_]+)") do
                vals[#vals + 1] = tok
            end
            if #vals >= 17 then
                for w_idx = 1, 16 do
                    local base = (w_idx - 1) * 17
                    if base + 17 <= #vals then
                        local st = {}
                        for ci = 0, 16 do
                            local raw_v = vals[base + ci + 1]
                            if raw_v == "true" then st[ci] = true
                            elseif raw_v == "false" then st[ci] = false
                            elseif raw_v:match("^%-?%d+%.?%d*$") then st[ci] = tonumber(raw_v)
                            else st[ci] = raw_v end
                        end
                        local r_idx = WRAITH_STANCE_MAP[w_idx]
                        if r_idx then applied = applied + apply_wraith_stance(r_idx, st) end
                    end
                end
                return applied > 0, applied
            end
        end

        return false, 0
    end

    configs_system.import = function(input)
        local data = input ~= nil and input or helps.clipboard_get()
        if type(data) ~= "string" or data == "" then
            print("Failed to import config: clipboard is empty")
            client.exec("play resource\\warning.wav")
            return
        end

        if data:find("selene_", 1, true) then
            local import_b64 = data:gsub("^%s*selene_", ""):gsub("selene_", "")
            local ok_d, raw_json = pcall(libs.base64.decode, import_b64)
            local ok_p, parsed = false, nil
            if ok_d and type(raw_json) == "string" then
                ok_p, parsed = pcall(json.parse, raw_json)
            end
            if ok_p and type(parsed) == "table" then
                load_full_cfg(parsed)
                log_preset("Imported config")
                local r, g, b = helps.get_accent_rgb()
                notifications.new("Config imported", r, g, b)
                client.exec("play ui\\beepclear")
                return
            end
        end

        local ok_w, w_count = try_import_wraith(data)
        if ok_w then
            log_preset("Imported config ", string.format("(%d)", w_count))
            local r, g, b = helps.get_accent_rgb()
            notifications.new(string.format("config imported ($%d$)", w_count), r, g, b)
            client.exec("play ui\\beepclear")
            return
        end

        print("Failed to import config: unsupported format (expected selene_ config)")
        client.exec("play resource\\warning.wav")
    end

    menu.home.configs.list:set_callback(function()
        local idx = menu.home.configs.list:get()
        if type(idx) == "number" and configs_db.menu_list[idx + 1] then
            menu.home.configs.input:set(configs_db.menu_list[idx + 1])
        end
    end)

    menu.home.configs.create:set_callback(function() 
        configs_system.create()
    end)

    menu.home.configs.save:set_callback(function() 
        configs_system.save(menu.home.configs.list:get() + 1)
    end)

    menu.home.configs.load:set_callback(function() 
        configs_system.load(menu.home.configs.list:get() + 1)
    end)

    menu.home.configs.delete:set_callback(function() 
        configs_system.delete(menu.home.configs.list:get() + 1)
    end)

    menu.home.configs.import:set_callback(function() 
        configs_system.import()
    end)

    menu.home.configs.export:set_callback(function() 
        configs_system.export()
    end)

    menu.home.info.discord:set_callback(function()
        helps.link('https://dsc.gg/netgraph')
    end)

    menu.home.configs.list:update(configs_db.menu_list)
    
end

---------------------------------------------------------------------------
---------------------------------------------------------------------------

--------------------------------------------------------------------------
--                                EVENTS                                --
--------------------------------------------------------------------------

local dormant_aimbot = {
    records = {},
    last_seen = {},
    searching = false,
}

local dormant_hitbox_offsets = {
    Head = 64,
    Chest = 48,
    Stomach = 38,
    Legs = 20,
}

function dormant_aimbot.setup_command(cmd)
    local settings = menu.misc.ragebot.dormant_aimbot
    if not settings.enabled:get() then
        if dormant_aimbot.searching or next(dormant_aimbot.records) ~= nil then
            dormant_aimbot.records = {}
            dormant_aimbot.searching = false
        end
        return
    end

    local player = entity.get_local_player()
    if next(dormant_aimbot.records) ~= nil then
        dormant_aimbot.records = {}
    end
    dormant_aimbot.searching = false
    local enemies = entity.get_players(true)
    local now = globals.realtime()
    for i = 1, #enemies do
        local target = enemies[i]
        if entity.is_alive(target) and entity.is_enemy(target) then
            if not entity.is_dormant(target) then
                local x, y, z = entity.get_origin(target)
                if x and y and z then
                    local rec = dormant_aimbot.last_seen[target]
                    if rec then
                        rec.x, rec.y, rec.z, rec.time = x, y, z, now
                    else
                        dormant_aimbot.last_seen[target] = {x = x, y = y, z = z, time = now}
                    end
                end
            elseif dormant_aimbot.last_seen[target]
                and now - dormant_aimbot.last_seen[target].time > 2.5 then
                dormant_aimbot.last_seen[target] = nil
            end
        else
            dormant_aimbot.last_seen[target] = nil
        end
    end
    if not settings.hotkey:get() or not player or not entity.is_alive(player) then
        return
    end

    local weapon = entity.get_player_weapon(player)
    local clip = weapon and entity.get_prop(weapon, "m_iClip1")
    if not weapon or not clip or clip <= 0 then return end

    local eye_x, eye_y, eye_z = client.eye_position()
    if not eye_x then return end
    local selected_hitboxes = settings.hitboxes:get()
    if type(selected_hitboxes) ~= "table" or #selected_hitboxes == 0 then return end
    local min_damage = settings.minimum_damage:get()
    local max_damage, best_x, best_y, best_z = 0, nil, nil, nil

    for i = 1, #enemies do
        local target = enemies[i]
        if entity.is_alive(target) and entity.is_enemy(target)
            and entity.is_dormant(target)
            and plist.get(target, "Add to whitelist") ~= true then
            local last_seen = dormant_aimbot.last_seen[target]
            if last_seen and now - last_seen.time <= 2.5 then
                dormant_aimbot.searching = true
                local best_hitbox_damage = 0
                local hx, hy, hz = nil, nil, nil
                for j = 1, #selected_hitboxes do
                    local offset = dormant_hitbox_offsets[selected_hitboxes[j]]
                    if offset then
                        local x, y, z = last_seen.x, last_seen.y, last_seen.z + offset
                        local _, damage = client.trace_bullet(player, eye_x, eye_y, eye_z, x, y, z)
                        if damage and damage > best_hitbox_damage
                            and damage >= min_damage
                            and not client.visible(x, y, z) then
                            best_hitbox_damage = damage
                            hx, hy, hz = x, y, z
                        end
                    end
                end

                if hx ~= nil then
                    dormant_aimbot.records[target] = true
                    if best_hitbox_damage > max_damage then
                        max_damage = best_hitbox_damage
                        best_x, best_y, best_z = hx, hy, hz
                    end
                end
            end
        end
    end

    if best_x == nil then return end
    local penalty = entity.get_prop(weapon, "m_fAccuracyPenalty")
    local spread = entity.get_prop(weapon, "m_fSpread")
    if penalty == nil or spread == nil then return end
    local max_inaccuracy = 0.075 - (settings.accuracy:get() - 30) * (0.065 / 70)
    if penalty + spread > max_inaccuracy then return end

    local cur = globals.curtime()
    local next_attack = entity.get_prop(player, "m_flNextAttack") or 0
    local next_primary = entity.get_prop(weapon, "m_flNextPrimaryAttack") or 0
    local next_secondary = entity.get_prop(weapon, "m_flNextSecondaryAttack") or 0
    if cur < math.max(next_attack, next_primary, next_secondary) or cmd.chokedcommands ~= 0 then
        return
    end

    local dx, dy, dz = best_x - eye_x, best_y - eye_y, best_z - eye_z
    cmd.pitch = math.deg(math.atan2(-dz, math.sqrt(dx * dx + dy * dy)))
    cmd.yaw = math.deg(math.atan2(dy, dx))
    cmd.in_attack = 1
end

function dormant_aimbot.render()
    local settings = menu.misc.ragebot.dormant_aimbot
    if not settings.enabled:get() or not settings.indicator:get()
        or not settings.hotkey:get() or not dormant_aimbot.searching then
        return
    end
    local can_hit = next(dormant_aimbot.records) ~= nil
    renderer.indicator(can_hit and 252 or 132, can_hit and 222 or 196, can_hit and 30 or 20, 245, "DORM")
end

local selene_netgraph_profile = {
    source = "selene.lua",
    game_build = "unknown",
    engine_interface = "VEngineClient014",
    get_net_channel_info = 78,
    average_latency = 10,
    average_loss = 11,
    average_choke = 12,
    remote_framerate = 25,
    globalvars_signature = "\xA1\xCC\xCC\xCC\xCC\x5E\x8B\x40\x10",
    globalvars_signature_offset = 1,
    frame_start_stddev_offset = 0x0C,
}

local netgraph = { } do
    local ffi = libs.ffi
    local settings = menu.misc.visuals.netgraph
    local framerate_avg_frac = 0.9
    local net_channel_info = vtable_bind(
        "engine.dll", selene_netgraph_profile.engine_interface,
        selene_netgraph_profile.get_net_channel_info, "void*(__thiscall*)(void*)"
    )
    local get_average_latency = vtable_thunk(
        selene_netgraph_profile.average_latency, "float(__thiscall*)(void*, int flow)"
    )
    local get_average_loss = vtable_thunk(
        selene_netgraph_profile.average_loss, "float(__thiscall*)(void*, int flow)"
    )
    local get_average_choke = vtable_thunk(
        selene_netgraph_profile.average_choke, "float(__thiscall*)(void*, int flow)"
    )
    local get_remote_framerate = vtable_thunk(
        selene_netgraph_profile.remote_framerate,
        "void(__thiscall*)(void*, float*, float*, float*)"
    )
    local updaterate = cvar.cl_updaterate
    local hold_server_framerate = cvar.net_graphholdsvframerate
    local frame_time = 0
    local average_latency = 0
    local average_packet_loss = 0
    local average_packet_choke = 0
    local server_frame_time = ffi.new("float[1]")
    local server_frame_stddev = ffi.new("float[1]")
    local server_start_stddev = ffi.new("float[1]")
    local font_flags = {
        Default = "",
        Small = "-",
        Bold = "b",
    }

    local globalvars_stddev_ptr = nil
    local signature = client.find_signature(
        "client.dll", selene_netgraph_profile.globalvars_signature
    )
    if signature ~= nil then
        local signature_bytes = ffi.cast("unsigned char*", signature)
        if signature_bytes[0] == 0xA1 and signature_bytes[5] == 0x5E
            and signature_bytes[6] == 0x8B and signature_bytes[7] == 0x40
            and signature_bytes[8] == 0x10 then
            local globalvars_address = ffi.cast("char*", signature)
                + selene_netgraph_profile.globalvars_signature_offset
            local gv = ffi.cast("void***", globalvars_address)[0][0]
            if gv ~= nil then
                globalvars_stddev_ptr = ffi.cast("float*", ffi.cast("char*", gv) + selene_netgraph_profile.frame_start_stddev_offset)
            end
        end
    end
    if globalvars_stddev_ptr == nil then
        client.color_log(255, 96, 96, "[Netgraph] Frame variance unavailable: CGlobalVarsBase signature did not validate.")
    end

    local cached_text = ""
    local cached_text_h = 0
    local cached_flags = ""
    local next_text_refresh = 0
    local lines_buf = {}

    local function update_framerate_data()
        frame_time = framerate_avg_frac * frame_time
            + (1 - framerate_avg_frac) * globals.absoluteframetime()
        if frame_time <= 0 then
            frame_time = 1
        end
    end

    local function update_networking_data(nci)
        if nci == nil then return end
        get_remote_framerate(nci, server_frame_time, server_frame_stddev, server_start_stddev)
        average_latency = get_average_latency(nci, 0)
        average_packet_loss = get_average_loss(nci, 1)
        average_packet_choke = get_average_choke(nci, 1)
        local update_rate = updaterate:get_float()
        if update_rate > 0.001 then
            average_latency = average_latency - 0.5 / update_rate
        end
        average_latency = math.max(0, average_latency)
    end

    function netgraph.render()
        if not settings.enabled:get() then return end

        update_framerate_data()
        local selected_font = settings.font:get()
        local flags = font_flags[selected_font]
        if flags == nil then return end

        local now = globals.realtime()
        if now >= next_text_refresh or cached_flags ~= flags then
            next_text_refresh = now + 0.05
            cached_flags = flags
            local nci = net_channel_info()
            update_networking_data(nci)

            local n = 0
            if settings.display:get("Framerate") then
                local variance = globalvars_stddev_ptr ~= nil
                    and string.format("%4.1f ms", globalvars_stddev_ptr[0] * 1000) or "N/A"
                n = n + 1
                lines_buf[n] = string.format(
                    "fps: %5i  var: %s  ping: %i ms",
                    1 / frame_time, variance, average_latency * 1000
                )
            end

            if nci ~= nil then
                if settings.display:get("Connection") then
                    n = n + 1
                    lines_buf[n] = string.format(
                        "loss: %3i%%  choke: %2i%%",
                        average_packet_loss * 100, average_packet_choke * 100
                    )
                end
                if settings.display:get("Server response") then
                    n = n + 1
                    lines_buf[n] = string.format(
                        "sv:%5.1f %s%4.1f ms   var: %6.3f ms",
                        server_frame_time[0] * 1000,
                        hold_server_framerate:get_int() == 1 and "~/" or "+-",
                        server_frame_stddev[0] * 1000,
                        server_start_stddev[0] * 1000
                    )
                end
            end
            for i = n + 1, #lines_buf do lines_buf[i] = nil end

            local text = table.concat(lines_buf, "\n")
            if flags == "-" then
                text = text:upper()
            end
            cached_text = text
            local _, th = renderer.measure_text(flags, text)
            cached_text_h = th or 0
        end

        if cached_text == "" then return end
        local screen_width, screen_height = client.screen_size()
        local offset = settings.offset:get() * 0.01
        local x = 60 + (screen_width - 260 - 60) * offset
        local y = screen_height - 59 - cached_text_h
        local r, g, b, a = settings.color:get()
        renderer.text(x, y, r, g, b, a, flags, nil, cached_text)
    end
end

local trash_talk = { } do
    local settings = menu.misc.features.trash_talk
    local queue_state = {last_sent_time = 0, queue = {}}
    local kill_phrases = {"Estk came to my door last night and said selene best ◣◢ I say ok king 👑",
    '忧郁[SELENE]摧毁一切!',
    '`𝐬𝐞𝐥𝐞𝐧𝐞.𝐰𝐬 𝐫𝐞𝐜𝐨𝐝𝐞 𝐨𝐰𝐧𝐢𝐧𝐠 𝐦𝐞 𝐚𝐧𝐝 𝐚𝐥𝐥',
    '𝐫𝐮 𝐩𝐚𝐬𝐭𝐞 𝐝𝐞𝐬𝐭𝐫𝐨𝐲𝐬 𝐟𝐫𝐨𝐦 𝐬𝐞𝐥𝐞𝐧𝐞 𝐫𝐞𝐜𝐨𝐝𝐞',
    '𝚍𝚘 𝚢𝚘𝚞 𝚠𝚊𝚗𝚝 𝚝𝚘 𝚋𝚎 𝚕𝚒𝚔𝚎 𝚖𝚎? 𝚋𝚞𝚢 `𝚜𝚎𝚕𝚎𝚗𝚎.𝚠𝚜 ',
    '☆꧁✬◦°˚°◦. ɛʐ ʄօʀ ꞩɛʟɛռɛ recode .◦°˚°◦✬꧂☆',
      "ｓｅｌｅｎｅ.ｌｕａ ｒｅｃｏｄｅ ｇａｖｅ ｍｅ ａ ｇｏｄｍｏｄｅ",
      "♥ 𝙎𝙀𝙇𝙀𝙉𝙀 𝘼𝙉𝙏𝙄-𝘼𝙄𝙈𝘽𝙊𝙏 𝙍𝙀𝘾𝙊𝘿𝙀 𝘼𝙉𝙂𝙇𝙀𝙎 ♥",
      '𝕞𝕪 𝕣𝕖𝕝𝕚𝕘𝕚𝕠𝕟... 𝕤𝕖𝕝𝕖𝕟𝕖~𝕣𝕖𝕔𝕠𝕕𝕖;𝔸𝕤-𝕊𝕒𝕝𝕒𝕞𝕦 𝔸𝕝𝕒𝕚𝕜𝕦𝕞 𝕨𝕒 ℝ𝕒𝕙𝕞𝕒𝕥𝕦𝕝𝕝𝕒𝕙',
      "𝙀𝙕 𝙈𝘼𝙋𝘼【１６－０】",
      "ⓁⒶⒸⒽⒷⓄⓂⒷ",
      "₦_₦",
      'zero chance to kill selene.ws recode user *_*',
      "♘ ☇ 𝚜𝚌𝚘𝚘𝚝 𝚡 𝚜𝚟𝚗 𝚏𝚝 𝚜𝚎𝚕𝚎𝚗𝚎.𝚕𝚞𝚊 recode (◣◢) ✟",
      "ஃᅔ>.< член в заднице у носорогов ＳＥＬＥＮＥ ＲＥＣＯＤＥᅕஃ",
      "i love selene recode;do you love it?",
      'family-friendly lua -> 𝖽𝗌𝖼.𝗀𝗀/𝗇𝖾𝗍𝗀𝗋𝖺𝗉𝗁',
      "щас моя братва с @dreamers залетит;и пизда тебе и твоим антипападайкам",
      "я призываю свою @dreamers gang все с selene.dev были",
      'сосал?;соври;не ври',
      '𝗶 𝘂𝘀𝗲 𝘀𝗲𝗹𝗲𝗻𝗲 𝘄𝘁𝗳',
      'kys selene-less fag',
      'you need selene stupid kids',
      'lord of missing is one, and its selene',
      'stop missing already, just be like me and get selene',
      "𝕚 𝕒𝕞 𝕚𝕥”𝕤 𝕕𝕠𝕟𝕥 𝕝𝕠𝕤𝕖  ◣◢ #selene",
      'god bless no stress ты опущен by selene хуесос',
      'stop missing already, just be like me and get selene',
      'too easy for selene.technologies',
      "selene.lua > all world",
      "𝕟𝕠 𝕤𝕜𝕚𝕝𝕝 𝕟𝕖𝕖𝕕 𝕛𝕦𝕤𝕥 𝕤𝕖𝕝𝕖𝕟𝕖",
      'Selene.ws will always be ahead *all dogs owned*',
      'впенен ботик by Selene.lua Recode >_<',
      'тебя хотят убить? не звони в полицию!;лучше купи selene.dev на скит и разберись с этими бичами(◣_◢)',
      'THIS IS SELENEEEEEE (◣_◢)',
      'натренированный ротик, сразу видно без селена гамаеш)',
      "bro really thought he had a chance against selene",
      "who let bro play without selene",
      '𝕊𝔼𝕃𝔼ℕ𝔼 𝕣𝕖𝕝𝕖𝕒𝕤𝕖𝕕... 𝕓𝕖 𝕤𝕔𝕒𝕣𝕖..(◣_◢)',
      "selene doing its thing again ^_^",
      'видно ты без Selene.lua сидишь, пора бы обновляться сосик)',
      '♆ Сливы Дьяволиц -> 𝖽𝗌𝖼.𝗀𝗀/𝗇𝖾𝗍𝗀𝗋𝖺𝗉𝗁 ♆',
      "(◣◢) selene has always been and always will be the greatest lua of all time (◣◢)",
      "слишком сочный для Selene.technologies",
      "ЧЕ замкдышь без selene в 2027?",
      "АЛо бомж да тебе даже sm_metan не поможет лол",
      "ХВАТИТь пукать говно тупое иди убейся нахуй;иди зайди в мой лучший дискорд - 𝖽𝗌𝖼.𝗀𝗀/𝗇𝖾𝗍𝗀𝗋𝖺𝗉𝗁",
      "сын шлюхи ты думал мой бигги джон-он by svnhvh сравнится с твоей?",
      "лол да даже пз тебя переиглает лолек;иди луашку (selene) прикупи",
      "лол чел кринж;щас моя братва с @dreamers залетит;и пизда тебе и твоим антипападайкам",
      "Убили?;Значит переиграли",
      "мой selene отчинчанчонил тебя придурок",
      "говоришь чит миссает иди купи sm_metan #selene",
      "соси хуйца плакса жалкая;че ты там вякаешь мой selene те в ротик надавал",
      '"˜”*°•.˜”*°• 𝐬𝐞𝐥𝐞𝐧𝐞 •°*”˜.•°*”˜"',
      "Смотри, как я летаю (thanks svnhvh)! Смотри, как ты падаешь (thanks selene.dev)!",
      "♠\239\184\143 𝐆𝐎𝐃 𝐁𝐋𝐄𝐒𝐒𝐒 𝐒𝐄𝐋𝐄𝐍𝐄.𝐖𝐒 ♠\239\184\143",
      "SELENE SEASON ON TRƱE #WITCHHOUSE AND #EVIL RADIO vibe 2026™",
      "rock star lifestyle #SELENE",
      'whatever you do, Selene.lua do it better ^_^',
      "𝙒𝘼𝙉𝙉𝘼 𝘽𝙀 𝙇𝙄𝙆𝙀 𝙈𝙀? 𝙂𝙀𝙏 @𝙎𝙀𝙇𝙀𝙉𝙀.𝙒𝙎",
      'once this game started 𝔂𝓸𝓾 𝓵𝓸𝓼𝓮𝓭 𝓪𝓵𝓻𝓮𝓪𝓭𝔂 #selene',
      'не будь терпилой, переходи на темную сторону *SELENE.lua vs all dogs*',
      '𝕊𝔼𝕃𝔼ℕ𝔼 𝕄𝔼𝕀ℕ 𝔾𝔸ℕ𝔾 𝕍𝕊 𝕋ℍ𝔼 𝕎𝕆ℝ𝕃𝔻',
      "мы летим низко;в бошке храню все selene",
      "𝚜𝚎𝚕𝚎𝚗𝚎.𝚕𝚞𝚊 𝚛𝚎𝚌𝚘𝚍𝚎 𝚋𝚕𝚎𝚜𝚜𝚎𝚍 𝚖𝚢 𝚊𝚗𝚝𝚒-𝚊𝚒𝚖𝚜 ✞",
      "UNMATCHED KING WITH SELENE RECODE",
      "get good, get gamesense, get selene.dev recode ◣◢",
      "ＥＺ １－ＷＡＹ ＷＩＴＨ ＳＥＬＥＮＥ ＲＥＣＯＤＥ #2027",
      'ṡëḷëṅë ḋöṁïṅäẗëṡ ḧṿḧ ṡċëṅë',
      "▶• ılıılıılıılıılıılı ｓｅｌｅｎｅ",
      "мой selene recode kills everyone \\^_^",
      "снова палю в экран;снова вижу этот дискорд;𝖽𝗌𝖼.𝗀𝗀/𝗇𝖾𝗍𝗀𝗋𝖺𝗉𝗁",
      "ȶʏ ʄօʀ ʍ2 ƈօʍքɨӼɨօռ աɨȶɦ ȶɦɛ քօքֆ ǟռɖ ȶɦɛ ɮǟռɢֆ ʄȶ 𝓼𝓮𝓵𝓮𝓷𝓮 𝓵𝓸𝓪",
      "♛ @𝙎𝙀𝙇𝙀𝙉𝙀 𝙍𝙀𝘾𝙊𝘿𝙀 ♛",
      "zｚＺ;playing with selene is so boooring",
      '#𝙨𝙚𝙡𝙚𝙣𝙚 𝙘𝙤𝙙𝙚 𝙬𝙖𝙨 𝙬𝙧𝙞𝙩𝙩𝙚𝙣 𝙗𝙮 𝐵𝓁𝑜𝑜𝒹 𝑜𝒻 𝐿𝓊𝒸𝒾𝒻𝑒𝓇 ٩(×̯×)۶',
      '𝕘𝕠𝕕 𝕘𝕒𝕧𝕖 𝕞𝕖 𝕡𝕠𝕨𝕖𝕣 𝕠𝕗 𝕒𝕟𝕥𝕚-𝕒𝕚𝕞 𝕊𝔼𝕃𝔼ℕ𝔼',
      'ＹＯＵ ＷＩＳＨ ＹＯＵ ＨＡＤ S E L E N E Ｕ ＨＲＳＮ',
      'ＹＯＵ ＨＡＤ ＦＵＮ ＬＡＵＧＨＩＮＧ ＵＮＴＩＬ ＮＯＷ #selene',
      'winning not possibility, sry #selene',
      "𝙔𝙤𝙪𝙧 𝙙𝙚𝙖𝙩𝙝 𝙬𝙖𝙨 𝙨𝙥𝙤𝙣𝙨𝙤𝙧𝙚𝙙 𝙗𝙮 @𝙨𝙚𝙡𝙚𝙣𝙚 𝙧𝙚𝙘𝙤𝙙𝙚",
      "𝙨𝙚𝙡𝙚𝙣𝙚 𝙧𝙚𝙘𝙤𝙙𝙚 𝙬𝙞𝙡𝙡 𝙖𝙡𝙬𝙖𝙮𝙨 𝙗𝙚 𝙖𝙝𝙚𝙖𝙙",
      "IM UNSTOPPABLE WITH THIS NEW SELENE RECODE ft. gamesense.pub",
      "селен луа рекод вгетай хуйня)) - 𝖽𝗌𝖼.𝗀𝗀/𝗇𝖾𝗍𝗀𝗋𝖺𝗉𝗁",
      "𝙨𝙘𝙧𝙞𝙥𝙩 𝙙𝙚 𝙖𝙡𝙩𝙖 𝙘𝙖𝙡𝙞𝙙𝙖𝙙 * 𝙨𝙚𝙡𝙚𝙣𝙚 𝙧𝙚𝙘𝙤𝙙𝙚 *",
      "xo-yaw уже не тот, теперь это selene.lua ᐢ˶༎҂ ᆺ ✚ ᐢ",
      "𝕤𝕖𝕝𝕖𝕟𝕖 𝕣𝕖𝕔𝕠𝕕𝕖 𝕕𝕖𝕤𝕥𝕣𝕠𝕪𝕤 𝕗𝕣𝕠𝕞 𝕣𝕖𝕝𝕖𝕒𝕤𝕖",
      'какой же ты хуевый;статик нынче не в моде',
      'как же ты сочно отлетел;с луасенсом играешь что ли?',
      'u think im lucky??;just selene.dev',
      'L;sit nN',
      'u mad?;i just broke lagcomp',
      'FEEL THE SELENEDEV;чмо ебаное',
      'че шнырь ебаный;ниче не перепутал?',
      'и что ты сейчас сделал;ты серьезно надеелся что ты сможешь меня убить?',
      "☆𝐬𝐯𝐧 𝐜𝐨𝐝𝐞 𝐜𝐨𝐫𝐩𝐨𝐫𝐚𝐭𝐢𝐨𝐧☆"}
    local death_phrases = {    "я стрельнул?",
    "фу",
    "хуесос;пытайся дальше",
    "опять чмо ебаное убивает",
    "ну фу;что ты делаеш",
    "отмена;сын шлюхи",
    "не ливай",
    "тут роллы пашут?",
    "ну фу;тебе повезло выблядок",
    "щас поиграем клоун;ливнешь мать шалава здохнет",
    "не повезло",
    "ну;что ты делаешь",
    "сыну бляди же повезёт",
    "без пота слабо хуйня?",
    "да сука",
    "мразота потеет",
    "нет;хуесос тупой",
    "тупой;куда ты летишь идиот",
    "что ты сделал;тупой даун;безмозглый",
    "опять;меня убивает;тупорылый;фу блять",
    "csy;сын шлюхи;тупой",
    "не;этот сочник пикнет",
    "ну;долбоеб сука;что ты делаешь мразь",
    "пиздец;что с читом",
    "сын шлюхи;1х1 2х2 прямо щас?",
    "ну уебище;куда я не стреляю",
    "ну как оно меня убивает;ну что это такое",
    "изи мапа",
    "подловила мразь",
    "потная мразота",
    "csy ik.[b;сын бляди ебаной;потеет сидит",
    "2х2 пошли;чмо ебаное дс кидай",
    "на подпике;хуесосина",
    "не радуйся пидорас",
    ",kznm;тупой долбаеб;реально;уебище",
    "ну конечно;я просто похлопаю тебе",
    "ахахах;что ты нахуй делаешь",
    "блядина;нахуй ты сидишь потееш;выйди в кд грязб",
    "не;как эьа хуйня убивает;это пиздец",
    "хуя;норм бектрек",
    "пошли 1х1 сын блядоты;дс опрокинь свой",
    "ебаная тварь;2х2 прямо щас кидай дс свой",
    "красава;лучший просто",
    "ишак;куда ты так",
    "нихуя ты меня шлепнул",
    "м;забавно",
    "ну он же реально;подрывает себя;и я не могу попасть",
    "ты че ваще ебанутый?;я твою мать ебал;ебаный тупой ублюдок",
    "в этом раунде селенчик не прокерил;значит прокерит в следующем",
    "я не могу в тебя попасть;сделаешь мне такие же пресетики?;на selene.ws",
    "ну как ты мои антиаимы в селене тапаешь??;че ебу дал?",
    "НУ ЧТО ТЫ ЗА ДОЛБАЕБ;БЛЯДИНА ЕБАНА Я ТЬЮВОЮ МАТЬ ЕБАЛ",
    "сын шлюхи ебаной я просто не знаю как тебя ещё назвать;за твои действия пидорас",
    "какой же ты ХУЕСОС;НУ Я МИССАЮ ЕМУ В РУКУ А ОН ДУМАЕТ;ЧТО ЭТО ЛЦ",
    "в глазах потемнело чуть",
    "а хуль",
    "уебище;сидит потеет",
    "фу;ну он же байтится;и както убивает меня",
    "фу уебище ебаное",
    "ебанат;фулл опен стоит",}
    local revenge_phrases = {"1",
    "1;вредитель",
    "1;позорник;норм играешь",
    "1;ну почему такие убивают меня",
    "1;старайся;сильнее",
    "е1;красава;и ты меня убил",
    "1;затупок",
    "1;наигрался",
    "1;лови патрон",
    "е1",
    "1;куда ты шлюха",
    "1;спи",
    "1;допрыгался",
    "1;закончилась мана",
    "1",
    "1",
    "1",
    "1;?",
    "1;?",
    "1;?",
    "1;?",
    "1;?",
    "1;?",
    "1;?",
    "1;?",
    "1;?",
    "1;?",
    "1;?",
    "1;?",
    "1;?",
    "1;?",
    "1;?",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1",
    "1;ливай позор",
    "1;рычи",}
    local one_phrases = {"1", "w1", "ё1", "t1", "1я", "1s", "1d", "1\\", "1", "1", "1", "1", "1", "1", "1", "1", "1"}
    local kill_index, death_index, revenge_index, one_index = 0, 0, 0, 0
    local tracked_killer, cached_local
    local active = false

    local function has_type(wanted)
        local selected = settings.types:get()
        if type(selected) ~= "table" then return false end
        for i = 1, #selected do
            if selected[i] == wanted then return true end
        end
        return false
    end

    local function shuffle(list)
        for i = #list, 2, -1 do
            local j = client.random_int(1, i)
            list[i], list[j] = list[j], list[i]
        end
    end

    local function clear_queue()
        queue_state.queue = {}
        queue_state.last_sent_time = 0
    end

    local function reset()
        clear_queue()
        tracked_killer = nil
        cached_local = nil
    end

    local function enqueue_raw(text, delay)
        queue_state.queue[#queue_state.queue + 1] = {
            text = text,
            delay = math.max(0.7, delay),
        }
        queue_state.last_sent_time = globals.realtime()
    end

    local function flush_queue()
        local first = queue_state.queue[1]
        if not first or globals.realtime() - queue_state.last_sent_time < first.delay then
            return
        end
        client.exec("say " .. first.text)
        table.remove(queue_state.queue, 1)
        queue_state.last_sent_time = globals.realtime()
    end

    local function enqueue_phrase(list, index, kill_mode)
        local next_index = index + 1
        if next_index > #list then
            shuffle(list)
            next_index = 1
        end
        local has_one = false
        local base_delay = 1.6
        for part in string.gmatch(list[next_index], "([^;]+)") do
            if part == "1" then has_one = true end
            local delay = base_delay + #part * 0.083
            if kill_mode then delay = math.min(3, delay) end
            enqueue_raw(part, delay)
            base_delay = kill_mode and 0.2 or 0.7
        end
        return next_index, has_one
    end

    local function on_level_init()
        reset()
    end

    local function on_round_start()
        tracked_killer = nil
    end

    local function on_net_update_end()
        local player = tonumber(entity.get_local_player()) or 0
        if player >= 1 and player <= 64 then
            cached_local = player
        end
        flush_queue()
    end

    local function on_player_death(event)
        local player = tonumber(entity.get_local_player()) or 0
        if player >= 1 and player <= 64 then
            cached_local = player
        else
            player = cached_local or 0
        end
        if player < 1 or player > 64 then return end

        local userid = event.userid
        local attacker = event.attacker
        local victim_userid = tonumber(userid)
        local attacker_userid = tonumber(attacker)
        if victim_userid == nil or victim_userid == 0 then return end

        local victim = client.userid_to_entindex(victim_userid)
        local attacker_index = attacker_userid ~= nil and attacker_userid ~= 0
            and client.userid_to_entindex(attacker_userid) or nil
        local is_tracked_killer = victim ~= nil and victim ~= 0 and victim ~= player
            and victim_userid ~= nil and tonumber(tracked_killer) == victim_userid

        if is_tracked_killer and attacker_index ~= player then
            if has_type("revenge") then
                clear_queue()
                revenge_index = enqueue_phrase(revenge_phrases, revenge_index, true)
            end
            tracked_killer = nil
            return
        end
        if attacker_userid == nil or attacker_userid == 0 then return end

        if victim == nil or victim == 0 or attacker_index == nil
            or attacker_index == 0 or attacker_index == victim then
            return
        end

        if attacker_index == player then
            local is_revenge = is_tracked_killer
            local revenge_on = has_type("revenge")
            local kill_on = has_type("kill")
            local one_on = has_type("1")
            local will_send = (is_revenge and revenge_on) or kill_on or one_on
            local generic_sent = false
            if will_send then clear_queue() end
            if is_revenge and revenge_on then
                revenge_index, generic_sent = enqueue_phrase(revenge_phrases, revenge_index, true)
            elseif kill_on then
                kill_index, generic_sent = enqueue_phrase(kill_phrases, kill_index, true)
            end
            if one_on and not generic_sent then
                one_index = enqueue_phrase(one_phrases, one_index, true)
            end
            if is_revenge then tracked_killer = nil end
        elseif victim == player then
            tracked_killer = attacker_userid
            if not has_type("death") then return end
            clear_queue()
            death_index = enqueue_phrase(death_phrases, death_index, false)
        end
    end

    local function sync_callbacks()
        local enabled = settings.enabled:get()
        if enabled and not active then
            active = true
            client.set_event_callback("level_init", on_level_init)
            client.set_event_callback("round_start", on_round_start)
            client.set_event_callback("net_update_end", on_net_update_end)
            client.set_event_callback("player_death", on_player_death)
        elseif not enabled and active then
            active = false
            client.unset_event_callback("level_init", on_level_init)
            client.unset_event_callback("round_start", on_round_start)
            client.unset_event_callback("net_update_end", on_net_update_end)
            client.unset_event_callback("player_death", on_player_death)
        end
        reset()
    end

    function trash_talk.shutdown()
        if active then
            active = false
            client.unset_event_callback("level_init", on_level_init)
            client.unset_event_callback("round_start", on_round_start)
            client.unset_event_callback("net_update_end", on_net_update_end)
            client.unset_event_callback("player_death", on_player_death)
        end
        reset()
    end

    shuffle(kill_phrases)
    shuffle(death_phrases)
    shuffle(revenge_phrases)
    shuffle(one_phrases)
    settings.enabled:set_callback(sync_callbacks)
    sync_callbacks()
end

local slowed_indicator = {} do
    local DB_KEY = "selenerecodeslowedxoxoxoxoxxofam"
    local saved = database.read(DB_KEY)
    local pos_x = (type(saved) == "table" and type(saved.x) == "number") and saved.x or nil
    local pos_y = (type(saved) == "table" and type(saved.y) == "number") and saved.y or nil
    local dragging = false
    local drag_ox, drag_oy = 0, 0
    local prev_lmb = false
    local anim_alpha = 0
    local anim_mod = 1.0

    local function clamp(v, lo, hi)
        if v < lo then return lo end
        if v > hi then return hi end
        return v
    end

    local function slowed_rgb(v)
        v = clamp(v, 0, 1)
        if v <= 0.5 then
            local t = v * 2.0
            return 255, math.floor(40 + t * 155), 35
        end
        local t = (v - 0.5) * 2.0
        return math.floor(255 - t * 95), math.floor(195 + t * 40), math.floor(35 + t * 15)
    end

    slowed_indicator.render = LPH_NO_VIRTUALIZE(function()
        if not menu.misc.visuals.slowed_down.enabled:get() then
            anim_alpha = 0
            dragging = false
            prev_lmb = false
            return
        end

        local sw, sh = client.screen_size()
        if not sw or sw <= 0 then return end
        local ft = clamp(globals.frametime(), 0.001, 0.05)

        local menu_open = ui.is_menu_open()
        local lp = entity.get_local_player()
        local alive = lp ~= nil and entity.is_alive(lp)
        local vel_mod = 1.0
        if alive then
            local raw_mod = entity.get_prop(lp, "m_flVelocityModifier")
            if type(raw_mod) == "number" and raw_mod == raw_mod then
                vel_mod = clamp(raw_mod, 0, 1)
            end
        end

        local is_slowed = alive and vel_mod < 0.995
        local want_show = is_slowed or menu_open
        local target_mod = is_slowed and vel_mod or 0.77

        anim_alpha = helps.lerp(anim_alpha, want_show and 255 or 0, math.min(1, ft * 14))
        anim_mod = helps.lerp(anim_mod, target_mod, math.min(1, ft * 16))
        if anim_alpha < 1 then
            dragging = false
            prev_lmb = false
            return
        end

        local box_w, box_h = 148, 30
        if pos_x == nil or pos_y == nil then
            pos_x = math.floor(sw * 0.5 - box_w * 0.5)
            pos_y = math.floor(sh * 0.5 - 175)
        end
        pos_x = clamp(pos_x, 8, math.max(8, sw - box_w - 8))
        pos_y = clamp(pos_y, 8, math.max(8, sh - box_h - 8))

        if menu_open then
            local mx, my = ui.mouse_position()
            local lmb = client.key_state(0x01) == true
            if lmb and not prev_lmb then
                if mx >= pos_x - 4 and mx <= pos_x + box_w + 4 and my >= pos_y - 4 and my <= pos_y + box_h + 4 then
                    dragging = true
                    drag_ox = mx - pos_x
                    drag_oy = my - pos_y
                end
            elseif not lmb then
                if dragging then
                    dragging = false
                    database.write(DB_KEY, { x = math.floor(pos_x + 0.5), y = math.floor(pos_y + 0.5) })
                end
            end
            if dragging then
                pos_x = clamp(mx - drag_ox, 8, math.max(8, sw - box_w - 8))
                pos_y = clamp(my - drag_oy, 8, math.max(8, sh - box_h - 8))
            end
            prev_lmb = lmb
        else
            dragging = false
            prev_lmb = false
        end

        local x = math.floor(pos_x + 0.5)
        local y = math.floor(pos_y + 0.5)
        local a = math.floor(anim_alpha + 0.5)
        local r, g, b = slowed_rgb(anim_mod)
        local pct = math.floor(anim_mod * 100 + 0.5)

        local tri_cx = x + 16
        local tri_top = y + 1
        local tri_bot = y + 28
        local dark_a = math.floor(a * 0.92)
        renderer.triangle(
            tri_cx,      tri_top - 2,
            tri_cx - 17, tri_bot + 1,
            tri_cx + 17, tri_bot + 1,
            10, 10, 12, dark_a
        )
        renderer.triangle(
            tri_cx,      tri_top + 1,
            tri_cx - 14, tri_bot - 1,
            tri_cx + 14, tri_bot - 1,
            r, g, b, a
        )
        renderer.rectangle(tri_cx - 1, tri_top + 10, 2, 9, 14, 14, 16, dark_a)
        renderer.rectangle(tri_cx - 1, tri_top + 21, 2, 2, 14, 14, 16, dark_a)

        local tx = x + 39
        local ty = y + 1
        local label = string.format("Slowed down %d%%", pct)
        renderer.text(tx + 1, ty + 1, 0, 0, 0, math.floor(a * 0.72), "b", 0, label)
        renderer.text(tx, ty, 248, 248, 250, a, "b", 0, label)

        local bx = tx
        local by = y + 17
        local bw = 104
        local bh = 10
        renderer.rectangle(bx, by, bw, bh, 0, 0, 0, math.floor(a * 0.88))
        renderer.rectangle(bx + 1, by + 1, bw - 2, bh - 2, 28, 30, 34, math.floor(a * 0.80))

        local fill_w = math.floor((bw - 2) * clamp(anim_mod, 0, 1) + 0.5)
        if fill_w > 0 then
            renderer.gradient(
                bx + 1, by + 1, fill_w, bh - 2,
                r, g, b, a,
                math.floor(r * 0.76), math.floor(g * 0.76), math.floor(b * 0.76), a,
                false
            )
            renderer.rectangle(bx + 1, by + 1, fill_w, 1, 255, 255, 255, math.floor(a * 0.18))
        end
    end)
end

local esp_flag_baim_safe = false
local esp_flag_dormant = false

local events = { } do
    menu_elements.hide_orig_aa(false, true)
    local prev_menu_open = false
    local next_aa_hide_t = 0

    client.set_event_callback('paint_ui', LPH_NO_VIRTUALIZE(function()
        local rt = globals.realtime()
        local m_open = ui.is_menu_open()
        if m_open then
            menu_elements.hide_orig_aa(false, true)
        end
        prev_menu_open = m_open
        if menu.misc.visuals.custom_scope.enabled:get() then
            ui.set(reference.visual.effects.remove_scope, true)
        end
        misc.step_ssg08_air(rt)
        visuals.render_ui()
        slowed_indicator.render()
    end))

    client.set_event_callback('paint', LPH_NO_VIRTUALIZE(function()
        esp_flag_baim_safe = menu.misc.features.baim_and_safe.enabled:get() and menu.misc.features.baim_and_safe.esp_flags:get()
        esp_flag_dormant = menu.misc.ragebot.dormant_aimbot.enabled:get() and menu.misc.ragebot.dormant_aimbot.hotkey:get()
        visuals.render()
        misc.render()
        notifications.render()
        dormant_aimbot.render()
        netgraph.render()
    end))

    client.set_event_callback('shutdown', LPH_NO_VIRTUALIZE(function()
        helps.ui_cache_clear()
        ragebot.restore_aimbot()
        menu_elements.hide_orig_aa(true, true)
        cvar.cam_idealdist:set_int(100)
        misc.restore_warmup_aa()
        misc.restore_ssg08_air()
        misc.reset_caches()
        builder.reset_antibrute()
        trash_talk.shutdown()
        event_logger_evades.reset()
        aimbot_screen_logs.shutdown()
        amnesia_ui.shutdown()
    end))

    client.set_event_callback("setup_command", LPH_NO_VIRTUALIZE(function(cmd) 
        builder.set_states(cmd)
        builder.setup_command(cmd)
        ragebot.setup_command()
        misc.warmup_aa(cmd)
        dormant_aimbot.setup_command(cmd)
        misc.edge_stop(cmd)
        misc.ssg08_air_stop(cmd)
    end))

    client.set_event_callback("net_update_end", LPH_NO_VIRTUALIZE(function()
        misc.net_update_end()
        queue = {}
    end))

    client.set_event_callback("player_spawn", LPH_NO_VIRTUALIZE(function(cmd)
        misc.player_spawn(cmd)
        builder.last_input_time = 0
    end))

    client.set_event_callback("round_end", LPH_NO_VIRTUALIZE(function()
        misc.round_end()
    end))

    client.set_event_callback("predict_command", LPH_NO_VIRTUALIZE(function(cmd)
        builder.predict_command(cmd)
    end))

    client.set_event_callback("round_prestart", LPH_NO_VIRTUALIZE(function()
        misc.round_prestart()
        builder.reset_antibrute()
        builder.reset_defensive()
        dormant_aimbot.last_seen = {}
        dormant_aimbot.records = {}
    end))

    local reset_aimbot_event_logger = LPH_NO_VIRTUALIZE(function()
        event_logger_evades.reset()
        aimbot_screen_logs.reset()
        ragebot.reset_shot_logs()
        misc.reset_caches()
        helps.ui_cache_clear()
        builder.reset_antibrute()
        builder.reset_defensive()
    end)

    client.set_event_callback("level_init", reset_aimbot_event_logger)
    client.set_event_callback("round_start", reset_aimbot_event_logger)
    client.set_event_callback("cs_game_disconnected", reset_aimbot_event_logger)

    client.set_event_callback("pre_render", LPH_NO_VIRTUALIZE(function()
            misc.pre_render()
    end))

    client.set_event_callback("aim_fire", LPH_NO_VIRTUALIZE(function(cmd)
        ragebot.aim_fire(cmd)
    end))

    client.set_event_callback("aim_hit", LPH_NO_VIRTUALIZE(function(cmd)
        ragebot.aim_hit(cmd)
        hitrate.total_shots = hitrate.total_shots + 1
        hitrate.hits = hitrate.hits + 1
    end))

    client.set_event_callback("aim_miss", LPH_NO_VIRTUALIZE(function(cmd)
        ragebot.aim_miss(cmd)

        if cmd.reason ~= "death" or cmd.reason ~= "unregistered shot" then
            hitrate.total_shots = hitrate.total_shots + 1
        end
    end))

    client.set_event_callback('player_hurt', LPH_NO_VIRTUALIZE(function(cmd)
        event_logger_evades.player_hurt(cmd)
        ragebot.player_hurt(cmd)
        visuals.player_hurt(cmd)
    end))

    client.set_event_callback("bullet_impact", LPH_NO_VIRTUALIZE(function(cmd)
        event_logger_evades.bullet_impact(cmd)
        visuals.add_tracer(cmd)
    end))

    client.set_event_callback("item_purchase", LPH_NO_VIRTUALIZE(function(cmd)
        ragebot.item_purchase(cmd)
    end))

    client.set_event_callback("player_death", LPH_NO_VIRTUALIZE(function(cmd)
        if type(cmd) == "table" and type(cmd.userid) == "number" then
            local lp = entity.get_local_player()
            if lp and client.userid_to_entindex(cmd.userid) == lp then
                builder.reset_antibrute()
                builder.reset_defensive()
                misc.autobuy_reset()
            end
        end
        visuals.healthshot(cmd)
    end))

    client.set_event_callback("player_connect_full", LPH_NO_VIRTUALIZE(function(cmd)
        if client.userid_to_entindex(cmd.userid) == entity.get_local_player() then
            hitrate.total_shots = 0
            hitrate.hits = 0
            notifications.clear()
            misc.autobuy_reset()
        end
    end))

    client.set_event_callback("run_command", LPH_NO_VIRTUALIZE(function(cmd)
        -- baim()
        -- predict()
        -- misc.auto_delay_weapon(cmd)
        builder.run_command(cmd)
        misc.run_command(cmd)
    end))
end

client.register_esp_flag("BAIM", 245, 82, 64, LPH_NO_VIRTUALIZE(function(player)
    if not esp_flag_baim_safe then return false end
    return plist.get(player, "Override prefer body aim") == "Force"
end))


client.register_esp_flag("SAFE", 245, 236, 64, LPH_NO_VIRTUALIZE(function(player)
    if not esp_flag_baim_safe then return false end
    return plist.get(player, "Override safe point") == "On"
end))

client.register_esp_flag("DORM", 252, 222, 30, LPH_NO_VIRTUALIZE(function(player)
    if not esp_flag_dormant then return false end
    return dormant_aimbot.records[player] == true and entity.is_dormant(player)
end))

-- selene_xmas_menu_snow
do
    local _xs_flakes, _xs_big = nil, nil
    local _xs_last_t = 0
    local _xs_last_rgb = nil
    local _xs_floor, _xs_min, _xs_max, _xs_sin, _xs_abs, _xs_pi = math.floor, math.min, math.max, math.sin, math.abs, math.pi
    local _xs_cols = { {100, 212, 255}, {235, 248, 255}, {72, 156, 255}, {165, 234, 255} }
    local function _xs_garland_h(x0, y0, w0, now, dir, step_px, phase_off, amp_px)
        if w0 < 24 then return end
        local cnt = _xs_max(5, _xs_floor(w0 / (step_px or 34)))
        local px, py = nil, nil
        local waves = _xs_max(2, _xs_floor(w0 / 130))
        local sag_amp = amp_px or 6.0
        for bi = 0, cnt do
            local t = bi / cnt
            local bx = _xs_floor(x0 + t * w0)
            local by = _xs_floor(y0 + _xs_sin((t * waves) % 1 * _xs_pi) * sag_amp * dir)
            if px ~= nil then
                renderer.line(px, py, bx, by, 58, 108, 156, 200)
                renderer.line(px, py + dir, bx, by + dir, 145, 212, 255, 60)
            end
            px, py = bx, by
            if bi > 0 and bi < cnt then
                local col = _xs_cols[((bi + (phase_off or 0)) % 4) + 1]
                local tw = 0.45 + 0.55 * _xs_sin(now * 2.9 + bi * 1.15 + (phase_off or 0))
                local ly = by + dir * 2
                renderer.circle(bx, ly, col[1], col[2], col[3], _xs_floor(44 * tw), 6, 0, 1.0)
                renderer.circle(bx, ly, col[1], col[2], col[3], _xs_floor(110 * tw), 4, 0, 1.0)
                renderer.circle(bx, ly, col[1], col[2], col[3], _xs_floor(200 + 55 * tw), 2, 0, 1.0)
                renderer.rectangle(bx - 1, by, 2, 1, 195, 232, 255, 190)
            end
        end
    end
    local function _xs_garland_v(x0, y0, h0, now, dir, step_px, phase_off)
        if h0 < 30 then return end
        local cnt = _xs_max(5, _xs_floor(h0 / (step_px or 38)))
        local px, py = nil, nil
        local waves = _xs_max(2, _xs_floor(h0 / 140))
        for bi = 0, cnt do
            local t = bi / cnt
            local by = _xs_floor(y0 + t * h0)
            local bx = _xs_floor(x0 + _xs_sin((t * waves) % 1 * _xs_pi) * 4.5 * dir)
            if px ~= nil then renderer.line(px, py, bx, by, 58, 108, 156, 190) end
            px, py = bx, by
            if bi > 0 and bi < cnt then
                local col = _xs_cols[((bi + (phase_off or 0)) % 4) + 1]
                local tw = 0.45 + 0.55 * _xs_sin(now * 2.7 + bi * 1.25 + (phase_off or 0))
                local lx = bx + dir * 2
                renderer.circle(lx, by, col[1], col[2], col[3], _xs_floor(38 * tw), 5, 0, 1.0)
                renderer.circle(lx, by, col[1], col[2], col[3], _xs_floor(100 * tw), 3, 0, 1.0)
                renderer.circle(lx, by, col[1], col[2], col[3], _xs_floor(195 + 55 * tw), 2, 0, 1.0)
            end
        end
    end
    local function _xs_groupbox(gx, gy, gw, gh, now, phase_off, sf_tex)
        if gw < 70 or gh < 50 then return end
        renderer.rectangle(gx, gy, gw, gh, 85, 170, 255, 8)
        renderer.rectangle(gx, gy, gw, 1, 130, 208, 255, 115)
        renderer.rectangle(gx, gy + gh - 1, gw, 1, 110, 195, 255, 80)
        renderer.rectangle(gx, gy, 1, gh, 110, 195, 255, 70)
        renderer.rectangle(gx + gw - 1, gy, 1, gh, 110, 195, 255, 70)
        renderer.gradient(gx + 1, gy + 1, gw - 2, 10, 110, 195, 255, 26, 110, 195, 255, 0, false)
        _xs_garland_h(gx + 12, gy + 1, gw - 24, now, 1, 34, phase_off, 3.2)
        for ix = gx + 18, gx + gw - 18, 28 do
            local ii = _xs_floor((ix - gx) / 28)
            local ih = 4 + ((ii * 5 + phase_off) % 5)
            renderer.triangle(ix - 2, gy + 1, ix + 2, gy + 1, ix, gy + 1 + ih, 165, 226, 255, 105)
        end
        if sf_tex then
            local cp = _xs_floor(150 + 65 * _xs_abs(_xs_sin(now * 2.0 + phase_off)))
            renderer.texture(sf_tex, gx + gw - 16, gy - 6, 13, 13, 175, 232, 255, cp, "f")
            renderer.texture(sf_tex, gx + 4, gy + gh - 15, 11, 11, 155, 220, 255, _xs_floor(cp * 0.7), "f")
        end
    end
    client.set_event_callback("paint_ui", function()
        if not ui.is_menu_open() then return end
        if helps.sync_theme_labels then
            local ar, ag, ab = helps.get_accent_rgb()
            local key = (ar or 0) * 65536 + (ag or 0) * 256 + (ab or 0) + (helps.is_xmas_theme() and 16777216 or 0)
            if _xs_last_rgb ~= key then
                _xs_last_rgb = key
                helps.sync_theme_labels()
            end
        end
        if not helps.is_xmas_theme() then return end
        local fc = globals.framecount()
        if _G._selene_xmas_snow_fc == fc then return end
        _G._selene_xmas_snow_fc = fc
        local mx0, my0 = ui.menu_position()
        local mw0, mh0 = ui.menu_size()
        if not mx0 or not my0 or not mw0 or not mh0 or mw0 < 60 or mh0 < 60 then return end
        local now = globals.realtime()
        local dt = _xs_last_t > 0 and _xs_max(0.001, _xs_min(0.05, now - _xs_last_t)) or (1 / 60)
        _xs_last_t = now
        if not _xs_flakes then
            _xs_flakes = {}
            for i = 1, 70 do
                local s1 = ((i * 73 + 19) % 997) / 997
                local s2 = ((i * 191 + 47) % 991) / 991
                local s3 = ((i * 313 + 83) % 983) / 983
                _xs_flakes[i] = { x = s1, y = s2, vy = 0.045 + s3 * 0.085, amp = 0.006 + s1 * 0.014, freq = 0.8 + s2 * 1.4, phase = s3 * 6.28318, r = (i % 5 == 0) and 3 or ((i % 2 == 0) and 2 or 1), a = _xs_floor(125 + s3 * 115) }
            end
            _xs_big = {}
            for i = 1, 14 do
                local s1 = ((i * 137 + 29) % 509) / 509
                local s2 = ((i * 223 + 61) % 503) / 503
                local s3 = ((i * 353 + 97) % 499) / 499
                _xs_big[i] = { x = s1, y = s2, vy = 0.024 + s3 * 0.038, amp = 0.012 + s1 * 0.018, freq = 0.55 + s2 * 0.85, phase = s3 * 6.28318, sz = 10 + (i % 4) * 2, a = _xs_floor(85 + s3 * 90) }
            end
        end
        local sf_tex = helps.xmas_snowflake_tex
        local pulse = 0.72 + 0.28 * _xs_sin(now * 2.0)
        local hw = _xs_floor(mw0 * 0.5)
        renderer.rectangle(mx0, my0, mw0, mh0, 70, 155, 255, 11)
        renderer.rectangle(mx0 - 1, my0 - 1, mw0 + 2, 1, 110, 195, 255, _xs_floor(145 * pulse))
        renderer.rectangle(mx0 - 1, my0 + mh0, mw0 + 2, 1, 110, 195, 255, _xs_floor(110 * pulse))
        renderer.rectangle(mx0 - 1, my0, 1, mh0, 110, 195, 255, _xs_floor(120 * pulse))
        renderer.rectangle(mx0 + mw0, my0, 1, mh0, 110, 195, 255, _xs_floor(120 * pulse))
        renderer.gradient(mx0, my0, hw, 2, 110, 195, 255, 85, 230, 248, 255, 245, true)
        renderer.gradient(mx0 + hw, my0, mw0 - hw, 2, 230, 248, 255, 245, 110, 195, 255, 85, true)
        renderer.gradient(mx0, my0 + 2, mw0, 18, 110, 195, 255, 42, 110, 195, 255, 0, false)
        renderer.gradient(mx0, my0 + mh0 - 18, mw0, 18, 110, 195, 255, 0, 110, 195, 255, 32, false)
        renderer.gradient(mx0, my0, 14, mh0, 110, 195, 255, 24, 110, 195, 255, 0, true)
        renderer.gradient(mx0 + mw0 - 14, my0, 14, mh0, 110, 195, 255, 0, 110, 195, 255, 24, true)
        local rail_x = mx0 + _xs_floor(_xs_max(62, _xs_min(96, mw0 * 0.115)))
        renderer.rectangle(rail_x, my0 + 8, 1, mh0 - 16, 110, 195, 255, 85)
        _xs_garland_v(rail_x + 1, my0 + 18, mh0 - 36, now, 1, 38, 2)
        local inner_x = rail_x + 16
        local inner_w = (mx0 + mw0 - 16) - inner_x
        local col_w = _xs_floor((inner_w - 16) * 0.5)
        if col_w > 110 then
            _xs_groupbox(inner_x, my0 + 20, col_w, mh0 - 36, now, 1, sf_tex)
            _xs_groupbox(inner_x + col_w + 16, my0 + 20, col_w, mh0 - 36, now, 3, sf_tex)
        end
        local snow_step = 24
        for sx = mx0 + 12, mx0 + mw0 - 14, snow_step do
            local idx = _xs_floor((sx - mx0) / snow_step)
            local rad = 4 + (idx % 3)
            renderer.circle(sx, my0 - 1, 215, 242, 255, 200, rad, 0, 1.0)
            renderer.circle(sx + 6, my0, 238, 250, 255, 220, rad - 1, 0, 1.0)
            local ic_h = 6 + ((idx * 7 + 3) % 9)
            local ic_w = 2 + (idx % 2)
            renderer.triangle(sx - ic_w, my0 + 2, sx + ic_w, my0 + 2, sx, my0 + 2 + ic_h, 155, 220, 255, 140)
            renderer.line(sx, my0 + 2, sx, my0 + 1 + _xs_floor(ic_h * 0.75), 235, 250, 255, 175)
            renderer.circle(sx + 3, my0 + mh0 - 1, 205, 238, 255, 95, rad + 1, 0, 1.0)
            renderer.circle(sx + 9, my0 + mh0, 235, 248, 255, 125, rad - 1, 0, 1.0)
        end
        _xs_garland_h(mx0 + 14, my0 + 2, mw0 - 28, now, 1, 34, 0, 6.0)
        _xs_garland_h(mx0 + 14, my0 + mh0 - 3, mw0 - 28, now, -1, 38, 2, 5.5)
        _xs_garland_v(mx0 + 2, my0 + 18, mh0 - 36, now, 1, 42, 1)
        _xs_garland_v(mx0 + mw0 - 3, my0 + 18, mh0 - 36, now, -1, 42, 3)
        if sf_tex then
            local cp1 = _xs_floor(190 + 65 * _xs_abs(_xs_sin(now * 1.9)))
            local cp2 = _xs_floor(175 + 65 * _xs_abs(_xs_sin(now * 1.9 + 1.5)))
            renderer.circle(mx0 + 2, my0 + 2, 110, 195, 255, 48, 13, 0, 1.0)
            renderer.texture(sf_tex, mx0 - 8, my0 - 8, 20, 20, 180, 235, 255, cp1, "f")
            renderer.circle(mx0 + mw0 - 2, my0 + 2, 110, 195, 255, 48, 13, 0, 1.0)
            renderer.texture(sf_tex, mx0 + mw0 - 12, my0 - 8, 20, 20, 180, 235, 255, cp1, "f")
            renderer.circle(mx0 + 2, my0 + mh0 - 2, 110, 195, 255, 38, 11, 0, 1.0)
            renderer.texture(sf_tex, mx0 - 6, my0 + mh0 - 10, 16, 16, 165, 226, 255, cp2, "f")
            renderer.circle(mx0 + mw0 - 2, my0 + mh0 - 2, 110, 195, 255, 38, 11, 0, 1.0)
            renderer.texture(sf_tex, mx0 + mw0 - 10, my0 + mh0 - 10, 16, 16, 165, 226, 255, cp2, "f")
            renderer.texture(sf_tex, rail_x - 6, my0 + 4, 13, 13, 170, 230, 255, cp2, "f")
            renderer.texture(sf_tex, rail_x - 6, my0 + mh0 - 17, 13, 13, 170, 230, 255, cp2, "f")
        end
        for sp = 1, 14 do
            local sx0 = mx0 + 18 + (((sp * 157 + 41) % 887) / 887) * (mw0 - 36)
            local sy0 = my0 + 22 + (((sp * 269 + 73) % 883) / 883) * (mh0 - 44)
            local tw = _xs_max(0, _xs_sin(now * 2.4 + sp * 1.73))
            local sa = _xs_floor(tw * tw * 175)
            if sa > 15 then
                local arm = 2 + _xs_floor(tw * 3)
                renderer.line(sx0 - arm, sy0, sx0 + arm, sy0, 210, 244, 255, sa)
                renderer.line(sx0, sy0 - arm, sx0, sy0 + arm, 210, 244, 255, sa)
            end
        end
        local x1, y1, w1, h1 = mx0 + 6, my0 + 6, mw0 - 12, mh0 - 12
        if sf_tex and _xs_big then
            for i = 1, #_xs_big do
                local bf = _xs_big[i]
                bf.y = bf.y + bf.vy * dt
                if bf.y > 1.0 then bf.y = bf.y - 1.0; bf.x = (bf.x + 0.417) % 1.0 end
                local fx = _xs_floor(x1 + ((bf.x + _xs_sin(now * bf.freq + bf.phase) * bf.amp) % 1.0) * (w1 - bf.sz))
                local fy = _xs_floor(y1 + bf.y * (h1 - bf.sz))
                local fade = _xs_min(1, bf.y * 6, (1 - bf.y) * 5)
                local fa = _xs_floor(bf.a * fade)
                if fa > 8 then renderer.texture(sf_tex, fx, fy, bf.sz, bf.sz, 165, 226, 255, fa, "f") end
            end
        end
        for i = 1, #_xs_flakes do
            local f = _xs_flakes[i]
            f.y = f.y + f.vy * dt
            if f.y > 1.0 then f.y = f.y - 1.0; f.x = (f.x + 0.371) % 1.0 end
            local fx = x1 + ((f.x + _xs_sin(now * f.freq + f.phase) * f.amp) % 1.0) * w1
            local fy = y1 + f.y * h1
            local fade = _xs_min(1, f.y * 8, (1 - f.y) * 6)
            local fa = _xs_floor(f.a * fade)
            if fa > 6 then
                if f.r >= 2 then renderer.circle(fx, fy, 110, 195, 255, _xs_floor(fa * 0.35), f.r + 1, 0, 1.0) end
                renderer.circle(fx, fy, 230, 246, 255, fa, f.r, 0, 1.0)
            end
        end
    end)
end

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
        local xmas = (helps and helps.is_xmas_theme and helps.is_xmas_theme()) == true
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
