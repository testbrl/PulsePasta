--!nonstrict
local FovSettings = {}

function FovSettings.initialize(configuration)
	configuration.sheriff = configuration.sheriff or {}
	local settings = configuration.sheriff.fov
	if type(settings) ~= "table" then
		settings = {}
		configuration.sheriff.fov = settings
	end

	settings.on = settings.on or false
	settings.size = settings.size or 180
	settings.r, settings.g, settings.b = settings.r or 120, settings.g or 220, settings.b or 255
	settings.lr, settings.lg, settings.lb = settings.lr or 255, settings.lg or 255, settings.lb or 255
	settings.style, settings.tr, settings.fa = settings.style or "Glow", settings.tr or 20, settings.fa or 12
	if settings.fill == nil then settings.fill = false end
	if settings.anim == nil then settings.anim = true end

	return settings
end

function FovSettings.changeSize(context, value)
	context.settings.size = context.environment.math.floor(value)
end

function FovSettings.changeFillStrength(context, value)
	context.settings.fa = context.environment.math.floor(value)
	if context.redraw then context.redraw() end
end

function FovSettings.changeTransparency(context, value)
	context.settings.tr = context.environment.math.floor(value)
	if context.redraw then context.redraw() end

	if context.picker and context.picker.SetAlpha then
		context.picker.SetAlpha(1 - context.settings.tr / 100)
	end
end

function FovSettings.changeAnimation(context, isEnabled)
	context.settings.anim = not not isEnabled
end

function FovSettings.changeLockColor(context, color)
	local floor = context.environment.math.floor
	context.settings.lr = floor(color.R * 255 + 0.5)
	context.settings.lg = floor(color.G * 255 + 0.5)
	context.settings.lb = floor(color.B * 255 + 0.5)

	if context.redraw then context.redraw() end
end

function FovSettings.changeFilled(context, isEnabled)
	local isFilled = true
	if not isEnabled then
		isFilled = context.disabledValue and context.disabledValue() or false
	end

	context.settings.fill = isFilled
	if context.redraw then context.redraw() end
end

function FovSettings.formatSize(environment, value)
	local numeric = environment.tonumber(value)
	if numeric and numeric >= 1500 then
		return "∞"
	end
	return environment.tostring(environment.math.floor(numeric or 0))
end

function FovSettings.changeColor(context, selection)
	local color = selection.color
	local floor = context.environment.math.floor
	context.settings.r = floor(color.R * 255 + 0.5)
	context.settings.g = floor(color.G * 255 + 0.5)
	context.settings.b = floor(color.B * 255 + 0.5)

	FovSettings._syncTransparency(context, selection.alpha)
	if context.redraw then context.redraw() end
end

function FovSettings._syncTransparency(context, alpha)
	if not context.environment.tonumber(alpha) then
		return
	end

	local transparency = context.environment.math.floor((1 - alpha) * 100 + 0.5)
	if transparency == context.settings.tr then
		return
	end

	context.settings.tr = transparency
	if context.slider and context.slider.Set then
		context.slider.Set(transparency)
	end
end

local Layout = {}

function Layout.resolve(routes, section, subsection, item)
	local route = routes[section .. "/" .. tostring(item)]
	if not route and subsection then
		route = routes[section .. "/" .. tostring(subsection) .. ":*"]
	end
	if not route then
		route = routes[section .. "/*"]
	end
	if not route then
		return section, nil
	end
	if route[2] ~= "@sub" then
		subsection = route[2]
	end
	return route[1], subsection, route[3]
end

