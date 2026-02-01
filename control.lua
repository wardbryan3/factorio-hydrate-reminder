-- Get interval from settings (will be updated on load)
local function get_interval_ticks()
if settings.global and settings.global["hydrate-reminder-interval"] then
    local interval_minutes = settings.global["hydrate-reminder-interval"].value
    return interval_minutes * 3600  -- 60 ticks/sec * 60 sec/min
    end
    return 30 * 3600  -- Default 30 minutes
    end

    -- Initialize global variables
    script.on_init(function()
    global = global or {}
    global.next_reminder = game.tick + get_interval_ticks()
    global.is_paused = false
    end)

    -- Handle settings changes
    script.on_configuration_changed(function(data)
    global = global or {}
    -- Reset reminder timer if our mod changed
    if data.mod_changes and data.mod_changes["hydrate-reminder"] then
        global.next_reminder = game.tick + get_interval_ticks()
        end
        end)

    -- Create unpause button for player
    local function create_unpause_button(player)
    -- Remove existing frame if it exists
    if player.gui.screen.hydrate_reminder_frame then
        player.gui.screen.hydrate_reminder_frame.destroy()
        end

        -- Create a frame to hold everything
        local frame = player.gui.screen.add{
            type = "frame",
            name = "hydrate_reminder_frame",
            caption = "Hydration Reminder",
            direction = "vertical"
        }

        -- Center the frame on screen
        local resolution = player.display_resolution
        local scale = player.display_scale
        frame.location = {
            x = resolution.width / (2 * scale) - 150,
            y = resolution.height / (2 * scale) - 75
        }

        -- Add message label
        frame.add{
            type = "label",
            caption = "Time to drink water!\nStay hydrated and healthy!"
        }.style.single_line = false

        -- Create a flow to center the button horizontally
        local button_flow = frame.add{
            type = "flow",
            direction = "horizontal"
        }
        button_flow.style.horizontal_align = "center"
        button_flow.style.horizontally_stretchable = true

        -- Add centered button to the flow
        local button = button_flow.add{
            type = "button",
            name = "hydrate_reminder_unpause",
            caption = "I've Hydrated!",
            style = "green_button"
        }

        -- Style the frame and button
        frame.style.minimal_width = 300
        button.style.minimal_width = 200
        button.style.height = 40
        button.style.top_margin = 10
        button.style.bottom_margin = 10
        button.style.font = "default-large-bold"
        end

        -- Handle game ticks
        script.on_nth_tick(60, function(event)  -- Check every second
        global = global or {}

        if not global.next_reminder then
            global.next_reminder = game.tick + get_interval_ticks()
            end

            if game.tick >= global.next_reminder then
                -- Show reminder to all players
                for _, player in pairs(game.players) do
                    player.play_sound{path="utility/achievement_unlocked", volume=0.8}
                    player.create_local_flying_text{
                        text="💧 Time to hydrate! 💧",
                        position=player.position,
                        color={r=0, g=0.7, b=1}
                    }
                    player.print({"hydrate-reminder.message"})

                    -- Create unpause button if we're going to pause
                    if #game.players == 1 then
                        create_unpause_button(player)
                        end
                        end

                        -- Try to pause the game (works in singleplayer)
        if #game.players == 1 then  -- Singleplayer only
            game.tick_paused = true
            global.is_paused = true
            end

            -- Schedule next reminder using current settings
            global.next_reminder = game.tick + get_interval_ticks()
            end

            -- Clean up button if game was unpaused another way
            if global.is_paused and not game.tick_paused then
                for _, player in pairs(game.players) do
                    if player.gui.screen.hydrate_reminder_unpause then
                        player.gui.screen.hydrate_reminder_unpause.destroy()
                        end
                        end
                        global.is_paused = false
                        end
                        end)

        -- Add a command to manually trigger reminder
        commands.add_command("hydrate", {"hydrate-reminder.command-help"}, function()
        global = global or {}
        global.next_reminder = game.tick - 1  -- Trigger on next check
        end)

        -- Add GUI button for unpausing
        script.on_event(defines.events.on_gui_click, function(event)
        if event.element and event.element.name == "hydrate_reminder_unpause" then
            -- Unpause the game
            game.tick_paused = false
            global = global or {}
            global.is_paused = false

            -- Get the player who clicked
            local player = game.players[event.player_index]

            -- Remove the entire frame (which contains the button)
        if player.gui.screen.hydrate_reminder_frame then
            player.gui.screen.hydrate_reminder_frame.destroy()
            end

            -- Also clean up any orphaned button (safety check)
        if player.gui.screen.hydrate_reminder_unpause then
            player.gui.screen.hydrate_reminder_unpause.destroy()
            end
            end
            end)