function Layout.create()
	local layout = {
		tabs = {
			{name = "Sheriff", icon = "shield", group = "Combat", desc = "Silent aim, aimbot and gun tools"},
			{name = "Murderer", icon = "swords", group = "Combat", desc = "Kill aura, knife throws and targets"},
			{name = "Player", icon = "user-round", group = "Player", desc = "Movement, speed and protection"},
			{name = "Visuals", icon = "eye", group = "Player", desc = "ESP, world lighting and effects", subs = {
				{key = "ESP", label = "ESP"},
				{key = "World", label = "World"},
				{key = "Weather", label = "Weather"},
				{key = "Sky", label = "Sky"},
				{key = "Effects", label = "Effects"},
				{key = "Auras", label = "Auras", Columns = 1},
				{key = "Skins", label = "Skins", Columns = 1},
			}},
			{name = "Farm", icon = "coins", group = "Economy", desc = "Auto farm, session stats and trading", subs = {
				{key = "Coin", label = "Coin"},
				{key = "Role", label = "Role"},
				{key = "Boxes", label = "Boxes"},
				{key = "Webhook", label = "Webhook"},
			}},
			{name = "Teleport", icon = "map-pin", group = "Economy", desc = "Jump to roles and players"},
			{name = "Troll", icon = "party-popper", group = "Fun", desc = "Pranks, flings, toys and emotes"},
			{name = "Animations", icon = "person-standing", group = "Fun", desc = "Free bundles, emotes and skins", subs = {
				{key = "bundles", label = "Bundles"},
				{key = "emotes", label = "Emotes"},
				{key = "skins", label = "Skins"},
				{key = "favorites", label = "Favorites"},
			}},
			{name = "Music", icon = "music", group = "Fun", desc = "Play your songs in the round", subs = {
				{key = "Boombox", label = "Boombox", Columns = 1},
				{key = "Sounds", label = "Sounds", Columns = 1},
				{key = "SoundCloud", label = "SoundCloud", Columns = 1},
			}},
			{name = "Chat", icon = "messages-square", group = "Fun", desc = "Talk with other Pulse users", badge = "0"},
			{name = "Pulse Users", icon = "users", group = "Fun", desc = "Join servers with other Pulse users"},
			{name = "Mobile", icon = "smartphone", group = "System", desc = "On-screen buttons for touch"},
			{name = "Config Hub", icon = "library", group = "System", desc = "Browse and share configs"},
			{name = "Settings", icon = "settings", group = "System", desc = "Menu, configs and performance", subs = {
				{key = "UI", label = "Interface"},
				{key = "Configs", label = "Configs"},
				{key = "Performance", label = "Performance"},
				{key = "About", label = "About"},
			}},
			{name = "Server", icon = "server", group = "System", desc = "Rejoin, hop and server info"},
		},
		map = {
			["Auto Farm/*"] = {"Farm"},
			["Auto Farm/Boxes:*"] = {"Farm", "Boxes"},
			["Auto Farm/Role:*"] = {"Farm", "Role"},
			["Auto Farm/Webhook:*"] = {"Farm", "Webhook"},
			["Combat/*"] = {"Sheriff"},
			["Combat/AimBot"] = {"Sheriff"},
			["Combat/AimBot FOV"] = {"Sheriff"},
			["Combat/Anti-Aim"] = {"Player"},
			["Combat/Custom Sounds"] = {"Music", "Sounds"},
			["Combat/Kill Player"] = {"Murderer"},
			["Combat/Knife Throw"] = {"Murderer"},
			["Combat/Murder"] = {"Murderer"},
			["Combat/Sheriff"] = {"Sheriff"},
			["Combat/Trade"] = {"Farm"},
			["Fling Players/*"] = {"Troll"},
			["Free anims/*"] = {"Animations", "@sub"},
			["Main/*"] = {"Player"},
			["Main/ESP"] = {"Visuals", "ESP"},
			["Main/ESP Box"] = {"Visuals", "ESP", "Box"},
			["Main/ESP Chams"] = {"Visuals", "ESP", "Chams"},
			["Main/ESP Colors"] = {"Visuals", "ESP", "Colors"},
			["Main/ESP Extras"] = {"Visuals", "ESP", "Extras"},
			["Main/ESP Font"] = {"Visuals", "ESP", "Text Style"},
			["Main/ESP Lights"] = {"Visuals", "ESP", "Lights"},
			["Main/ESP Look"] = {"Visuals", "ESP", "Look"},
			["Main/ESP Presets"] = {"Visuals", "ESP", "Presets"},
			["Main/ESP Text"] = {"Visuals", "ESP", "Text"},
			["Main/Movement"] = {"Player"},
			["Main/UIS:*"] = {"Mobile"},
			["Server/*"] = {"Server"},
			["Settings/*"] = {"Settings", "@sub"},
			["Teleport/*"] = {"Teleport"},
			["Troll Fun/*"] = {"Troll"},
			["Troll Fun/Audio Effects"] = {"Music", "SoundCloud"},
			["Troll Fun/Game Sounds"] = {"Music", "Sounds"},
			["Troll Fun/Library"] = {"Music", "SoundCloud"},
			["Troll Fun/Movement"] = {"Player", nil, "Speed & Jump"},
			["Troll Fun/Music:*"] = {"Music", "Boombox"},
			["Troll Fun/SoundCloud"] = {"Music", "SoundCloud"},
			["Troll Fun/Wall Hop"] = {"Player"},
			["Visuals/*"] = {"Visuals", "Effects"},
			["Visuals/Auras:*"] = {"Visuals", "Auras"},
			["Visuals/Extras"] = {"Visuals", "ESP"},
			["Visuals/Optimizer"] = {"Settings", "Performance"},
			["Visuals/Performance"] = {"Settings", "Performance"},
			["Visuals/Random:*"] = {"Visuals", "Effects"},
			["Visuals/Shaders:*"] = {"Visuals", "World"},
			["Visuals/SkyFX:*"] = {"Visuals", "Sky"},
			["Visuals/WSkins:*"] = {"Visuals", "Skins"},
			["Visuals/Weather:*"] = {"Visuals", "Weather"},
		},
	}

	local icons = {
		["Add Song"] = "list-plus", ["AimBot"] = "crosshair", ["Air"] = "wind", ["Ambience"] = "cloud-lightning",
		["Animation combo"] = "layers", ["Animation options"] = "person-standing", ["Animation packs"] = "package",
		["Appearance"] = "palette", ["Atmosphere"] = "cloud-fog", ["Audio Effects"] = "sliders-horizontal",
		["Auras"] = "sparkles", ["Box"] = "square-dashed", ["Bundles"] = "package", ["Buttons Style"] = "layout-grid",
		["Camera"] = "camera", ["Chams"] = "box", ["Clear Atmosphere"] = "cloud-sun", ["Coins"] = "coins",
		["Color"] = "palette", ["Colors"] = "palette", ["Creatures"] = "bird", ["Custom Cursor"] = "mouse-pointer-2",
		["Custom Skies"] = "cloudy", ["Custom Sounds"] = "volume-2", ["Dark"] = "skull", ["Detail"] = "sliders-horizontal",
		["ESP"] = "scan-eye", ["Effects"] = "wand-sparkles", ["Emote catalog"] = "sticker", ["Emote options"] = "sticker",
		["Emotes"] = "sticker", ["Energy"] = "zap", ["Equip Toy"] = "toy-brick", ["Extras"] = "puzzle",
		["Fake Items"] = "package", ["Farm"] = "coins", ["Favs"] = "star", ["Flames"] = "flame",
		["Fling Players"] = "zap", ["Fun"] = "party-popper", ["Game Sounds"] = "speaker", ["General"] = "settings-2",
		["Glow"] = "sparkles", ["Ground"] = "mountain-snow", ["Gun"] = "target", ["Hacker"] = "terminal",
		["Hats"] = "crown", ["Health"] = "heart-pulse", ["Ice & Love"] = "snowflake", ["Import"] = "download",
		["Job ID"] = "hash", ["Kill Effects"] = "skull", ["Kill Player"] = "skull", ["Knife"] = "sword",
		["Knife Effects"] = "sparkles", ["Knife Throw"] = "sword", ["Library"] = "library", ["Lighting"] = "lightbulb",
		["Lights"] = "sparkles", ["Look"] = "swatch-book", ["Looks"] = "swatch-book", ["Magic"] = "wand-sparkles",
		["Map Vote"] = "vote", ["Menu"] = "layout-panel-left", ["Motion"] = "wind", ["Movement"] = "footprints",
		["Murder"] = "swords", ["Music"] = "music", ["Music Player"] = "disc-3", ["My Songs"] = "list-music",
		["My configs"] = "folder", ["Mystic"] = "moon-star", ["New config"] = "file-plus", ["Night Sky"] = "moon-star",
		["Optimizer"] = "gauge", ["Other"] = "shapes", ["Particle colors"] = "palette", ["Performance"] = "cpu",
		["Player"] = "disc-3", ["Presets"] = "sparkles", ["Pulse Hub"] = "info", ["Scenes"] = "clapperboard",
		["Screen"] = "scan", ["Server"] = "server", ["Server Info"] = "info", ["Shaders"] = "sun",
		["Sheriff"] = "shield", ["Skin"] = "user-round", ["Skin Catalog"] = "layout-grid", ["Skins"] = "shirt",
		["Sky"] = "cloud-sun", ["Sky Effects"] = "sparkles", ["Sky Settings"] = "sliders-horizontal", ["SoundCloud"] = "cloud",
		["Stats"] = "chart-bar", ["TP Player"] = "map-pin", ["TP Role"] = "user-round", ["Text"] = "type",
		["Text Style"] = "type", ["Theme"] = "palette", ["Tracers"] = "spline", ["Trade"] = "arrow-left-right",
		["Trail"] = "footprints", ["Troll"] = "drama", ["UIS"] = "layout-grid", ["Visuals"] = "eye",
		["Wall Hop"] = "arrow-up-from-line", ["Weapon Skins"] = "sword", ["Weather"] = "cloud-rain", ["Wings & Halos"] = "feather",
		["World"] = "globe", ["Your HWID"] = "fingerprint",
	}

	-- Мобильные настройки по умолчанию: компактное окно, свёрнутый сайдбар и комфортный скейл под тач
	local defaults = {
		accent = "ff7a1a",
		autoFit = true,
		base = "Halloween",
		bgIntensity = 1.13,
		bgStyle = "Halloween",
		blur = false,
		cardStyle = "Frosted",
		density = "Comfortable",
		font = "Roboto",
		groupLabels = false,
		menuKey = "LeftControl",
		motion = true,
		opacity = 0.78,
		radius = 0.5,
		scale = 0.92,
		sidebarCollapsed = true,
		sidebarWidth = 156,
		sounds = true,
		textScale = 1.15,
		tooltips = false,
		volume = 1,
		groups = {},
		size = { 540, 380 },
		tabOrder = {
			Combat = {"Murderer", "Sheriff"},
			Economy = {"Teleport", "Farm"},
			Fun = {"Animations", "Troll", "Music", "Chat", "Pulse Users"},
			Player = {"Visuals", "Player"},
			System = {"Mobile", "Config Hub", "Settings", "Server"},
		},
		collapsed = {
			["Sheriff/Кастом звуки"] = true,
			["Troll/Болтанка"] = true,
			["Visuals/Box"] = true,
		},
	}

	return {
		NovaLayout = layout,
		NovaSectionIcons = icons,
		NOVA_DEFAULTS = defaults,
		novaResolve = function(section, subsection, item)
			return Layout.resolve(layout.map, section, subsection, item)
		end,
	}
end

function Layout.createTabs(window, layout)
	local tabs = {}
	local currentGroup

	for _, definition in ipairs(layout.NovaLayout.tabs) do
		if definition.group ~= currentGroup then
			currentGroup = definition.group
			window:TabGroup(currentGroup)
		end

		local tab = window:Tab({
			Name = definition.name,
			Icon = definition.icon,
			Desc = definition.desc,
			Badge = definition.badge,
		})
		tabs[definition.name] = tab

		if definition.subs then
			tab:SubTabs(definition.subs)
		end
	end

	return tabs
end

local PulseWindow = {}

local function getMobileSize(environment)
	local camera = environment.workspace and environment.workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize
	if viewport and viewport.X > 0 and viewport.Y > 0 then
		local width = math.clamp(math.floor(viewport.X * 0.78), 360, 620)
		local height = math.clamp(math.floor(viewport.Y * 0.76), 260, 420)
		return environment.Vector2.new(width, height)
	end
	return environment.Vector2.new(540, 380)
end

function PulseWindow.create(environment, nova, layout, parent)
	local mobileSize = getMobileSize(environment)
	local window = nova:CreateWindow({
		Title = "Pulse Hub Mobile",
		Subtitle = "Murder Mystery 2",
		Footer = "v1.1 • Touch",
		Initial = "P",
		GuiName = "PulseMM2HubMobile",
		Parent = parent,
		Logo = "rbxassetid://102076719808486",
		LogoGlow = environment.Color3.fromRGB(255, 122, 26),
		Accent = environment.Color3.fromRGB(214, 68, 88),
		Size = mobileSize,
		Key = environment.Enum.KeyCode.LeftControl,
		SidebarWidth = 156,
		Scale = 0.92,
		Density = "Comfortable",
		SearchText = "Search",
		Blur = false,
		Mobile = true,
		StateDefaults = layout.NOVA_DEFAULTS,
	})
	local tabs = Layout.createTabs(window, layout)
	return window, tabs
end

local Movement = {}

function Movement.install(context)
	local environment = context.environment
	local settings = context.configuration
	local section = context.section

	context.connect(context.inputService.JumpRequest, function()
		if not settings.infJump then return end
		local character = context.player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then return end
		pcall(function()
			humanoid:ChangeState(environment.Enum.HumanoidStateType.Jumping)
		end)
	end)

	section:ToggleKey({
		Text = "Infinite Jumps",
		Default = context.defaults.infJump,
		Bind = environment.getgenv().__pulseBindFromName(settings.infJumpKey or ""),
		Callback = function(enabled) settings.infJump = not not enabled end,
		OnBind = function(key) settings.infJumpKey = key and key.Name or "" end,
	})

	section:Toggle({
		Text = "Anti-Fling",
		Default = context.defaults.antiFling,
		Callback = function(enabled) settings.antiFling = not not enabled end,
	})
end

function Movement.installSpeed(context)
	local environment = context.environment
	local section = context.section
	local state = {on = false, value = 16, method = "WalkSpeed", base = 16, applied = false, elapsed = 0}
	local methods = {"WalkSpeed", "CFrame", "TP Walk", "Velocity", "Mover"}
	local jumpEnabled, jumpPower = false, 50

	local function humanoid()
		local character = context.player.Character
		return character and character:FindFirstChildOfClass("Humanoid")
	end

	local function dropMover()
		if not state.mover then return end
		pcall(function() state.mover:Destroy() end)
		state.mover = nil
	end

	local function apply()
		local characterHumanoid = humanoid()
		if not characterHumanoid then return end

		if state.on and state.method == "WalkSpeed" then
			if characterHumanoid.WalkSpeed ~= state.value then
				characterHumanoid.WalkSpeed = state.value
			end
			state.applied = true
			return
		end

		if state.applied then
			state.applied = false
			if characterHumanoid.WalkSpeed ~= state.base then
				characterHumanoid.WalkSpeed = state.base
			end
		end
	end

	local function step(_, delta)
		if not state.on or state.method == "WalkSpeed" or (context.configuration.fly and context.configuration.fly.on) then
			dropMover()
			return
		end

		local characterHumanoid = humanoid()
		local character = context.player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not characterHumanoid or not root or characterHumanoid.Health <= 0 or characterHumanoid.Sit then
			dropMover()
			return
		end

		delta = math.clamp(tonumber(delta) or 1 / 60, 0, 0.1)
		local direction = characterHumanoid.MoveDirection
		local movement = environment.Vector3.new(direction.X, 0, direction.Z)
		if movement.Magnitude > 1 then movement = movement.Unit end
		local moving = movement.Magnitude > 0.01
		local extra = state.value - characterHumanoid.WalkSpeed

		if state.method == "CFrame" then
			dropMover()
			if moving and extra > 0 then
				root.CFrame = root.CFrame + movement * extra * delta
			end
			return
		end

		if state.method == "TP Walk" then
			dropMover()
			state.elapsed += delta
			if state.elapsed >= 0.1 then
				local interval = math.min(state.elapsed, 0.2)
				state.elapsed = 0
				if moving and extra > 0 then
					root.CFrame = root.CFrame + movement * extra * interval
				end
			end
			return
		end

		if state.method == "Velocity" then
			dropMover()
			if moving then
				root.AssemblyLinearVelocity = environment.Vector3.new(
					movement.X * state.value,
					root.AssemblyLinearVelocity.Y,
					movement.Z * state.value
				)
			end
			return
		end

		if state.method == "Mover" then
			if not state.mover or state.mover.Parent ~= root then
				dropMover()
				local mover = environment.Instance.new("BodyVelocity")
				mover.Name = "PulseSpeedMover"
				mover.MaxForce = environment.Vector3.new(100000, 0, 100000)
				mover.P = 10000
				mover:SetAttribute("PulseMine", true)
				mover.Velocity = environment.Vector3.zero
				mover.Parent = root
				state.mover = mover
			end
			state.mover.Velocity = movement * state.value
		end
	end

	local function applyJump()
		local characterHumanoid = humanoid()
		if characterHumanoid and jumpEnabled then
			characterHumanoid.UseJumpPower = true
			characterHumanoid.JumpPower = jumpPower
		end
	end

	context.connect(context.runService.Stepped, step)

	local globals = environment.getgenv()
	local speedToggle
	globals.__pulseSetSpeed = function(enabled)
		enabled = not not enabled
		if speedToggle and speedToggle.Set then
			pcall(speedToggle.Set, enabled)
			return
		end
		state.on = enabled
		if not enabled then dropMover() end
		apply()
	end
	globals.__pulseGetSpeed = function() return not not state.on end

	speedToggle = section:ToggleKey({
		Text = "Walk Speed",
		Default = false,
		Callback = function(enabled)
			state.on = not not enabled
			if not state.on then dropMover() end
			apply()
		end,
		Settings = function()
			section:Slider({
				Text = "Walk Speed Value",
				Min = 16,
				Max = 100,
				Default = 16,
				Decimals = 0,
				Callback = function(value)
					state.value = tonumber(value) or 16
					apply()
				end,
			})
			local options = {}
			for _, method in ipairs(methods) do
				table.insert(options, {code = method, label = method})
			end
			section:Dropdown({
				Text = "Speed Method",
				Options = options,
				Default = "WalkSpeed",
				Callback = function(value)
					if not table.find(methods, value) then return end
					state.method, state.elapsed = value, 0
					dropMover()
					apply()
				end,
			})
		end,
	})

	section:Toggle({
		Text = "Jump Power",
		Default = false,
		Callback = function(enabled)
			jumpEnabled = enabled
			if enabled then
				applyJump()
				return
			end
			local characterHumanoid = humanoid()
			if characterHumanoid then
				characterHumanoid.UseJumpPower = true
				characterHumanoid.JumpPower = 50
			end
		end,
		Settings = function()
			section:Slider({
				Text = "Jump Power Value",
				Min = 50,
				Max = 200,
				Default = 50,
				Decimals = 0,
				Callback = function(value)
					jumpPower = value
					applyJump()
				end,
			})
		end,
	})

	if context.isAlive then
		environment.task.spawn(function()
			while context.isAlive() do
				environment.task.wait(0.5)
				local characterHumanoid = humanoid()
				if characterHumanoid then
					apply()
					if jumpEnabled then
						if not characterHumanoid.UseJumpPower then
							characterHumanoid.UseJumpPower = true
						end
						if characterHumanoid.JumpPower ~= jumpPower then
							characterHumanoid.JumpPower = jumpPower
						end
					end
				end
			end
		end)
	end

	return function()
		state.on = false
		dropMover()
		apply()
	end
end

return {
	FovSettings = FovSettings,
	Layout = Layout,
	PulseWindow = PulseWindow,
	Movement = Movement,
}
