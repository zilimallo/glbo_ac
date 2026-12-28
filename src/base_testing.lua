-- sorry chris and nahrello, i don't remember where i get this
-- made by retarded chris
-- edited by sexy nahrello 
-- Token collection replaced with the Atlas v1.2 system (tokenSys): CollectibleEvent tracking, per-field priority lists, new pickup movement
-- Added from v1.2: Only Hide Honey Tokens, Minimum Scorching Tokens To Line Up, Disable Roblox Leave Menu


if _G.loading then
	local owner = type(_G.loading) == "table" and _G.loading.atlasLoader
	if type(owner) ~= "thread" or coroutine.status(owner) ~= "dead" then
		warn("[Atlas] Another load is already in progress.")
		return
	end
end

-- A failed or cancelled startup must release only its own load guard.
local boot = {lock = {atlasLoader = coroutine.running()}}
_G.loading = boot.lock
local function releaseLoad()
	if _G.loading == boot.lock then _G.loading = nil end
end

local function runAtlas(...)
if not getthreadidentity or getthreadidentity()<8 then return(cloneref and cloneref(game:GetService("StarterGui")) or game:GetService("StarterGui")):SetCore("SendNotification",{Title="Warning",Text="Your executor is not supported.",Duration=10})end


do
	local deadline = os.clock() + 90
	while not game:IsLoaded() do
		if os.clock() >= deadline then error("[Atlas] Game loading timed out. Try again.", 0) end
		task.wait()
	end
end

local function getService(serviceName)
	return cloneref and cloneref(game:GetService(serviceName)) or game:GetService(serviceName)
end

local VirtualInputManager = getService("VirtualInputManager")
local ReplicatedStorage = getService("ReplicatedStorage")
local UserInputService = getService("UserInputService")
local TeleportService = getService("TeleportService")
local localPlayer = getService("Players").LocalPlayer
local TweenService = getService("TweenService")
local HttpService = getService("HttpService")
local VirtualUser = getService("VirtualUser")
local RunService = getService("RunService")
local Lighting = getService("Lighting")

local userIdFlags = {
	[0] = false,
}

-- The one script URL used every time Atlas re-executes itself (server hop, Load Config)
local SCRIPT_URL = "https://raw.githubusercontent.com/zilimallo/glbo_ac/refs/heads/main/main_test.lua"

local function getUrl(fileName, v5)
	if fileName == "script.lua" then
	end

	if fileName == "main-deobfuscatedv2" or fileName == "hivehub.lua" then
		return "https://raw.githubusercontent.com/zilimallo/glbo_ac/refs/heads/main/" .. fileName
	end

	if not v5 then
		-- FIX: without _G.weburl the icon became the bare string "icon.png", which Discord rejects as an invalid URL.
		-- Returning nil omits the field from the JSON instead.
		if fileName == "icon.png" and not _G.weburl then
			return nil
		end
		return (_G.weburl and (_G.weburl .. "/") or "https://raw.githubusercontent.com/zilimallo/glbo_ac/refs/heads/main/") .. fileName
	end
	return _G.serverurl and _G.serverurl .. "/" .. fileName or "" .. fileName
end

if game.PlaceId == 15579077077 then
	local StarterGui = getService("StarterGui")
	return StarterGui:SetCore("SendNotification", { Title = "Warning", Text = "Hive Hub is not supported.", Duration = 5 })
end

if game.PlaceId ~= 1537690962 and game.PlaceId ~= 5937569214 and game.PlaceId ~= 3719762683 then
	local StarterGui = getService("StarterGui")
	return StarterGui:SetCore("SendNotification", { Title = "Warning", Text = "You're not in Bee Swarm Simulator.", Duration = 5 })
end

-- LoadingScreenGui may already be gone on re-execution.
do
	local deadline = os.clock() + 90
	while true do
		localPlayer = localPlayer or getService("Players").LocalPlayer
		local gui = localPlayer and localPlayer:FindFirstChild("PlayerGui")
		local loading = gui and gui:FindFirstChild("LoadingScreenGui")
		local message = loading and loading:FindFirstChild("LoadingMessage")
		local screen = gui and gui:FindFirstChild("ScreenGui")
		local stats = localPlayer and localPlayer:FindFirstChild("CoreStats")
		if (not message or not message.Visible) and screen and screen:FindFirstChild("ActivateButton")
			and stats and stats:FindFirstChild("Honey") then break end
		if os.clock() >= deadline then error("[Atlas] Game UI loading timed out. Try again.", 0) end
		RunService.Heartbeat:Wait()
	end
end

if identifyexecutor then
	print(identifyexecutor())
end

local cfg = {
	vars = {
		walkspeedenabled = false,
		walkspeed = 45,
		walkdynamic = false,
		walkspeed2 = 1.5,
		movement = "Walk",
		tweenspeed = 6,
		jumpshortcuts = false,
		glidershortcuts = false,
		gliderhop = false,
		cannon = false,
	},
	autofarm = {
		enabled = false,
		autosprinkler = false,
		autodig = false,
		fieldinterval = 10,
		field1 = "Dandelion Field",
		field2 = "None",
		field3 = "None",
		patternenabled = false,
		patternblacklist = false,
		patternstart = "Center",
		sprinklerpos = "Center",
		pattern = "CornerXSnake",
		autopopstar = true,
		autogummystar = true,
		autoxflame = false,
		xflametokens = 0,
		autoscorchingstar = true,
		scorchingscore = 0,
		autoguidingstar = false,
		guidingfieldblacklist = false,
		smileytime = 4,
		smileyminduped = 5,
		smileyadaptive = true,
		smileybuffer = 2.5,
		farmcombococonuts = true,
		combofield = false,
		comboamount = 0,
		farmblooms = false,
		farmpetals = true,
		farmbubbles = false,
		farmcoconuts = true,
		farmdupedtokens = true,
		farmfireflies = false,
		farmfires = false,
		farmfuzzbombs = false,
		farmleaves = false,
		farmmarks = false,
		farmmeteorshowers = false,
		farmprecise = true,
		farmprecisemark = true,
		trackprecise = false,
		precisemin = 30,
		farmpuppyball = true,
		farmshowers = true,
		farmlobs = false,
		farmtriangulate = false,
		farmclouds = true,
		farmballoons2 = false,
		ignorehoneytokens = false,
		farmposenabled = false,
		farmposition = false,
		prioritytokens = false,
		dupedtokens = false,
		lobtokens = false,
		farmbadges = false,
		badgesclaim = false,
		badgep = "Lowest Pollen Needed",
		badgebl = false,
	},
	autoquest = {
		enabled = false,
		claim2 = false,
		bestbluefield = false,
		bestredfield = false,
		bestwhitefield = false,
		goomethod = "Gumdrops",
		xmas = false,
		pollen = true,
		goo = true,
		mobs = true,
		ants = false,
		ragetokens = true,
		puffshrooms = true,
		dupedtokens = false,
		windshrine = false,
		memorymatch = true,
		sharebeans = false,
		craft = false,
		toys = false,
		blooms = false,
		tools = false,
		defaulttool = "None",
		oldtool = false,
		planters = false,
		tokens = true,
		allowedplanters = false,
		feedbees = false,
		levelbees = false,
		treats = false,
		rj = false,
		rjbl = false,
		beebear = false,
		gummybear = false,
		stickbug = false,
		blackbear = false,
		motherbear = false,
		pandabear = false,
		sciencebear = false,
		dapperbear = false,
		onett = false,
		spiritbear = false,
		blackbear2 = false,
		brownbear = false,
		buckobee = false,
		rileybee = false,
		honeybee = false,
		polarbear = false,
	},
	antilag = {
		tokens = false,
		honeytokens = false,
		particles = false,
		precise = false,
		dupedtokens = false,
		stations = false,
		bees = false,
		flowers = false,
		balloons = false,
		textures = false,
		decorations = false,
		norender = false,
		players = false,
		bssui = false,
		main = false,
	},
	amulet = {
		ant = false,
		ant2 = false,
		ant3 = false,
		ant4 = false,
		kb = false,
		kb2 = false,
		kb3 = false,
		kb4 = false,
		moon4 = false,
		rbc = false,
		rbc2 = false,
		rbc3 = false,
		rbc4 = false,
		sb = false,
		sb2 = false,
		sb3 = false,
		sb4 = false,
		snail = false,
		snail2 = false,
		snail3 = false,
		snail4 = false,
		star3 = false,
		star4 = false,
	},
	ant = { enabled = false, antpass = false },
	beesmas = {
		beesmasfeast = false,
		candles = false,
		gingerbreadhouse = false,
		onettlidart = false,
		samovar = false,
		stockings = false,
		snowmachine = false,
		gummybeacon = false,
		gummybeacon2 = false,
		gummybeacon3 = false,
		wintermm = false,
		honeymaskforwreath = false,
		snowbear = false,
		roboparty = false,
		partyspawn = false,
		partymobsbl2 = false,
		coolbreeze = false,
		snowflake = false,
		snowflakeAt = 95,
	},
	boosters = {
		enabled2 = false,
		allowed = false,
		fieldsblacklist = false,
		required = false,
		wanted = 1,
		min = 1,
	},
	convert = {
		convertHoney = true,
		convertHoneyAt = 100,
		convertHiveBalloon = false,
		convertHiveBalloonAt = 30,
		waitBeforeConverting = false,
		timeToWait = 15,
		standInPrecise = true,
		standInPreciseAt = 75,
		coconut = false,
		coconutAt = 85,
		autoHoneyMask = false,
		defaultMask = "Diamond Mask",
		instantToggle = false,
		instantType = false,
		festivegift = false,
		convertField = false,
		resetWhenConverting = false,
		alwaysConvertBalloon = false,
		convert6xBubbleBloat = false,
		useEnzymesBalloon = false,
	},
	combat = {
		avoidmobs = true,
		killAphid = true,
		snail = false,
		killmondochick = false,
		lootmondo = false,
		mondochicktime = 15,
		mondoprep = false,
		mondopreptime = 20,
		killvicious = false,
		giftedvicious = false,
		viciousmax = 12,
		viciousmin = 1,
		killwindy = false,
		windymax = 25,
		windymin = 1,
		donatevials = false,
		killLadybug = false,
		killRhinoBeetle = false,
		killSpider = false,
		killMantis = false,
		killScorpion = false,
		killWerewolf = false,
		killcrab = false,
		crabmethod = "Walk",
		craboil = false,
		killcommando = false,
		commandomethod = "Walk",
		commandoshell = true,
		commandohelp = false,
		demonmask = false,
		dmwhitelist = false,
		stingers = false,
		wlstingers = false,
		starsaw = false,
		wlstarsaw = false,
		babylove = false,
		killtunnelbear = false,
		killkingbeetle = false,
	},
	detected = {
		background = false,
		fastshowertween = false,
		fastcoconuttween = false,
		fastraretween = false,
		rares = false,
	},
	dispensers = {
		blueberry = false,
		honey = false,
		strawberry = false,
		treat = false,
		coconut = false,
		antpass = false,
		robopass = false,
		royaljelly = false,
		glue = false,
	},
	face = {
		balloons = false,
		gballoons = false,
		bubbles = false,
		gbubbles = false,
		fires = false,
		refresh = false,
		blooms = false,
		center = false,
		shiftlock = false,
		sldirection = "South",
		method = "Shift Lock",
	},
	hive = {
		bee = false,
		mutas3 = false,
		feedtype = "Bitterberry",
		neonberry = false,
		beetypes = false,
		amount = 50,
		stoprjgifted = false,
		rjbeetypes = false,
		rjrarity = false,
	},
	hiveleveler = {
		slot = false,
		slots = false,
		mode = "Whole Hive",
		targetlevel = 15,
		autobft = true,
		bondpct = 100,
		sortmode = "Lowest Cost",
		autobuy = false,
		reservehoney = 0,
		feedchunk = 0,
	},
	memorymatch = { blacklist = false, basic = false, mega = false, night = false, extreme = false },
	misc = {
		autorejoin2 = false,
		anonymous = false,
		mobiletoggle = false,
		console = false,
		activityGroups = false,
		activityCopyKiB = 64,
		bughud = true,
		custompatterns = false,
		farmmultiplefields = false,
		rolldouble = false,
		follow = false,
		followfieldblacklist = false,
		bqbuy = false,
		bqbuyconf = false,
		dapperslots = 5,
		bqdel2 = false,
		bqdelconf = false,
		realpot = false,
		noleavemenu = false,
	},
	planters = {
		enabled = false,
		method = "Manual",
		manual = {
			farmfield = false,
			planter1 = {
				harvest = false,
				plant = false,
				harvestatpercentage = true,
				harvestat = 100,
				harvestaftertime = false,
				timetoharvest = 4,
				ignoresmoking = false,
				planter = "Plastic Planter",
				field1 = "Dandelion Field",
				field2 = "None",
				field3 = "None",
				field4 = "None",
				lastfield = false,
			},
			planter2 = {
				harvest = false,
				plant = false,
				harvestatpercentage = true,
				harvestat = 100,
				harvestaftertime = false,
				timetoharvest = 4,
				ignoresmoking = false,
				planter = "Plastic Planter",
				field1 = "Dandelion Field",
				field2 = "None",
				field3 = "None",
				field4 = "None",
				lastfield = false,
			},
			planter3 = {
				harvest = false,
				plant = false,
				harvestatpercentage = true,
				harvestat = 100,
				harvestaftertime = false,
				timetoharvest = 4,
				ignoresmoking = false,
				planter = "Plastic Planter",
				field1 = "Dandelion Field",
				field2 = "None",
				field3 = "None",
				field4 = "None",
				lastfield = false,
			},
		},
		nectar = {
			preset = "Custom",
			allowedplanters = false,
			blacklistedfields = false,
			ignorefielddeg = true,
			ignoresmoking = false,
			farmfield = false,
			harvestatpercentage = false,
			harvestat = 100,
			harvestaftertime = true,
			timetoharvest = 2,
			comforting = false,
			motivating = false,
			satisfying = false,
			refreshing = false,
			invigorating = false,
			comfortingp = 1,
			motivatingp = 2,
			satisfyingp = 3,
			refreshingp = 4,
			invigoratingp = 5,
			comfortingmin2 = 16,
			motivatingmin2 = 16,
			satisfyingmin2 = 16,
			refreshingmin2 = 16,
			invigoratingmin2 = 16,
			comfortinglastfield = "",
			motivatinglastfield = "",
			satisfyinglastfield = "",
			refreshinglastfield = "",
			invigoratinglastfield = "",
		},
		cycles = {
			lastcycle = false,
			started = false,
			cycle1 = {
				planter1 = { planter = "None", field = "Dandelion Field" },
				planter2 = { planter = "None", field = "Dandelion Field" },
				planter3 = { planter = "None", field = "Dandelion Field" },
				ignoresmoking = false,
				harvestatpercentage = true,
				harvestat = 100,
				harvestaftertime = false,
				timetoharvest = 2,
			},
			cycle2 = {
				planter1 = { planter = "None", field = "Dandelion Field" },
				planter2 = { planter = "None", field = "Dandelion Field" },
				planter3 = { planter = "None", field = "Dandelion Field" },
				ignoresmoking = false,
				harvestatpercentage = true,
				harvestat = 100,
				harvestaftertime = false,
				timetoharvest = 2,
			},
			cycle3 = {
				planter1 = { planter = "None", field = "Dandelion Field" },
				planter2 = { planter = "None", field = "Dandelion Field" },
				planter3 = { planter = "None", field = "Dandelion Field" },
				ignoresmoking = false,
				harvestatpercentage = true,
				harvestat = 100,
				harvestaftertime = false,
				timetoharvest = 2,
			},
			cycle4 = {
				planter1 = { planter = "None", field = "Dandelion Field" },
				planter2 = { planter = "None", field = "Dandelion Field" },
				planter3 = { planter = "None", field = "Dandelion Field" },
				ignoresmoking = false,
				harvestatpercentage = true,
				harvestat = 100,
				harvestaftertime = false,
				timetoharvest = 2,
			},
			cycle5 = {
				planter1 = { planter = "None", field = "Dandelion Field" },
				planter2 = { planter = "None", field = "Dandelion Field" },
				planter3 = { planter = "None", field = "Dandelion Field" },
				ignoresmoking = false,
				harvestatpercentage = true,
				harvestat = 100,
				harvestaftertime = false,
				timetoharvest = 2,
			},
		},
		rewards = {
			enabled = false,
			smoothie = false,
			swirledwax = false,
			swirledwaxp = false,
			causticwax = false,
			causticwaxp = false,
		},
	},
	puffshrooms = {
		enabled = false,
		blacklistedfields = false,
		highlvlpriority = false,
		priorityfields = false,
		rarity = "Common",
		maintain = false,
		mintime = 30,
		min = 1,
		max = 15,
	},
	rbc = {
		enabled = false,
		preset = "Blue",
		buydrives = false,
		usedrives = false,
		goldcogmowers = true,
		trackmobs = false,
		precise = false,
		precisemin = 5,
		cogupgrades = true,
		upgradesenabled = false,
		upgrades = false,
		rerollupgrades = false,
		rerollupgmax = 2,
		rerollbees = false,
		rerollbeesmax = 2,
		materialsenabled = false,
		materials = false,
		stoproundend = false,
		disableroundend = false,
		maxround = 15,
		bestbluefield = false,
		bestredfield = false,
		bestwhitefield = false,
		goomethod = "Gumdrops",
		homepage = false,
		homepagemin = 1,
		highestcog = false,
		cogconvert = false,
		highestcogmax = 9,
		rerollquests = false,
		rerollmin = 10,
		buypass = false,
		passcooldown = 0,
		mask = false,
		maskround = 5,
		bluemask = "Diamond Mask",
		redmask = "Demon Mask",
		whitemask = "Gummy Mask",
		tool = false,
		toolround = 4,
		bluetool = "Tide Popper",
		redtool = "Dark Scythe",
		whitetool = "Gummyballer",
	},
	sprouts = {
		enabled = false,
		fieldsblacklist = false,
		rarity3 = false,
		plant = false,
		collect = true,
		plantday = false,
		plantnight = false,
		amount = false,
		left = 0,
	},
	hopping = {
		sprout = false,
		vicious = false,
		windy = false,
		sproutreport = true,
		viciousreport = true,
		windyreport = true,
	},
	themes = {
		selected = "Default",
	},
	stickbug = {
		enabled = false,
		circle = true,
		totem = true,
		loot = false,
		spawn = false,
		tickets = false,
		maintain = false,
	},
	look = { custom = false, r = 0, g = 0, b = 0, background = "", title = "" },
	toys = {
		enabled = false,
		interrupt = true,
		intwhitelist = false,
		conversions = 2,
		prog = false,
		progahead = false,
		progblender = true,
		maxCraftBatch = 0,
		farmCraftMaterials = false,
		progblendertickets = false,
		progamulet = false,
		progamuletreroll = false,
		progamuletrolls = 5,
		progamuletcount = 0,
		progpassive = false,
		route = false,
		hiddenstickers = false,
		hiddentreasures = false,
		autoscanrunes = false,
		autoactivaterune = false,
		autobramble = false,
		autosunflower = false,
		autobamboo = false,
		autojoinanomaly = false,
		meteor = false,
		honeystorm = false,
		wealthclock = false,
		sproutsummoner = false,
		windshrine = false,
		shrineitem = "",
		shrineamount = 1,
		farmwinds = false,
		windsblacklist = false,
		sawSync = false,
		sawDelay = 0,
		sawPrep = false,
		sawRepeat = false,
		materials = false,
		materials2 = false,
		stickerstacker = false,
		stackmethod = "Tickets",
		stackselect = false,
		discardstickers = false,
		discardselect = false,
		stickerprinter = false,
		printereggs = false,
		nectarcondenser = false,
		nectars = false,
	},
	webhook = {
		enabled = false,
		url = "",
		interval = 5,
		nectars = true,
		planters = true,
		balloon = false,
		drives = false,
		dappershop = false,
		items = false,
		console = false,
		stickers = false,
		beequips = false,
		questdone2 = false,
		disconnect = false,
		disconnectid = "",
		graph = false,
		graphurl = "",
		natro = false,
		dashboard = false,
		key = "",
	},
}

local cache = {}

local state = {
	rares = {},
	hooks = {},
	bluefields = {},
	redfields = {},
	whitefields = {},
	conversions = 0,
	honeyatstart = localPlayer.CoreStats.Honey.Value,
	beesmas = workspace.Toys:FindFirstChild("Beesmas Tree") ~= nil,
	tweenLocked = true,
	walkSpeedLocked = true,
	hoppingLocked = true,
	start = os.clock(),
}

local function getRootPart()
	return localPlayer.Character:WaitForChild("HumanoidRootPart")
end

local function getHumanoid()
	return localPlayer.Character:WaitForChild("Humanoid")
end

local threadCount = 0
local secureCall = nil
local remoteData = nil
local questData = nil
local questTasks = {}
local input = {}
local logger = {}
local monsterSpawners = {}
local gameApi = {}

for _, child in ipairs(workspace.MonsterSpawners:GetChildren()) do
	monsterSpawners[child.Name] = { MonsterType = child.MonsterType.Value, Position = child.Position, Name = child.Name }

	if not child:FindFirstChild("Attachment") then
		monsterSpawners[child.Name].timer = child.TimerAttachment.TimerGui.TimerLabel
	else
		monsterSpawners[child.Name].timer = child.Attachment.TimerGui.TimerLabel
	end
end

local gameGui = {
	RBChallenge = localPlayer.PlayerGui.ScreenGui.ChallengeInfo.RBChallengeInfo,
	ActivateButton = localPlayer.PlayerGui.ScreenGui.ActivateButton,
	MinigameLayer = localPlayer.PlayerGui.ScreenGui.MinigameLayer,
	Dialog = localPlayer.PlayerGui.ScreenGui.NPC,
}

local planterInfo = {
	["Paper Planter"] = 1,
	["Ticket Planter"] = 2,
	["Sticker Planter"] = 3,
	["Festive Planter"] = 4,
	["Plastic Planter"] = 2,
	["Candy Planter"] = 4,
	["Red Clay Planter"] = 6,
	["Blue Clay Planter"] = 6,
	["Tacky Planter"] = 8,
	["Pesticide Planter"] = 10,
	["Hydroponic Planter"] = 12,
	["Heat-Treated Planter"] = 12,
	["Petal Planter"] = 14,
	["The Planter Of Plenty"] = 16,
	comforting = { "Pine Tree Forest", "Bamboo Field", "Dandelion Field" },
	invigorating = { "Pepper Patch", "Mountain Top Field", "Cactus Field", "Clover Field" },
	refreshing = { "Coconut Field", "Strawberry Field", "Blue Flower Field" },
	satisfying = { "Pumpkin Patch", "Pineapple Patch", "Sunflower Field" },
	motivating = { "Rose Field", "Spider Field", "Stump Field", "Mushroom Field" },
	timers = {},
	planters = {
		["Plastic Planter"] = {
			GrowthFields = {},
			NectarTypes = { satisfying = 1, comforting = 1, invigorating = 1, refreshing = 1, motivating = 1 },
		},
		["Ticket Planter"] = {
			GrowthFields = {},
			NectarTypes = { satisfying = 2, comforting = 2, invigorating = 2, refreshing = 2, motivating = 2 },
		},
		["Sticker Planter"] = {
			GrowthFields = {},
			NectarTypes = { satisfying = 2, comforting = 2, invigorating = 2, refreshing = 2, motivating = 2 },
		},
		["Festive Planter"] = {
			GrowthFields = {},
			NectarTypes = { satisfying = 3, comforting = 3, invigorating = 3, refreshing = 3, motivating = 3 },
		},
		["Candy Planter"] = {
			GrowthFields = { ["Coconut Field"] = 1.25, ["Strawberry Field"] = 1.25, ["Pineapple Patch"] = 1.25 },
			NectarTypes = { motivating = 1.2 },
		},
		["Red Clay Planter"] = {
			GrowthFields = {
				["Pepper Patch"] = 1.25,
				["Rose Field"] = 1.25,
				["Strawberry Field"] = 1.25,
				["Mushroom Field"] = 1.25,
			},
			NectarTypes = { invigorating = 1.2, satisfying = 1.2 },
		},
		["Blue Clay Planter"] = {
			GrowthFields = {
				["Blue Flower Field"] = 1.25,
				["Pine Tree Forest"] = 1.25,
				["Stump Field"] = 1.25,
				["Bamboo Field"] = 1.25,
			},
			NectarTypes = { refreshing = 1.2, comforting = 1.2 },
		},
		["Tacky Planter"] = {
			GrowthFields = {
				["Sunflower Field"] = 1.25,
				["Mushroom Field"] = 1.25,
				["Dandelion Field"] = 1.25,
				["Clover Field"] = 1.25,
				["Blue Flower Field"] = 1.25,
			},
			NectarTypes = { satisfying = 1.25, comforting = 1.25 },
		},
		["Pesticide Planter"] = {
			GrowthFields = { ["Strawberry Field"] = 1.3, ["Spider Field"] = 1.3, ["Bamboo Field"] = 1.3 },
			NectarTypes = { motivating = 1.3, satisfying = 1.3 },
		},
		["Hydroponic Planter"] = {
			GrowthFields = {
				["Blue Flower Field"] = 1.5,
				["Pine Tree Forest"] = 1.5,
				["Stump Field"] = 1.5,
				["Bamboo Field"] = 1.5,
			},
			NectarTypes = { refreshing = 1.4, comforting = 1.4 },
		},
		["Heat-Treated Planter"] = {
			GrowthFields = {
				["Pepper Patch"] = 1.5,
				["Rose Field"] = 1.5,
				["Strawberry Field"] = 1.5,
				["Mushroom Field"] = 1.5,
			},
			NectarTypes = { invigorating = 1.4, motivating = 1.4 },
		},
		["Petal Planter"] = {
			GrowthFields = {
				["Sunflower Field"] = 1.5,
				["Dandelion Field"] = 1.5,
				["Spider Field"] = 1.5,
				["Pineapple Patch"] = 1.5,
				["Coconut Field"] = 1.5,
			},
			NectarTypes = { satisfying = 1.5, comforting = 1.5 },
		},
		["The Planter Of Plenty"] = {
			GrowthFields = {
				["Mountain Top Field"] = 1.5,
				["Coconut Field"] = 1.5,
				["Pepper Patch"] = 1.5,
				["Stump Field"] = 1.5,
			},
			NectarTypes = {
				satisfying = 1.5,
				comforting = 1.5,
				invigorating = 1.5,
				refreshing = 1.5,
				motivating = 1.5,
			},
		},
	},
	swirled = {
		["Plastic Planter"] = { field = "Coconut Field", cooldown = 2628000 },
		["Candy Planter"] = { field = "Cactus Field", cooldown = 3110400 },
		["Red Clay Planter"] = { field = "Sunflower Field", cooldown = 2628000 },
		["Blue Clay Planter"] = { field = "Spider Field", cooldown = 2628000 },
		["Tacky Planter"] = { field = "Pumpkin Patch", cooldown = 2628000 },
		["Pesticide Planter"] = { field = "Strawberry Field", cooldown = 3110400 },
		["Heat-Treated Planter"] = { field = "Blue Flower Field", cooldown = 3110400 },
		["Hydroponic Planter"] = { field = "Mushroom Field", cooldown = 3110400 },
		["Petal Planter"] = { field = "Strawberry Field", cooldown = 2628000 },
	},
	caustic = {
		["Plastic Planter"] = { field = "Rose Field", cooldown = 2628000 },
		["Candy Planter"] = { field = "Mountain Top Field", cooldown = 3110400 },
		["Red Clay Planter"] = { field = "Clover Field", cooldown = 2628000 },
		["Blue Clay Planter"] = { field = "Clover Field", cooldown = 2628000 },
		["Tacky Planter"] = { field = "Bamboo Field", cooldown = 2628000 },
		["Heat-Treated Planter"] = { field = "Coconut Field", cooldown = 3110400 },
		["Hydroponic Planter"] = { field = "Coconut Field", cooldown = 3110400 },
		["Petal Planter"] = { field = "Dandelion Field", cooldown = 2628000 },
	},
}

local discord = {
	emojis = {
		nectars = {
			Comforting = "<:Comforting:1281650571295719465>",
			Motivating = "<:Motivating:1281650572386107473>",
			Satisfying = "<:Satisfying:1281650573606781039>",
			Refreshing = "<:Refreshing:1281650568460242985>",
			Invigorating = "<:Invigorating:1281650569735442462>",
		},
		planters = {
			["Paper Planter"] = "<:Paper:1304867679072555012>",
			["Ticket Planter"] = "<:Ticket:1277726200524963996>",
			["Sticker Planter"] = "<:Sticker:1277726199069540353>",
			["Festive Planter"] = "<:Festive:1301689282469171272>",
			["Plastic Planter"] = "<:Plastic:1276233244626522176>",
			["Candy Planter"] = "<:Candy:1276233242848133203>",
			["Red Clay Planter"] = "<:RedClay:1276233241229131927>",
			["Blue Clay Planter"] = "<:BlueClay:1276233239769387090>",
			["Tacky Planter"] = "<:Tacky:1276233237815103518>",
			["Pesticide Planter"] = "<:Pesticide:1276233235676008500>",
			["Petal Planter"] = "<:Petal:1276233230927794216>",
			["Heat-Treated Planter"] = "<:HeatTreated:1276233234224517282>",
			["Hydroponic Planter"] = "<:Hydroponic:1276233232794255463>",
			["The Planter Of Plenty"] = "<:ThePlanterOfPlenty:1276233229178896386>",
		},
		fields = {
			["Bamboo Field"] = "<:Bamboo:1291117918691528704>",
			["Blue Flower Field"] = "<:BlueFlower:1291117953722486835>",
			["Cactus Field"] = "<:Cactus:1291117876631175221>",
			["Clover Field"] = "<:Clover:1291117828887285902>",
			["Coconut Field"] = "<:Coconut:1291117831596806296>",
			["Dandelion Field"] = "<:Dandelion:1291117956574478336>",
			["Mountain Top Field"] = "<:MountainTop:1291117830389108768>",
			["Mushroom Field"] = "<:Mushroom:1291117955387494400>",
			["Pepper Patch"] = "<:PepperPatch:1291117871178715318>",
			["Pine Tree Forest"] = "<:PineTreeForest:1291117872419962981>",
			["Pineapple Patch"] = "<:Pineapple:1291117915721957437>",
			["Pumpkin Patch"] = "<:PumpkinPatch:1291117875117031467>",
			["Rose Field"] = "<:Rose:1291117873724522546>",
			["Spider Field"] = "<:Spider:1291117919920722083>",
			["Strawberry Field"] = "<:Strawberry:1291117952434966580>",
			["Stump Field"] = "<:Stump:1291117917261266985>",
			["Sunflower Field"] = "<:Sunflower:1291117957660807300>",
		},
		drives = {
			"<:RedDrive:1324186975573508126>",
			"<:WhiteDrive:1324187006598905876>",
			"<:BlueDrive:1324186900382351421>",
			"<:GlitchedDrive:1324186946313912381>",
		},
		bq = {
			["Autumn Sunhat"] = "<:AutumnSunhat:1348657007359561768>",
			Bandage = "<:Bandage:1348657008995471523>",
			["Bang Snap"] = "<:BangSnap:1348657010756816966>",
			["Bead Lizard"] = "<:BeadLizard:1348657012212502528>",
			Beret = "<:Beret:1348657013613396048>",
			["Bottle Cap"] = "<:BottleCap:1348657048434249818>",
			["Camo Bandana"] = "<:CamoBandana:1348657049910906920>",
			["Camphor Lip Balm"] = "<:CamphorLipBalm:1348657051542224916>",
			["Candy Ring"] = "<:CandyRing:1348657052917960756>",
			["Charm Bracelet"] = "<:CharmBracelet:1348657054402875523>",
			["Demon Talisman"] = "<:DemonTalisman:1348657121482248282>",
			Kazoo = "<:Kazoo:1348657122895859734>",
			Paperclip = "<:Paperclip:1348657124795875388>",
			["Pink Eraser"] = "<:PinkEraser:1348657127152943195>",
			["Rose Headband"] = "<:RoseHeadband:1348657128839188511>",
			["Smiley Sticker"] = "<:SmileySticker:1348657156324593728>",
			Sweatband = "<:Sweatband:1349055477534691420>",
			Thimble = "<:Thimble:1348657158639583352>",
			Thumbtack = "<:Thumbtack:1348657159835222037>",
			Whistle = "<:Whistle:1348657161697497200>",
		},
	},
	default_graph = {
		honey_values = {},
		backpack_values = {},
		static_buff_values = {},
		status_changes = {},
		honey_12h = {},
		field = {},
		gatherTime = 0,
		convertTime = 0,
		otherTime = 0,
		hourGatherTime = 0,
		hourConvertTime = 0,
		hourOtherTime = 0,
		buff_values = {
			haste = {},
			melody = {},
			redboost = {},
			blueboost = {},
			whiteboost = {},
			focus = {},
			bombcombo = {},
			balloonaura = {},
			jbshare = {},
			babylove = {},
			inspire = {},
			bear = {},
			pollenmark = {},
			honeymark = {},
			festivemark = {},
			popstar = {},
			scorchingstar = {},
			gummystar = {},
			guiding = {},
			reindeerfetch = {},
		},
		buff_values2 = {
			balloonpollen = {},
			fieldcorruption = {},
			flameheat = {},
			precision = {},
			precisemark = {},
		},
	},
	stats = {
		["Total Boss Kills"] = 0,
		["Total Bug Kills"] = 0,
		["Total Vicious Kills"] = 0,
		["Total Windy Kills"] = 0,
		["Total Planters"] = 0,
		["Total Sprouts"] = 0,
		["Collected Tickets"] = 0,
		["Quests Done"] = 0,
		Disconnects = 0,
	},
}

local toyUse = { time = {} }
local inventory = { time = {} }

local locations = {
	blender = {
		RedExtract = true,
		BlueExtract = true,
		Enzymes = true,
		Oil = true,
		Glue = true,
		TropicalDrink = true,
		Gumdrops = true,
		MoonCharm = true,
		Glitter = true,
		StarJelly = true,
		PurplePotion = true,
		SoftWax = true,
		HardWax = true,
		SwirledWax = true,
		CausticWax = true,
		FieldDice = true,
		SmoothDice = true,
		LoadedDice = true,
		SuperSmoothie = true,
		Turpentine = true,
	},
	["Petal Shop"] = Vector3.new(-500, 50, 450),
	EventShop = Vector3.new(-230, 16, 400),
	BasicEggShop = Vector3.new(-140, 2, 240),
	TreatShop = Vector3.new(-228.2, 5, 89.4),
	BasicShop = Vector3.new(77, 5, 293),
	ProShop = Vector3.new(165, 69, -155),
	BlueHQ = Vector3.new(282, 5, 83),
	RedHQ = Vector3.new(-325, 21, 197),
	Mountaintop = Vector3.new(-19, 177, -160),
	CoconutShop = Vector3.new(-140, 72, 500),
	LavaShop = Vector3.new(298, 26, 272),
	DiamondMaskShop = Vector3.new(-337, 132, -390),
	GummyBearShop = Vector3.new(273, 25270, -785),
	DapperPlanterShop = Vector3.new(540, 139, -325),
	BadgeBearersGuild = Vector3.new(-390, 69, -25),
	Ace = Vector3.new(-487, 70, 1),
}

httprequest = function(requestOptions, v25)
	local ok, result = pcall(http_request, requestOptions)

	if not ok or not (not result.Success or not (result.StatusCode == 200 or result.StatusCode == 204)) then
		if ok then
			return result.Body
		end
		task.wait()
		logger.warn(result)
	elseif not result.Headers or not result.Headers["Content-Type"] or not string.find(result.Headers["Content-Type"], "text/html") then
		logger.warn(v25, result.StatusCode, "-", result.Body or result.StatusMessage)
	else
		logger.warn(v25, result.StatusCode)
	end
end

local function stopMovement()
	local humanoid = getHumanoid()

	-- Always drop the per-frame noclip connection and the gyro, even when the character is dead.
	-- Before, a death mid-tween left the connection running every frame forever (memory + lag).
	if state.tweennoclip then
		state.tweennoclip:Disconnect()
		state.tweennoclip = nil
	end

	if state.gyro and (humanoid.Health == 0 or not state.gyro.Parent) then
		pcall(function()
			state.gyro:Destroy()
		end)
		state.gyro = nil
	end

	if humanoid.health ~= 0 then
		local rootPart = getRootPart()
		humanoid:MoveTo(rootPart.Position)

		if cfg.vars.movement ~= "Tween" then
			state.break1 = true
		else
			for _, child in ipairs(rootPart:GetChildren()) do
				if child.ClassName == "AlignPosition" or child.ClassName == "AlignOrientation" then
					child:Destroy()
				end
			end

			if state.tweennoclip then
				state.tweennoclip:Disconnect()
				state.tweennoclip = nil
			end

			humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		end

		if state.gyro then
			state.gyro:Destroy()
			state.gyro = nil
		end
	end
end

-- Weak values: finished threads (every secureCall, every token/bubble/flame timer) used to stay in this
-- list forever and were the main memory leak. Running/scheduled threads are still held by the engine.
local threads = { list = setmetatable({}, { __mode = "v" }) }
local connections = { list = {} }

gameApi.SetupSecureCall = function()
	if not secureCall then
		secureCall = newcclosure(function(n, ...)
			local Z, p
			local q
			threadCount += 1
			local callId = threadCount

			threads.list[callId] = task.spawn(function(...)
				setthreadidentity(5)

				Z, p = pcall(function(...)
					return table.pack(n(...))
				end, ...)

				q = true
			end, ...)

			while not q do
				task.wait()
			end

			threads.list[callId] = nil

			if not Z then
				error(p)
			end

			return table.unpack(p)
		end)
	end
end

gameApi.Setup = function(api)
	api.Events = ReplicatedStorage.Events
	api.Badges = require(ReplicatedStorage.Badges)
	api.ItemPackages = require(ReplicatedStorage.ItemPackages)
	api.ClientStatCache = require(ReplicatedStorage.ClientStatCache)
	api.CyclingShopTools = require(ReplicatedStorage.ShopTools.CyclingShopTools)
	api.StickerStack = require(ReplicatedStorage.StickerStack)
	api.Quests = require(ReplicatedStorage.Quests)
	api.BuffTile = require(ReplicatedStorage.Gui.TileDisplay.BuffTile).GetBuffTile
	api.MemoryMatch = require(ReplicatedStorage.Gui.MemoryMatch).RegisterTileSelected
	api.LocalCollect = require(ReplicatedStorage.Collectors.LocalCollect).Run
	api.LocalPlanters = require(ReplicatedStorage.LocalPlanters).CheckForNearbyHarvestablePlanters
	api.MemoryMatchManager = require(ReplicatedStorage.MemoryMatchManager).SetActiveGame
	api.ClientMonsterTools = require(ReplicatedStorage.ClientMonsterTools).GetSpawnerCooldown
	api.RoboBearGuiClose = require(ReplicatedStorage.Gui.RoboBearGui).ClosePromptBox
	api.GateManager = require(ReplicatedStorage.GateManager).UpdateGateColors
	api.Blender = require(ReplicatedStorage.BlenderRecipes).Get
	api.EggTypes = require(ReplicatedStorage.EggTypes).GetTypes
	api.StatReqs = require(ReplicatedStorage.StatReqs).Check
	api.BeeMutations = require(ReplicatedStorage.BeeStats.BeeMutations)
	api.Amulets = require(game.ReplicatedStorage.Amulets).ModsDescription
	api.StatModifiers = require(ReplicatedStorage.StatModifiers).Description
	api.BeeStatMods = require(ReplicatedStorage.BeeStats.BeeStatMods).GetType
	api.WaxTypes = require(game.ReplicatedStorage.WaxTypes).ByID
	api.StatTools = require(ReplicatedStorage.StatTools)
	local activatables = ReplicatedStorage.Activatables
	api.Hives = require(activatables.Hives).ButtonEffect
	api.NPCs = require(activatables.NPCs).ButtonEffect
	api.Shops = require(activatables.Shops).ButtonEffect
	api.Toys = require(activatables.Toys).ButtonEffect
	api.ToysText = require(activatables.Toys).ButtonText
	secureCall(api.LocalCollect)

	if type(debug.getupvalue(api.LocalPlanters, 1)) ~= "table" then
		error("debug.getupvalue failed")
	end

	if not getconnections(gameGui.Dialog.ButtonOverlay.MouseButton1Click)[1].Function then
		error("getconnections failed")
	end
end

gameApi.Cache = function(api, ...)
	return secureCall(api.ClientStatCache.Get, nil, ...)
end

gameApi.CacheUpdate = function(api, ...)
	return secureCall(api.ClientStatCache.Update, nil, ...)
end

gameApi.CacheSet = function(api, ...)
	return secureCall(api.ClientStatCache.Set, nil, ...)
end

gameApi.Event = function(api, eventName, ...)
	local remote = api.Events[eventName]
	if not remote:IsA("RemoteEvent") then
		return remote:InvokeServer(...)
	end
	return remote:FireServer(...)
end

gameApi.CanBuy = function(api, item, costs, v29)
	if not costs then
		costs = secureCall(api.ItemPackages.GetCost, v29, item)
		if not costs then
			return false
		end
	end

	local ipairs_ = ipairs
	local costList = not costs[1] and { costs } or costs

	for _, cost in ipairs_(costList) do
		if not (cost.Category ~= "Honey" or not (localPlayer.CoreStats.Honey.Value < cost.Amount)) then
			return false
		end

		if cost.Category == "Honey" then
			continue
		end

		if not secureCall(api.ItemPackages.PlayerHas, cost, item) then
			return false
		end
	end

	return true
end

local mergeTable

mergeTable = function(target, source)
	for k, value in pairs(target) do
		if type(value) ~= "table" or type(source[k]) ~= "table" then
			if source[k] ~= nil then
				target[k] = source[k]
			end
		elseif next(source[k]) ~= nil then
			mergeTable(value, source[k])
		end
	end
end

local function saveConfig(cacheOnly)
	if not cacheOnly then
		writefile("atlas/" .. state.config .. ".json", HttpService:JSONEncode(cfg))
	else
		writefile("atlascache-" .. localPlayer.Name .. ".json", HttpService:JSONEncode(cache))
	end
end

local function waitForLanding()
	local now = os.clock()
	local root = getRootPart()
	local lastPos = root and root.Position or nil
	local stillSince = nil

	while true do
		local hum = getHumanoid()
		if not hum or hum.Health == 0 then
			break
		end
		local st = hum:GetState()
		local hasPara = localPlayer.Character and (localPlayer.Character:FindFirstChild("Glider") or localPlayer.Character:FindFirstChild("Parachute")) ~= nil
		local inAirState = hum.Jump
			or st == Enum.HumanoidStateType.Freefall
			or st == Enum.HumanoidStateType.Landed
			or hasPara

		if not inAirState then
			break
		end
		if os.clock() - now >= 4 then
			break
		end

		-- Anti-ledge-freeze: if wedged motionless on a roof lip/edge in Freefall pose, don't freeze for 4s
		root = getRootPart()
		if root and lastPos and not hasPara then
			local moved = (root.Position - lastPos).Magnitude
			local spd = root.AssemblyLinearVelocity.Magnitude
			if moved < 0.25 and spd < 1.8 then
				stillSince = stillSince or os.clock()
				if os.clock() - stillSince >= 0.45 then
					hum.Jump = true
					break
				end
			else
				lastPos = root.Position
				stillSince = nil
			end
		end

		RunService.Heartbeat:Wait()
	end
end

-- Humanoid.Jump = true never fires UserInputService.JumpRequest; calling connection:Disable()
-- permanently detaches PlayerScripts.Controls on Android executors (breaking both manual & auto Glider).
local function disableJumpRequests()
	local hum = getHumanoid()
	if hum and hum.Health > 0 then
		hum.Jump = true
	end
end

local function distanceTo(target, flat)
	local position = getRootPart().Position
	local vector = flat

	if vector then
		local z = target.Z
		vector = Vector3.new(target.X, getRootPart().Position.Y, z)
	end

	return (position - (vector or target)).magnitude
end

local function findMatch(list, text, byKey)
	if not byKey then
		for _, item in ipairs(list) do
			if not string.find(text, item, 1, true) then
				continue
			end
			return item
		end
	else
		for k in pairs(list) do
			if not string.find(text, k, 1, true) then
				continue
			end
			return k
		end
	end
end

local function formatNumber(number)
	local rounded = math.round(number)
	if rounded == 0 then
		return "0"
	end
	local negative = rounded < 0
	local absolute = math.abs(rounded)
	if absolute < 1000 then
		return tostring(absolute)
	end
	local suffixes = { "k", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "O", "N" }
	local suffixIndex = 0
	local formatted = ""

	while absolute > 999 do
		suffixIndex += 1
		absolute /= 1000
		formatted = math.floor(absolute * 100) / 100 .. (suffixes[suffixIndex] or "?")
	end

	return negative and "-" .. formatted or formatted
end

local function formatTime(seconds)
	return string.format("%02i:%02i:%02i", math.floor(seconds / 60 / 60), math.floor(seconds / 60 % 60), math.floor(seconds % 60))
end

local deepCopy

deepCopy = function(source)
	local copy = {}

	for k, value in pairs(source) do
		if type(value) ~= "table" then
			copy[k] = value
		else
			copy[k] = deepCopy(value)
		end
	end

	return copy
end

local function isPlanterItemConflict(planterName, fieldName, itemName)
	if (itemName ~= "Gumdrops" or not (planterName == "The Planter Of Plenty" or planterName == "Candy Planter" or fieldName == "Stump Field")) and (itemName ~= "Blueberry" or not (fieldName == "Blue Flower Field" or fieldName == "Bamboo Field" or fieldName == "Stump Field" or fieldName == "Pine Tree Forest")) and (itemName ~= "Strawberry" or not (fieldName == "Mushroom Field" or fieldName == "Strawberry Field" or fieldName == "Rose Field" or fieldName == "Pepper Patch")) and (itemName ~= "Pineapple" or fieldName ~= "Pineapple Patch") and (itemName ~= "SunflowerSeed" or not (planterName == "Tacky Planter" or fieldName == "Sunflower Field")) and (itemName ~= "Honeysuckle" or not (planterName == "Blue Clay Planter" or fieldName == "Sunflower Field" or fieldName == "Blue Flower Field" or fieldName == "Rose Field")) and (itemName ~= "Stinger" or (planterName ~= "Heat-Treated Planter" or fieldName ~= "Cactus Field") and not (fieldName == "Cactus Field" or fieldName == "Rose Field")) and (itemName ~= "Whirligig" or fieldName ~= "Pine Tree Forest") and (itemName ~= "Micro-Converter" or not (planterName == "The Planter Of Plenty" or not (planterName ~= "Blue Clay Planter" or fieldName ~= "Spider Field"))) and (itemName ~= "JellyBeans" or not (planterName == "The Planter Of Plenty" or planterName == "Petal Planter" or planterName == "Candy Planter")) and (itemName ~= "BlueExtract" or planterName ~= "Hydroponic Planter") and (itemName ~= "RedExtract" or not (planterName == "Heat-Treated Planter" or planterName == "Red Clay Planter")) and (itemName ~= "Glue" or planterName ~= "Candy Planter" or fieldName ~= "Stump Field") and (itemName ~= "Oil" or not (planterName == "Hydroponic Planter" or fieldName == "Sunflower Field")) and (itemName ~= "Enzymes" or not (planterName == "Heat-Treated Planter" or fieldName == "Pineapple Patch")) and (itemName ~= "Neonberry" or not (planterName == "The Planter Of Plenty" or planterName == "Pesticide Planter")) then
		return
	end
	return true
end

local serializeTable

serializeTable = function(value, depth)
	local currentDepth = depth or 0
	local indent = string.rep("\t", currentDepth + 1)
	if type(value) ~= "table" or not (currentDepth < 5) then
		return
	end
	local lines = { "{" }

	for k, entry in pairs(value) do
		table.insert(lines, indent .. k .. " = " .. (type(entry) == "table" and (serializeTable(entry, currentDepth + 1) or "") or type(entry) == "string" and "\"" .. string.gsub(entry, "\n", "\\n") .. "\"" or tostring(entry)))
	end

	table.insert(lines, string.sub(indent, 2) .. "}")
	return table.concat(lines, "\n")
end

threads.Add = function(manager, threadId, callback)
	local thread = task.spawn(callback)

	if thread then
		manager.list[threadId] = thread
	end
end

threads.Get = function(manager, threadId)
	local thread = manager.list[threadId]

	if thread and coroutine.status(thread) == "dead" then
		manager.list[threadId] = nil
		return nil
	end

	return thread
end

threads.Cancel = function(manager, threadId)
	local thread = manager.list[threadId]

	if thread then
		pcall(function()
			task.cancel(thread)
		end)

		manager.list[threadId] = nil
	end
end

threads.CancelAll = function(manager)
	for k, thread in pairs(manager.list) do
		pcall(function()
			task.cancel(thread)
		end)

		manager.list[k] = nil
	end
end

connections.Add = function(manager, connectionId, connection)
	manager.list[connectionId] = connection
end

connections.Get = function(manager, connectionId)
	return manager.list[connectionId]
end

connections.Cancel = function(manager, connectionId)
	local connection = manager.list[connectionId]

	if connection then
		pcall(function()
			connection:Disconnect()
		end)

		manager.list[connectionId] = nil
	end
end

connections.CancelAll = function(manager)
	for k, connection in pairs(connections.list) do
		pcall(function()
			connection:Disconnect()
		end)

		manager.list[k] = nil
	end
end

local ui = {}
local uiParts = {}

if _G.atlas then
	local previous = _G.atlas
	previous:Destroy()
	local deadline = os.clock() + 3
	while _G.atlas == previous and os.clock() < deadline do
		RunService.Heartbeat:Wait()
	end
end

local ScreenGui = Instance.new("ScreenGui")
boot.gui = ScreenGui
-- Install teardown before creating UI or subscribing to long-lived services.
function boot.dispose()
	if boot.disposed then return end
	boot.disposed = true
	if boot.stopHud then pcall(boot.stopHud) end
	connections:CancelAll()
	threads:CancelAll()
	if boot.onStop then pcall(boot.onStop) end
	for _, part in pairs(uiParts) do pcall(function() part:Destroy() end) end
	if _G.atlas == ScreenGui then _G.atlas = nil end
end
ScreenGui.Destroying:Connect(boot.dispose)
local mobileToggleButton, controls, currentField, position, currentFieldName, vector, availableFields, setField, getFieldAt, isPathClear
local randomFieldPosition, updateAvailableFields, tracked, watchBalloons, watchClouds, watchDupedTokens, watchStations, watchAlerts, watchFlames, watchFlowers
local watchBlooms, watchNpcBees, watchRbcMobs, findMeteor, tokenSys

-- Appearance (Config > Appearance): read the saved UI color, background and title from the config
-- that's about to load, so the window is built with them. uiLook.apply() updates them live.
local uiLook = { folders = {} }

do
	local ok, saved = pcall(function()
		local configFile = "atlas/Preset 1.json"

		if isfile("atlas-" .. localPlayer.Name .. ".json") then
			configFile = "atlas/" .. readfile("atlas-" .. localPlayer.Name .. ".json")
		end

		if isfile(configFile) then
			return HttpService:JSONDecode(readfile(configFile))
		end
	end)

	local look = ok and type(saved) == "table" and type(saved.look) == "table" and saved.look or {}

	if look.custom and tonumber(look.r) and tonumber(look.g) and tonumber(look.b) then
		_G.uicolor = Color3.fromRGB(look.r, look.g, look.b)
		_G.atlaslookcolor = true
	elseif _G.atlaslookcolor then
		_G.uicolor = nil
		_G.atlaslookcolor = nil
	end

	if type(look.background) == "string" and look.background ~= "" then
		_G.background = tonumber(look.background) and "rbxassetid://" .. look.background or look.background
		_G.atlaslookbackground = true
	elseif _G.atlaslookbackground then
		_G.background = nil
		_G.atlaslookbackground = nil
	end

	if type(look.title) == "string" and look.title ~= "" then
		uiLook.title = look.title
	end
end

do
	ScreenGui.ScreenInsets = Enum.ScreenInsets.None
	ScreenGui.Parent = gethui and gethui() or getService("CoreGui")
	_G.atlas = ScreenGui
	local visible = true
	local fieldClones = {}
	local vector2 = Vector2.new(450, 280)
	local vector22 = Vector2.new(450, 280)
	local vector23 = Vector2.new(450, 280)
	local vector24 = Vector2.new(450, 280)
	local color_ = Color3.fromRGB(21, 22, 23)
	local color_2 = Color3.fromRGB(30, 30, 30)
	local color_3 = Color3.fromRGB(42, 42, 42)
	local color_4 = Color3.fromRGB(52, 53, 56)
	local color_5 = Color3.fromRGB(65, 67, 71)
	local ImageLabel = Instance.new("ImageLabel")
	ImageLabel.Name = "Window"
	ImageLabel.Active = true
	ImageLabel.BackgroundColor3 = color_
	ImageLabel.BorderSizePixel = 0
	ImageLabel.ClipsDescendants = true
	ImageLabel.Position = UDim2.new(0, 5, 0, 100)
	ImageLabel.Size = UDim2.new(0, vector22.X, 0, vector22.Y)
	ImageLabel.Parent = ScreenGui
	mobileToggleButton = ImageLabel

	local fieldImages = {
		["Dandelion Field"] = "rbxassetid://2908769047",
		["Sunflower Field"] = "rbxassetid://2908769405",
		["Mushroom Field"] = "rbxassetid://2908769124",
		["Clover Field"] = "rbxassetid://2908768973",
		["Blue Flower Field"] = "rbxassetid://2908768899",
		["Bamboo Field"] = "rbxassetid://2908768829",
		["Spider Field"] = "rbxassetid://2908769301",
		["Strawberry Field"] = "rbxassetid://2908769330",
		["Pineapple Patch"] = "rbxassetid://2908769153",
		["Stump Field"] = "rbxassetid://2908769372",
		["Cactus Field"] = "rbxassetid://2908768937",
		["Pumpkin Patch"] = "rbxassetid://2908769220",
		["Pine Tree Forest"] = "rbxassetid://2908769190",
		["Rose Field"] = "rbxassetid://2908818982",
		["Mountain Top Field"] = "rbxassetid://2908769086",
		["Coconut Field"] = "rbxassetid://2908769010",
		["Pepper Patch"] = "http://www.roblox.com/asset/?id=3835712489",
		None = "rbxassetid://10747384394",
	}

	local planterImages = {
		["Paper Planter"] = "rbxassetid://8310368347",
		["Ticket Planter"] = "rbxassetid://8346910600",
		["Sticker Planter"] = "rbxassetid://15742519363",
		["Festive Planter"] = "rbxassetid://8310370747",
		["Plastic Planter"] = "rbxassetid://8284642158",
		["Candy Planter"] = "rbxassetid://8284643507",
		["Red Clay Planter"] = "rbxassetid://8284644329",
		["Blue Clay Planter"] = "rbxassetid://8284645953",
		["Tacky Planter"] = "rbxassetid://8284648621",
		["Pesticide Planter"] = "rbxassetid://8284650236",
		["Petal Planter"] = "rbxassetid://8284657454",
		["Heat-Treated Planter"] = "rbxassetid://8284652694",
		["Hydroponic Planter"] = "rbxassetid://8284655951",
		["The Planter Of Plenty"] = "rbxassetid://8310373847",
		None = "rbxassetid://10747384394",
	}

	local activeTabFrame = nil
	local activeTabFrame2 = nil
	local activeTabButton = nil
	local dragState = nil

	connections:Add("drag", UserInputService.InputChanged:Connect(function(n)
		if dragState and (n.UserInputType == Enum.UserInputType.MouseMovement or n.UserInputType == Enum.UserInputType.Touch) then
			for P, Z in pairs(dragState) do
				if Z == "resize" or Z == "resize2" then
					local l = n.Position.X - P.AbsolutePosition.X
					local o = n.Position.Y - P.AbsolutePosition.Y
					local p = Z == "resize" and vector2 or vector23

					if l >= p.X and o >= p.Y then
						P.Size = UDim2.new(0, l, 0, o)

						if Z == "resize" then
							vector22 = Vector2.new(l, o)
						else
							vector24 = Vector2.new(l, o)
						end
					elseif l >= p.X then
						P.Size = UDim2.new(0, l, 0, p.Y)

						if Z == "resize" then
							vector22 = Vector2.new(l, p.Y)
						else
							vector24 = Vector2.new(l, p.Y)
						end
					elseif o >= p.Y then
						P.Size = UDim2.new(0, p.X, 0, o)

						if Z == "resize" then
							vector22 = Vector2.new(p.X, o)
						else
							vector24 = Vector2.new(p.X, o)
						end
					else
						P.Size = UDim2.new(0, p.X, 0, p.Y)

						if Z == "resize" then
							vector22 = Vector2.new(p.X, p.Y)
						else
							vector24 = Vector2.new(p.X, p.Y)
						end
					end
				elseif Z == "slider" then
					P(n)
				else
					local O = Z[2]
					local l = n.Position - Z[1]
					P.Position = UDim2.new(O.X.Scale, O.X.Offset + l.X, O.Y.Scale, O.Y.Offset + l.Y)
				end
			end
		end
	end))

	connections:Add("stopdrag", UserInputService.InputEnded:Connect(function(n)
		if n.UserInputType == Enum.UserInputType.MouseButton1 or n.UserInputType == Enum.UserInputType.Touch then
			dragState = nil
		end
	end))

	uiLook.defaultTitle = _G.title and string.find(string.lower(_G.title), "atlas") and not string.find(string.lower(_G.title), "pre") and not string.find(string.lower(_G.title), "paid") and _G.title or "Nahrello's Atlas (UNBLACKLISTED ADDITION)"
	local title = uiLook.title or uiLook.defaultTitle
	local uicolor = _G.uicolor and _G.uicolor or Color3.fromRGB(0, 0, 0)
	local isDesktop = ScreenGui.AbsoluteSize.X >= 850 and ScreenGui.AbsoluteSize.Y >= 500

	if _G.background then
		ImageLabel.Image = _G.background
	end

	isDesktop = _G.desktop or isDesktop
	local Frame = Instance.new("Frame")
	Frame.Name = "Bar"
	Frame.BackgroundColor3 = uicolor
	Frame.BorderSizePixel = 0
	Frame.Size = UDim2.new(1, 0, 0, 25)
	uiParts.bar = Frame
	local UICorner = Instance.new("UICorner")
	UICorner.CornerRadius = UDim.new(0, 5)
	UICorner.Parent = Frame
	local TextLabel = Instance.new("TextLabel")
	TextLabel.Name = "Title"
	TextLabel.BackgroundTransparency = 1
	TextLabel.Font = Enum.Font.GothamBold
	TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	TextLabel.TextSize = 14
	TextLabel.TextXAlignment = Enum.TextXAlignment.Left
	TextLabel.Position = UDim2.new(0, 10, 0, 0)
	TextLabel.Size = UDim2.new(0.5, -10, 0, 25)
	TextLabel.Parent = Frame
	local ImageButton = Instance.new("ImageButton")
	ImageButton.Name = "Indicator"
	ImageButton.BackgroundTransparency = 1
	ImageButton.Image = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4731371541"
	ImageButton.Position = UDim2.new(1, -25, 0, 2.5)
	ImageButton.Rotation = 90
	ImageButton.Size = UDim2.new(0, 20, 0, 20)
	ImageButton.Parent = Frame
	local Frame2 = Instance.new("Frame")
	Frame2.BackgroundColor3 = uicolor
	Frame2.BorderSizePixel = 0
	Frame2.Position = UDim2.new(0, 0, 0.85, 0)
	Frame2.Size = UDim2.new(1, 0, 0, 4)
	Frame2.Parent = Frame
	local TextButton = Instance.new("TextButton")
	TextButton.AutoButtonColor = false
	TextButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	TextButton.BackgroundTransparency = 0.96
	TextButton.Font = Enum.Font.GothamBold
	TextButton.TextColor3 = Color3.fromRGB(237, 237, 237)
	TextButton.TextSize = 11.5
	TextButton.TextXAlignment = Enum.TextXAlignment.Left
	TextButton.Size = UDim2.new(1, 0, 0, 23)
	uiParts.tabbutton = TextButton
	local UICorner2 = Instance.new("UICorner")
	UICorner2.CornerRadius = UDim.new(0, 4)
	UICorner2.Parent = TextButton
	local ImageLabel2 = Instance.new("ImageLabel")
	ImageLabel2.Name = "TabIcon"
	ImageLabel2.BackgroundTransparency = 1
	ImageLabel2.Position = UDim2.new(0, 5, 0, 5)
	ImageLabel2.Size = UDim2.new(0, 12, 0, 12)
	ImageLabel2.Parent = TextButton
	local Frame3 = Instance.new("Frame")
	Frame3.BackgroundTransparency = 1
	Frame3.BorderSizePixel = 0
	Frame3.Size = UDim2.new(1, -5, 1, 0)
	uiParts.tab = Frame3
	local UIListLayout = Instance.new("UIListLayout")
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Padding = UDim.new(0, 5)
	UIListLayout.Parent = Frame3
	local Frame4 = Instance.new("Frame")
	Frame4.Name = "Folder"
	Frame4.BackgroundTransparency = 1
	Frame4.BorderSizePixel = 0
	Frame4.Size = UDim2.new(1, 0, 0, 23)
	uiParts.folder = Frame4
	local TextButton2 = Instance.new("TextButton")
	TextButton2.AutoButtonColor = false
	TextButton2.BackgroundColor3 = color_3
	TextButton2.BorderSizePixel = 0
	TextButton2.Font = Enum.Font.GothamBold
	TextButton2.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
	TextButton2.TextSize = 13
	TextButton2.TextXAlignment = Enum.TextXAlignment.Left
	TextButton2.Size = UDim2.new(1, 0, 0, 23)
	TextButton2.Parent = Frame4
	local UICorner3 = Instance.new("UICorner")
	UICorner3.Name = "UICorner"
	UICorner3.CornerRadius = UDim.new(0, 4)
	UICorner3.Parent = TextButton2
	local ImageLabel3 = Instance.new("ImageLabel")
	ImageLabel3.Name = "Indicator"
	ImageLabel3.BackgroundTransparency = 1
	ImageLabel3.Image = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4731371541"
	ImageLabel3.Position = UDim2.new(1, -25, 0, 1)
	ImageLabel3.Rotation = 180
	ImageLabel3.Size = UDim2.new(0, 20, 0, 20)
	ImageLabel3.Parent = TextButton2
	local Frame5 = Instance.new("Frame")
	Frame5.Name = "Box"
	Frame5.BackgroundTransparency = 1
	Frame5.BorderSizePixel = 0
	Frame5.ClipsDescendants = true
	Frame5.Position = UDim2.new(0, 0, 0, 21)
	Frame5.Size = UDim2.new(1, 0, 1, -21)
	Frame5.Parent = Frame4
	local UICorner4 = Instance.new("UICorner")
	UICorner4.Name = "UICorner"
	UICorner4.CornerRadius = UDim.new(0, 4)
	UICorner4.Parent = Frame5
	local UIListLayout2 = Instance.new("UIListLayout")
	UIListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout2.Padding = UDim.new(0, 4)
	UIListLayout2.Parent = Frame5
	local UIPadding = Instance.new("UIPadding")
	UIPadding.Name = "UIPadding"
	UIPadding.PaddingTop = UDim.new(0, 12)
	UIPadding.PaddingLeft = UDim.new(0, 10)
	UIPadding.Parent = Frame5
	local Frame6 = Instance.new("Frame")
	Frame6.Name = "Frame"
	Frame6.BackgroundColor3 = color_3
	Frame6.BorderSizePixel = 0
	Frame6.Position = UDim2.new(0, 0, 0, 18)
	Frame6.Size = UDim2.new(1, 0, 0, 5)
	Frame6.Parent = Frame4
	Frame6.Visible = false
	local Frame7 = Instance.new("Frame")
	Frame7.Name = "HorizontalAlignment"
	Frame7.BackgroundTransparency = 1
	Frame7.BorderSizePixel = 0
	Frame7.Size = UDim2.new(1, 0, 0, 20)
	uiParts.ha = Frame7

	do
		local TextButton3 = Instance.new("TextButton")
		TextButton3.Name = "Button"
		TextButton3.AutoButtonColor = false
		TextButton3.BackgroundColor3 = uicolor
		TextButton3.BorderSizePixel = 0
		TextButton3.ClipsDescendants = true
		TextButton3.Font = Enum.Font.GothamBold
		TextButton3.TextColor3 = Color3.new(1, 1, 1)
		TextButton3.TextSize = 13
		TextButton3.Size = UDim2.new(0, 91, 0, 20)
		uiParts.button = TextButton3
		local UICorner5 = Instance.new("UICorner")
		UICorner5.Name = "UICorner"
		UICorner5.CornerRadius = UDim.new(0, 4)
		UICorner5.Parent = TextButton3
	end

	local TextLabel2 = Instance.new("TextLabel")
	TextLabel2.Name = "Label"
	TextLabel2.BackgroundTransparency = 1
	TextLabel2.Font = Enum.Font.GothamSemibold
	TextLabel2.TextColor3 = Color3.new(1, 1, 1)
	TextLabel2.TextSize = 13
	TextLabel2.TextXAlignment = Enum.TextXAlignment.Left
	uiParts.label = TextLabel2

	do
		local Frame8 = Instance.new("Frame")
		Frame8.Name = "Switch"
		Frame8.BackgroundTransparency = 1
		Frame8.BorderSizePixel = 0
		Frame8.Size = UDim2.new(1, -20, 0, 20)
		uiParts.switch = Frame8
		local TextButton3 = Instance.new("TextButton")
		TextButton3.Name = "Switch"
		TextButton3.AutoButtonColor = false
		TextButton3.BackgroundColor3 = uicolor
		TextButton3.BackgroundTransparency = 0.4
		TextButton3.BorderSizePixel = 0
		TextButton3.Font = Enum.Font.SourceSans
		TextButton3.Text = ""
		TextButton3.TextColor3 = Color3.new(1, 1, 1)
		TextButton3.TextSize = 18
		TextButton3.Size = UDim2.new(0, 20, 0, 20)
		TextButton3.Parent = Frame8
		local UICorner5 = Instance.new("UICorner")
		UICorner5.Name = "UICorner"
		UICorner5.CornerRadius = UDim.new(0, 4)
		UICorner5.Parent = TextButton3
		local TextLabel3 = Instance.new("TextLabel")
		TextLabel3.Name = "Title"
		TextLabel3.BackgroundTransparency = 1
		TextLabel3.Position = UDim2.new(1.2, 0, 0, 0)
		TextLabel3.Size = UDim2.new(0, 20, 0, 20)
		TextLabel3.Font = Enum.Font.GothamSemibold
		TextLabel3.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
		TextLabel3.TextSize = 13
		TextLabel3.TextXAlignment = Enum.TextXAlignment.Left
		TextLabel3.Parent = TextButton3
	end

	do
		local Frame8 = Instance.new("Frame")
		Frame8.Name = "TextBox"
		Frame8.BackgroundColor3 = color_4
		Frame8.BorderSizePixel = 0
		Frame8.Size = UDim2.new(1, -15, 0, 20)
		uiParts.textbox = Frame8
		local UICorner5 = Instance.new("UICorner")
		UICorner5.Name = "UICorner"
		UICorner5.CornerRadius = UDim.new(0, 4)
		UICorner5.Parent = Frame8
		local TextBox = Instance.new("TextBox")
		TextBox.BackgroundTransparency = 1
		TextBox.BorderSizePixel = 0
		TextBox.Font = Enum.Font.GothamBold
		TextBox.MultiLine = false
		TextBox.PlaceholderColor3 = Color3.new(0.784314, 0.784314, 0.784314)
		TextBox.Text = ""
		TextBox.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
		TextBox.TextSize = 13
		TextBox.TextXAlignment = Enum.TextXAlignment.Left
		TextBox.Position = UDim2.new(0, 10, 0, 0)
		TextBox.Size = UDim2.new(1, -10, 1, 0)
		TextBox.Parent = Frame8
	end

	do
		local Frame8 = Instance.new("Frame")
		Frame8.Name = "Dropdown"
		Frame8.BackgroundTransparency = 1
		Frame8.BorderSizePixel = 0
		Frame8.Size = UDim2.new(0, 200, 0, 20)
		uiParts.dropdown = Frame8
		local TextButton3 = Instance.new("TextButton")
		TextButton3.AutoButtonColor = false
		TextButton3.BackgroundColor3 = color_4
		TextButton3.BorderSizePixel = 0
		TextButton3.Font = Enum.Font.GothamBold
		TextButton3.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
		TextButton3.TextSize = 13
		TextButton3.TextXAlignment = Enum.TextXAlignment.Left
		TextButton3.Size = UDim2.new(1, 0, 0, 20)
		TextButton3.Parent = Frame8
		local UICorner5 = Instance.new("UICorner")
		UICorner5.Name = "UICorner"
		UICorner5.CornerRadius = UDim.new(0, 4)
		UICorner5.Parent = TextButton3
		local ImageLabel4 = Instance.new("ImageLabel")
		ImageLabel4.Name = "Indicator"
		ImageLabel4.BackgroundTransparency = 1
		ImageLabel4.Image = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4744658743"
		ImageLabel4.Rotation = -90
		ImageLabel4.Position = UDim2.new(1, -20, 0, 3)
		ImageLabel4.Size = UDim2.new(0, 15, 0, 15)
		ImageLabel4.Parent = TextButton3
		local Frame9 = Instance.new("Frame")
		Frame9.Name = "Box"
		Frame9.BackgroundColor3 = color_4
		Frame9.BorderSizePixel = 0
		Frame9.Position = UDim2.new(0, 0, 0, 24)
		Frame9.Size = UDim2.new(1, 0, 1, -20)
		Frame9.Parent = Frame8
		local UICorner6 = Instance.new("UICorner")
		UICorner6.Name = "UICorner"
		UICorner6.CornerRadius = UDim.new(0, 4)
		UICorner6.Parent = Frame9
		local ScrollingFrame = Instance.new("ScrollingFrame")
		ScrollingFrame.Name = "Objects"
		ScrollingFrame.BackgroundTransparency = 1
		ScrollingFrame.BorderSizePixel = 0
		ScrollingFrame.CanvasSize = UDim2.new()
		ScrollingFrame.ScrollBarThickness = 6
		ScrollingFrame.ScrollingDirection = Enum.ScrollingDirection.Y
		ScrollingFrame.Size = UDim2.new(1, 0, 1, 0)
		ScrollingFrame.Parent = Frame9
		ScrollingFrame.ZIndex = 2
		local UIListLayout3 = Instance.new("UIListLayout")
		UIListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout3.Parent = ScrollingFrame
		local UICorner7 = Instance.new("UICorner")
		UICorner7.Name = "UICorner"
		UICorner7.CornerRadius = UDim.new(0, 4)
		UICorner7.Parent = ScrollingFrame
	end

	do
		local Frame8 = Instance.new("Frame")
		Frame8.Name = "Slider"
		Frame8.BackgroundColor3 = color_4
		Frame8.BorderSizePixel = 0
		Frame8.Size = UDim2.new(1, -15, 0, 20)
		uiParts.slider = Frame8
		local UICorner5 = Instance.new("UICorner")
		UICorner5.Name = "UICorner"
		UICorner5.CornerRadius = UDim.new(0, 4)
		UICorner5.Parent = Frame8
		local TextButton3 = Instance.new("TextButton")
		TextButton3.Name = "Button"
		TextButton3.Transparency = 1
		TextButton3.Size = UDim2.new(1, 0, 1, 0)
		TextButton3.Parent = Frame8
		local Frame9 = Instance.new("Frame")
		Frame9.Name = "Indicator"
		Frame9.BackgroundColor3 = color_5
		Frame9.BorderSizePixel = 0
		Frame9.Size = UDim2.new(0, 0, 0, 20)
		Frame9.Parent = Frame8
		local UICorner6 = Instance.new("UICorner")
		UICorner6.Name = "UICorner"
		UICorner6.CornerRadius = UDim.new(0, 4)
		UICorner6.Parent = Frame9
		local TextLabel3 = Instance.new("TextLabel")
		TextLabel3.Name = "Title"
		TextLabel3.BackgroundTransparency = 1
		TextLabel3.Font = Enum.Font.GothamBold
		TextLabel3.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
		TextLabel3.TextSize = 13
		TextLabel3.TextXAlignment = Enum.TextXAlignment.Center
		TextLabel3.Position = UDim2.new(0.5, 0, 0.5, -10)
		TextLabel3.Size = UDim2.new(0, 0, 0, 20)
		TextLabel3.Parent = Frame8
		local TextLabel4 = Instance.new("TextLabel")
		TextLabel4.Name = "Value"
		TextLabel4.BackgroundTransparency = 1
		TextLabel4.Font = Enum.Font.GothamBold
		TextLabel4.Text = "0"
		TextLabel4.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
		TextLabel4.TextSize = 13
		TextLabel4.Position = UDim2.new(1, -45, 0.5, -10)
		TextLabel4.Size = UDim2.new(0, 45, 0, 20)
		TextLabel4.Parent = Frame8
	end

	do
		local Frame8 = Instance.new("Frame")
		Frame8.Name = "Modal"
		Frame8.BackgroundColor3 = Color3.fromRGB(27, 27, 29)
		Frame8.BorderSizePixel = 0
		Frame8.Position = UDim2.new(0.5, -150, 0.05, 0)
		Frame8.Size = UDim2.new(0, 300, 0.9, 0)
		uiParts.modal = Frame8
		local UICorner5 = Instance.new("UICorner")
		UICorner5.Name = "UICorner"
		UICorner5.CornerRadius = UDim.new(0, 4)
		UICorner5.Parent = Frame8
		local ScrollingFrame = Instance.new("ScrollingFrame")
		ScrollingFrame.Name = "Box"
		ScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		ScrollingFrame.BackgroundTransparency = 1
		ScrollingFrame.BorderSizePixel = 0
		ScrollingFrame.CanvasSize = UDim2.new()
		ScrollingFrame.ScrollBarThickness = 6
		ScrollingFrame.ScrollingDirection = Enum.ScrollingDirection.Y
		ScrollingFrame.Size = UDim2.new(1, 0, 1, 0)
		ScrollingFrame.Parent = Frame8
		local UIListLayout3 = Instance.new("UIListLayout")
		UIListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout3.Padding = UDim.new(0, 16)
		UIListLayout3.Parent = ScrollingFrame
		local UIPadding2 = Instance.new("UIPadding")
		UIPadding2.Name = "UIPadding"
		UIPadding2.PaddingLeft = UDim.new(0, 10)
		UIPadding2.PaddingRight = UDim.new(0, 10)
		UIPadding2.PaddingTop = UDim.new(0, 10)
		UIPadding2.PaddingBottom = UDim.new(0, 10)
		UIPadding2.Parent = ScrollingFrame
		local TextButton3 = Instance.new("TextButton")
		TextButton3.Name = "Close"
		TextButton3.AutoButtonColor = false
		TextButton3.BackgroundColor3 = color_4
		TextButton3.BorderSizePixel = 0
		TextButton3.Font = Enum.Font.GothamBold
		TextButton3.Text = "Close"
		TextButton3.TextColor3 = Color3.new(1, 1, 1)
		TextButton3.TextSize = 13
		TextButton3.Position = UDim2.new(0.5, -40, 1, -30)
		TextButton3.Size = UDim2.new(0, 80, 0, 20)
		TextButton3.Parent = Frame8
		local UICorner6 = Instance.new("UICorner")
		UICorner6.Name = "UICorner"
		UICorner6.CornerRadius = UDim.new(0, 4)
		UICorner6.Parent = TextButton3
		local Frame9 = Instance.new("Frame")
		Frame9.Name = "Search"
		Frame9.BackgroundTransparency = 1
		Frame9.BorderSizePixel = 0
		Frame9.Size = UDim2.new(1, 0, 0, 20)
		Frame9.Parent = ScrollingFrame
		local TextBox = Instance.new("TextBox")
		TextBox.BackgroundColor3 = color_4
		TextBox.BorderSizePixel = 0
		TextBox.Font = Enum.Font.GothamBold
		TextBox.PlaceholderText = "Search"
		TextBox.Text = ""
		TextBox.TextColor3 = Color3.new(1, 1, 1)
		TextBox.TextSize = 13
		TextBox.Position = UDim2.new(1, -120, 0, 0)
		TextBox.Size = UDim2.new(0, 120, 0, 20)
		TextBox.Parent = Frame9
		local UICorner7 = Instance.new("UICorner")
		UICorner7.Name = "UICorner"
		UICorner7.CornerRadius = UDim.new(0, 4)
		UICorner7.Parent = TextBox
		local TextLabel3 = Instance.new("TextLabel")
		TextLabel3.Name = "Title"
		TextLabel3.BackgroundTransparency = 1
		TextLabel3.Font = Enum.Font.GothamBold
		TextLabel3.TextColor3 = Color3.new(1, 1, 1)
		TextLabel3.TextSize = 18
		TextLabel3.TextXAlignment = Enum.TextXAlignment.Left
		TextLabel3.Size = UDim2.new(1, 0, 0, 20)
		TextLabel3.Parent = Frame9
	end

	do
		local TextService = getService("TextService")

		if ScreenGui:FindFirstChild("Console") then
			ScreenGui.Console:Destroy()
		end

		logger.visible = false
		local Frame8 = Instance.new("Frame")
		Frame8.Name = "Console"
		Frame8.Active = true
		Frame8.BackgroundColor3 = color_
		Frame8.BackgroundTransparency = 0.05
		Frame8.BorderSizePixel = 0
		Frame8.ClipsDescendants = true
		Frame8.Position = UDim2.new(0, isDesktop and 775 or 475, 0, 100)
		Frame8.Size = UDim2.new(0, vector24.X, 0, vector24.Y)
		Frame8.Visible = false
		Frame8.Parent = ScreenGui
		local ScrollingFrame = Instance.new("ScrollingFrame")
		ScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.XY
		ScrollingFrame.BackgroundTransparency = 1
		ScrollingFrame.BorderSizePixel = 0
		ScrollingFrame.CanvasSize = UDim2.new()
		ScrollingFrame.ElasticBehavior = Enum.ElasticBehavior.Never
		ScrollingFrame.ScrollBarThickness = 6
		ScrollingFrame.ScrollingDirection = Enum.ScrollingDirection.XY
		ScrollingFrame.Position = UDim2.new(0, 5, 0, 30)
		ScrollingFrame.Size = UDim2.new(1, -10, 1, -35)
		ScrollingFrame.Parent = Frame8
		local UIListLayout3 = Instance.new("UIListLayout")
		UIListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout3.Padding = UDim.new(0, 4)
		UIListLayout3.Parent = ScrollingFrame
		local Frame9 = Instance.new("Frame")
		Frame9.Name = "Resize"
		Frame9.BackgroundTransparency = 1
		Frame9.BorderSizePixel = 0
		Frame9.Position = UDim2.new(1, -20, 1, -20)
		Frame9.Size = UDim2.new(0, 20, 0, 20)
		Frame9.Parent = Frame8
		local UICorner5 = Instance.new("UICorner")
		UICorner5.CornerRadius = UDim.new(0, 5)
		UICorner5.Parent = Frame8

		Frame9.InputBegan:Connect(function(n)
			if n.UserInputType == Enum.UserInputType.MouseButton1 or n.UserInputType == Enum.UserInputType.Touch then
				if not dragState then
					dragState = {}
				end

				dragState[Frame8] = "resize2"
			end
		end)

		local clone = uiParts.bar:Clone()
		local indicator = clone.Indicator
		clone.Title.Text = "Atlas Console"
		clone.Parent = Frame8

		clone.InputBegan:Connect(function(n)
			if n.UserInputType == Enum.UserInputType.MouseButton1 or n.UserInputType == Enum.UserInputType.Touch then
				if not dragState then
					dragState = {}
				end

				dragState[Frame8] = { n.Position, Frame8.Position }
			end
		end)

		indicator.MouseButton1Click:Connect(function()
			visible = not visible
			clone.Frame.Visible = visible
			TweenService:Create(Frame8, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = visible and UDim2.new(0, vector24.X, 0, vector24.Y) or UDim2.new(0, vector24.X, 0, 25) }):Play()
			TweenService:Create(indicator, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Rotation = visible and 90 or 180 }):Play()
		end)

		logger.toggle = function(visible2)
			logger.visible = visible2
			Frame8.Visible = visible2
		end

		logger.size = function()
			return Frame8.AbsoluteSize, Frame8.AbsolutePosition
		end

		local now = os.clock()
		local pendingLogs = {}
		local consoleLines = {}
		local consoleLabels = {}

		logger.print = function(level, textColor3, ...)
			local args = { ... }
			local message

			if level ~= "Table" then
				for i = 1, #args do
					args[i] = tostring(args[i])
				end

				message = table.concat(args, " ")
			else
				local formattedArgs = table.create(#args)

				for i = 1, #args do
					local argValue = args[i]

					if type(argValue) ~= "table" then
						argValue = { argValue }
					end

					formattedArgs[i] = serializeTable(argValue)
				end

				message = table.concat(formattedArgs, "\n")
			end

			local prefix = "[" .. os.date("%X") .. "] [" .. level .. "] "
			local atBottom = ScrollingFrame.CanvasPosition.Y >= ScrollingFrame.AbsoluteCanvasSize.Y - ScrollingFrame.AbsoluteWindowSize.Y - 5

			for match in string.gmatch(message, "([^\n]+)") do
				local text = prefix .. match
				local textSize = TextService:GetTextSize(text, 14, Enum.Font.Ubuntu, Vector2.new(math.huge, 0))
				prefix = ""
				local TextLabel3 = Instance.new("TextLabel")
				TextLabel3.BackgroundTransparency = 1
				TextLabel3.Font = Enum.Font.Ubuntu
				TextLabel3.Text = text
				TextLabel3.TextSize = 14
				TextLabel3.TextColor3 = textColor3
				TextLabel3.TextXAlignment = Enum.TextXAlignment.Left
				TextLabel3.Size = UDim2.new(0, textSize.X, 0, 15)
				TextLabel3.Parent = ScrollingFrame
				table.insert(consoleLabels, TextLabel3)

				if logger.hudPush then
					logger.hudPush(level, match)
				end

				if not state.disconnect and not (not cfg.webhook.dashboard or cfg.webhook.key == "") then
					local insert = table.insert
					local v77 = pendingLogs
					local logEntry = {}
					local timestamp = DateTime.now()

					do
						local values = table.pack(match, level, timestamp:ToIsoDate())
						table.move(values, 1, values.n, 1, logEntry)
					end

					insert(v77, logEntry)

					if not now or os.clock() - now >= 40 then
						local batch = table.clone(pendingLogs)
						table.clear(pendingLogs)
						now = os.clock()
						local payloadLogs = {}

						for _, batchEntry in ipairs(batch) do
							table.insert(payloadLogs, {
								timestamp = batchEntry[3],
								log_level = batchEntry[2] == "Warn" and "warning" or batchEntry[2] == "Error" and "error" or "info",
								content = batchEntry[1],
							})
						end

						threadCount += 1

						threads:Add(threadCount, function()
							httprequest({
								Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = cfg.webhook.key },
								Method = "POST",
								Url = "https://api.gumtune.net/logs/batch_new",
								Body = HttpService:JSONEncode({ roblox_account_id = tostring(localPlayer.UserId), logs = payloadLogs }),
							}, "Failed to send logs to dashboard:")
						end)
					end
				end

				if #consoleLabels > 30 then
					local oldestLabel = table.remove(consoleLabels, 1)

					if not state.disconnect and not (not cfg.webhook.enabled or not cfg.webhook.console or cfg.webhook.url == "") then
						table.insert(consoleLines, oldestLabel.Text)

						if #consoleLines >= 20 then
							local linesCopy = table.clone(consoleLines)
							table.clear(consoleLines)
							threadCount += 1

							threads:Add(threadCount, function()
								discord.Send("Atlas Console", "```" .. table.concat(linesCopy, "\n") .. "```", true)
							end)
						end
					end

					oldestLabel:Destroy()
				end
			end

			if atBottom then
				ScrollingFrame.CanvasPosition = Vector2.new(0, ScrollingFrame.AbsoluteCanvasSize.Y)
			end
		end
	end

	logger.log = function(...)
		logger.print("Info", Color3.fromRGB(255, 255, 255), ...)
	end

	logger.debug = function(...)
		logger.print("Debug", Color3.fromRGB(255, 255, 255), ...)
	end

	logger.warn = function(...)
		logger.print("Warn", Color3.fromRGB(255, 230, 30), ...)
	end

	logger.error = function(...)
		logger.print("Error", Color3.fromRGB(255, 0, 0), ...)
	end

	logger.table = function(...)
		logger.print("Table", Color3.fromRGB(255, 255, 255), ...)
	end

	do
		-- Compact, calm, draggable Activity & Debug HUD (toggleable via Debug > Show Activity HUD)
		if ScreenGui:FindFirstChild("ActivityHud") then
			ScreenGui.ActivityHud:Destroy()
		end

		local HUD_W = math.clamp(ScreenGui.AbsoluteSize.X - 24, 320, 444)
		local HUD_H = math.clamp(ScreenGui.AbsoluteSize.Y - 120, 220, 310)
		local HUD_COLLAPSED_H = 26
		local hudCollapsed = false
		local hudHistory = {}
		local hudAction = "Idle"
		local hudMode = ""

		local hudFrame = Instance.new("Frame")
		hudFrame.Name = "ActivityHud"
		hudFrame.Active = true
		hudFrame.BackgroundColor3 = color_
		hudFrame.BackgroundTransparency = 0.05
		hudFrame.BorderSizePixel = 0
		hudFrame.ClipsDescendants = true
		hudFrame.Position = UDim2.new(0, 14, 0, 56)
		hudFrame.Size = UDim2.new(0, HUD_W, 0, HUD_H)
		hudFrame.Visible = false
		hudFrame.ZIndex = 20
		hudFrame.Parent = ScreenGui

		local hudCorner = Instance.new("UICorner")
		hudCorner.CornerRadius = UDim.new(0, 6)
		hudCorner.Parent = hudFrame

		local hudStroke = Instance.new("UIStroke")
		hudStroke.Color = Color3.fromRGB(64, 73, 86)
		hudStroke.Transparency = 0.45
		hudStroke.Thickness = 1
		hudStroke.Parent = hudFrame

		local hudBar = Instance.new("Frame")
		hudBar.Name = "Header"
		hudBar.BackgroundColor3 = uicolor
		hudBar.BackgroundTransparency = 0.05
		hudBar.BorderSizePixel = 0
		hudBar.Size = UDim2.new(1, 0, 0, HUD_COLLAPSED_H)
		hudBar.ZIndex = 21
		hudBar.Parent = hudFrame

		local hudBarCorner = Instance.new("UICorner")
		hudBarCorner.CornerRadius = UDim.new(0, 6)
		hudBarCorner.Parent = hudBar

		hudBar.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				if not dragState then
					dragState = {}
				end
				dragState[hudFrame] = { inp.Position, hudFrame.Position }
			end
		end)

		local statusDot = Instance.new("Frame")
		statusDot.BackgroundColor3 = Color3.fromRGB(122, 166, 204)
		statusDot.BorderSizePixel = 0
		statusDot.Position = UDim2.new(0, 9, 0.5, -4)
		statusDot.Size = UDim2.new(0, 8, 0, 8)
		statusDot.ZIndex = 22
		statusDot.Parent = hudBar
		local dotCorner = Instance.new("UICorner")
		dotCorner.CornerRadius = UDim.new(1, 0)
		dotCorner.Parent = statusDot

		local hudTitle = Instance.new("TextLabel")
		hudTitle.BackgroundTransparency = 1
		hudTitle.Font = Enum.Font.GothamBold
		hudTitle.Text = "Atlas  /  Activity"
		hudTitle.TextColor3 = Color3.fromRGB(224, 230, 238)
		hudTitle.TextSize = 12
		hudTitle.TextXAlignment = Enum.TextXAlignment.Left
		hudTitle.Position = UDim2.new(0, 22, 0, 0)
		hudTitle.Size = UDim2.new(1, -148, 1, 0)
		hudTitle.ZIndex = 22
		hudTitle.TextTruncate = Enum.TextTruncate.AtEnd
		hudTitle.Parent = hudBar

		local xyzBadge = Instance.new("TextLabel")
		xyzBadge.Name = "Coords"
		xyzBadge.BackgroundTransparency = 1
		xyzBadge.Font = Enum.Font.GothamMedium
		xyzBadge.Text = "0,0,0"
		xyzBadge.TextColor3 = Color3.fromRGB(168, 194, 218)
		xyzBadge.TextSize = 10
		xyzBadge.TextXAlignment = Enum.TextXAlignment.Right
		xyzBadge.Position = UDim2.new(1, -122, 0, 0)
		xyzBadge.Size = UDim2.new(0, 92, 1, 0)
		xyzBadge.ZIndex = 22
		xyzBadge.TextTruncate = Enum.TextTruncate.AtEnd
		xyzBadge.Parent = hudBar

		local minBtn = Instance.new("TextButton")
		minBtn.AutoButtonColor = false
		minBtn.BackgroundColor3 = color_3
		minBtn.BorderSizePixel = 0
		minBtn.Font = Enum.Font.GothamBold
		minBtn.Text = "-"
		minBtn.TextColor3 = Color3.fromRGB(208, 216, 226)
		minBtn.TextSize = 12
		minBtn.Position = UDim2.new(1, -26, 0.5, -9)
		minBtn.Size = UDim2.new(0, 20, 0, 18)
		minBtn.ZIndex = 22
		minBtn.Parent = hudBar
		local minCorner = Instance.new("UICorner")
		minCorner.CornerRadius = UDim.new(0, 4)
		minCorner.Parent = minBtn

		local hudBody = Instance.new("Frame")
		hudBody.BackgroundTransparency = 1
		hudBody.Position = UDim2.new(0, 8, 0, 30)
		hudBody.Size = UDim2.new(1, -16, 1, -34)
		hudBody.ZIndex = 21
		hudBody.Parent = hudFrame

		local copyBtn = Instance.new("TextButton")
		copyBtn.AutoButtonColor = false
		copyBtn.BackgroundColor3 = color_3
		copyBtn.BorderSizePixel = 0
		copyBtn.Font = Enum.Font.GothamMedium
		copyBtn.Text = "Copy"
		copyBtn.TextColor3 = Color3.fromRGB(208, 216, 226)
		copyBtn.TextSize = 11
		copyBtn.Position = UDim2.new(0, 78, 1, -21)
		copyBtn.Size = UDim2.new(0, 56, 0, 20)
		copyBtn.ZIndex = 24
		copyBtn.Parent = hudBody
		local copyCorner = Instance.new("UICorner")
		copyCorner.CornerRadius = UDim.new(0, 4)
		copyCorner.Parent = copyBtn

		local function makeHudLine(yPos, height, font, size, color, initialText)
			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Font = font
			lbl.Text = initialText or ""
			lbl.TextColor3 = color
			lbl.TextSize = size
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
			lbl.Position = UDim2.new(0, 0, 0, yPos)
			lbl.Size = UDim2.new(1, 0, 0, height)
			lbl.ZIndex = 22
			lbl.Parent = hudBody
			return lbl
		end

		local actionLbl = makeHudLine(0, 16, Enum.Font.GothamSemibold, 12, Color3.fromRGB(178, 208, 232), "Now: Idle")
		local metaLbl = makeHudLine(38, 15, Enum.Font.Gotham, 11, Color3.fromRGB(164, 174, 188), "Field: - | Move: - | Bag: 0% | XYZ: -")
		local tasksLbl = makeHudLine(55, 15, Enum.Font.Gotham, 11, Color3.fromRGB(152, 184, 166), "Active: Idle")

		local diagLines = {}
		for i=1,7 do
			diagLines[i] = makeHudLine(72+(i-1)*16,15,Enum.Font.Gotham,11,Color3.fromRGB(169,202,223),"")
		end
		local divider = Instance.new("Frame")
		divider.BackgroundColor3 = Color3.fromRGB(60, 69, 82)
		divider.BackgroundTransparency = 0.45
		divider.BorderSizePixel = 0
		divider.Position = UDim2.new(0, 0, 0, 186)
		divider.Size = UDim2.new(1, 0, 0, 1)
		divider.ZIndex = 22
		divider.Parent = hudBody

		local logSlots = {}
		for i = 1, 3 do
			logSlots[i] = makeHudLine(192 + (i - 1) * 16, 15, Enum.Font.Gotham, 11, Color3.fromRGB(204, 211, 220), "")
		end

		local function levelColor(lvl)
			if lvl == "Error" then
				return Color3.fromRGB(226, 142, 142)
			elseif lvl == "Warn" then
				return Color3.fromRGB(232, 196, 128)
			end
			return Color3.fromRGB(204, 211, 220)
		end

		local function renderHudLogs()
			local total = #hudHistory
			local startIdx = math.max(1, total - 2)
			for slot = 1, 3 do
				local entry = hudHistory[startIdx + slot - 1]
				if entry then
					logSlots[slot].Text = entry.text
					logSlots[slot].TextColor3 = entry.color
				else
					logSlots[slot].Text = ""
				end
			end
		end

		minBtn.MouseButton1Click:Connect(function()
			hudCollapsed = not hudCollapsed
			minBtn.Text = hudCollapsed and "+" or "-"
			hudBody.Visible = not hudCollapsed
			hudTitle.Text = hudCollapsed and (actionLbl.Visible and hudAction or "Atlas") or "Atlas  /  Activity"
			if not hudCollapsed then renderHudLogs() end
			TweenService:Create(
				hudFrame,
				TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Size = UDim2.new(0, HUD_W, 0, hudCollapsed and HUD_COLLAPSED_H or HUD_H) }
			):Play()
		end)

		-- Diagnostics stay local. Record & Copy live inside the expanded panel so the collapsed bar stays spacious.
		local recBtn = copyBtn:Clone()
		recBtn.Name = "Record"
		recBtn.Position = UDim2.new(0, 0, 1, -21)
		recBtn.Size = UDim2.new(0, 74, 0, 20)
		recBtn.Text = "Rec"
		recBtn.ZIndex = 24
		recBtn.Parent = hudBody
		local motionLbl = makeHudLine(19, 16, Enum.Font.GothamMedium, 11, Color3.fromRGB(180,216,202), "")
		local fileLbl = makeHudLine(247, 17, Enum.Font.Gotham, 11, Color3.fromRGB(192,198,208), "Record starts a local log. Stop saves it.")
		local rec = { active=false, lines={}, part=1, busy=false, sizes={} }
		local motion = { fps=0, frames=0, stalls=0, speed=0, idle=0, last=0, lastStats=0 }
		local activity = { label="", expires=0, modeUntil=0, started=0 }
		local function clockText(sec)
			return string.format("%02d:%02d", math.floor(sec/60), math.floor(sec%60))
		end

		local sections={"Activity","Movement","Field & bag","Tasks","Token decisions","Star Saw","Console"}
		table.insert(sections,"Damage")
		local sources={}
		local function group(name,keys)
			table.insert(sections,name)
			sources[name]=string.split(keys," ")
		end
		group("Token objects","tokens tokenlink")
		group("Dupes & Smiley","dupedbear dupedsmiley dupedtokens")
		group("Precise & marks","precise precise2 precisemark marks triangulate")
		group("Field effects","flames balloons bubbles clouds petals fuzzbombs blooms leaves showers lobs")
		group("Coconuts & abilities","coconuts combococonuts puppyball guiding meteors")
		group("Field events","planters sprouts puffshrooms stickers fireflies sprinklers totems runes treasures")
		group("Enemies","mobs aphids vicious giftedvicious windy windymob")
		group("Bosses","cococrab commando kingbeetle snowbear stumpsnail tunnelbear stickbug mondo")
		group("Hazards","antfire avoid crabcoconuts grenades cogsaws")
		group("Robo Bear","cogs mech cogturrets goldcogs megamech partycog partymech partycogturret partymegamech")
		group("Other state","slots stickbugtext comboamount corruptedfield gummybeacon precisegroup")
		for _,name in ipairs({"Buffs","Materials","Nectar","Field boosts"}) do
			table.insert(sections,name)
			sources[name]={}
		end
		local function enabled(name)
			local t=cfg and cfg.misc and cfg.misc.activityGroups
			if type(t)=="table" and t[name]~=nil then return t[name]==true end
			return sources[name]==nil
		end
		local rows={}
		local function row(name,label)
			table.insert(rows,{group=name,label=label})
		end
		row("Activity",actionLbl)
		row("Movement",motionLbl)
		row("Field & bag",metaLbl)
		row("Tasks",tasksLbl)
		for i,label in ipairs(diagLines) do row(i<=4 and "Token decisions" or "Star Saw",label) end
		local syncLine=makeHudLine(0,16,Enum.Font.Gotham,11,Color3.fromRGB(255,211,127),"")
		row("Star Saw",syncLine)
		local delayLine=makeHudLine(0,16,Enum.Font.Gotham,11,Color3.fromRGB(169,202,223),"")
		local modeLine=makeHudLine(0,16,Enum.Font.Gotham,11,Color3.fromRGB(169,202,223),"")
		row("Star Saw",delayLine)
		row("Star Saw",modeLine)
		local ownerLine=makeHudLine(0,16,Enum.Font.Gotham,11,Color3.fromRGB(169,202,223),"Stinger Owner: Idle")
		row("Star Saw",ownerLine)
		local damageLine=makeHudLine(0,16,Enum.Font.Gotham,11,Color3.fromRGB(255,156,132),"Damage V2 r2.1 | Record to track")
		row("Damage",damageLine)
		local lists={}
		for _,name in ipairs(sections) do
			if sources[name] then
				local label=makeHudLine(0,16,Enum.Font.Gotham,11,Color3.fromRGB(158,215,191),"")
				label.TextWrapped=true
				label.TextTruncate=Enum.TextTruncate.None
				label.AutomaticSize=Enum.AutomaticSize.Y
				lists[name]=label
				row(name,label)
			end
		end
		for _,label in ipairs(logSlots) do row("Console",label) end
		divider.Visible=false
		local function scroll()
			local pane=Instance.new("ScrollingFrame")
			pane.Size=UDim2.new(1,0,1,-44)
			pane.BackgroundTransparency=1
			pane.BorderSizePixel=0
			pane.ScrollBarThickness=4
			pane.CanvasSize=UDim2.new()
			pane.AutomaticCanvasSize=Enum.AutomaticSize.Y
			pane.ScrollingDirection=Enum.ScrollingDirection.Y
			pane.ZIndex=22
			pane.Parent=hudBody
			local layout=Instance.new("UIListLayout")
			layout.SortOrder=Enum.SortOrder.LayoutOrder
			layout.Padding=UDim.new(0,2)
			layout.Parent=pane
			return pane
		end
		local view,settings=scroll(),scroll()
		settings.Visible=false
		for i,r in ipairs(rows) do
			r.label.LayoutOrder=i
			r.label.Size=UDim2.new(1,-7,0,16)
			r.label.Parent=view
		end
		local function hudButton(parent,caption)
			local btn=copyBtn:Clone()
			btn.Text=caption
			btn.Name=caption
			btn.Size=UDim2.new(1,-7,0,25)
			btn.ZIndex=24
			btn.Parent=parent
			return btn
		end
		local edit=hudButton(hudBody,"Configure")
		edit.Size=UDim2.new(0,80,0,20)
		edit.Position=UDim2.new(1,-80,1,-21)
		fileLbl.Position=UDim2.new(0,0,1,-41)
		fileLbl.Size=UDim2.new(1,0,0,16)
		-- Activity log clipboard controls. Keep preferences separate from saved file boundaries.
		rec.limitButton = hudButton(settings, "Copy limit")
		rec.limitButton.LayoutOrder = -2
		rec.restartButton = hudButton(settings, "Restart copy from beginning")
		rec.restartButton.LayoutOrder = -1
		-- Old MiB settings are not safe for the mobile clipboard.
		rec.limits = {64, 32, 16, 128}
		function rec.limit()
			local value = tonumber(cfg and cfg.misc and cfg.misc.activityCopyKiB)
			return table.find(rec.limits, value) and value or 64
		end
		function rec.refreshCopy()
			local kb = rec.limit()
			local size = kb .. " KiB"
			if cfg and cfg.misc then cfg.misc.activityCopyKiB = kb end
			rec.limitButton.Text = "Copy limit: " .. size .. "  (tap to change)"
			rec.restartButton.Visible = rec.plan ~= nil
			copyBtn.Text = rec.copying and "..." or rec.plan and "Next" or "Copy"
		end
		function rec.resetCopy()
			rec.plan = nil
			rec.refreshCopy()
		end
		rec.limitButton.Activated:Connect(function()
			if rec.copying or not (cfg and cfg.misc) then return end
			local i = table.find(rec.limits, rec.limit())
			cfg.misc.activityCopyKiB = rec.limits[i % #rec.limits + 1]
			rec.resetCopy()
			fileLbl.Text = "Copy starts from the first line."
			if not pcall(saveConfig) then fileLbl.Text = "Copy limit changed for this session only." end
		end)
		rec.restartButton.Activated:Connect(function()
			if rec.copying then return end
			rec.resetCopy()
			fileLbl.Text = "Tap Copy to start from the first line."
		end)
		local toggles={}
		local function refreshGroups()
			rec.refreshCopy()
			for _,r in ipairs(rows) do r.label.Visible=enabled(r.group) end
			for name,btn in pairs(toggles) do
				btn.Text=(enabled(name) and "[ON]   " or "[OFF]  ")..name
				btn.TextColor3=enabled(name) and Color3.fromRGB(152,238,197) or Color3.fromRGB(177,182,196)
			end
		end
		for i,name in ipairs(sections) do
			local btn=hudButton(settings,name)
			btn.LayoutOrder=i
			toggles[name]=btn
			btn.Activated:Connect(function()
				local value=not enabled(name)
				if type(cfg.misc.activityGroups)~="table" then cfg.misc.activityGroups={} end
				cfg.misc.activityGroups[name]=value
				refreshGroups()
				motion.lastStats=0
				if not pcall(saveConfig) then fileLbl.Text="Group not saved" end
			end)
		end
		edit.Activated:Connect(function()
			settings.Visible=not settings.Visible
			view.Visible=not settings.Visible
			edit.Text=settings.Visible and "Done" or "Configure"
			refreshGroups()
		end)
		refreshGroups()
		local eventGroup={SMILEY="Dupes & Smiley",ACTION="Activity",END="Activity",RESULT="Activity",STALL="Movement",MOVE="Movement",PICK="Token decisions",STAR="Star Saw",ABILITY="Star Saw",PASSIVES="Star Saw",SAW_CONFIG="Star Saw",STINGER="Star Saw",SAW_ALERT="Star Saw",SYNC="Star Saw",STINGER_OWNER="Star Saw"}
		local function appendEvent(kind, text)
			if not rec.active then return end
			if eventGroup[kind] and not enabled(eventGroup[kind]) then return end
			local stamp = os.date("%Y-%m-%d %H:%M:%S")
			local line = string.format("%s\t+%.3fs\t%s\t%s", stamp, os.clock()-rec.start, kind, text)
			table.insert(rec.lines, line)
		end

		-- Keep the observer's locals out of the HUD function at Luau optimization level 0.
		local function initDamageTracking()
			-- Damage V2 is a recording-only observer. Use the local monotonic clock for all ages.
			local d={shots={},frames={},models={},links={},ids=setmetatable({},{__mode="k"}),mobId=0,serial=0,fxSerial=0,searchId=0,epoch=0}
			logger.damage=d
			local fmt=string.format
			local function point(v)
				if typeof(v)=="Vector3" then return v end
				if typeof(v)=="CFrame" then return v.Position end
				if typeof(v)=="Instance" then
					if v:IsA("BasePart") then return v.Position end
					local body=v:FindFirstChild("HumanoidRootPart") or v:FindFirstChild("Body") or v:FindFirstChild("Head")
					if body and body:IsA("BasePart") then return body.Position end
					if v:IsA("Model") and v.PrimaryPart then return v.PrimaryPart.Position end
				end
			end
			local function xyz(p)
				return p and fmt("%.1f,%.1f,%.1f",p.X,p.Y,p.Z) or "?"
			end
			local function age(now,t)
				return t and fmt("%.3fs",now-t) or "?"
			end
			local function rootPart()
				local char=d.hum and d.hum.Parent
				return char and char:FindFirstChild("HumanoidRootPart")
			end
			local function field(p)
				if not p or not getFieldAt then return "field=? edgeXZ=?" end
				local ok,zone=pcall(getFieldAt,p)
				if not ok or not zone or not zone:IsA("BasePart") then return "field=? edgeXZ=?" end
				local r=zone.CFrame:PointToObjectSpace(p)
				return fmt("field=%s edgeXZ=%.1f,%.1f",zone.Name,zone.Size.X/2-math.abs(r.X),zone.Size.Z/2-math.abs(r.Z))
			end
			local function push(list,item,limit)
				if #list>=limit then table.remove(list,1) end
				table.insert(list,item)
			end
			local function snapshot(now)
				local root=rootPart()
				if not root then return end
				local p=root.Position
				local frames=d.frames
				local prev=frames[#frames]
				local elapsed=prev and now-prev.time
				local delta=prev and p-prev.p
				local still=0
				if elapsed and elapsed>0 and elapsed<=0.35 and delta.X^2+delta.Z^2 < (elapsed*0.5)^2 then
					still=prev.still+elapsed
				elseif elapsed==0 then
					still=prev.still
				end
				local active=activity.expires>now
				return {time=now,p=p,v=root.AssemblyLinearVelocity,still=still,dir=d.hum.MoveDirection,
					action=active and activity.label or "none",target=active and point(activity.target) or nil,
					source=d.source,owner=d.owner,goal=d.goal,at=d.at}
			end
			-- Only store observed locations. A model ID is stable within this recording.
			local function nearby(p,now,update)
				local list,seen={},{}
				local function add(m)
					if seen[m] or not m.Parent or (d.hum and m==d.hum.Parent) then return end
					seen[m]=true
					local pos=point(m)
					if not pos then return end
					local dist=(pos-p).Magnitude
					if dist>100 then return end
					local hum=m:FindFirstChildOfClass("Humanoid")
					if hum and (hum.Health<=0 or game:GetService("Players"):GetPlayerFromCharacter(m)) then return end
					local last=d.ids[m]
					if not last then
						d.mobId+=1
						last={id=d.mobId,name=m.Name:gsub("[%c]"," "):sub(1,48)}
						d.ids[m]=last
					end
					local dt=last.t and now-last.t
					local velocity
					if dt and dt<=0.6 then
						velocity=dt>=0.05 and (pos-last.pos)*(1/dt) or last.v
					end
					local prior=not update and dt and dt>0 and dt<=0.30 and (not d.lastHit or last.t>d.lastHit) and last.dist or nil
					if update or not dt then last.pos,last.t,last.v,last.dist=pos,now,velocity,dist end
					table.insert(list,{label=last.name.."#"..last.id,name=last.name,dist=dist,p=pos,v=velocity,prior=prior,dt=dt})
				end
				local folder=workspace:FindFirstChild("Monsters")
				if folder then for _,m in ipairs(folder:GetChildren()) do add(m) end end
				for m in pairs(d.models) do add(m) end
				table.sort(list,function(a,b) return a.dist<b.dist end)
				return list
			end
			local function mobText(list)
				local names={}
				for i=1,math.min(#list,6) do
					local m=list[i]
					local previous=m.prior and fmt(" prev=%.1f@-%.2fs",m.prior,m.dt) or ""
					names[i]=fmt("%s dist=%.1f pos=%s v=%s%s",m.label,m.dist,xyz(m.p),xyz(m.v),previous)
				end
				return fmt("count=%d | %s",#list,#list>0 and table.concat(names," | ") or "none")
			end
			-- Distinguish an observed stop from an explicit stall reported by the collector.
			local function motionReason(f)
				if f.still<0.25 then
					return f.v and f.v.X^2+f.v.Z^2>=0.25 and "moving" or "brief"
				end
				if d.stallAt and f.time-d.stallAt<=0.75 then return "reported-stall" end
				if d.waitAt and f.time-d.waitAt<=0.45 then return d.waitReason end
				local goal=f.goal
				local near=goal and (f.p.X-goal.X)^2+(f.p.Z-goal.Z)^2<=25
				if (f.action=="Target / Flame" or f.action=="Target > Flame") and f.source=="Object" and near then return "flame" end
				if f.action=="Token stalled" then return "reported-stall" end
				if f.action=="Waiting / Outside marks or balloons" then return "overlap" end
				if f.action=="Waiting / No field point" then return "no-point" end
				if f.action=="Waiting / Already nearby" then return "nearby" end
				if f.at and f.time-f.at<1 and goal and not near then return "still-with-goal" end
				return "still-unknown"
			end
			local function noteWait(f)
				local reason=f.still>=0.25 and motionReason(f) or nil
				if d.waitLabel==reason then return end
				if d.waitLabel then
					appendEvent("DMG_WAIT",fmt("end reason=%s lastStill=%.2fs",d.waitLabel,d.lastStill or 0))
				end
				d.waitLabel=reason
				if reason then
					appendEvent("DMG_WAIT",fmt("begin reason=%s stillXZ=%.2fs pos=%s cmd=%s goal=%s",
						reason,f.still,xyz(f.p),f.source or "?",xyz(f.goal)))
				end
			end
			function d.stall()
				if d.on and rec.active and enabled("Damage") then d.stallAt=os.clock() end
			end
			local function sampleFrame()
				local now=os.clock()
				if not d.hum or not d.on or not rec.active or not enabled("Damage") or (d.nextFrame and now<d.nextFrame) then return end
				d.nextFrame=now+0.095
				local f=snapshot(now)
				if not f then return end
				push(d.frames,f,24)
				noteWait(f)
				d.lastStill=f.still
				if not d.mobTime or now-d.mobTime>=0.19 then
					d.mobs=nearby(f.p,now,true)
					d.mobTime=now
				end
			end
			local function sampleGuard()
				if not pcall(sampleFrame) and not d.warned then
					d.warned=true
					appendEvent("DMG_STATUS","V2 | partial motion or mob history")
				end
			end
			local function originHint(name,p,now)
				if not p or not d.mobTime or now-d.mobTime>0.35 then return "?" end
				local best,which,second=12
				for _,m in ipairs(d.mobs) do
					local relevant=name=="CogSawProjectile" or (m.name:find("Mechsquito",1,true)
						and (name~="MegaMechsquitoShot" or m.name:find("Mega",1,true)))
					if relevant then
						local dist=(m.p-p).Magnitude
						if dist<best then
							second,best,which=which and best or second,dist,m.label
						elseif not second or dist<second then second=dist end
					end
				end
				if not which then return "?" end
				if second and second-best<2 then return "ambiguous" end
				return fmt("%s@%.1f",which,best)
			end
			-- Log field names and types once per shape in each saved part. Never dump the FX table.
			local fromKeys={"Pos1","StartPos","Origin","From","Start","StartPosition","FromPosition"}
			local toKeys={"Pos2","EndPos","TargetPos","To","End","EndPosition","TargetPosition","Position","Pos"}
			local function endpoint(data,keys)
				for _,key in ipairs(keys) do
					local v=point(data[key])
					if v then return v,key end
				end
				return nil,"?"
			end
			local function shape(name,data)
				if d.shapePart~=rec.part then
					d.shapes,d.shapeCount,d.shapePart={},0,rec.part
				end
				local fields={}
				for k,value in next,data do
					if #fields==24 then table.insert(fields,"...") break end
					local key="?"
					if type(k)=="string" and #k<=28 and k:match("^[%a_][%w_]*$") then
						key=k
					elseif type(k)=="number" and k>=1 and k<=32 and k%1==0 then
						key="["..k.."]"
					end
					table.insert(fields,key.."="..typeof(value))
				end
				table.sort(fields)
				local sig=name.." "..table.concat(fields,",")
				if d.shapes[sig] then return d.shapes[sig] end
				if d.shapeCount>=16 then return "other" end
				d.shapeCount+=1
				local id="S"..d.fxSerial
				d.shapes[sig]=id
				appendEvent("DMG_SCHEMA",id.." "..sig)
				return id
			end
			local function gapText(dist)
				return dist and fmt("%.2f",dist) or "?"
			end
			function d.fx(name,data)
				if not d.on or not rec.active or not d.hum or not enabled("Damage") or type(data)~="table" then return end
				local now=os.clock()
				local root=rootPart()
				local player=root and root.Position
				local a,ak=endpoint(data,fromKeys)
				local b,bk=endpoint(data,toKeys)
				local server=workspace:FindFirstChild("ServerTime")
				local clock=server and server.Value
				local t0,t1=data.StartTime,data.EndTime
				d.fxSerial+=1
				local shot={name=name,time=now,a=a,b=b,origin=originHint(name,a,now),id=d.fxSerial,after=d.serial,
					ak=ak,bk=bk,shape=shape(name,data),player=player,atB=player and b and (player-b).Magnitude}
				-- Receipt time is not launch time. Only interpolate when both endpoints are timestamped.
				if type(clock)=="number" and type(t1)=="number" and t1-clock>=-2 and t1-clock<=10 then
					shot.finish=now+(t1-clock)
					if type(t0)=="number" and t1>t0 and t1-t0<=10 and t0-clock<=0.25 then
						shot.start=now+(t0-clock)
					end
				end
				d.seen=(d.seen or 0)+1
				d.lastFx=now
				local oldest=d.shots[1]
				if #d.shots>=32 and (now-oldest.time<=2 or (oldest.finish and oldest.finish>=now-0.30)) then
					d.evicted+=1
				end
				push(d.shots,shot,32)
				appendEvent("DMG_SHOT",fmt("F%d %s %s afterHP=%d AKey=%s BKey=%s A=%s B=%s playerFX=%s gapFX=%s",
					shot.id,name,shot.shape,shot.after,ak,bk,xyz(a),xyz(b),xyz(player),gapText(shot.atB)))
				end
			local function closest(a,b)
				local v=b-a
				local len=v:Dot(v)
				local u=len>0 and math.clamp(-a:Dot(v)/len,0,1) or 0
				return (a+v*u).Magnitude,u
			end
			local function evaluate(s,f)
				local now=f.time
				local since=math.max(now-0.30,d.lastHit or -math.huge)
				local a,b=s.a,s.b
				local timed=s.start and s.finish and a and b
				local info={shot=s,mode=timed and "linear" or (s.finish and "endOnly" or "spatial")}
				-- A single observed B is a point of interest, never a confirmed path or a hit.
				if b then
					info.nowB=(f.p-b).Magnitude
					info.minB,info.bTime=info.nowB,now
					if s.atB and s.atB<info.minB then info.minB,info.bTime=s.atB,s.time end
					for _,frame in ipairs(d.frames) do
						if frame.time>=s.time and frame.time<=now then
							local dist=(frame.p-b).Magnitude
							if dist<info.minB then info.minB,info.bTime=dist,frame.time end
						end
					end
				end
				if not a or not b then
					info.mode=b and "pointB" or "incomplete"
					return info
				end
				info.current=closest(a-f.p,b-f.p)
				local delta=b-a
				if delta.Magnitude>0 then info.dir=delta*(1/delta.Magnitude) end
				local function proj(t) return a+delta*((t-s.start)/(s.finish-s.start)) end
				local function consider(dist,t)
					if not info.gap or dist<info.gap then info.gap,info.at,info.pos=dist,t,proj(t) end
				end
				local prev
				local function compare(cur)
					local t=cur.time
					if t>=since and t<=now and (timed or t>=s.time) then
						local path=closest(a-cur.p,b-cur.p)
						if not info.path or path<info.path then info.path=path end
						if timed and t>=s.start and t<=s.finish then consider((proj(t)-cur.p).Magnitude,t) end
					end
					if timed and prev and t>prev.time and t-prev.time<=0.25 then
						local lo,hi=math.max(s.start,prev.time,since),math.min(s.finish,t,now)
						if lo<=hi then
							local function relative(u)
								return proj(u)-(prev.p+(cur.p-prev.p)*((u-prev.time)/(t-prev.time)))
							end
							local gap,ratio=closest(relative(lo),relative(hi))
							consider(gap,lo+(hi-lo)*ratio)
						end
					end
					prev=cur
				end
				for _,v in ipairs(d.frames) do if v.time>=now-0.55 then compare(v) end end
				compare(f)
				-- Distances are evidence thresholds, not game hitbox sizes.
				if info.gap and info.gap<=6 then info.rank=2
				elseif not timed and (not s.finish or s.finish>=since) and info.path and info.path<=6 then info.rank=1 end
				return info
			end
			local function inspect(f,mobs)
				local ranked={}
				for _,s in ipairs(d.shots) do
					if f.time-s.time<=2 or (s.finish and s.finish>=f.time-0.30) then
						table.insert(ranked,evaluate(s,f))
					end
				end
				table.sort(ranked,function(a,b)
					local r,t=a.rank or 0,b.rank or 0
					if r~=t then return r>t end
					local da,db=a.gap or a.path or math.huge,b.gap or b.path or math.huge
					if da~=db then return da<db end
					return a.shot.id>b.shot.id
				end)
				local high,low,details={},{},{}
				for i,info in ipairs(ranked) do
					local s=info.shot
					if info.rank then table.insert(info.rank==2 and high or low,s.name) end
					local fields=fmt("%s age=%s mode=%s A=%s B=%s id=F%d schema=%s AKey=%s BKey=%s newSinceHP=%s",
						s.name,age(f.time,s.time),info.mode,xyz(s.a),xyz(s.b),s.id,s.shape,s.ak,s.bk,tostring(s.after==d.serial-1))
					if s.b then
						fields..=fmt(" playerFX=%s gapFX=%s gapHP=%s minB=%s minBAgo=%s",
							xyz(s.player),gapText(s.atB),gapText(info.nowB),gapText(info.minB),age(f.time,info.bTime))
					end
					if s.a and s.b then
						fields..=fmt(" dir=%s originNear=%s gapNow=%s pathGap=%s timedGap=%s closestAgo=%s proj=%s endIn=%s",
							xyz(info.dir),s.origin,info.current and fmt("%.1f",info.current) or "?",
							info.path and fmt("%.1f",info.path) or "?",info.gap and fmt("%.1f",info.gap) or "?",
							age(f.time,info.at),xyz(info.pos),s.finish and fmt("%.3fs",s.finish-f.time) or "?")
					end
					details[i]=fields
				end
				for _,m in ipairs(mobs) do
					if m.dist<=7 then table.insert(low,"contact "..m.label)
					elseif m.prior and m.prior<=7 then table.insert(low,"recent proximity "..m.label) end
				end
				local candidate,confidence="unknown","none"
				if #high+#low>1 then candidate,confidence="ambiguous","low"
				elseif #high==1 then candidate,confidence=high[1],"medium"
				elseif #low==1 then candidate,confidence=low[1],"low" end
				local function hints(items)
					return #items>0 and table.concat(items,",",1,math.min(#items,5)) or "-"
				end
				local detail=fmt("recent=%d seen=%d lastAgo=%s latest=%s evicted=%d timedCandidates=%d [%s] weakCandidates=%d [%s] | %s",
					#ranked,d.seen or 0,age(f.time,d.lastFx),d.lastFx and ("F"..d.fxSerial) or "-",d.evicted,
					#high,hints(high),#low,hints(low),#details>0 and table.concat(details," | ") or "none")
				return candidate,confidence,detail
			end
			-- Observe the actual farmStep search. Do not generate extra random points or replay a filter.
			function d.route(map,used)
				if not d.on or not rec.active or not enabled("Damage") then return end
				local has=map and next(map)~=nil
				d.policy=has and (used and "passed" or "present-but-omitted") or "empty"
				d.policyAt=os.clock()
			end
			local function policy(now)
				return fmt("rbcMap=%s ago=%s lastAvoidFieldMoveAgo=%s",d.policy or "?",age(now,d.policyAt),age(now,d.lastAvoid))
			end
			function d.beginSearch(options)
				if not d.on or not d.hum or not rec.active or not enabled("Damage") then return end
				local n=0
				if type(options.avoid)=="table" then for _ in pairs(options.avoid) do n+=1 end end
				return {epoch=d.epoch,time=os.clock(),rbc=options.rbc==true,radius=options.range,hazards=n,
					tried=0,range=0,area=0,cross=0,timer=0,fallback=0}
			end
			local function history(f)
				local frames={}
				local nextAge=0.07
				for i=#d.frames,1,-1 do
					local old=d.frames[i]
					local dt=f.time-old.time
					if dt>2.0 then break end
					if dt>=nextAge then
						table.insert(frames,1,fmt("-%.2fs %s v=%s %s %s/%s goal=%s",dt,xyz(old.p),xyz(old.v),
							old.action,old.owner or "?",old.source or "?",xyz(old.goal)))
						nextAge=dt+0.16
					end
				end
				return #frames>0 and table.concat(frames," | ") or "no history"
			end
			local function state(f)
				return fmt("action=%s target=%s | cmd=%s/%s age=%s goal=%s | pos=%s v=%s input=%s stillXZ=%.2fs | %s",
					f.action,xyz(f.target),f.owner or "?",f.source or "?",age(f.time,f.at),xyz(f.goal),
					xyz(f.p),xyz(f.v),xyz(f.dir),f.still,field(f.p)).." | motion="..motionReason(f)
			end
			function d.finishSearch(s,target,status)
				if not d.on or s.epoch~=d.epoch or not rec.active or not enabled("Damage") then return end
				local now=os.clock()
				if not d.searchAt or now-d.searchAt>1 then d.blocked,d.filtered=0,0 end
				d.searchAt=now
				d.waitAt=status~="move" and now or nil
				d.waitReason=status
				d.searchId+=1
				local filter="-"
				if status=="overlap" then
					local kind=questTasks and questTasks.itemtype
					filter=(kind=="marks" or kind=="balloons") and kind or "?"
				end
				d.search=fmt("outcome=%s rbc=%s radius=%s hazards=%d tried=%d accepted=%d range=%d area=%d crossing=%d timer=%d fallback=%d elapsed=%.3fs search=Q%d sent=%d filter=%s point=%s",
					status,tostring(s.rbc),tostring(s.radius or "-"),s.hazards,s.tried,target and 1 or 0,
					s.range,s.area,s.cross,s.timer,s.fallback,now-s.time,d.searchId,status=="move" and 1 or 0,filter,xyz(target))
				if status=="overlap" then
					d.filtered+=1
					local settings=cfg.autofarm
					appendEvent("DMG_FILTER",fmt("consecutive=%d marks=%s balloons=%s | %s | %s",
						d.filtered,tostring(settings.farmmarks==true),tostring(settings.farmballoons2==true),d.search,policy(now)))
				else
					d.filtered=0
				end
				if target then d.blocked=0 return end
				d.blocked=(d.blocked or 0)+1
				local f=snapshot(now)
				local context=f and state(f) or "no root"
				local mobs=d.mobs and d.mobTime and now-d.mobTime<0.4 and mobText(d.mobs) or "?"
				appendEvent("DMG_BLOCK",fmt("V2 consecutive=%d | %s | %s | %s | nearby %s",d.blocked,d.search,policy(now),context,mobs))
			end
			local function hit(now)
				local f=snapshot(now)
				if not f then return "unknown","none","no root","no history","?","?" end
				local mobs=nearby(f.p,now,false)
				local candidate,confidence,detail=inspect(f,mobs)
				return candidate,confidence,state(f),history(f),mobText(mobs),detail
			end
			local function report(old,hp)
				local now=os.clock()
				d.serial+=1
				local id="#"..d.serial.." "
				local ok,candidate,confidence,live,path,mobs,detail=pcall(hit,now)
				d.lastHit=now
				if not ok then
					candidate,confidence,live,path,mobs,detail="unknown","none","snapshot unavailable","?","?","?"
				end
				local text=fmt("-%.1f HP %.1f->%.1f",old-hp,old,hp)
				appendEvent("DAMAGE",fmt("%s%s | candidate=%s confidence=%s | %s | TrackMobs=%s | V2 r2.1",
					id,text,candidate,confidence,live,tostring(cfg.rbc.trackmobs)))
				appendEvent("DMG_PATH",id..path)
				appendEvent("DMG_MOBS",id..mobs)
				appendEvent("DMG_FX",id..detail)
				appendEvent("DMG_SEARCH",fmt("%sago=%s %s | %s",id,age(now,d.searchAt),d.search or "no field search",policy(now)))
				d.label.Text=fmt("V2 r2.1 %s-%.1f HP | %s (%s)",id,old-hp,candidate,confidence)
			end
			local function resetHistory()
				d.epoch+=1
				table.clear(d.frames)
				table.clear(d.shots)
				d.mobs,d.mobTime,d.nextFrame=nil,nil,nil
				d.at,d.source,d.owner,d.co,d.goal=nil,nil,nil,nil,nil
				d.blocked,d.policy,d.policyAt,d.search,d.searchAt,d.lastAvoid=0,nil,nil,nil,nil,nil
				d.filtered,d.waitReason,d.waitAt,d.waitLabel,d.stallAt,d.lastStill=0,nil,nil,nil,nil,nil
				d.lastHit=nil
				d.warned=false
				d.seen,d.lastFx,d.ownerAt=0,nil,nil
				d.shapes,d.shapeCount,d.shapePart,d.evicted={},0,rec.part,0
			end
			function d.stop()
				d.on=false
				d.haveConfig=false
				for _,conn in pairs(d.links) do conn:Disconnect() end
				table.clear(d.links)
				table.clear(d.models)
				table.clear(d.ids)
				d.hum=nil
				resetHistory()
			end
			function d.sync(hum)
				if not rec.active or not enabled("Damage") then
					if d.on then d.stop() end
					return
				end
				if not d.on then
					d.on=true
					if d.session~=rec.start then d.mobId,d.serial,d.fxSerial,d.searchId,d.session=0,0,0,0,rec.start end
					local function add(m)
						local name=m.Name
						if name:find("Mechsquito",1,true) or name:find("Cogmower",1,true) or name:find("Cogturret",1,true)
							or (m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and not game:GetService("Players"):GetPlayerFromCharacter(m)) then
							d.models[m]=true
						end
					end
					d.links.add=workspace.ChildAdded:Connect(add)
					d.links.remove=workspace.ChildRemoved:Connect(function(m) d.models[m]=nil end)
					for _,m in ipairs(workspace:GetChildren()) do add(m) end
					d.links.frames=RunService.Heartbeat:Connect(sampleGuard)
					d.label.Text="Damage V2 r2.1 | Listening"
				end
				-- Keep the settings visible even in log parts with no rejected field points.
				local farming=cfg.autofarm
				local marks=farming and farming.farmmarks==true
				local balloons=farming and farming.farmballoons2==true
				local track=cfg.rbc.trackmobs==true
				if not d.haveConfig or d.cfgPart~=rec.part or d.marks~=marks or d.balloons~=balloons or d.track~=track then
					d.haveConfig,d.cfgPart,d.marks,d.balloons,d.track=true,rec.part,marks,balloons,track
					appendEvent("DMG_CONFIG",fmt("V2 r2.1 marks=%s balloons=%s TrackMobs=%s",tostring(marks),tostring(balloons),tostring(track)))
				end
				if hum==d.hum then return end
				if d.links.hp then d.links.hp:Disconnect() d.links.hp=nil end
				d.hum=hum
				resetHistory()
				if not hum then return end
				local previous=hum.Health
				d.links.hp=hum.HealthChanged:Connect(function(hp)
					if hum~=d.hum or not d.on or not rec.active then return end
					local old=previous
					previous=hp
					if hp<old and enabled("Damage") then report(old,hp) end
				end)
				sampleGuard()
			end
		end
		initDamageTracking()
		logger.damage.label=damageLine

		logger.smileyDecision=function(reason,count,minimum,remaining,travel,bufferSecs)
			if not rec.active or not enabled("Dupes & Smiley") then return end
			local function seconds(n) return n and string.format("%.2fs",n) or "?" end
			appendEvent("SMILEY",string.format("%s %d/%d | Remaining=%s Travel=%s Buffer=%s Emergency=%s",
				reason,count,minimum,seconds(remaining),seconds(travel),seconds(bufferSecs),
				remaining and (remaining <= (travel or 0)+bufferSecs and "ON" or "OFF") or "unknown"))
		end
		logger.sawStatus=function(msg) appendEvent("SYNC",msg) end
		logger.anomalyEvent=function(msg) appendEvent("ANOMALY",msg) end
		local function reportObjects()
			if not tracked then return end
			for name,label in pairs(lists) do
				if enabled(name) then
					local parts={}
					for _,key in ipairs(sources[name]) do
						local data=tracked[key]
						if type(data)=="table" then
							local count=0
							for _ in pairs(data) do count+=1 end
							if count>0 then table.insert(parts,key.." "..count) end
						elseif data then
							table.insert(parts,key.." on")
						end
					end
					if name=="Field events" then
						if type(tracked.runes)=="table" then
							local rfields={}
							for inst,meta in pairs(tracked.runes) do
								if inst and inst.Parent then
									local fn=type(meta)=="table" and meta.field or nil
									if fn and fn~="" then table.insert(rfields,fn) end
								end
							end
							if #rfields>0 then
								table.sort(rfields)
								table.insert(parts,"runeFields["..table.concat(rfields,"/").."]")
							end
						end
						local anom=state and state.lastAnomaly
						if type(anom)=="table" and anom.time and os.time()-anom.time<=120 then
							table.insert(parts,"anomaly "..tostring(anom.field or "Active"))
						end
					end
					if name=="Token objects" and tokenSys and tokenSys.map then
						local cats={}
						for _,entry in pairs(tokenSys.map) do
							local cat=entry.cat1 or "other"
							cats[cat]=(cats[cat] or 0)+1
						end
						for k,v in pairs(cats) do table.insert(parts,k.." "..v) end
					end
					if tokenSys and tokenSys.readHudBuffs and #sources[name]==0 then tokenSys.readHudBuffs(name,parts) end
					table.sort(parts)
					local summary=name.."  |  "..(#parts>0 and table.concat(parts,", ") or "-")
					if label.Text~=summary or rec.active and motion.lastStats==0 then appendEvent("OBJECTS",summary) end
					label.Text=summary
				end
			end
		end
		-- Local observations only. A passive icon is not evidence of activation.
		local sawProbe = {}
		local function resetSaw()
			sawProbe = {seen=setmetatable({}, {__mode="k"}), nextRead=0, nextGrid=0}
		end
		resetSaw()
		-- Observe the active route without issuing material requests.
		function logger.stingerRoute(owner)
			logger.stingerSeen=os.clock()
			logger.stingerOwner=owner
			if rec.active and sawProbe.owner~=owner then
				appendEvent("STINGER_OWNER",owner)
				sawProbe.owner=owner
			end
		end
		function logger.readStingerRoute(now)
			if not logger.stingerSeen or now-logger.stingerSeen>5 then return "Idle" end
			return logger.stingerOwner
		end
		
		local function sawSignal(name, data)
			if not enabled("Star Saw") then return end
			if not (rec.active or logger.hudVisible) or type(data)~="table" then return end
			local value = type(data.Values)=="table" and data.Values[1] or nil
			local action=type(data.Action)=="string" and data.Action or "?"
			local raw=type(value)=="number" and tostring(value) or "?"
			local msg=name.." "..action.." value1="..raw
			if name=="Star Saw" then
				sawProbe.eventAt=os.clock()
				sawProbe.event=action.." "..raw
			end
			if sawProbe[name]~=msg then
				sawProbe[name]=msg
				appendEvent("ABILITY",msg)
			end
		end
		logger.observeStars=function(data)
			if type(data)~="table" then return end
			sawSignal("Star Saw",data["Star Saw"] or data.StarSaw)
			sawSignal("Scorching Star",data["Scorching Star"])
		end
		
		local function sawAlerts(now)
			local gui=localPlayer.PlayerGui:FindFirstChild("ScreenGui")
			local alerts=gui and gui:FindFirstChild("Alerts")
			if not alerts then return end
			local p=sawProbe
			for _,label in ipairs(alerts:GetChildren()) do
				if label:IsA("TextLabel") or label:IsA("TextButton") then
					local msg=label.Text
					if msg~="" and p.seen[label]~=msg then
						p.seen[label]=msg
						local event
						if string.find(msg,"from Star Saw",1,true) then
							if string.find(msg,"Stinger",1,true) then event="refund"
							elseif string.find(msg,"Honey",1,true) then event="honey" end
						elseif string.find(msg,"Activated",1,true) and string.find(msg,"Stinger",1,true) then
							event="stinger"
						end
						if event and p.primed then
							if event~="honey" or not p.honey or now-p.honey>2 then
								appendEvent("SAW_ALERT",event)
							end
							p[event]=now
						end
					end
				end
			end
			p.primed=true
		end
		
		local function sampleSaw(now)
			local p=sawProbe
			if now<p.nextRead then return end
			p.nextRead=now+0.5
			sawAlerts(now)
			local pg=state and state.passivesgrid
			local bg=state and state.boostsgrid
			local tiles={}
			local iconText,format,bar="?",pg and "absent" or "?",nil
			local scor=bg and "off" or "?"
			local sting=bg and "off" or "?"
			local function readGrid(grid,passive)
				if not grid then return end
				for _,child in ipairs(grid:GetChildren()) do
					local box=child:FindFirstChild("BG")
					local icon=box and box:FindFirstChild("Icon")
					if not icon then continue end
					local image=icon.Image
					local id=string.match(image,"[?&]id=(%d+)") or string.match(image,"(%d+)")
					if not id then continue end
					if passive then
						local label=box:FindFirstChild("Text")
						local raw=label and string.sub(string.gsub(label.Text,"%c"," "),1,16) or ""
						if raw=="" then raw="-" end
						if rec.active and now>=p.nextGrid then table.insert(tiles,id.."="..raw) end
						if id=="5101566678" then
							iconText=raw
							format=image=="http://www.roblox.com/asset/?id=5101566678" and "exact" or "alternate"
							if icon.ImageTransparency>=1 or not icon.Visible or not child.Visible then format..="/hidden" end
						end
					elseif id=="2314214749" and child.Visible then
						sting="on"
						local meter=box:FindFirstChild("Bar")
						if meter then bar=meter.Size.Y.Scale end
					elseif id=="5101329167" and child.Visible then scor="on" end
				end
			end
			readGrid(pg,true)
			readGrid(bg,false)
			if rec.active and now>=p.nextGrid then
				p.nextGrid=now+3
				table.sort(tiles)
				local grid=table.concat(tiles," ")
				if grid~=p.grid then
					appendEvent("PASSIVES",grid~="" and grid or "no tiles")
					p.grid=grid
				end
			end
			if scor~=p.scor then
				p.scorAt=scor=="on" and p.scor=="off" and now or nil
				p.scor=scor
			end
			if sting~=p.sting then
				p.stingAt=sting=="on" and p.sting=="off" and now or nil
				p.sting=sting
			end
			local count="?"
			if gameApi and gameApi.ClientStatCache then
				local ok,eggs=pcall(gameApi.Cache,gameApi,"Eggs")
				if ok and type(eggs)=="table" and type(eggs.Stinger)=="number" then count=tostring(eggs.Stinger) end
			end
			local function age(t) return t and string.format(" +%.1fs",now-t) or "" end
			local progress=state and state.scorchingTokens
			local saw=p.refund and now-p.refund<=3 and "refund" or p.honey and now-p.honey<=2 and "honey" or "?"
			local raw=p.eventAt and now-p.eventAt<3 and p.event or iconText
			local c=cfg.toys
			local m=c.materials2 and c.materials2.Stinger or {}
			local delay=math.clamp(tonumber(c.sawDelay) or 0,0,45)
			local aura,start,source
			if tokenSys and tokenSys.sawWindow then aura,start,source=tokenSys.sawWindow(m,now) end
			local elapsed=start and math.max(0,now-start)
			local remaining=elapsed and math.max(0,delay-elapsed)
			local function secs(v) return v and string.format("%.1fs",v) or "-" end
			local function flag(x) return x and "ON" or "OFF" end
			local function counter(x)
				local n=tonumber(x)
				return (n==0 or n==1 or n==2) and tostring(n).."/3" or "?"
			end
			local owner=logger.readStingerRoute(now)
			ownerLine.Text="Stinger Owner: "..owner
			if rec.active and p.owner~=owner then
				appendEvent("STINGER_OWNER",owner)
				p.owner=owner
			end
			local status=c.sawSync and (tokenSys and tokenSys.sawState and tokenSys.sawState.status or "Waiting for farm") or "Off"
			if owner~="Toys" then status="Inactive" end
			local timing=string.format("delay=%s elapsed=%s remaining=%s source=%s aura=%s sync=%s prep=%s repeat=%s status=%s",delay,secs(elapsed),secs(remaining),source or "-",aura or "-",flag(c.sawSync),flag(c.sawPrep),flag(c.sawRepeat),status)
			delayLine.Text=string.format("%s %s  |  Delay %ss  |  Left %s",aura or "Idle",secs(elapsed),delay,secs(remaining))
			modeLine.Text="Pre-stack "..flag(c.sawPrep).."  |  Reactivate "..flag(c.sawRepeat).."  |  "..(source or "-")
			if aura=="Scorching" and start then p.scorAt=start end
			diagLines[5].Text=string.format("Scorch %s%s  |  Tokens %s/30",scor,age(p.scorAt),tostring(progress or "?"))
			diagLines[6].Text=string.format("Saw %s  |  Icon %s  |  Hit %s",counter(iconText),format,saw)
			diagLines[7].Text=string.format("Stinger x%s  |  Buff %s%s",count,sting,age(p.stingAt))
			if rec.active then

				local flags=string.format("auto=%s enabled=%s until=%s scorch=%s interval=%s/%s",
					tostring(cfg and cfg.toys and cfg.toys.materials),tostring(m[1]),tostring(m[7]),tostring(m[5]),tostring(m[3]),tostring(m[2]))
				flags..=string.format(" sync=%s delay=%s prep=%s repeat=%s pop=%s gummy=%s",flag(c.sawSync),delay,flag(c.sawPrep),flag(c.sawRepeat),flag(m[4]),flag(m[6]))
				if flags~=p.flags then appendEvent("SAW_CONFIG",flags) p.flags=flags end
				local requested=cache and cache.Materials and cache.Materials.Stinger
				if requested and p.checked and requested~=p.requested then appendEvent("STINGER","request recorded") end
				p.checked,p.requested=true,requested
				appendEvent("STAR",table.concat({diagLines[5].Text,diagLines[6].Text,diagLines[7].Text,"iconText="..iconText,
					timing,"owner="..owner,"raw="..raw,"barY="..(bar and string.format("%.3f",bar) or "?"),"abilityFeed="..tostring(tokenSys and tokenSys.abilityHooked or false)}," | "))
			end
		end
		local function safeSampleSaw(now)
			local ok=pcall(sampleSaw,now)
			if not ok then
				diagLines[5].Text,diagLines[6].Text,diagLines[7].Text="Star data unavailable","",""
				if not sawProbe.failed then appendEvent("STAR","read failed") sawProbe.failed=true end
			end
		end
		local function storeLog()
			if rec.busy or #rec.lines == 0 then return end
			rec.busy = true
			local segment = rec.lines
			rec.lines = {}
			local path = string.format("%s-%02d.txt", rec.base, rec.part)
			local content = table.concat(segment, "\n") .. "\n"
			local ok = pcall(function()
				if not isfolder("atlas") then makefolder("atlas") end
				assert(not isfile(path))
				assert(writefile(path, content) ~= false and isfile(path))
			end)
			if ok then
				rec.sizes[rec.part] = #content
				rec.part += 1
				rec.saved = path
				rec.failed = false
				if not rec.plan then fileLbl.Text = "Saved  " .. path end
				if not rec.active then rec.lastText = content end
			else
				rec.active = false
				rec.resetCopy()
				logger.damage.stop()
				for _,line in ipairs(rec.lines) do table.insert(segment,line) end
				rec.lines = segment
				rec.failed = true
				fileLbl.Text = "Save failed. Copy log or tap Retry."
			end
			rec.busy = false
		end

		local function updateButtons()
			recBtn.Text = rec.active and ("Stop " .. clockText(os.clock()-rec.start)) or rec.failed and "Retry" or "Rec"
			recBtn.BackgroundColor3 = rec.active and Color3.fromRGB(154,53,60) or color_3
		end

		local function stopRecording()
			if not rec.active or rec.busy then return end
			rec.resetCopy()
			appendEvent("STOP", "stalls=" .. tostring(motion.stalls-rec.stalls))
			rec.active = false
			logger.damage.stop()
			storeLog()
			updateButtons()
		end

		recBtn.MouseButton1Click:Connect(function()
			if rec.busy or rec.copying then return end
			if rec.active then stopRecording() return end
			if rec.failed then storeLog() updateButtons() return end
			local now = os.clock()
			rec.base = "atlas/activity-" .. os.date("%Y%m%d-%H%M%S") .. "-" .. tostring(math.floor(now*1000))
			rec.resetCopy()
			rec.sizes, rec.lastText, rec.saved = {}, nil, nil
			rec.start, rec.lines, rec.part, rec.stalls = now, {}, 1, motion.stalls
			rec.active = true
			logger.damage.label.Text="Damage V2 r2.1 | Listening"
			logger.damage.sync(localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid"))
			resetSaw()
			motion.lastStats = 0
			fileLbl.Text = "Recording locally  /  Stop to save in atlas"
			appendEvent("START", hudAction)
			updateButtons()
		end)

		-- Clipboard snapshot: only this recording's saved prefix and one frozen tail.
		function rec.snapshot()
			local tail = rec.lastText
			local count = #rec.sizes
			if tail then
				count -= 1 -- Stop also saved the cached tail to disk.
			elseif #rec.lines > 0 then
				tail = table.concat(rec.lines, "\n") .. "\n"
			elseif not rec.base then
				local lines = {}
				for _,r in ipairs(rows) do
					if enabled(r.group) and r.group ~= "Console" then table.insert(lines,r.label.Text) end
				end
				if enabled("Console") then
					for _,item in ipairs(hudHistory) do table.insert(lines,item.text) end
				end
				tail = table.concat(lines, "\n")
			end
			return {base=rec.base, sizes=rec.sizes, count=count, tail=tail or "",
				limit=rec.limit()*1024, part=1, offset=1, page=1}
		end

		-- Advance only after the clipboard accepts this page. Never cut a line in two.
		function rec.copyPage(p)
			local part, offset, left = p.part, p.offset, math.min(p.limit, 128 * 1024)
			local pieces = {}
			local nextCache
			local last = p.count + (#p.tail > 0 and 1 or 0)
			while part <= last and left > 0 do
				local data = p.tail
				if part == p.cachedPart then
					data = p.cachedData
				elseif part <= p.count then
					local path = string.format("%s-%02d.txt", p.base, part)
					local ok, bytes = pcall(readfile, path)
					if not ok or type(bytes) ~= "string" or #bytes ~= p.sizes[part] then
						return false, "Cannot read full file " .. part .. ". Check atlas."
					end
					data = bytes
				end
				local finish = #data
				if finish-offset+1 > left then
					local cut, cursor = nil, offset
					while true do
						local nl = string.find(data, "\n", cursor, true)
						if not nl or nl-offset+1 > left then break end
						cut, cursor = nl, nl+1
					end
					if not cut then
						if #pieces == 0 then return false, "Line too long. Use saved log file." end
						if part <= p.count then nextCache = data end
						break
					end
					finish = cut
				end
				table.insert(pieces, string.sub(data, offset, finish))
				left -= finish-offset+1
				if finish < #data then
					if part <= p.count then nextCache = data end
					offset = finish+1
					break
				end
				part, offset = part+1, 1
			end
			if #pieces == 0 then return false, "Nothing to copy." end
			local payload = #pieces == 1 and pieces[1] or table.concat(pieces)
			if #payload > 128 * 1024 then return false, "Clipboard limit exceeded." end
			if setclipboard(payload) == false then return false, "Copy failed. Lower Copy limit." end
			-- Cache only the unfinished file. A failed copy leaves both cursors unchanged.
			p.cachedPart, p.cachedData = nextCache and part or nil, nextCache
			p.part, p.offset, p.page = part, offset, p.page+1
			return true, part <= last
		end

		copyBtn.MouseButton1Click:Connect(function()
			if rec.copying then return end
			if rec.busy then fileLbl.Text = "Saving log. Tap again shortly." return end
			local p = rec.plan or rec.snapshot()
			rec.copying = true
			rec.refreshCopy()
			local ok, done, more = pcall(rec.copyPage, p)
			rec.copying = false
			if ok and done then
				rec.plan = more and p or nil
				if more then
					fileLbl.Text = "Copied " .. (p.page-1) .. ". Paste, then tap Next."
				elseif p.page > 2 then
					fileLbl.Text = "Copied final part " .. (p.page-1) .. "."
				else
					fileLbl.Text = p.base and "Full log sent to clipboard." or "HUD sent to clipboard."
				end
			else
				fileLbl.Text = ok and more or "Copy failed. Lower Copy limit."
			end
			rec.refreshCopy()
			if not ok or not done or not more then
				local label = ok and done and "OK" or "Err"
				copyBtn.Text = label
				task.delay(1.2, function()
					if copyBtn.Parent and copyBtn.Text == label then rec.refreshCopy() end
				end)
			end
		end)

		logger.hudVisible = false
		logger.toggleHud = function(show)
			refreshGroups()
			logger.hudVisible = not not show
			hudFrame.Visible = logger.hudVisible
			if logger.hudVisible then renderHudLogs() end
		end

		logger.hudPush = function(level, message)
			local line = os.date("%H:%M:%S") .. "  " .. tostring(message)
			table.insert(hudHistory, { text = line, color = levelColor(level), level = level })
			if #hudHistory > 40 then table.remove(hudHistory, 1) end
			if hudFrame.Visible and not hudCollapsed then renderHudLogs() end
		end

		-- Never call the dashboard logger for diagnostic events.
		logger.observe = function(label, ttl, target)
			local now = os.clock()
			if activity.label ~= label or now >= activity.expires or (target and activity.target and target ~= activity.target) then
				activity.started = now
				appendEvent("ACTION", label)
			end
			activity.label, activity.expires, activity.target = label, now + (ttl or 1), target
		end
		logger.setAction = logger.observe
		logger.setHudMode = function(modeText)
			hudMode = modeText or ""
			activity.modeUntil = os.clock() + 300
		end
		logger.resolveDest = function(target, label)
			if type(label) == "string" and label ~= "" then
				return label
			end
			if typeof(target) == "Vector3" then
				local sp = localPlayer and localPlayer:FindFirstChild("SpawnPos")
				if sp and sp.Value and (target - sp.Value.Position).Magnitude <= 26 then
					return "Hive"
				end
				if getFieldAt then
					local ok, zone = pcall(getFieldAt, target)
					if ok and zone and zone.Name then
						return zone.Name
					end
				end
				return string.format("%.0f,%.0f,%.0f", target.X, target.Y, target.Z)
			end
			return "Target"
		end
		logger.setNav = function(dest, target, stepText, resetTimer)
			local label = "Move > " .. tostring(dest or "Target")
			local now = os.clock()
			if state then
				state.navDest = tostring(dest or "Target")
				state.navTarget = target
				state.navStep = stepText
			end
			if resetTimer or activity.label ~= label then
				if resetTimer or not (state and state.navStarted) then
					activity.started = now
					if state then state.navStarted = now end
				else
					activity.started = state.navStarted
				end
				appendEvent("ACTION", label)
			end
			activity.label, activity.expires, activity.target = label, now + 6, target
		end
		logger.clearNav = function()
			if state then
				state.navDest = nil
				state.navTarget = nil
				state.navStep = nil
				state.navStarted = nil
			end
			logger.endAction("Move > ")
		end
		logger.endAction = function(prefix)
			if string.sub(activity.label,1,#prefix) == prefix then
				activity.expires, activity.target = 0, nil
				appendEvent("END", activity.label)
				activity.label = ""
			end
		end
		logger.noteStall = function(d, delay)
			motion.stalls += 1
			if logger.damage then logger.damage.stall() end
			appendEvent("STALL", string.format("%.1f studs, retry in %ds",d,delay))
			logger.observe("Token stalled",0.45)
		end

		logger.approachEnd = function(label,reason,elapsed,d)
			if reason == "stalled" or reason == "timeout" then
				motion.stalls += 1
				if logger.damage then logger.damage.stall() end
			end
			appendEvent("RESULT",string.format("%s %s %.2fs %.1f studs",label,reason,elapsed,d))
			logger.endAction(label)
		end
		logger.isMonitoring = function() return logger.hudVisible or rec.active end
		logger.dupePhase = function(kind, obj)
			if not logger.isMonitoring() then return end
			local charge = obj.Name == true and obj.ChargeStart
			local p = motion.prev
			local target = obj.Position
			local near = p and (p.X-target.X)^2 + (p.Z-target.Z)^2 <= 16
			local phase = charge and " / Charging" or near and " / Waiting" or " / Approaching"
			logger.observe(kind .. phase, 0.45, target)
			if charge then activity.started = charge end
		end
		-- Decision telemetry. Never rescan game objects or invoke filters for display.
		local scans = setmetatable({}, {__mode="k"})
		local trace = { changes={}, serial=0, moveAt=-100, at=-100 }
		local function owner(co)
			for name,thread in pairs(threads.list) do
				if thread==co and type(name)=="string" then return name end
			end
			return "unnamed"
		end
		logger.moveSource = function(source,goal,avoid)
			local damage=logger.damage
			if damage and damage.on and rec.active and enabled("Damage") then
				local co,now=coroutine.running(),os.clock()
				if damage.co~=co or not damage.ownerAt or now-damage.ownerAt>=1 then
					damage.co,damage.owner,damage.ownerAt=co,owner(co),now
				end
				damage.at,damage.source,damage.goal=now,source,goal
				damage.waitAt,damage.stallAt,damage.filtered,damage.blocked=nil,nil,0,0
				if type(avoid)=="table" and next(avoid) then damage.lastAvoid=now end
			end
			if not enabled("Movement") and not enabled("Token decisions") then return end
			if not logger.isMonitoring() then return end
			local co,now=coroutine.running(),os.clock()
			if co~=trace.co or source~=trace.source or now-trace.moveAt>1 then
				trace.co,trace.source,trace.owner=co,source,owner(co)
				appendEvent("MOVE",trace.owner.." / "..source)
			end
			trace.moveAt=now
		end
		logger.startPick = function(opts)
			if not enabled("Token decisions") then return end
			if not logger.isMonitoring() then return end
			scans[coroutine.running() or logger]={seen={},scope=opts.ignorefield and "All" or currentFieldName or "none",
				loot=opts.loot,ignore=opts.ignoreprio,stage="not scanned"}
		end
		logger.pickScan = function()
			return scans[coroutine.running() or logger]
		end
		local function switches(now)
			local list=trace.changes
			while list[1] and now-list[1]>=1 do table.remove(list,1) end
			return #list
		end
		logger.finishPick = function(kind,obj)
			local co=coroutine.running() or logger
			local scan=scans[co]
			if not scan then return end
			scans[co]=nil
			local now=os.clock()
			local ok,fail,reasons=0,0,{}
			local passedPriority,rejectedPriority=0,0
			for item,why in pairs(scan.seen) do
				local info=tokenSys.map[item.ID]
				if info and (info.cat1=="priotoken" or info.cat1=="priotokenloot") then
					if why==true then passedPriority+=1 else rejectedPriority+=1 end
				end
				if why==true then ok+=1 else
					fail+=1
					reasons[why]=(reasons[why] or 0)+1
				end
			end
			local parts={}
			for k,v in pairs(reasons) do table.insert(parts,k.." "..v) end
			table.sort(parts)
			local detail=#parts>0 and table.concat(parts,", ") or "-"
			local tag=kind or "none"
			local key=obj
			if kind=="Token" and obj then
				local info=tokenSys.map[obj.ID]
				tag=tostring(obj.Buff or (info and info.cat1) or "Token")
			end
			local changed=key~=trace.key or kind~=trace.kind
			if changed and key then
				if trace.key then table.insert(trace.changes,now) end
				trace.serial+=1
			end
			trace.key,trace.kind,trace.at=key,kind,now
			trace.scope,trace.detail=scan.scope,detail
			trace.summary=string.format("%s  |  Pass %d  Reject %d",scan.stage,ok,fail)
			local flags=(scan.loot and " loot" or "")..(scan.ignore and " ignoreprio" or "")
			local rate=switches(now)
			if rec.active and (changed or not trace.logged or now-trace.logged>=0.6) then
				trace.logged=now
				local pos=kind=="Token" and obj and obj.Position
				local point=pos and string.format(" XZ %.1f,%.1f",pos.X,pos.Z) or ""
				if pos and scan.root then point ..= string.format(" %.1f st",math.sqrt((pos.X-scan.root.X)^2+(pos.Z-scan.root.Z)^2)) end
				appendEvent("PICK",string.format("#%d %s%s | %s%s | %s | %s | changes/s %d",trace.serial,tag,point,scan.scope,flags,trace.summary.." | priority pass "..passedPriority.." reject "..rejectedPriority,detail,rate))
			end
		end
		local function readTrace(now)
			local fresh=now-trace.at<=1.5
			local field=fresh and trace.scope or currentFieldName or "none"
			local count,prio=0,0
			if tokenSys and tokenSys.map then
				for _,info in pairs(tokenSys.map) do
					if (field=="All" or info.field==field) and info.End>now then
						count+=1
						if info.cat1=="priotoken" or info.cat1=="priotokenloot" or info.cat2=="priotokenloot" then prio+=1 end
					end
				end
			end
			local move=now-trace.moveAt<1 and (trace.owner.." / "..trace.source) or "-"
			diagLines[1].Text=string.format("%s  |  Tokens %d  Priority %d",field,count,prio)
			diagLines[2].Text=fresh and trace.summary or "No recent selection"
			diagLines[3].Text="Rejected  "..(fresh and trace.detail or "-")
			diagLines[4].Text=string.format("Changes %d/s  |  Last move  %s",switches(now),move)
			return table.concat({diagLines[1].Text,diagLines[2].Text,diagLines[3].Text,diagLines[4].Text}," | ")
		end
		local function sample(now)
			local char = localPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			logger.damage.sync(hum)
			local p = root and root.Position
			local dt = now - motion.last
			if p and motion.prev and dt > 0 and dt < 1 and motion.root == root then
				local dx, dz = p.X-motion.prev.X, p.Z-motion.prev.Z
				motion.speed = math.sqrt(dx*dx+dz*dz)/dt
				motion.idle = motion.speed < 0.5 and motion.idle+dt or 0
			else
				motion.speed, motion.idle = 0, 0
			end
			motion.last, motion.prev, motion.root = now, p, root
			local current = now < activity.expires
			local action = current and activity.label or (now < activity.modeUntil and hudMode ~= "" and hudMode) or "Idle"
			local navFallback = false
			if not p or not hum or hum.Health <= 0 then action = "Waiting for character"
			elseif state and state.fasttween then action = "Rare token travel"
			elseif state and state.stop and not current then action = "Autofarm paused"
			elseif not current and motion.speed >= 0.5 then
				if state and state.navDest then
					action = "Move > " .. tostring(state.navDest)
					navFallback = true
				elseif now < activity.modeUntil and hudMode ~= "" then
					action = hudMode .. " (Moving)"
				elseif motion.field and motion.field ~= "-" then
					action = "Move @ " .. motion.field
				else
					action = "Moving"
				end
			end
			local timed = current and action == activity.label
			local navPrefix = string.sub(action, 1, 7) == "Move > "
			if (timed or navFallback) and navPrefix and state and state.navStep and state.navStep ~= "" then
				action ..= " " .. state.navStep
			end
			local distTarget = (timed and activity.target) or (navFallback and state and state.navTarget)
			if distTarget and p then
				local dx, dz = distTarget.X-p.X, distTarget.Z-p.Z
				action ..= string.format(" %.0fst",math.sqrt(dx*dx+dz*dz))
			end
			if timed then action ..= string.format(" %.1fs", now-activity.started) end
			hudAction = action
			local xyz = p and string.format("%.0f,%.0f,%.0f", p.X,p.Y,p.Z) or "-"
			local cs = localPlayer:FindFirstChild("CoreStats")
			local pol = cs and cs:FindFirstChild("Pollen")
			local cap = cs and cs:FindFirstChild("Capacity")
			local bag = pol and cap and cap.Value>0 and tostring(math.floor(100*pol.Value/cap.Value)).."%" or "-"
			if now-motion.lastStats >= 0.5 or not motion.field then
				motion.field = "-"
				if p and getFieldAt then
					local ok, zone = pcall(getFieldAt,p)
					if ok and zone then motion.field = zone.Name end
				end
			end
			local meta = string.format("%s  |  Bag %s  |  XYZ %s",motion.field,bag,xyz)
			local metrics = string.format("%d FPS  |  %.1f st/s  |  Still %.1fs  |  Stalls %d",motion.fps,motion.speed,motion.idle,motion.stalls)
			if now-motion.lastStats >= 0.5 then
				local names = {}
				for k,co in pairs(threads.list) do
					if type(k)=="string" and k~="Tooltip" and type(co)=="thread" and coroutine.status(co)~="dead" then
						table.insert(names,k)
					end
				end
				table.sort(names)
				tasksLbl.Text = "Active  " .. (#names>0 and table.concat(names,", ") or "-")
				local fields={}
				if enabled("Activity") then table.insert(fields,action) end
				if enabled("Movement") then table.insert(fields,metrics) end
				if enabled("Field & bag") then table.insert(fields,meta) end
				if enabled("Token decisions") then table.insert(fields,readTrace(now)) end
				if enabled("Tasks") then table.insert(fields,tasksLbl.Text) end
				if enabled("Star Saw") then
					safeSampleSaw(now)
					local v=tokenSys and tokenSys.sawState
					syncLine.Text=cfg.toys.sawSync and (logger.readStingerRoute(now)~="Toys" and "Sync  |  Inactive" or ("Sync  |  "..(v and v.status or "Waiting for farm")) ) or "Star Saw sync off"
				end
				if not pcall(reportObjects) then appendEvent("OBJECTS","read unavailable") end
				if #fields>0 then appendEvent("SAMPLE",table.concat(fields," | ")) end

				motion.lastStats = now
			end
			if hudFrame.Visible then
				hudTitle.Text = hudCollapsed and (enabled("Activity") and hudAction or "Atlas") or "Atlas  /  Activity"
				xyzBadge.Text = xyz
				actionLbl.Text = hudAction
				motionLbl.Text, metaLbl.Text = metrics, meta
				local isNavNow = string.sub(hudAction, 1, 7) == "Move > "
					or string.sub(hudAction, 1, 8) == "Glide > "
					or string.sub(hudAction, 1, 9) == "Cannon > "
					or string.sub(hudAction, 1, 6) == "Air > "
				statusDot.BackgroundColor3 = rec.active and Color3.fromRGB(226,114,114)
					or isNavNow and Color3.fromRGB(126,184,226)
					or (state and state.stop and not current) and Color3.fromRGB(148,158,172)
					or motion.idle>=1 and Color3.fromRGB(228,190,114)
					or Color3.fromRGB(131,213,167)
				updateButtons()
			end
			if rec.active and #rec.lines >= 3900 and not rec.busy then storeLog() updateButtons() end
		end

		local fpsStart = os.clock()
		local frameConn = RunService.RenderStepped:Connect(function()
			if not (hudFrame.Visible or rec.active) then return end
			motion.frames += 1
			local now = os.clock()
			if now-fpsStart >= 0.5 then
				motion.fps = math.round(motion.frames/(now-fpsStart))
				motion.frames, fpsStart = 0, now
			end
		end)
		boot.stopHud = function()
			frameConn:Disconnect()
			logger.damage.stop()
			stopRecording()
		end
		task.spawn(function()
			while ScreenGui and ScreenGui.Parent do
				if hudFrame.Visible or rec.active then
					local ok = pcall(sample, os.clock())
					if not ok then actionLbl.Text = "Waiting for data" hudTitle.Text = "Waiting for data" end
				else
					if sawProbe.primed or sawProbe.checked then resetSaw() end
					trace.key,trace.kind,trace.co,trace.at,trace.moveAt=nil,nil,nil,-100,-100
					table.clear(trace.changes)
					motion.prev, motion.root, motion.frames, fpsStart = nil,nil,0,os.clock()
				end
				task.wait(0.2)
			end
		end)
	end

	do
		local ImageButton2 = Instance.new("ImageButton")
		ImageButton2.Name = "Button"
		ImageButton2.BackgroundTransparency = 1
		ImageButton2.Image = "rbxasset://textures/ui/TopBar/iconBase.png"
		ImageButton2.Position = UDim2.new(0.5, -22, 0, 12)
		ImageButton2.Size = UDim2.new(0, 44, 0, 44)
		ImageButton2.Parent = ScreenGui
		ImageButton2.Visible = false
		local UICorner5 = Instance.new("UICorner")
		UICorner5.Name = "UICorner"
		UICorner5.CornerRadius = UDim.new(0, 6)
		UICorner5.Parent = ImageButton2
		local ImageLabel4 = Instance.new("ImageLabel")
		ImageLabel4.Name = "Image"
		ImageLabel4.BackgroundTransparency = 1
		ImageLabel4.Image = "rbxassetid://120901539385431"
		ImageLabel4.Position = UDim2.new(0, 8, 0, 8)
		ImageLabel4.Size = UDim2.new(0, 28, 0, 28)
		ImageLabel4.Parent = ImageButton2

		ImageButton2.InputBegan:Connect(function(n)
			if n.UserInputType == Enum.UserInputType.MouseButton1 or n.UserInputType == Enum.UserInputType.Touch then
				if not dragState then
					dragState = {}
				end

				dragState[ImageButton2] = { n.Position, ImageButton2.Position }
			end
		end)

		ImageButton2.MouseButton1Click:Connect(function()
			state.mobiletoggle = mobileToggleButton.Visible
			mobileToggleButton.Visible = not mobileToggleButton.Visible

			if cfg.misc.console then
				logger.toggle(mobileToggleButton.Visible)
			end
		end)
	end

	local UICorner5 = Instance.new("UICorner")
	UICorner5.CornerRadius = UDim.new(0, 5)
	UICorner5.Parent = ImageLabel

	do
		local clone = uiParts.bar:Clone()
		local indicator = clone.Indicator
		clone.Title.Text = title
		uiLook.titleLabel = clone.Title
		clone.Parent = ImageLabel

		clone.InputBegan:Connect(function(n)
			if n.UserInputType == Enum.UserInputType.MouseButton1 or n.UserInputType == Enum.UserInputType.Touch then
				if not dragState then
					dragState = {}
				end

				dragState[ImageLabel] = { n.Position, ImageLabel.Position }
			end
		end)

		indicator.MouseButton1Click:Connect(function()
			visible = not visible
			clone.Frame.Visible = visible
			TweenService:Create(ImageLabel, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = visible and UDim2.new(0, vector22.X, 0, vector22.Y) or UDim2.new(0, vector22.X, 0, 25) }):Play()
			TweenService:Create(indicator, TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Rotation = visible and 90 or 180 }):Play()
		end)
	end

	local Frame8 = Instance.new("Frame")
	Frame8.Name = "TabButtons"
	Frame8.BackgroundColor3 = color_2
	Frame8.BackgroundTransparency = 1
	Frame8.BorderSizePixel = 0
	Frame8.Position = UDim2.new(0, 0, 0, 25)
	Frame8.Size = UDim2.new(0, 90, 1, -25)
	Frame8.Parent = ImageLabel
	local ScrollingFrame = Instance.new("ScrollingFrame")
	ScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ScrollingFrame.BackgroundTransparency = 1
	ScrollingFrame.BorderSizePixel = 0
	ScrollingFrame.CanvasSize = UDim2.new()
	ScrollingFrame.ScrollBarThickness = 0
	ScrollingFrame.ScrollingDirection = Enum.ScrollingDirection.Y
	ScrollingFrame.Position = UDim2.new(0, 5, 0, 5)
	ScrollingFrame.Size = UDim2.new(1, 0, 1, 0)
	ScrollingFrame.Parent = Frame8
	local UIPadding2 = Instance.new("UIPadding")
	UIPadding2.PaddingRight = UDim.new(0, 10)
	UIPadding2.PaddingBottom = UDim.new(0, 10)
	UIPadding2.Parent = ScrollingFrame
	local UIListLayout3 = Instance.new("UIListLayout")
	UIListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout3.Padding = UDim.new(0, 4)
	UIListLayout3.Parent = ScrollingFrame

	if isDesktop then
		Frame8.BackgroundTransparency = 0
		ImageLabel.Size = UDim2.new(0, 750, 0, 400)
		vector2 = Vector2.new(750, 400)
		vector22 = Vector2.new(750, 400)
		local UICorner6 = Instance.new("UICorner")
		UICorner6.CornerRadius = UDim.new(0, 5)
		UICorner6.Parent = Frame8
	end

	local Frame9 = Instance.new("Frame")
	Frame9.Name = "Resize"
	Frame9.BackgroundTransparency = 1
	Frame9.BorderSizePixel = 0
	Frame9.Position = UDim2.new(1, -20, 1, -20)
	Frame9.Size = UDim2.new(0, 20, 0, 20)
	Frame9.Parent = ImageLabel
	Frame9.ZIndex = 2

	Frame9.InputBegan:Connect(function(n)
		if n.UserInputType == Enum.UserInputType.MouseButton1 or n.UserInputType == Enum.UserInputType.Touch then
			if not dragState then
				dragState = {}
			end

			dragState[ImageLabel] = "resize"
		end
	end)

	uiLook.sidebar = { frame = Frame8, transparency = Frame8.BackgroundTransparency }

	if _G.background then
		Frame8.BackgroundTransparency = 0.5
	end

	uiLook.apply = function(look)
		-- UI color: recolor everything currently using the old accent color, then future elements use the new one
		local newColor = look.custom and Color3.fromRGB(tonumber(look.r) or 0, tonumber(look.g) or 0, tonumber(look.b) or 0) or Color3.fromRGB(0, 0, 0)

		if newColor ~= uicolor then
			local oldColor = uicolor

			local function recolor(root)
				if root:IsA("GuiObject") and root.BackgroundColor3 == oldColor then
					root.BackgroundColor3 = newColor
				end

				for _, descendant in ipairs(root:GetDescendants()) do
					if descendant:IsA("GuiObject") and descendant.BackgroundColor3 == oldColor then
						descendant.BackgroundColor3 = newColor
					end
				end
			end

			recolor(ScreenGui)

			for _, part in pairs(uiParts) do
				if typeof(part) == "Instance" and not part:IsDescendantOf(ScreenGui) then
					recolor(part)
				end
			end

			uicolor = newColor
			_G.uicolor = look.custom and newColor or nil
			_G.atlaslookcolor = look.custom and true or nil
		end

		-- Background image
		local background = type(look.background) == "string" and string.gsub(look.background, "%s", "") or ""

		if tonumber(background) then
			background = "rbxassetid://" .. background
		end

		if background ~= "" then
			ImageLabel.Image = background
			_G.background = background
			_G.atlaslookbackground = true

			if uiLook.sidebar then
				uiLook.sidebar.frame.BackgroundTransparency = 0.5
			end

			for _, folder in ipairs(uiLook.folders) do
				folder.frame.BackgroundColor3 = color_2
				folder.frame.BackgroundTransparency = 0.4
			end
		else
			ImageLabel.Image = ""
			_G.background = nil
			_G.atlaslookbackground = nil

			if uiLook.sidebar then
				uiLook.sidebar.frame.BackgroundTransparency = uiLook.sidebar.transparency
			end

			for _, folder in ipairs(uiLook.folders) do
				folder.frame.BackgroundColor3 = folder.color
				folder.frame.BackgroundTransparency = folder.transparency
			end
		end

		-- Title bar text
		if uiLook.titleLabel then
			uiLook.titleLabel.Text = type(look.title) == "string" and look.title ~= "" and look.title or uiLook.defaultTitle
		end
	end

	local Frame10 = Instance.new("Frame")
	Frame10.Name = "SearchBox"
	Frame10.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Frame10.BackgroundTransparency = 0.96
	Frame10.BorderSizePixel = 0
	Frame10.Size = UDim2.new(1, 0, 0, 23)
	Frame10.Parent = ScrollingFrame
	local Frame11 = Instance.new("Frame")
	Frame11.Name = "Divider"
	Frame11.BackgroundColor3 = Color3.fromRGB(56, 56, 56)
	Frame11.BorderSizePixel = 0
	Frame11.Position = UDim2.new(0, 0, 0, 28)
	Frame11.Size = UDim2.new(1, 0, 0, 2)
	Frame11.Parent = ScrollingFrame
	local UICorner6 = Instance.new("UICorner")
	UICorner6.CornerRadius = UDim.new(0, 4)
	UICorner6.Parent = Frame10
	local TextBox = Instance.new("TextBox")
	TextBox.BackgroundTransparency = 1
	TextBox.Font = Enum.Font.GothamBold
	TextBox.PlaceholderText = "Search"
	TextBox.PlaceholderColor3 = Color3.fromRGB(237, 237, 237)
	TextBox.Text = ""
	TextBox.TextColor3 = Color3.fromRGB(237, 237, 237)
	TextBox.TextSize = 11.5
	TextBox.Position = UDim2.new(0, 0, 0, 0)
	TextBox.Size = UDim2.new(1, 0, 0, 23)
	TextBox.Parent = Frame10
	local ImageLabel4 = Instance.new("ImageLabel")
	ImageLabel4.Name = "SearchIcon"
	ImageLabel4.BackgroundTransparency = 1
	ImageLabel4.Image = "rbxassetid://10734943674"
	ImageLabel4.Position = UDim2.new(0, 5, 0, 5)
	ImageLabel4.Size = UDim2.new(0, 12, 0, 12)
	ImageLabel4.Parent = Frame10

	TextBox.Changed:Connect(function()
		if #TextBox.Text > 0 and TextBox.Text ~= "Search" then
			for _, child in ipairs(ScrollingFrame:GetChildren()) do
				if child.Name == "TextButton" then
					child.Visible = string.find(string.lower(child.Text), string.lower(TextBox.Text), 1, true) ~= nil
				end
			end

			for _, fieldClone in pairs(fieldClones) do
				if string.find(string.lower(fieldClone[1]), string.lower(TextBox.Text), 1, true) then
					fieldClone[2].Visible = true
				end
			end
		else
			for _, child in ipairs(ScrollingFrame:GetChildren()) do
				if child.Name == "TextButton" then
					child.Visible = true
				end
			end
		end
	end)

	ui.AddTab = function(tabName, image, twoColumn, v71)
		local clone = uiParts.tabbutton:Clone()
		clone.Text = "        " .. tabName
		clone.Parent = ScrollingFrame
		clone.TabIcon.Image = image
		local ScrollingFrame2 = Instance.new("ScrollingFrame")
		ScrollingFrame2.Name = "Tab"
		ScrollingFrame2.AutomaticCanvasSize = Enum.AutomaticSize.Y
		ScrollingFrame2.BackgroundTransparency = 1
		ScrollingFrame2.BorderSizePixel = 0
		ScrollingFrame2.CanvasSize = UDim2.new()
		ScrollingFrame2.ScrollBarThickness = 5
		ScrollingFrame2.ScrollBarImageTransparency = 1
		ScrollingFrame2.ScrollingDirection = Enum.ScrollingDirection.Y
		ScrollingFrame2.VerticalScrollBarInset = Enum.ScrollBarInset.None
		ScrollingFrame2.Position = UDim2.new(0, 95, 0, 30)
		ScrollingFrame2.Size = UDim2.new(1, -95, 1, -30)
		uiParts[tabName] = ScrollingFrame2
		local UIPadding3 = Instance.new("UIPadding")
		UIPadding3.PaddingBottom = UDim.new(0, 5)
		UIPadding3.Parent = ScrollingFrame2
		local tabApi = {}
		local ScrollingFrame3 = nil
		local clone2 = nil
		local clone3 = uiParts.tab:Clone()
		clone3.Parent = ScrollingFrame2

		if not (not isDesktop or not twoColumn) then
			ScrollingFrame3 = Instance.new("ScrollingFrame")
			ScrollingFrame3.Name = "Tab"
			ScrollingFrame3.AutomaticCanvasSize = Enum.AutomaticSize.Y
			ScrollingFrame3.BackgroundTransparency = 1
			ScrollingFrame3.BorderSizePixel = 0
			ScrollingFrame3.CanvasSize = UDim2.new()
			ScrollingFrame3.ScrollBarThickness = 5
			ScrollingFrame3.ScrollBarImageTransparency = 1
			ScrollingFrame3.ScrollingDirection = Enum.ScrollingDirection.Y
			ScrollingFrame3.VerticalScrollBarInset = Enum.ScrollBarInset.None
			ScrollingFrame3.Position = UDim2.new(0.5, 47.5, 0, 30)
			ScrollingFrame2.Size = UDim2.new(0.5, -47.5, 1, -30)
			ScrollingFrame3.Size = ScrollingFrame2.Size
			local UIPadding4 = Instance.new("UIPadding")
			UIPadding4.PaddingBottom = UDim.new(0, 5)
			UIPadding4.Parent = ScrollingFrame3
			clone2 = uiParts.tab:Clone()
			clone2.Parent = ScrollingFrame3
			uiParts[tabName .. "2"] = ScrollingFrame3
		end

		clone.MouseEnter:Connect(function()
			if activeTabButton ~= clone then
				TweenService:Create(clone, TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { BackgroundTransparency = 0.93 }):Play()
			end
		end)

		clone.MouseLeave:Connect(function()
			if activeTabButton ~= clone then
				TweenService:Create(clone, TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { BackgroundTransparency = 0.96 }):Play()
			end
		end)

		clone.MouseButton1Click:Connect(function()
			if activeTabFrame and activeTabButton ~= clone then
				activeTabFrame.Parent = nil

				if activeTabFrame2 then
					activeTabFrame2.Parent = nil
				end

				TweenService:Create(activeTabButton, TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { BackgroundTransparency = 0.96 }):Play()
				TweenService:Create(clone, TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { BackgroundTransparency = 0.85 }):Play()
				ScrollingFrame2.Parent = ImageLabel
				activeTabButton = clone
				activeTabFrame = ScrollingFrame2

				if isDesktop and twoColumn then
					activeTabFrame2 = ScrollingFrame3
					ScrollingFrame3.Parent = ImageLabel
				end
			end
		end)

		if v71 then
			TweenService:Create(clone, TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { BackgroundTransparency = 0.85 }):Play()
			ScrollingFrame2.Parent = ImageLabel
			activeTabButton = clone
			activeTabFrame = ScrollingFrame2
		end

		tabApi.AddFolder = function(folderName, useRightColumn)
			local folderApi = {}
			local v76 = false
			local dropdowns = {}
			local openDropdownBoxes = {}
			local v79 = nil
			local clone4 = uiParts.folder:Clone()
			local textButton = clone4.TextButton
			local box = clone4.Box
			table.insert(uiLook.folders, { frame = clone4, color = clone4.BackgroundColor3, transparency = clone4.BackgroundTransparency })

			if _G.background then
				clone4.BackgroundColor3 = color_2
				clone4.BackgroundTransparency = 0.4

				if _G.uicolor then
					clone4.Frame.BackgroundColor3 = _G.uicolor
					textButton.BackgroundColor3 = _G.uicolor
				end
			end

			textButton.Text = "   " .. folderName
			clone4.Parent = isDesktop and useRightColumn and clone2 or clone3

			folderApi.AddHorizontalAlignment = function(n)
				local H = uiParts.ha:Clone()

				if n then
					H.Size = UDim2.new(1, 0, 0, n)
				end

				H.Parent = box
			end

			folderApi.AddLabel = function(n)
				local L = uiParts.label:Clone()
				L.Text = n
				L.Size = UDim2.new(1, 0, 0, 17)
				L.Parent = box
				table.insert(fieldClones, { n, clone })
				return L
			end

			folderApi.AddButton = function(text, callback, width)
				table.insert(fieldClones, { text, clone })
				local clone5 = uiParts.button:Clone()

				if width then
					clone5.Size = UDim2.new(0, width, 0, 20)
				end

				clone5.Text = text
				clone5.Parent = box

				clone5.MouseButton1Click:Connect(function()
					threadCount += 1

					threads:Add(threadCount, function()
						local ImageLabel5 = Instance.new("ImageLabel")
						ImageLabel5.Name = "Circle"
						ImageLabel5.BackgroundTransparency = 1
						ImageLabel5.Image = "rbxassetid://266543268"
						ImageLabel5.ImageTransparency = 0.5
						ImageLabel5.Parent = clone5
						local mouse = localPlayer:GetMouse()
						ImageLabel5.Position = UDim2.new(0, mouse.X - ImageLabel5.AbsolutePosition.X, 0, mouse.Y - ImageLabel5.AbsolutePosition.Y)
						local circleSize = clone5.AbsoluteSize.X > clone5.AbsoluteSize.Y and clone5.AbsoluteSize.X * 1.5 or clone5.AbsoluteSize.X < clone5.AbsoluteSize.Y and clone5.AbsoluteSize.Y * 1.5 or clone5.AbsoluteSize.X == clone5.AbsoluteSize.Y and clone5.AbsoluteSize.X * 1.5 or 0
						ImageLabel5:TweenSizeAndPosition(UDim2.new(0, circleSize, 0, circleSize), UDim2.new(0.5, -circleSize / 2, 0.5, -circleSize / 2), "Out", "Quad", 0.5, false, nil)
						local tween = TweenService:Create(ImageLabel5, TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { ImageTransparency = 1 })
						tween:Play()
						tween.Completed:Wait()
						ImageLabel5:Destroy()
					end)

					callback()
				end)
			end

			folderApi.AddSwitch = function(text, callback, configSource, configKey, options)
				local switchApi = {}
				local clone5 = uiParts.switch:Clone()
				local switch = clone5.Switch
				local title2 = switch.Title
				title2.Text = text
				clone5.Parent = box

				if not (not options or not options.Tooltip) then
					local ImageButton2 = Instance.new("ImageButton")
					ImageButton2.Name = "Indicator"
					ImageButton2.AutoButtonColor = false
					ImageButton2.BackgroundTransparency = 1
					ImageButton2.Image = "rbxassetid://10723415903"
					ImageButton2.ImageTransparency = 0.5
					ImageButton2.Position = UDim2.new(1, -15, 0, 2.5)
					ImageButton2.Size = UDim2.new(0, 15, 0, 15)
					ImageButton2.Parent = clone5

					ImageButton2.MouseButton1Click:Connect(function()
						ui.Notify(text, options.Tooltip)
					end)
				end

				local isOn = false
				local configTable = configSource and type(configSource) == "string" and cfg[configSource] or configSource

				if not (not configTable or not configTable[configKey]) then
					if not (not options or not options.Tween or cfg.vars.movement ~= "Walk") then
						ui.Notify(text, "Tween must be enabled in config tab")
						configTable[configKey] = false
						saveConfig()

						if callback then
							callback(false)
						end
					elseif not (not options or not options.Hook or not (not isfunctionhooked or not restorefunction or not setthreadidentity or not getthreadidentity or getthreadidentity() < 8)) then
						ui.Notify(text, "Your exploit does not support hooking functions")
						configTable[configKey] = false
						saveConfig()

						if callback then
							callback(false)
						end
					elseif not (not options or not options.FaceFires or cfg.face.fires) then
						ui.Notify(text, "Face fires must be enabled")
						configTable[configKey] = false
						saveConfig()
					elseif options and options.BeesmasUnlock and state.isBeesmasToyUnlocked and not state.isBeesmasToyUnlocked(options.BeesmasUnlock) then
						configTable[configKey] = false
						saveConfig()
						if callback then
							callback(false)
						end
					elseif not options or not options.Cannon or cfg.vars.movement ~= "Walk" or cfg.vars.cannon then
						if not options or not options.Group or localPlayer:IsInGroup(3982592) then
							isOn = true
							switch.Text = utf8.char(10003)

							if callback then
								callback(true)
							end
						else
							ui.Notify(text, "You must join the bss group")
							configTable[configKey] = false
							saveConfig()
						end
					else
						ui.Notify(text, "You must enable the red cannon")
						configTable[configKey] = false
						saveConfig()
					end
				end

				switch.MouseButton1Click:Connect(function()
					if not isOn and options and options.Tween and cfg.vars.movement == "Walk" then
						ui.Notify(text, "Tween must be enabled in config tab")
					elseif not isOn and options and options.Hook and (not isfunctionhooked or not restorefunction or not setthreadidentity or not getthreadidentity or getthreadidentity() < 8) then
						ui.Notify(text, "Your exploit does not support hooking functions")
					elseif not isOn and options and options.FaceFires and not cfg.face.fires then
						ui.Notify(text, "Face fires must be enabled")
					elseif not isOn and options and options.Cannon and cfg.vars.movement == "Walk" and not cfg.vars.cannon then
						ui.Notify(text, "You must enable the red cannon")
					elseif not isOn and options and options.Group and not localPlayer:IsInGroup(3982592) then
						ui.Notify(text, "You must join the bss group")
					elseif not isOn and options and options.Bee and not cfg.hive.bee then
						ui.Notify(text, "No bee selected")
					elseif not isOn and options and options.BeesmasUnlock and state.isBeesmasToyUnlocked then
						local unlocked, info = state.isBeesmasToyUnlocked(options.BeesmasUnlock)
						if not unlocked then
							local bearLabel = (type(info) == "table" and info.bear) or "Bear"
							ui.Notify(text, "Locked! Complete " .. bearLabel .. "'s Beesmas quest first.")
							return
						end
						isOn = not isOn
						switch.Text = isOn and utf8.char(10003) or ""

						if configSource then
							configTable[configKey] = isOn
							saveConfig()
						end

						if callback then
							callback(isOn)
						end
					else
						isOn = not isOn
						switch.Text = isOn and utf8.char(10003) or ""

						if configSource then
							configTable[configKey] = isOn
							saveConfig()
						end

						if callback then
							callback(isOn)
						end
					end
				end)

				switchApi.Set = function(newState)
					isOn = newState
					switch.Text = isOn and utf8.char(10003) or ""

					if configSource then
						configTable[configKey] = isOn
						saveConfig()
					end

					if callback then
						callback(isOn)
					end
				end

				switchApi.SetTitle = function(text2)
					title2.Text = text2
				end

				switchApi.IsVisible = function()
					return clone5.Visible
				end

				switchApi.SetVisible = function(visible2)
					clone5.Visible = visible2
				end

				table.insert(fieldClones, { text, clone })
				return switchApi
			end

			folderApi.AddTextBox = function(placeholderText, callback, text, skipInitialCallback, options)
				local textBoxApi = {}
				local clone5 = uiParts.textbox:Clone()
				local textBox = clone5.TextBox

				if not (not options or not options.Size) then
					clone5.Size = UDim2.new(0, options.Size, 0, 20)
				end

				textBox.PlaceholderText = placeholderText
				clone5.Parent = box

				textBox.FocusLost:Connect(function()
					if not options or not options.Number then
						callback(textBox.Text)
					else
						local numberValue = tonumber(textBox.Text)
						if not numberValue then
							textBox.Text = ""
							return
						end
						callback(numberValue)
					end

					if not (not options or not options.Clear) then
						textBox.Text = ""
					end
				end)

				if text then
					textBox.Text = text

					if not skipInitialCallback then
						callback(text)
					end
				end

				textBoxApi.Set = function(text2)
					if text2 then
						textBox.Text = text2
						callback(text2)
					end
				end

				table.insert(fieldClones, { placeholderText, clone })
				return textBoxApi
			end

			folderApi.AddDropdown = function(dropdownTitle, items, itemsAreKeyed, callback, configSource, configKey, options)
				local isOpen = false
				local selected = {}
				local itemButtons = {}
				local dropdownApi = {}
				local clone5 = uiParts.dropdown:Clone()

				if not (not options or not options.Width) then
					clone5.Size = UDim2.new(0, options.Width, 0, 20)
				end

				local box2 = clone5.Box
				local objects = box2.Objects
				local textButton2 = clone5.TextButton
				local indicator = textButton2.Indicator
				textButton2.Text = "   " .. dropdownTitle
				clone5.Parent = box
				local blacklist = options and options.Blacklist
				local multiple = options and options.Multiple
				local field = options and options.Field
				local planter = options and options.Planter
				local configTable = configSource and type(configSource) == "string" and cfg[configSource] or configSource

				if not multiple and not (not configTable or not configTable[configKey]) then
					local currentValue = configTable[configKey]
					textButton2.Text = "   " .. dropdownTitle .. ": " .. currentValue

					if callback then
						callback(currentValue, currentValue)
					end
				end

				dropdownApi.Set = function(newValue)
					if newValue then
						if not multiple or not itemsAreKeyed then
							if not multiple then
								textButton2.Text = "   " .. dropdownTitle .. ": " .. newValue
							else
								for _, itemName in ipairs(items) do
									local itemValue = newValue[itemName]
									selected[itemName] = itemValue

									if itemValue then
										for _, child in ipairs(objects:GetChildren()) do
											if child.ClassName == "TextButton" then
												if child.Text == "   " .. itemName then
													child.Text = "   " .. utf8.char(10003) .. " " .. itemName
												end
											end
										end
									end
								end
							end
						else
							for k in pairs(items) do
								local entryValue = newValue[k]
								selected[k] = entryValue

								if entryValue then
									for _, child in ipairs(objects:GetChildren()) do
										if child.ClassName == "TextButton" then
											if child.Text == "   " .. k then
												child.Text = "   " .. utf8.char(10003) .. " " .. k
											end
										end
									end
								end
							end
						end

						local previousValue = nil

						if configTable then
							previousValue = configTable[configKey]
							configTable[configKey] = newValue
							saveConfig()
						end

						if callback then
							callback(newValue, previousValue)
						end
					end
				end

				dropdownApi.Add = function(itemName, isSelected)
					local indentPrefix = "   "
					local selectedIndent = " "
					local TextButton3, ImageLabel5 = Instance.new("TextButton")

					if not field then
						if planter then
							indentPrefix = "       "
							selectedIndent = "      "
							ImageLabel5 = Instance.new("ImageLabel")
							ImageLabel5.BackgroundTransparency = 1
							ImageLabel5.Image = planterImages[itemName]
							ImageLabel5.Position = UDim2.new(0, isSelected and multiple and 20 or 5, 0.5, -7.5)
							ImageLabel5.Size = UDim2.new(0, 15, 0, 15)
							ImageLabel5.Parent = TextButton3
							ImageLabel5.ZIndex = 2
						end
					else
						indentPrefix = "       "
						selectedIndent = "      "
						ImageLabel5 = Instance.new("ImageLabel")
						ImageLabel5.BackgroundTransparency = 1
						ImageLabel5.Image = fieldImages[itemName]
						ImageLabel5.Position = UDim2.new(0, isSelected and multiple and 20 or 5, 0.5, -7.5)
						ImageLabel5.Size = UDim2.new(0, 15, 0, 15)
						ImageLabel5.Parent = TextButton3
						ImageLabel5.ZIndex = 2
					end

					TextButton3.Name = "DropdownButton"
					TextButton3.AutoButtonColor = false
					TextButton3.BackgroundTransparency = 1
					TextButton3.BackgroundColor3 = uicolor
					TextButton3.BorderSizePixel = 0
					TextButton3.Font = Enum.Font.GothamBold
					TextButton3.Text = isSelected and "   " .. utf8.char(10003) .. selectedIndent .. itemName or indentPrefix .. itemName
					TextButton3.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
					TextButton3.TextSize = 14
					TextButton3.TextXAlignment = Enum.TextXAlignment.Left
					TextButton3.Size = UDim2.new(1, 0, 0, 20)
					TextButton3.Parent = objects
					TextButton3.ZIndex = 2
					itemButtons[itemName] = { TextButton3, ImageLabel5, indentPrefix, selectedIndent }
					local UICorner7 = Instance.new("UICorner")
					UICorner7.Name = "UICorner"
					UICorner7.CornerRadius = UDim.new(0, 4)
					UICorner7.Parent = TextButton3

					TextButton3.MouseEnter:Connect(function()
						TextButton3.BackgroundTransparency = 0
					end)

					TextButton3.MouseLeave:Connect(function()
						TextButton3.BackgroundTransparency = 1
					end)

					if not multiple then
						TextButton3.MouseButton1Click:Connect(function()
							if not options or not options.Noupdate then
								textButton2.Text = "   " .. dropdownTitle .. ": " .. itemName
							end

							isOpen = false
							objects.CanvasSize = UDim2.new()
							TweenService:Create(clone5, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, options and options.Width or 200, 0, 20) }):Play()
							TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Rotation = isOpen and 90 or -90 }):Play()

							if not isOpen then
								if not isOpen then
									openDropdownBoxes[objects] = nil
								end
							else
								openDropdownBoxes[objects] = true
							end

							box2.Size = UDim2.new(1, 0, 1, isOpen and -25 or -20)
							local totalHeight = 0

							for k in pairs(openDropdownBoxes) do
								local contentHeight = (#k:GetChildren() - 2) * 20 + 5
								totalHeight += contentHeight > 160 and 160 or contentHeight
							end

							TweenService:Create(clone4, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(1, 0, 0, v79 + totalHeight) }):Play()
							local previousValue = nil

							if configTable then
								previousValue = configTable[configKey]
								configTable[configKey] = itemName
								saveConfig()
							end

							if callback then
								callback(itemName, previousValue)
							end
						end)
					else
						TextButton3.MouseButton1Click:Connect(function()
							selected[itemName] = not selected[itemName]
							local text = selected[itemName]

							if text then
								local selectedLabel = selectedIndent .. itemName
								text = "   " .. utf8.char(10003) .. selectedLabel
							end

							TextButton3.Text = text or indentPrefix .. itemName

							if ImageLabel5 then
								ImageLabel5.Position = UDim2.new(0, selected[itemName] and 20 or 5, 0.5, -7.5)
							end

							local newSelection = {}

							for k, enabled in pairs(selected) do
								if not ((not blacklist or enabled) and not (not blacklist and enabled)) then
									newSelection[k] = true
								end
							end

							local previousValue = configTable[configKey]
							configTable[configKey] = newSelection
							saveConfig()

							if callback then
								callback(newSelection, previousValue)
							end
						end)
					end
				end

				dropdownApi.SyncFromConfig = function()
					if not multiple or not configTable then
						return
					end

					local stored = configTable[configKey] or {}

					for itemName, info in pairs(itemButtons) do
						local on = stored[itemName]

						if blacklist then
							on = not on
						end

						on = on and true or false
						selected[itemName] = on
						info[1].Text = on and "   " .. utf8.char(10003) .. info[4] .. itemName or info[3] .. itemName

						if info[2] then
							info[2].Position = UDim2.new(0, on and 20 or 5, 0.5, -7.5)
						end
					end
				end

				dropdownApi.Remove = function(itemName)
					for _, child in ipairs(objects:GetChildren()) do
						if not (child.ClassName ~= "TextButton" or child.Text ~= "   " .. itemName) then
							child:Destroy()
							break
						end
					end
				end

				dropdownApi.SetTitle = function(newTitle)
					textButton2.Text = "   " .. newTitle
					dropdownTitle = newTitle
				end

				dropdownApi.SetValue = function(newValue)
					textButton2.Text = "   " .. dropdownTitle .. ": " .. newValue
				end

				dropdownApi.IsVisible = function()
					return clone5.Visible
				end

				dropdownApi.SetVisible = function(visible2)
					clone5.Visible = visible2
				end

				dropdownApi.Toggle = function(open)
					if #objects:GetChildren() - 2 > 0 then
						isOpen = open
						local contentHeight = 0

						if not isOpen then
							objects.CanvasSize = UDim2.new()
						else
							contentHeight = (#objects:GetChildren() - 2) * 20 + 5

							if contentHeight > 160 then
								objects.CanvasSize = UDim2.new(1, 0, 1, contentHeight - 160)
								contentHeight = 160
							end
						end

						TweenService:Create(clone5, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, options and options.Width or 200, 0, contentHeight + 20) }):Play()
						TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Rotation = isOpen and 90 or -90 }):Play()

						if not isOpen then
							if not isOpen then
								openDropdownBoxes[objects] = nil
							end
						else
							openDropdownBoxes[objects] = true
						end

						local totalHeight = 0

						for k in pairs(openDropdownBoxes) do
							local itemHeight = (#k:GetChildren() - 2) * 20 + 5

							if itemHeight > 160 then
								itemHeight = 160
							end

							totalHeight += itemHeight
						end

						box2.Size = UDim2.new(1, 0, 1, isOpen and -25 or -20)
						TweenService:Create(clone4, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(1, 0, 0, v79 + totalHeight) }):Play()
					end
				end

				textButton2.MouseButton1Click:Connect(function()
					dropdownApi.Toggle(not isOpen)
				end)

				threadCount += 1

				threads:Add(threadCount, function()
					if not (not options or not options.Start) then
						dropdownApi.Add(options.Start)
					end

					if items == "Players" then
						local Players = getService("Players")

						for _, player in Players:GetPlayers() do
							if player ~= localPlayer then
								dropdownApi.Add(player.Name)
							end
						end

						threadCount += 1

						connections:Add(threadCount, Players.PlayerAdded:Connect(function(n)
							dropdownApi.Add(n.Name)
						end))

						threadCount += 1

						connections:Add(threadCount, Players.PlayerRemoving:Connect(function(n)
							dropdownApi.Remove(n.Name)
						end))
					elseif not multiple then
						if not items or not itemsAreKeyed then
							if items then
								for _, item in ipairs(items) do
									dropdownApi.Add(item)
									task.wait(0.01)
								end
							end
						else
							local keys = {}

							for k in pairs(items) do
								table.insert(keys, k)
							end

							table.sort(keys)

							for _, key in ipairs(keys) do
								dropdownApi.Add(key)
								task.wait(0.01)
							end
						end
					elseif not blacklist and not (not configTable or not configTable[configKey]) then
						local savedSelection = configTable[configKey]

						if not itemsAreKeyed then
							for _, itemKey in ipairs(items) do
								local itemValue = savedSelection[itemKey]
								selected[itemKey] = itemValue
								dropdownApi.Add(itemKey, itemValue)
								task.wait(0.01)
							end
						else
							local keys = {}

							for k in pairs(items) do
								table.insert(keys, k)
							end

							table.sort(keys)

							for _, key in ipairs(keys) do
								local itemValue = savedSelection[key]
								selected[key] = itemValue
								dropdownApi.Add(key, itemValue)
								task.wait(0.01)
							end
						end

						if callback then
							callback(savedSelection)
						end
					elseif not blacklist then
						if not itemsAreKeyed then
							for _, item in ipairs(items) do
								selected[item] = false
								dropdownApi.Add(item)
								task.wait(0.01)
							end
						else
							local keys = {}

							for k in pairs(items) do
								table.insert(keys, k)
							end

							table.sort(keys)

							for _, key in ipairs(keys) do
								selected[key] = false
								dropdownApi.Add(key)
								task.wait(0.01)
							end
						end
					elseif not (not blacklist or not configTable or not configTable[configKey]) then
						local savedSelection = configTable[configKey]

						if not itemsAreKeyed then
							for _, itemKey in ipairs(items) do
								local itemValue = savedSelection[itemKey]
								selected[itemKey] = not itemValue
								dropdownApi.Add(itemKey, not itemValue)
								task.wait(0.01)
							end
						else
							local keys = {}

							for k in pairs(items) do
								table.insert(keys, k)
							end

							table.sort(keys)

							for _, key in ipairs(keys) do
								local itemValue = savedSelection[key]
								selected[key] = not itemValue
								dropdownApi.Add(key, not itemValue)
								task.wait(0.01)
							end
						end
					elseif blacklist then
						if not itemsAreKeyed then
							for _, item in ipairs(items) do
								selected[item] = true
								dropdownApi.Add(item, true)
								task.wait(0.01)
							end
						else
							local keys = {}

							for k in pairs(items) do
								table.insert(keys, k)
							end

							table.sort(keys)

							for _, key in ipairs(keys) do
								selected[key] = true
								dropdownApi.Add(key, true)
								task.wait(0.01)
							end
						end
					end
				end)

				dropdowns[dropdownApi] = true
				table.insert(fieldClones, { dropdownTitle, clone })
				return dropdownApi
			end

			folderApi.AddSlider = function(sliderTitle, callback, minValue, maxValue, configSource, configKey, options)
				table.insert(fieldClones, { sliderTitle, clone })
				local sliderApi = {}
				local clone5 = uiParts.slider:Clone()
				clone5.Parent = box
				local button = clone5.Button
				local indicator = clone5.Indicator
				local value = clone5.Value
				local left = options and options.Left
				local decimal = options and options.Decimal
				local lastValue = nil
				local configTable = configSource and type(configSource) == "string" and cfg[configSource] or configSource
				local title2 = clone5.Title
				title2.Text = left and "   " .. sliderTitle or sliderTitle

				if left then
					title2.TextXAlignment = Enum.TextXAlignment.Left
					title2.Position = UDim2.new(0, 0, 0.5, -10)
				end

				local function v90(v91)
					local v92 = math.clamp(v91.Position.X - clone5.AbsolutePosition.X, 0, clone5.AbsoluteSize.X)
					local v93 = minValue + v92 / clone5.AbsoluteSize.X * (maxValue - minValue)
					TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, v92, 0, 20) }):Play()
					local text = decimal and math.round(v93 * 10) / 10 or math.floor(v93)
					value.Text = text
					configTable[configKey] = text
					saveConfig()
					local v94 = lastValue
					lastValue = text

					if not (not v94 or not callback or v94 == lastValue) then
						callback(lastValue)
					end
				end

				button.MouseButton1Down:Connect(function(n)
					if not dragState then
						dragState = {}
					end

					dragState[v90] = "slider"
				end)

				sliderApi.Set = function(newValue)
					local maxWidth = isDesktop and twoColumn and ImageLabel.AbsoluteSize.X * 0.5 - 47 - 5 - 10 - 15
					maxWidth = maxWidth or ImageLabel.AbsoluteSize.X - 95 - 5 - 10 - 15
					local clampedValue = math.clamp(tonumber(newValue) or 0, minValue, maxValue)
					TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, (clampedValue - minValue) / (maxValue - minValue) * maxWidth, 0, 20) }):Play()
					local text = decimal and math.round(clampedValue * 10) / 10 or math.floor(clampedValue)
					value.Text = text
					configTable[configKey] = text
					saveConfig()
					local previousValue = lastValue
					lastValue = text

					if not (not previousValue or not callback or previousValue == lastValue) then
						callback(lastValue)
					end
				end

				sliderApi.SetVisible = function(visible2)
					clone5.Visible = visible2
				end

				sliderApi.SetTitle = function(newTitle)
					title2.Text = "   " .. newTitle
				end

				if configSource then
					local storedValue = configTable[configKey]

					if storedValue then
						sliderApi.Set(storedValue)
					end
				end

				return sliderApi
			end

			folderApi.AddModal = function(n, y, o, Z, p)
				table.insert(fieldClones, { n, clone })
				local P = uiParts.button:Clone()
				P.Size = UDim2.new(0, o, 0, 20)
				P.Text = n
				P.Parent = box

				P.MouseButton1Click:Connect(function()
					ui.Modal(Z, y, p)
				end)
			end

			folderApi.AddAmuletModal = function(n, y, o)
				table.insert(fieldClones, { n, clone })
				local H = uiParts.button:Clone()
				H.Size = UDim2.new(0, 130, 0, 20)
				H.Text = "Configure Amulet"
				H.Parent = box

				H.MouseButton1Click:Connect(function()
					ui.AmuletModal(n, y, o)
				end)
			end

			folderApi.AddBeeModal = function(text, configKey, v81)
				local TextButton3 = Instance.new("TextButton")
				TextButton3.Name = "Button"
				TextButton3.AutoButtonColor = false
				TextButton3.BackgroundColor3 = uicolor
				TextButton3.ClipsDescendants = true
				TextButton3.Font = Enum.Font.GothamBold
				TextButton3.Text = text
				TextButton3.TextColor3 = Color3.new(1, 1, 1)
				TextButton3.TextSize = 13
				TextButton3.Size = UDim2.new(0, 110, 0, 20)
				TextButton3.Parent = box
				local UICorner7 = Instance.new("UICorner")
				UICorner7.Name = "UICorner"
				UICorner7.CornerRadius = UDim.new(0, 4)
				UICorner7.Parent = TextButton3

				TextButton3.MouseButton1Click:Connect(function()
					local beeSelection = configKey and cfg[configKey]
					local beeModels = ReplicatedStorage.BeeModels
					local Modal = ScreenGui:FindFirstChild("Modal")

					if Modal then
						Modal:Destroy()
					end

					local Frame12 = Instance.new("Frame")
					Frame12.Name = "Modal"
					Frame12.BackgroundColor3 = Color3.fromRGB(27, 27, 29)
					Frame12.BorderSizePixel = 0
					Frame12.Position = UDim2.new(0.5, -125, 0.125, 0)
					Frame12.Size = UDim2.new(0, 250, 0.75, 0)
					Frame12.Parent = ScreenGui
					local UICorner8 = Instance.new("UICorner")
					UICorner8.Name = "UICorner"
					UICorner8.CornerRadius = UDim.new(0, 4)
					UICorner8.Parent = Frame12
					local ScrollingFrame4 = Instance.new("ScrollingFrame")
					ScrollingFrame4.Name = "Box"
					ScrollingFrame4.AutomaticCanvasSize = Enum.AutomaticSize.Y
					ScrollingFrame4.BackgroundTransparency = 1
					ScrollingFrame4.BorderSizePixel = 0
					ScrollingFrame4.CanvasSize = UDim2.new()
					ScrollingFrame4.ScrollBarThickness = 6
					ScrollingFrame4.ScrollingDirection = Enum.ScrollingDirection.Y
					ScrollingFrame4.Size = UDim2.new(1, 0, 1, 0)
					ScrollingFrame4.Parent = Frame12
					local UIPadding4 = Instance.new("UIPadding")
					UIPadding4.Name = "UIPadding"
					UIPadding4.PaddingBottom = UDim.new(0, 5)
					UIPadding4.Parent = ScrollingFrame4
					local TextButton4 = Instance.new("TextButton")
					TextButton4.Name = "Close"
					TextButton4.AutoButtonColor = false
					TextButton4.BackgroundColor3 = color_4
					TextButton4.BorderSizePixel = 0
					TextButton4.Font = Enum.Font.GothamBold
					TextButton4.Text = "Close"
					TextButton4.TextColor3 = Color3.new(1, 1, 1)
					TextButton4.TextSize = 13
					TextButton4.Position = UDim2.new(0.5, -40, 1, -30)
					TextButton4.Size = UDim2.new(0, 80, 0, 20)
					TextButton4.Parent = Frame12
					local UICorner9 = Instance.new("UICorner")
					UICorner9.Name = "UICorner"
					UICorner9.CornerRadius = UDim.new(0, 4)
					UICorner9.Parent = TextButton4

					TextButton4.MouseButton1Click:Connect(function()
						Frame12:Destroy()
					end)

					local teamColors = { None = Color3.fromRGB(27, 42, 53), Red = Color3.fromRGB(234, 75, 71), Blue = Color3.fromRGB(91, 159, 237) }

					local beeTeams = {
						Rascal = "Red",
						Bumble = "Blue",
						Cool = "Blue",
						Rad = "Red",
						Looker = "Skip",
						Bubble = "Blue",
						Rage = "Red",
						Frosty = "Blue",
						Bucko = "Blue",
						Riley = "Red",
						Fire = "Red",
						Diamond = "Blue",
						Shy = "Red",
						Demon = "Red",
						Ninja = "Blue",
						Carpenter = "Skip",
						Cobalt = "Blue",
						Crimson = "Red",
						Vicious = "Blue",
						Festive = "Red",
						Tadpole = "Blue",
						Spicy = "Red",
						Buoyant = "Blue",
						Precise = "Red",
					}

					for i = 1, 5 do
						for i2 = 1, 10 do
							local cell = state.hive.Cells["C" .. i .. "," .. i2]

							if cell:FindFirstChild("Faceplate") then
								local team = beeTeams[string.gsub(cell.CellType.Value, "Bee", "")]
								local ImageButton2 = Instance.new("ImageButton")
								ImageButton2.Name = "Bee"
								ImageButton2.AutoButtonColor = false
								ImageButton2.BackgroundColor3 = cell.Backplate.Color
								ImageButton2.BorderSizePixel = 0
								ImageButton2.Image = beeModels[string.gsub(cell.CellType.Value, "Bee", "")].FaceTexture.Texture

								if team ~= "Skip" then
									ImageButton2.ImageColor3 = teamColors[team and team or "None"]
								end

								ImageButton2.Position = UDim2.new(0, 5 + (i - 1) * 35, 0, 320 - (i2 - 1) * 35)
								ImageButton2.Size = UDim2.new(0, 30, 0, 30)
								ImageButton2.Parent = ScrollingFrame4
								local text2 = nil
								local textColor3 = nil

								for _, child in ipairs(cell:GetChildren()) do
									if not (child.Name ~= "LevelPart" or child.SurfaceGui.TextLabel.Text == "☢️") then
										local textLabel = child.SurfaceGui.TextLabel
										text2 = textLabel.Text
										textColor3 = textLabel.TextColor3
										break
									end
								end

								local TextLabel3 = Instance.new("TextLabel")
								TextLabel3.Name = "Level"
								TextLabel3.BackgroundTransparency = 1
								TextLabel3.Font = Enum.Font.GothamBold
								TextLabel3.Text = text2 or "1"
								TextLabel3.TextColor3 = textColor3 or Color3.new(1, 1, 1)
								TextLabel3.TextSize = 10
								TextLabel3.TextStrokeTransparency = 0
								TextLabel3.TextXAlignment = Enum.TextXAlignment.Left
								TextLabel3.TextYAlignment = Enum.TextYAlignment.Bottom
								TextLabel3.Position = UDim2.new(0, 6 + (i - 1) * 35, 0, 320 - (i2 - 1) * 35)
								TextLabel3.Size = UDim2.new(0, 10, 0, 30)
								TextLabel3.Parent = ScrollingFrame4

								if cell:FindFirstChild("GiftedCell") then
									local TextLabel4 = Instance.new("TextLabel")
									TextLabel4.Name = "Gifted"
									TextLabel4.BackgroundTransparency = 1
									TextLabel4.Font = Enum.Font.GothamBold
									TextLabel4.Text = "★"
									TextLabel4.TextColor3 = Color3.fromRGB(255, 229, 0)
									TextLabel4.TextSize = 15
									TextLabel4.TextStrokeTransparency = 0
									TextLabel4.Position = UDim2.new(0, 5 + (i - 1) * 35, 0, 310 - (i2 - 1) * 35)
									TextLabel4.Size = UDim2.new(0, 10, 0, 30)
									TextLabel4.Parent = ScrollingFrame4
								end

								if not (not beeSelection or beeSelection[v81] ~= i .. "," .. i2) then
									local TextLabel4 = Instance.new("TextLabel")
									TextLabel4.Name = "Selected"
									TextLabel4.BackgroundTransparency = 1
									TextLabel4.Font = Enum.Font.GothamBold
									TextLabel4.Text = "Sel"
									TextLabel4.TextColor3 = textColor3 or Color3.new(1, 1, 1)
									TextLabel4.TextSize = 10
									TextLabel4.TextStrokeTransparency = 0
									TextLabel4.TextXAlignment = Enum.TextXAlignment.Right
									TextLabel4.TextYAlignment = Enum.TextYAlignment.Bottom
									TextLabel4.Position = UDim2.new(0, 24 + (i - 1) * 35, 0, 320 - (i2 - 1) * 35)
									TextLabel4.Size = UDim2.new(0, 10, 0, 30)
									TextLabel4.Parent = ScrollingFrame4
								end

								ImageButton2.MouseButton1Click:Connect(function()
									beeSelection[v81] = i .. "," .. i2
									saveConfig()
									Frame12:Destroy()
								end)
							end
						end
					end
				end)

				table.insert(fieldClones, { text, clone })
			end

			folderApi.Toggle = function(visible2, v80)
				if not (not v80 or isDesktop) then
					return
				end
				local measuredHeight = 37

				for _, child in ipairs(box:GetChildren()) do
					if child.ClassName ~= "UIPadding" then
						if child.ClassName ~= "UIListLayout" then
							if child.ClassName ~= "UICorner" then
								if child.Visible then
									measuredHeight += child.Size.Y.Offset + 4
								end
							end
						end
					end
				end

				if not v79 then
					v79 = measuredHeight
				end

				clone4.Frame.Visible = visible2
				box.BackgroundTransparency = visible2 and 0.96 or 1
				box.ClipsDescendants = not visible2
				v76 = visible2
				TweenService:Create(clone4, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = visible2 and UDim2.new(1, 0, 0, measuredHeight) or UDim2.new(1, 0, 0, 23) }):Play()
				TweenService:Create(textButton.Indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Rotation = visible2 and 90 or 180 }):Play()
			end

			folderApi.Refresh = function()
				if v79 then
					for k in pairs(dropdowns) do
						k.Toggle(false)
					end

					local measuredHeight = 37

					for _, child in ipairs(box:GetChildren()) do
						if child.ClassName ~= "UIPadding" then
							if child.ClassName ~= "UIListLayout" then
								if child.ClassName ~= "UICorner" then
									if child.Visible then
										if child.Name ~= "Dropdown" then
											measuredHeight += child.Size.Y.Offset + 4
										else
											measuredHeight += 24
										end
									end
								end
							end
						end
					end

					v79 = measuredHeight
					TweenService:Create(clone4, TweenInfo.new(0, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = v76 and UDim2.new(1, 0, 0, measuredHeight) or v }):Play()
				end
			end

			folderApi.SetVisible = function(visible2)
				clone4.Visible = visible2
			end

			textButton.MouseButton1Click:Connect(function()
				folderApi.Toggle(not v76)
			end)

			table.insert(fieldClones, { folderName, clone })
			return folderApi
		end

		return tabApi
	end

	ui.Modal = function(text, entryNames, entryInfo)
		local Modal = ScreenGui:FindFirstChild("Modal")

		if Modal then
			Modal:Destroy()
		end

		local clone = uiParts.modal:Clone()
		local close = clone.Close
		local box = clone.Box
		local search = box.Search
		search.Title.Text = text
		local textBox = search.TextBox
		clone.Parent = ScreenGui

		close.MouseButton1Click:Connect(function()
			clone:Destroy()
		end)

		textBox.Changed:Connect(function()
			for _, child in ipairs(box:GetChildren()) do
				if child.Name == "Frame" then
					if not string.find(string.lower(child.Switch.Title.Text), string.lower(textBox.Text), 1, true) then
						child.Visible = false
					else
						child.Visible = true
					end
				end
			end
		end)

		local bqbuyconf = nil

		if not (text ~= "BQs To Buy" or cfg.misc.bqbuyconf) then
			cfg.misc.bqbuyconf = {}
		elseif not (text ~= "BQs To Delete" or cfg.misc.bqdelconf) then
			cfg.misc.bqdelconf = {}
		elseif not (text ~= "Mutations" or cfg.hive.mutas3) then
			cfg.hive.mutas3 = {}
		elseif not (text ~= "RBC Materials" or cfg.rbc.materials) then
			cfg.rbc.materials = {}
		elseif text ~= "RBC Upgrades" or cfg.rbc.upgrades then
			if not (text ~= "Materials" or cfg.toys.materials2) then
				cfg.toys.materials2 = {}
			end
		else
			cfg.rbc.upgrades = {}
		end

		if text == "BQs To Buy" then
			bqbuyconf = cfg.misc.bqbuyconf
		elseif text == "BQs To Delete" then
			bqbuyconf = cfg.misc.bqdelconf
		elseif text == "Mutations" then
			bqbuyconf = cfg.hive.mutas3
		elseif text == "RBC Materials" then
			bqbuyconf = cfg.rbc.materials
		elseif text ~= "RBC Upgrades" then
			if text == "Materials" then
				bqbuyconf = cfg.toys.materials2
			end
		else
			bqbuyconf = cfg.rbc.upgrades
		end

		local function addEntry(itemName, itemConfig)
			local clone2 = uiParts.switch:Clone()
			clone2.Name = "Frame"
			local rowHeight = 45

			if text == "BQs To Delete" then
				rowHeight = 70
			elseif text == "RBC Upgrades" then
				rowHeight = 95
			elseif not (text ~= "RBC Materials" or itemName ~= "Stinger") then
				rowHeight = 120
			elseif text == "RBC Materials" then
				rowHeight = 70
			elseif text ~= "Materials" or itemName ~= "Stinger" then
				if text == "Materials" then
					rowHeight = 150
				end
			else
				rowHeight = 275
			end

			local itemInfo = entryInfo and entryInfo[itemName]
			clone2.Size = UDim2.new(1, 0, 0, rowHeight)
			clone2.Parent = box
			local isEnabled = false
			local switch = clone2.Switch
			switch.Title.Text = itemInfo and itemInfo[1] or itemName

			if not (not itemConfig or not itemConfig[1]) then
				switch.Text = utf8.char(10003)
				isEnabled = true
			end

			switch.MouseButton1Click:Connect(function()
				isEnabled = not isEnabled
				switch.Text = isEnabled and utf8.char(10003) or ""

				if not itemConfig and text == "Mutations" then
					bqbuyconf[itemName] = { isEnabled, itemInfo[2] }
					itemConfig = bqbuyconf[itemName]
				elseif not itemConfig and (text == "BQs To Buy" or text == "BQs To Delete") then
					local entryKey = itemName
					local newEntry = {}
					local enabledValue = isEnabled
					local deleteFlag = text == "BQs To Delete" and 1 or 0

					if text == "BQs To Delete" then
					end

					newEntry[1] = enabledValue
					newEntry[2] = deleteFlag
					newEntry[3] = nil
					bqbuyconf[entryKey] = newEntry
					itemConfig = bqbuyconf[itemName]
				elseif not itemConfig and not (text ~= "RBC Materials" or itemName ~= "Stinger") then
					bqbuyconf[itemName] = { isEnabled, 15, {}, {}, false }
					itemConfig = bqbuyconf[itemName]
				elseif not itemConfig and text == "RBC Materials" then
					bqbuyconf[itemName] = { isEnabled, 15, {} }
					itemConfig = bqbuyconf[itemName]
				elseif not itemConfig and text == "RBC Upgrades" then
					bqbuyconf[itemName] = { isEnabled, false, 100, false }
					itemConfig = bqbuyconf[itemName]
				elseif not itemConfig and not (text ~= "Materials" or itemName ~= "Stinger") then
					bqbuyconf[itemName] = { isEnabled, 15, false, false, false, false, false }
					itemConfig = bqbuyconf[itemName]
				elseif not itemConfig and text == "Materials" then
					bqbuyconf[itemName] = { isEnabled, 15, false, false, false, false }
					itemConfig = bqbuyconf[itemName]
				else
					itemConfig[1] = isEnabled
				end

				saveConfig()
			end)

			if text == "Mutations" then
				local clone3 = uiParts.slider:Clone()
				clone3.Position = UDim2.new(0, 0, 0, 25)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
				local button = clone3.Button
				local indicator = clone3.Indicator
				local value = clone3.Value
				local title2 = clone3.Title
				title2.Text = "   Minimum"
				title2.TextXAlignment = Enum.TextXAlignment.Left
				title2.Position = UDim2.new(0, 0, 0.5, -10)
				local sliderMin = itemInfo[2]
				local sliderMax = itemInfo[3]

				local function v79(v80)
					local v81 = math.clamp(v80.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
					TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, v81, 0, 20) }):Play()
					local text2

					if not (itemInfo[2] < 1) then
						text2 = math.floor(sliderMin + v81 / clone3.AbsoluteSize.X * (sliderMax - sliderMin))
					else
						text2 = math.floor((sliderMin + v81 / clone3.AbsoluteSize.X * (sliderMax - sliderMin)) * 100) / 100
					end

					value.Text = text2

					if not itemConfig then
						bqbuyconf[itemName] = { false, text2 }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[2] = text2
					end

					saveConfig()
				end

				button.MouseButton1Down:Connect(function(n)
					if not dragState then
						dragState = {}
					end

					dragState[v79] = "slider"
				end)

				local initialValue = itemConfig and itemConfig[2] or sliderMin
				value.Text = initialValue

				TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
					Size = UDim2.new(0, (math.clamp(tonumber(initialValue) or 0, sliderMin, sliderMax) - sliderMin) / (sliderMax - sliderMin) * clone3.AbsoluteSize.X, 0, 20),
				}):Play()
			elseif text == "BQs To Buy" then
				local clone3 = uiParts.slider:Clone()
				clone3.Position = UDim2.new(0, 0, 0, 25)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
				local button = clone3.Button
				local indicator = clone3.Indicator
				local value = clone3.Value
				local title2 = clone3.Title
				title2.Text = "   Minimum Potential To Buy"
				title2.TextXAlignment = Enum.TextXAlignment.Left
				title2.Position = UDim2.new(0, 0, 0.5, -10)

				local function v77(v78)
					local v79 = math.clamp(v78.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
					TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, v79, 0, 20) }):Play()
					local text2 = math.floor(0 + v79 / clone3.AbsoluteSize.X * 5) or 0
					value.Text = text2

					if not itemConfig then
						bqbuyconf[itemName] = { false, text2 }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[2] = text2
					end

					saveConfig()
				end

				button.MouseButton1Down:Connect(function(n)
					if not dragState then
						dragState = {}
					end

					dragState[v77] = "slider"
				end)

				local text2 = itemConfig and itemConfig[2] or 0
				value.Text = text2
				TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, (math.clamp(tonumber(text2) or 0, 0, 5) - 0) / 5 * clone3.AbsoluteSize.X, 0, 20) }):Play()
			elseif text == "BQs To Delete" then
				local alwaysDelete = false
				local switch2 = uiParts.switch:Clone().Switch
				switch2.Title.Text = "Always Delete"
				switch2.Position = UDim2.new(0, 0, 0, 25)
				switch2.Parent = clone2

				if not (not itemConfig or not itemConfig[3]) then
					switch2.Text = utf8.char(10003)
					alwaysDelete = true
				end

				switch2.MouseButton1Click:Connect(function()
					alwaysDelete = not alwaysDelete
					switch2.Text = alwaysDelete and utf8.char(10003) or ""

					if not itemConfig then
						bqbuyconf[itemName] = { false, current, alwaysDelete }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[3] = alwaysDelete
					end

					saveConfig()
				end)

				local clone3 = uiParts.slider:Clone()
				clone3.Position = UDim2.new(0, 0, 0, 50)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
				local button = clone3.Button
				local indicator = clone3.Indicator
				local value = clone3.Value
				local title2 = clone3.Title
				title2.Text = "   Minimum Potential To Keep"
				title2.TextXAlignment = Enum.TextXAlignment.Left
				title2.Position = UDim2.new(0, 0, 0.5, -10)

				local function v78(v79)
					local v80 = math.clamp(v79.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
					TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, v80, 0, 20) }):Play()
					local text2 = math.floor(1 + v80 / clone3.AbsoluteSize.X * 4) or 0
					value.Text = text2

					if not itemConfig then
						bqbuyconf[itemName] = { false, text2, false }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[2] = text2
					end

					saveConfig()
				end

				button.MouseButton1Down:Connect(function(n)
					if not dragState then
						dragState = {}
					end

					dragState[v78] = "slider"
				end)

				local text2 = itemConfig and itemConfig[2] or 1
				value.Text = text2
				TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, (math.clamp(tonumber(text2) or 0, 1, 5) - 1) / 4 * clone3.AbsoluteSize.X, 0, 20) }):Play()
			elseif text == "RBC Materials" then
				if itemName == "Stinger" then
					local autoStarSaw = false
					local switch2 = uiParts.switch:Clone().Switch
					switch2.Title.Text = "Auto Star Saw"
					switch2.Position = UDim2.new(0, 0, 0, 25)
					switch2.Parent = clone2

					if not (not itemConfig or not itemConfig[5]) then
						switch2.Text = utf8.char(10003)
						autoStarSaw = true
					end

					switch2.MouseButton1Click:Connect(function()
						autoStarSaw = not autoStarSaw
						switch2.Text = autoStarSaw and utf8.char(10003) or ""

						if not itemConfig then
							bqbuyconf[itemName] = { false, 15, false, false, autoStarSaw }
							itemConfig = bqbuyconf[itemName]
						else
							itemConfig[5] = autoStarSaw
						end

						saveConfig()
					end)
				end

				local clone3 = uiParts.slider:Clone()
				clone3.Position = UDim2.new(0, 0, 0, itemName == "Stinger" and 50 or 25)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
				local button = clone3.Button
				local indicator = clone3.Indicator
				local value = clone3.Value
				local title2 = clone3.Title
				title2.Text = "   Interval (" .. ((itemName == "Gumdrops" or itemName == "Stinger" or itemName == "Snowflake") and "secs)" or "mins)")
				title2.TextXAlignment = Enum.TextXAlignment.Left
				title2.Position = UDim2.new(0, 0, 0.5, -10)

				local function v77(v78)
					local v79 = math.clamp(v78.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
					TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, v79, 0, 20) }):Play()
					local text2 = math.floor(1 + v79 / clone3.AbsoluteSize.X * 59) or 0
					value.Text = text2

					if not itemConfig and itemName == "Stinger" then
						bqbuyconf[itemName] = { false, text2, false, false, false }
						itemConfig = bqbuyconf[itemName]
					elseif not itemConfig then
						bqbuyconf[itemName] = { false, text2, false }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[2] = text2
					end

					saveConfig()
				end

				button.MouseButton1Down:Connect(function(n)
					if not dragState then
						dragState = {}
					end

					dragState[v77] = "slider"
				end)

				local text2 = itemConfig and itemConfig[2] or 15
				value.Text = text2
				TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, (math.clamp(tonumber(text2) or 0, 1, 60) - 1) / 59 * clone3.AbsoluteSize.X, 0, 20) }):Play()
				local roundsDropdown = nil

				if itemName == "Stinger" then
					local clone4 = uiParts.dropdown:Clone()
					clone4.Position = UDim2.new(0, 0, 0, 75)
					clone4.Parent = clone2
					local textButton = clone4.TextButton
					textButton.Text = "   Mobs To Use For"
					local box2 = clone4.Box
					local objects = box2.Objects
					local indicator2 = textButton.Indicator
					local savedMobs = itemConfig and itemConfig[4] or nil
					local isOpen = false
					local selected = {}

					local function addOption(optionName, isSelected)
						local TextButton3 = Instance.new("TextButton")
						TextButton3.Name = "DropdownButton"
						TextButton3.AutoButtonColor = false
						TextButton3.BackgroundTransparency = 1
						TextButton3.BackgroundColor3 = uicolor
						TextButton3.BorderSizePixel = 0
						TextButton3.Font = Enum.Font.GothamBold
						TextButton3.Text = isSelected and "   " .. utf8.char(10003) .. " " .. optionName or "   " .. optionName
						TextButton3.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
						TextButton3.TextSize = 14
						TextButton3.TextXAlignment = Enum.TextXAlignment.Left
						TextButton3.Size = UDim2.new(1, 0, 0, 20)
						TextButton3.Parent = objects
						TextButton3.ZIndex = 2
						local UICorner7 = Instance.new("UICorner")
						UICorner7.Name = "UICorner"
						UICorner7.CornerRadius = UDim.new(0, 4)
						UICorner7.Parent = TextButton3

						TextButton3.MouseEnter:Connect(function()
							TextButton3.BackgroundTransparency = 0
						end)

						TextButton3.MouseLeave:Connect(function()
							TextButton3.BackgroundTransparency = 1
						end)

						TextButton3.MouseButton1Click:Connect(function()
							selected[optionName] = not selected[optionName] or nil
							TextButton3.Text = "   " .. (selected[optionName] and utf8.char(10003) .. " " or "") .. optionName

							if not itemConfig then
								bqbuyconf[itemName] = { false, 15, false, { [optionName] = not selected[optionName] or nil }, false }
								itemConfig = bqbuyconf[itemName]
								savedMobs = itemConfig[4]
							elseif not savedMobs then
								itemConfig[4] = { [optionName] = not selected[optionName] or nil }
								savedMobs = itemConfig[4]
							else
								savedMobs[optionName] = not selected[optionName] or nil
							end

							saveConfig()
						end)
					end

					textButton.MouseButton1Click:Connect(function()
						if #objects:GetChildren() - 2 > 0 then
							isOpen = not isOpen
							local contentHeight = 0

							if not isOpen then
								objects.CanvasSize = UDim2.new()
							else
								contentHeight = (#objects:GetChildren() - 2) * 20 + 5

								if contentHeight > 160 then
									objects.CanvasSize = UDim2.new(1, 0, 1, contentHeight - 160)
									contentHeight = 160
								end
							end

							TweenService:Create(clone4, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, 200, 0, contentHeight + 20) }):Play()
							TweenService:Create(roundsDropdown, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Position = UDim2.new(0, 0, 0, isOpen and 100 + contentHeight or 100) }):Play()
							TweenService:Create(indicator2, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Rotation = isOpen and 90 or -90 }):Play()
							box2.Size = UDim2.new(1, 0, 1, isOpen and -25 or -20)
							TweenService:Create(clone2, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(1, 0, 0, rowHeight + contentHeight) }):Play()
						end
					end)

					for _, optionLabel in ipairs({
						"Field Cogmowers",
						"Quest Cogmowers",
						"Golden Cogmowers",
						"Field Mechsquitoes",
						"Quest Mechsquitoes",
						"Field Mega Mechsquitoes",
						"Quest Mega Mechsquitoes",
						"Cogturrets",
					}) do
						local wasSelected = savedMobs and savedMobs[optionLabel]
						selected[optionLabel] = not wasSelected
						addOption(optionLabel, not wasSelected)
					end
				end

				local clone4 = uiParts.dropdown:Clone()
				clone4.Position = UDim2.new(0, 0, 0, itemName == "Stinger" and 100 or 50)
				clone4.Parent = clone2
				roundsDropdown = clone4
				local textButton = clone4.TextButton
				textButton.Text = "   Rounds To Use At"
				local box2 = clone4.Box
				local objects = box2.Objects
				local indicator2 = textButton.Indicator
				local savedRounds = itemConfig and itemConfig[3] or nil
				local isOpen = false
				local selected = {}

				local function addOption(optionName, isSelected)
					local TextButton3 = Instance.new("TextButton")
					TextButton3.Name = "DropdownButton"
					TextButton3.AutoButtonColor = false
					TextButton3.BackgroundTransparency = 1
					TextButton3.BackgroundColor3 = uicolor
					TextButton3.BorderSizePixel = 0
					TextButton3.Font = Enum.Font.GothamBold
					TextButton3.Text = isSelected and "   " .. utf8.char(10003) .. " " .. optionName or "   " .. optionName
					TextButton3.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
					TextButton3.TextSize = 14
					TextButton3.TextXAlignment = Enum.TextXAlignment.Left
					TextButton3.Size = UDim2.new(1, 0, 0, 20)
					TextButton3.Parent = objects
					TextButton3.ZIndex = 2
					local UICorner7 = Instance.new("UICorner")
					UICorner7.Name = "UICorner"
					UICorner7.CornerRadius = UDim.new(0, 4)
					UICorner7.Parent = TextButton3

					TextButton3.MouseEnter:Connect(function()
						TextButton3.BackgroundTransparency = 0
					end)

					TextButton3.MouseLeave:Connect(function()
						TextButton3.BackgroundTransparency = 1
					end)

					TextButton3.MouseButton1Click:Connect(function()
						selected[optionName] = not selected[optionName] or nil
						TextButton3.Text = "   " .. (selected[optionName] and utf8.char(10003) .. " " or "") .. optionName

						if not itemConfig and itemName == "Stinger" then
							bqbuyconf[itemName] = { false, 15, { [optionName] = not selected[optionName] or nil }, false, false }
							itemConfig = bqbuyconf[itemName]
							savedRounds = itemConfig[3]
						elseif not itemConfig then
							bqbuyconf[itemName] = { false, 15, { [optionName] = not selected[optionName] or nil } }
							itemConfig = bqbuyconf[itemName]
							savedRounds = itemConfig[3]
						elseif not savedRounds then
							itemConfig[3] = { [optionName] = not selected[optionName] or nil }
							savedRounds = itemConfig[3]
						else
							savedRounds[optionName] = not selected[optionName] or nil
						end

						saveConfig()
					end)
				end

				textButton.MouseButton1Click:Connect(function()
					if #objects:GetChildren() - 2 > 0 then
						isOpen = not isOpen
						local contentHeight = 0

						if not isOpen then
							objects.CanvasSize = UDim2.new()
						else
							contentHeight = (#objects:GetChildren() - 2) * 20 + 5

							if contentHeight > 160 then
								objects.CanvasSize = UDim2.new(1, 0, 1, contentHeight - 160)
								contentHeight = 160
							end
						end

						TweenService:Create(clone4, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, 200, 0, contentHeight + 20) }):Play()
						TweenService:Create(indicator2, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Rotation = isOpen and 90 or -90 }):Play()
						box2.Size = UDim2.new(1, 0, 1, isOpen and -25 or -20)
						TweenService:Create(clone2, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(1, 0, 0, rowHeight + contentHeight) }):Play()
					end
				end)

				for i = 1, 25 do
					local optionLabel = "Round " .. i
					local wasSelected = savedRounds and savedRounds[optionLabel]
					selected[optionLabel] = not wasSelected
					addOption(optionLabel, not wasSelected)
				end
			elseif text ~= "RBC Upgrades" then
				if text == "Materials" then
					local clone3 = uiParts.slider:Clone()
					clone3.Position = UDim2.new(0, 0, 0, 25)
					clone3.Size = UDim2.new(1, 0, 0, 20)
					clone3.Parent = clone2
					local button = clone3.Button
					local indicator = clone3.Indicator
					local value = clone3.Value
					local title2 = clone3.Title
					title2.Text = "   Interval (" .. ((itemName == "Gumdrops" or itemName == "Stinger" or itemName == "Snowflake") and "secs)" or "mins)")
					title2.TextXAlignment = Enum.TextXAlignment.Left
					title2.Position = UDim2.new(0, 0, 0.5, -10)

					local function v77(v78)
						local v79 = math.clamp(v78.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
						TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, v79, 0, 20) }):Play()
						local text2 = math.floor(1 + v79 / clone3.AbsoluteSize.X * 59) or 0
						value.Text = text2

						if not itemConfig and itemName == "Stinger" then
							bqbuyconf[itemName] = { false, text2, false, false, false, false, false }
							itemConfig = bqbuyconf[itemName]
						elseif not itemConfig then
							bqbuyconf[itemName] = { false, text2, false, false, false, false }
							itemConfig = bqbuyconf[itemName]
						else
							itemConfig[2] = text2
						end

						saveConfig()
					end

					button.MouseButton1Down:Connect(function(n)
						if not dragState then
							dragState = {}
						end

						dragState[v77] = "slider"
					end)

					local text2 = itemConfig and itemConfig[2] or 15
					value.Text = text2
					local v78 = TweenService
					local create = TweenService.Create
					local v79 = indicator
					local tweenInfo = TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In)
					local v80 = {}
					local uDim2New = UDim2.new
					local v81 = 0
					v80.Size = uDim2New(v81, (math.clamp(tonumber(text2) or 0, 1, 60) - 1) / 59 * clone3.AbsoluteSize.X, 0, 20)
					create(v78, v79, tweenInfo, v80):Play()
					local useAfterInterval = false
					local switch2 = uiParts.switch:Clone().Switch
					switch2.Title.Text = "Use After Interval"
					switch2.Position = UDim2.new(0, 0, 0, 50)
					switch2.Parent = clone2

					if not (not itemConfig or not itemConfig[3]) then
						switch2.Text = utf8.char(10003)
						useAfterInterval = true
					end

					switch2.MouseButton1Click:Connect(function()
						useAfterInterval = not useAfterInterval
						switch2.Text = useAfterInterval and utf8.char(10003) or ""

						if not itemConfig and itemName == "Stinger" then
							bqbuyconf[itemName] = { false, 15, useAfterInterval, false, false, false, false }
							itemConfig = bqbuyconf[itemName]
						elseif not itemConfig then
							bqbuyconf[itemName] = { false, 15, useAfterInterval, false, false, false }
							itemConfig = bqbuyconf[itemName]
						else
							itemConfig[3] = useAfterInterval
						end

						saveConfig()
					end)

					if itemName == "Stinger" then
						local useUntilStarSaw = false
						local switch3 = uiParts.switch:Clone().Switch
						switch3.Title.Text = "Use Until Star Saw"
						switch3.Position = UDim2.new(0, 0, 0, 75)
						switch3.Parent = clone2

						if not (not itemConfig or not itemConfig[7]) then
							switch3.Text = utf8.char(10003)
							useUntilStarSaw = true
						end

						switch3.MouseButton1Click:Connect(function()
							useUntilStarSaw = not useUntilStarSaw
							switch3.Text = useUntilStarSaw and utf8.char(10003) or ""

							if not itemConfig then
								bqbuyconf[itemName] = { false, 15, false, false, false, false, useUntilStarSaw }
								itemConfig = bqbuyconf[itemName]
							else
								itemConfig[7] = useUntilStarSaw
							end

							saveConfig()
						end)

						local ImageButton2 = Instance.new("ImageButton")
						ImageButton2.Name = "Indicator"
						ImageButton2.AutoButtonColor = false
						ImageButton2.BackgroundTransparency = 1
						ImageButton2.Image = "rbxassetid://10723415903"
						ImageButton2.ImageTransparency = 0.5
						ImageButton2.Position = UDim2.new(1, -20, 0, 75)
						ImageButton2.Size = UDim2.new(0, 15, 0, 15)
						ImageButton2.Parent = clone2

						ImageButton2.MouseButton1Click:Connect(function()
							ui.Notify("Auto Star Saw", "This is only when 2nd SSA ability is active")
						end)
					-- Star Saw options share the existing Toys config.
					local function sawOption(key,caption,y,help)
						local toggle=uiParts.switch:Clone().Switch
						toggle.Name=key
						toggle.Title.Text=caption
						toggle.Position=UDim2.new(0,0,0,y)
						toggle.Text=cfg.toys[key] and utf8.char(10003) or ""
						toggle.Parent=clone2
						toggle.MouseButton1Click:Connect(function()
							cfg.toys[key]=not cfg.toys[key]
							toggle.Text=cfg.toys[key] and utf8.char(10003) or ""
							if key=="sawSync" and tokenSys and tokenSys.sawState then tokenSys.sawState.status=nil end
							saveConfig()
						end)
						local info=ImageButton2:Clone()
						info.Position=UDim2.new(1,-22,0,y)
						info.Parent=clone2
						info.Activated:Connect(function() ui.Notify(caption,help) end)
					end
					sawOption("sawSync","Synchronize Star Saw",175,"Enable Stinger, Use Until Star Saw and a star above. Delay targets the time Star Saw activates after that star appears. At 0s it triggers as soon as ready.")
					local delaySlider=uiParts.slider:Clone()
					delaySlider.Name="sawDelay"
					delaySlider.Position=UDim2.new(0,0,0,200)
					delaySlider.Size=UDim2.new(1,0,0,20)
					delaySlider.Title.Text="   Activation Delay (secs)"
					delaySlider.Title.TextXAlignment=Enum.TextXAlignment.Left
					delaySlider.Title.Position=UDim2.new(0,0,0.5,-10)
					delaySlider.Parent=clone2
					local function drawDelay(n)
						delaySlider.Value.Text=tostring(n)
						delaySlider.Indicator.Size=UDim2.new(n/45,0,0,20)
					end
					local function changeDelay(input)
						local width=delaySlider.AbsoluteSize.X
						if not delaySlider.Parent or width<=0 then return end
						local n=math.round(math.clamp((input.Position.X-delaySlider.AbsolutePosition.X)/width,0,1)*45)
						if n~=cfg.toys.sawDelay then
							cfg.toys.sawDelay=n
							drawDelay(n)
							saveConfig()
						end
					end
					drawDelay(math.clamp(tonumber(cfg.toys.sawDelay) or 0,0,45))
					delaySlider.Button.InputBegan:Connect(function(input)
						if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
							dragState=dragState or {}
							dragState[changeDelay]="slider"
							changeDelay(input)
						end
					end)
					sawOption("sawPrep","Pre-stack Star Saw",225,"Uses Stingers before the selected star appears to reach 2/3. Cooldown may delay activation.")
					sawOption("sawRepeat","Reactivate Star Saw",250,"May use two more Stingers during Star Saw. Waits 30 seconds before trying to activate again within the same aura.")
					end

					local usePopStar = false
					local switch3 = uiParts.switch:Clone().Switch
					switch3.Title.Text = "Use When Pop Star"
					local uDim2New2 = UDim2.new
					local v84 = 0
					switch3.Position = uDim2New2(v84, 0, 0, itemName == "Stinger" and 100 or 75)
					switch3.Parent = clone2

					if not (not itemConfig or not itemConfig[4]) then
						switch3.Text = utf8.char(10003)
						usePopStar = true
					end

					switch3.MouseButton1Click:Connect(function()
						usePopStar = not usePopStar
						switch3.Text = usePopStar and utf8.char(10003) or ""

						if not itemConfig and itemName == "Stinger" then
							bqbuyconf[itemName] = { false, 15, false, usePopStar, false, false, false }
							itemConfig = bqbuyconf[itemName]
						elseif not itemConfig then
							bqbuyconf[itemName] = { false, 15, false, usePopStar, false, false }
							itemConfig = bqbuyconf[itemName]
						else
							itemConfig[4] = usePopStar
						end

						saveConfig()
					end)

					local useScorchingStar = false
					local switch4 = uiParts.switch:Clone().Switch
					switch4.Title.Text = "Use When Scorching Star"
					switch4.Position = UDim2.new(v84, 0, 0, itemName == "Stinger" and 125 or 100)
					switch4.Parent = clone2

					if not (not itemConfig or not itemConfig[5]) then
						switch4.Text = utf8.char(10003)
						useScorchingStar = true
					end

					switch4.MouseButton1Click:Connect(function()
						useScorchingStar = not useScorchingStar
						switch4.Text = useScorchingStar and utf8.char(10003) or ""

						if not itemConfig and itemName == "Stinger" then
							bqbuyconf[itemName] = { false, 15, false, false, useScorchingStar, false, false }
							itemConfig = bqbuyconf[itemName]
						elseif not itemConfig then
							bqbuyconf[itemName] = { false, 15, false, false, useScorchingStar, false }
							itemConfig = bqbuyconf[itemName]
						else
							itemConfig[5] = useScorchingStar
						end

						saveConfig()
					end)

					local useGummyStar = false
					local switch5 = uiParts.switch:Clone().Switch
					switch5.Title.Text = "Use When Gummy Star"
					switch5.Position = UDim2.new(v84, 0, 0, itemName == "Stinger" and 150 or 125)
					switch5.Parent = clone2

					if not (not itemConfig or not itemConfig[6]) then
						switch5.Text = utf8.char(10003)
						useGummyStar = true
					end

					switch5.MouseButton1Click:Connect(function()
						useGummyStar = not useGummyStar
						switch5.Text = useGummyStar and utf8.char(10003) or ""

						if not itemConfig and itemName == "Stinger" then
							bqbuyconf[itemName] = { false, 15, false, false, false, useGummyStar, false }
							itemConfig = bqbuyconf[itemName]
						elseif not itemConfig then
							bqbuyconf[itemName] = { false, 15, false, false, false, useGummyStar }
							itemConfig = bqbuyconf[itemName]
						else
							itemConfig[6] = useGummyStar
						end

						saveConfig()
					end)
				end
			else
				local lockUpgrade = false
				local switch2 = uiParts.switch:Clone().Switch
				switch2.Title.Text = "Lock Upgrade"
				switch2.Position = UDim2.new(0, 0, 0, 25)
				switch2.Parent = clone2

				if not (not itemConfig or not itemConfig[2]) then
					switch2.Text = utf8.char(10003)
					lockUpgrade = true
				end

				switch2.MouseButton1Click:Connect(function()
					lockUpgrade = not lockUpgrade
					switch2.Text = lockUpgrade and utf8.char(10003) or ""

					if not itemConfig then
						bqbuyconf[itemName] = { false, lockUpgrade, 100, false }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[2] = lockUpgrade
					end

					saveConfig()
				end)

				local clone3 = uiParts.slider:Clone()
				clone3.Position = UDim2.new(0, 0, 0, 50)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
				local button = clone3.Button
				local indicator = clone3.Indicator
				local value = clone3.Value
				local title2 = clone3.Title
				title2.Text = "   Maximum Level"
				title2.TextXAlignment = Enum.TextXAlignment.Left
				title2.Position = UDim2.new(0, 0, 0.5, -10)

				local function v78(v79)
					local v80 = math.clamp(v79.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
					TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, v80, 0, 20) }):Play()
					local text2 = math.floor(1 + v80 / clone3.AbsoluteSize.X * 99) or 0
					value.Text = text2

					if not itemConfig then
						bqbuyconf[itemName] = { false, false, text2, false }
						itemConfig = bqbuyconf[itemName]
					else
						itemConfig[3] = text2
					end

					saveConfig()
				end

				button.MouseButton1Down:Connect(function(n)
					if not dragState then
						dragState = {}
					end

					dragState[v78] = "slider"
				end)

				local text2 = itemConfig and itemConfig[3] or 100
				value.Text = text2
				TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, (math.clamp(tonumber(text2) or 0, 1, 100) - 1) / 99 * clone3.AbsoluteSize.X, 0, 20) }):Play()
				local clone4 = uiParts.dropdown:Clone()
				clone4.Position = UDim2.new(0, 0, 0, 75)
				clone4.Parent = clone2
				local textButton = clone4.TextButton
				textButton.Text = "   Rounds To Buy At"
				local box2 = clone4.Box
				local objects = box2.Objects
				local indicator2 = textButton.Indicator
				local savedRounds = itemConfig and itemConfig[4] or nil
				local isOpen = false
				local selected = {}

				local function addOption(optionName, isSelected)
					local TextButton3 = Instance.new("TextButton")
					TextButton3.Name = "DropdownButton"
					TextButton3.AutoButtonColor = false
					TextButton3.BackgroundTransparency = 1
					TextButton3.BackgroundColor3 = uicolor
					TextButton3.BorderSizePixel = 0
					TextButton3.Font = Enum.Font.GothamBold
					TextButton3.Text = isSelected and "   " .. utf8.char(10003) .. " " .. optionName or "   " .. optionName
					TextButton3.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
					TextButton3.TextSize = 14
					TextButton3.TextXAlignment = Enum.TextXAlignment.Left
					TextButton3.Size = UDim2.new(1, 0, 0, 20)
					TextButton3.Parent = objects
					TextButton3.ZIndex = 2
					local UICorner7 = Instance.new("UICorner")
					UICorner7.Name = "UICorner"
					UICorner7.CornerRadius = UDim.new(0, 4)
					UICorner7.Parent = TextButton3

					TextButton3.MouseEnter:Connect(function()
						TextButton3.BackgroundTransparency = 0
					end)

					TextButton3.MouseLeave:Connect(function()
						TextButton3.BackgroundTransparency = 1
					end)

					TextButton3.MouseButton1Click:Connect(function()
						selected[optionName] = not selected[optionName] or nil
						TextButton3.Text = "   " .. (selected[optionName] and utf8.char(10003) .. " " or "") .. optionName

						if not itemConfig then
							bqbuyconf[itemName] = { false, false, 100, { [optionName] = not selected[optionName] or nil } }
							itemConfig = bqbuyconf[itemName]
							savedRounds = itemConfig[4]
						elseif not savedRounds then
							itemConfig[4] = { [optionName] = not selected[optionName] or nil }
							savedRounds = itemConfig[4]
						else
							savedRounds[optionName] = not selected[optionName] or nil
						end

						saveConfig()
					end)
				end

				textButton.MouseButton1Click:Connect(function()
					if #objects:GetChildren() - 2 > 0 then
						isOpen = not isOpen
						local contentHeight = 0

						if not isOpen then
							objects.CanvasSize = UDim2.new()
						else
							contentHeight = (#objects:GetChildren() - 2) * 20 + 5

							if contentHeight > 160 then
								objects.CanvasSize = UDim2.new(1, 0, 1, contentHeight - 160)
								contentHeight = 160
							end
						end

						TweenService:Create(clone4, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, 200, 0, contentHeight + 20) }):Play()
						TweenService:Create(indicator2, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Rotation = isOpen and 90 or -90 }):Play()
						box2.Size = UDim2.new(1, 0, 1, isOpen and -25 or -20)
						TweenService:Create(clone2, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(1, 0, 0, rowHeight + contentHeight) }):Play()
					end
				end)

				for i = 1, 25 do
					local optionLabel = "Round " .. i
					local wasSelected = savedRounds and savedRounds[optionLabel]
					selected[optionLabel] = not wasSelected
					addOption(optionLabel, not wasSelected)
				end
			end
		end

		for _, entryName in ipairs(entryNames) do
			addEntry(entryName, bqbuyconf[entryName])
			task.wait(0.01)
		end

		local clone2 = uiParts.ha:Clone()
		clone2.Size = UDim2.new(1, 0, 0, 15)
		clone2.Parent = box
	end

	ui.AmuletModal = function(text, amuletKey, v70)
		local Modal = ScreenGui:FindFirstChild("Modal")

		if Modal then
			Modal:Destroy()
		end

		local clone = uiParts.modal:Clone()
		clone.Parent = ScreenGui
		local box = clone.Box
		local close = clone.Close
		local search = box.Search
		search.Title.Text = text
		search.TextBox:Destroy()

		close.MouseButton1Click:Connect(function()
			clone:Destroy()
		end)

		local tierList = { "Bronze", "Silver", "Gold", "Diamond" }

		if not cfg.amulet[amuletKey .. "4"] then
			cfg.amulet[amuletKey .. "4"] = {}
		end

		if not cfg.amulet[amuletKey .. "3"] then
			cfg.amulet[amuletKey .. "3"] = "Bronze"
		end

		local tierEntries = cfg.amulet[amuletKey .. "4"]
		local selectedTier = cfg.amulet[amuletKey .. "3"]

		if not state.amulets then
			local okAmulets, decodedAmulets = pcall(function()
				return HttpService:JSONDecode(game:HttpGet(getUrl("amulets.json")))
			end)
			if not okAmulets or type(decodedAmulets) ~= "table" then
				ui.Notify("Amulets", "Failed to load amulets.json")
				clone:Destroy()
				return
			end
			state.amulets = decodedAmulets
		end

		if text ~= "Stick Bug Amulet" then
			table.insert(tierList, "Supreme")
		end

		local amuletData = state.amulets[v70 and text or selectedTier .. " " .. text]
		if not amuletData then
			ui.Notify("Amulets", "Missing amulet data")
			clone:Destroy()
			return
		end
		local statRows = {}

		local function getStatSuffix(statText, v78)
			if string.find(statText, "+Passive:") then
				return "+Passive:"
			end

			if string.find(statText, "-%d*%%") then
				return "-%"
			end

			if string.find(statText, "%%") then
				return "+%"
			end
			return v78 == "Mul" and "x" or "+"
		end

		local function addStatRow(parent, v78, statConfig, text2, minValue, maxValue, stepSize, hasRequired, v84)
			local statEntry = statConfig[text2]
			local isPassive = string.find(text2, "Passive") ~= nil
			local clone2 = uiParts.switch:Clone()
			clone2.Name = "Frame"
			local uDim2New = UDim2.new
			local v87 = 1
			local v88 = 0
			local v89 = 0
			clone2.Size = uDim2New(v87, v88, v89, (isPassive and 20 or 45) + (hasRequired and 25 or 0) + (v84 and 25 or 0))
			clone2.Position = UDim2.new(0, 0, 0, v78)
			clone2.Parent = parent
			local isEnabled = false
			local switch = clone2.Switch
			switch.Title.Text = text2

			if not (not statEntry or not statEntry[1]) then
				switch.Text = utf8.char(10003)
				isEnabled = true
			end

			switch.MouseButton1Click:Connect(function()
				isEnabled = not isEnabled
				switch.Text = isEnabled and utf8.char(10003) or ""

				if not statEntry then
					local v91 = text2
					local newEntry = {}
					local v93 = isEnabled
					local v94 = false
					local v95 = not isPassive and minValue or nil
					newEntry[1] = v93
					newEntry[2] = v94
					newEntry[3] = v95
					statConfig[v91] = newEntry
					statEntry = statConfig[text2]
				else
					statEntry[1] = isEnabled
				end

				saveConfig()
			end)

			if hasRequired then
				local isRequired = false
				local switch2 = uiParts.switch:Clone().Switch
				switch2.Title.Text = "Required"
				switch2.Position = UDim2.new(0, 0, 0, 25)
				switch2.Parent = clone2

				if not (not statEntry or not statEntry[2]) then
					switch2.Text = utf8.char(10003)
					isRequired = true
				end

				switch2.MouseButton1Click:Connect(function()
					isRequired = not isRequired
					switch2.Text = isRequired and utf8.char(10003) or ""

					if not statEntry then
						statConfig[text2] = { false, isRequired, not isPassive and minValue or nil }
						statEntry = statConfig[text2]
					else
						statEntry[2] = isRequired
					end

					saveConfig()
				end)
			end

			if not isPassive then
				local clone3 = uiParts.slider:Clone()
				clone3.Position = UDim2.new(0, v89, 0, (hasRequired or v84) and 50 or 25)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
				local button = clone3.Button
				local indicator = clone3.Indicator
				local value = clone3.Value
				local title2 = clone3.Title
				title2.Text = "   Minimum"
				title2.TextXAlignment = Enum.TextXAlignment.Left
				title2.Position = UDim2.new(0, 0, 0.5, -10)

				local function v91(v92)
					local v93 = math.clamp(v92.Position.X - clone3.AbsolutePosition.X, 0, clone3.AbsoluteSize.X)
					TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, v93, 0, 20) }):Play()
					local text3 = math.floor(math.floor((minValue + v93 / clone3.AbsoluteSize.X * (maxValue - minValue)) / stepSize) * stepSize * 100) / 100
					value.Text = text3

					if not statEntry then
						statConfig[text2] = { false, false, text3 }
						statEntry = statConfig[text2]
					else
						statEntry[3] = text3
					end

					saveConfig()
				end

				button.MouseButton1Down:Connect(function(n)
					if not dragState then
						dragState = {}
					end

					dragState[v91] = "slider"
				end)

				local sliderValue = statEntry and statEntry[3] or minValue
				value.Text = sliderValue
				TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(0, (maxValue > minValue and (math.clamp(tonumber(sliderValue) or 0, minValue, maxValue) - minValue) / (maxValue - minValue) or 1) * clone3.AbsoluteSize.X, 0, 20) }):Play()
			end

			if v84 then
				local clone3 = uiParts.label:Clone()
				clone3.Text = "Chance: " .. v84 .. "%"
				clone3.Position = UDim2.new(0, 0, 0, isPassive and 50 or 75)
				clone3.Size = UDim2.new(1, 0, 0, 20)
				clone3.Parent = clone2
			end
		end

		local function buildPoolRows()
			for i, pool in ipairs(amuletData) do
				local Frame12 = Instance.new("Frame")
				Frame12.Name = "Frame"
				Frame12.BackgroundTransparency = 1
				Frame12.BorderSizePixel = 0
				local uDim2New = UDim2.new
				local v80 = 1
				local v81 = 0
				local v82 = 0
				Frame12.Size = uDim2New(v80, v81, v82, i == 1 and 60 or 80)
				Frame12.Parent = box
				table.insert(statRows, Frame12)
				local clone2 = uiParts.label:Clone()
				clone2.TextSize = 14
				local uDim2New2 = UDim2.new
				local v83 = 0
				clone2.Position = uDim2New2(v81, v82, v83, i == 1 and 0 or 20)
				clone2.Parent = Frame12

				if not pool.Pool then
					clone2.Text = "Pool " .. i
					local rowOffset = i == 1 and 15 or 35
					local chancePercent = pool.Chance and pool.Chance ~= 1 and math.floor(pool.Chance * 100 * 10) / 10

					if chancePercent then
						Frame12.Size = UDim2.new(1, 0, 0, i == 1 and 110 or 130)
					end

					local savedValues = tierEntries["P" .. i] or {}
					tierEntries["P" .. i] = savedValues
					local descSuffix = string.match(pool.Desc, "%s(.+)")
					addStatRow(Frame12, rowOffset, savedValues, getStatSuffix(pool.Desc, pool.Op) .. " " .. descSuffix, pool.Value[1], pool.Value[2] or pool.Value[1], pool.Resolution or 0.01, chancePercent and true, chancePercent)
					task.wait(0.01)
				else
					local rowOffset = i == 1 and 15 or 35

					for _, poolEntry in ipairs(pool.Pool) do
						if not pool.Chance and (not poolEntry.Chance or poolEntry.Chance == 1) then
							if pool.Select > 1 then
								v82 += 1
							end
						else
							v81 += 1
							v82 += 1
						end

						v83 += poolEntry.Type == "PlayerAbility" and 25 or 50
					end

					Frame12.Size = UDim2.new(1, 0, 0, (i == 1 and 15 or 35) + v83 + v81 * 25 + v82 * 25)

					if pool.Select > 1 then
						clone2.Text = "Pool " .. i .. ": " .. pool.Select .. " Mod(s)"
					else
						clone2.Text = "Pool " .. i
					end

					for _, poolEntry in ipairs(pool.Pool) do
						local savedValues = tierEntries["P" .. i] or {}
						tierEntries["P" .. i] = savedValues
						local descSuffix = string.match(poolEntry.Desc, "%s(.+)")
						local entryChance = poolEntry.Chance and poolEntry.Chance ~= 1 and math.floor(poolEntry.Chance * 100 * 10) / 10 or pool.Chance and math.floor(pool.Chance * 100 * 10) / 10
						addStatRow(Frame12, rowOffset, savedValues, getStatSuffix(poolEntry.Desc, poolEntry.Op) .. " " .. descSuffix, poolEntry.Value[1], poolEntry.Value[2] or poolEntry.Value[1], poolEntry.Resolution or 0.01, entryChance or pool.Select > 1, entryChance)
						rowOffset = rowOffset + (poolEntry.Type == "PlayerAbility" and 25 or 50) + ((entryChance or pool.Select > 1) and 25 or 0) + (entryChance and 25 or 0)
						task.wait(0.01)
					end
				end
			end

			local clone2 = uiParts.ha:Clone()
			clone2.Size = UDim2.new(1, 0, 0, 15)
			clone2.Parent = box
			table.insert(statRows, clone2)
		end

		if not v70 then
			local clone2 = uiParts.dropdown:Clone()
			clone2.Size = UDim2.new(1, 0, 0, 20)
			clone2.Parent = box
			local textButton = clone2.TextButton
			textButton.Text = "   Amulet Type: " .. selectedTier
			local box2 = clone2.Box
			local objects = box2.Objects
			local indicator = textButton.Indicator
			local isOpen = false

			local function toggleDropdown()
				isOpen = not isOpen
				local dropdownHeight = 0

				if not isOpen then
					objects.CanvasSize = UDim2.new()
				else
					dropdownHeight = (#objects:GetChildren() - 2) * 20 + 5

					if dropdownHeight > 160 then
						objects.CanvasSize = UDim2.new(1, 0, 1, dropdownHeight - 160)
						dropdownHeight = 160
					end
				end

				TweenService:Create(clone2, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Size = UDim2.new(1, 0, 0, dropdownHeight + 20) }):Play()
				TweenService:Create(indicator, TweenInfo.new(0.08, Enum.EasingStyle.Linear, Enum.EasingDirection.In), { Rotation = isOpen and 90 or -90 }):Play()
				box2.Size = UDim2.new(1, 0, 1, isOpen and -25 or -20)
			end

			local function addOption(optionName)
				local TextButton3 = Instance.new("TextButton")
				TextButton3.Name = "DropdownButton"
				TextButton3.AutoButtonColor = false
				TextButton3.BackgroundTransparency = 1
				TextButton3.BackgroundColor3 = uicolor
				TextButton3.BorderSizePixel = 0
				TextButton3.Font = Enum.Font.GothamBold
				TextButton3.Text = "   " .. optionName
				TextButton3.TextColor3 = Color3.new(0.784314, 0.784314, 0.784314)
				TextButton3.TextSize = 14
				TextButton3.TextXAlignment = Enum.TextXAlignment.Left
				TextButton3.Size = UDim2.new(1, 0, 0, 20)
				TextButton3.Parent = objects
				TextButton3.ZIndex = 2
				local UICorner7 = Instance.new("UICorner")
				UICorner7.Name = "UICorner"
				UICorner7.CornerRadius = UDim.new(0, 4)
				UICorner7.Parent = TextButton3

				TextButton3.MouseEnter:Connect(function()
					TextButton3.BackgroundTransparency = 0
				end)

				TextButton3.MouseLeave:Connect(function()
					TextButton3.BackgroundTransparency = 1
				end)

				TextButton3.MouseButton1Click:Connect(function()
					textButton.Text = "   Amulet Type: " .. optionName
					toggleDropdown()
					selectedTier = optionName
					amuletData = state.amulets[selectedTier .. " " .. text]

					for n = 1, #statRows do
						local n = table.remove(statRows)
						n:Destroy()
					end

					cfg.amulet[amuletKey .. "4"] = {}
					cfg.amulet[amuletKey .. "3"] = optionName
					saveConfig()
					tierEntries = cfg.amulet[amuletKey .. "4"]
					buildPoolRows()
				end)
			end

			textButton.MouseButton1Click:Connect(toggleDropdown)

			for _, optionName in ipairs(tierList) do
				addOption(optionName)
			end
		end

		buildPoolRows()
	end

	ui.Notify = function(text, text2)
		if ScreenGui:FindFirstChild("Tooltip") then
			ScreenGui.Tooltip:Destroy()
		end

		local flatText, newlineCount = string.gsub(text2, "\n", " ")
		logger.log(text .. ":", flatText)
		local tip=Instance.new("Frame")
		tip.Name="Tooltip"
		tip.BackgroundColor3=Color3.fromRGB(27,27,29)
		tip.BackgroundTransparency=0
		tip.BorderSizePixel=0
		tip.AnchorPoint=Vector2.new(1,1)
		tip.Position=UDim2.new(1,-8,1,-8)
		tip.Size=UDim2.new(0,math.min(300,math.max(140,ScreenGui.AbsoluteSize.X-16)),0,0)
		tip.AutomaticSize=Enum.AutomaticSize.Y
		tip.ZIndex=100
		local corner=Instance.new("UICorner")
		corner.CornerRadius=UDim.new(0,7)
		corner.Parent=tip
		local padding=Instance.new("UIPadding")
		padding.PaddingLeft=UDim.new(0,12)
		padding.PaddingRight=UDim.new(0,12)
		padding.PaddingTop=UDim.new(0,10)
		padding.PaddingBottom=UDim.new(0,10)
		padding.Parent=tip
		local layout=Instance.new("UIListLayout")
		layout.SortOrder=Enum.SortOrder.LayoutOrder
		layout.Padding=UDim.new(0,5)
		layout.Parent=tip
		for i,content in ipairs({text,text2}) do
			local line=Instance.new("TextLabel")
			line.Name=i==1 and "Title" or "Description"
			line.LayoutOrder=i
			line.Size=UDim2.new(1,0,0,0)
			line.AutomaticSize=Enum.AutomaticSize.Y
			line.TextWrapped=true
			line.TextXAlignment=Enum.TextXAlignment.Left
			line.TextYAlignment=Enum.TextYAlignment.Top
			line.Font=i==1 and Enum.Font.GothamBold or Enum.Font.GothamSemibold
			line.TextSize=i==1 and 14 or 13
			line.TextColor3=i==1 and Color3.new(1,1,1) or Color3.fromRGB(211,218,229)
			line.BackgroundTransparency=1
			line.Text=content
			line.ZIndex=101
			line.Parent=tip
		end
		tip.Parent=ScreenGui
		threads:Add("Tooltip",function()
			task.wait(math.clamp(#text2/18,4,10))
			tip:Destroy()
		end)
	end

	controls = {
		home = ui.AddTab("Home", "rbxassetid://10723415903", nil, true),
		farming = ui.AddTab("Farming", "rbxassetid://10723407389", true),
		combat = ui.AddTab("Combat", "rbxassetid://10734975692", true),
		hopping = not state.hoppingLocked and ui.AddTab("Hopping", "rbxassetid://10723426722", true) or nil,
		quests = ui.AddTab("Quests", "rbxassetid://10709781824", true),
		planters = ui.AddTab("Planters", "rbxassetid://10747362748", true),
		toys = ui.AddTab("Toys", "rbxassetid://10747361919", true),
		rbc = ui.AddTab("RBC", "http://www.roblox.com/asset/?id=113324128574355", true),
		webhook = ui.AddTab("Webhook", "rbxassetid://10723426722", true),
		config = ui.AddTab("Config", "rbxassetid://10734950309", true),
		debug = ui.AddTab("Debug", "rbxassetid://10709782845", true),
	}

	currentField = nil
	position = nil
	currentFieldName = nil
	vector = nil
	availableFields = {}

	setField = function(fieldName)
		if currentFieldName ~= fieldName then
			currentField = workspace.FlowerZones[fieldName]
			position = currentField.Position
			currentFieldName = fieldName
			local x = currentField.Size.X
			local z = currentField.Size.Z

			if fieldName == "Bamboo Field" then
				x -= 6
				z -= 8
			elseif fieldName == "Clover Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Coconut Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Dandelion Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Mountain Top Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Mushroom Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Pine Tree Forest" then
				x -= 5
				z -= 5
			elseif fieldName == "Pineapple Patch" then
				x -= 5
				z -= 5
			elseif fieldName == "Pumpkin Patch" then
				x -= 5
				z -= 5
			elseif fieldName == "Rose Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Spider Field" then
				x -= 5
				z -= 5
			elseif fieldName == "Strawberry Field" then
				x -= 5
				z -= 5
			elseif fieldName ~= "Stump Field" then
				if fieldName == "Sunflower Field" then
					x -= 5
					z -= 5
				end
			else
				x -= 20
				z -= 20
			end

			vector = Vector3.new(x - 5, nil, z - 5)
		end
	end

	getFieldAt = function(point)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterDescendantsInstances = { workspace.FlowerZones }
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		local hit = workspace:Raycast(point - Vector3.new(0, 35, 0), Vector3.new(0, 50, 0), raycastParams)
		if not hit or hit.Instance.Parent.Name ~= "FlowerZones" then
			return
		end
		return hit.Instance
	end

	isPathClear = function(target, avoid, v71, v72, v73, diagnostic)
		local position2 = getRootPart().Position
		local offset = target - position2
		local magnitude = offset.magnitude
		local unit = offset.unit

		for k, radius in pairs(avoid) do
			local timestamp = nil

			if radius > 100 then
				timestamp = radius
				radius = 24
			end

			local position3

			if type(k) ~= "vector" then
				if k.Name == true then
					position3 = k.Position
				else
					local Plane = k:FindFirstChild("Plane")

					if not Plane then
						position3 = k.Position
					else
						position3 = Plane.Position
					end
				end
			else
				position3 = k
			end

			if (target - position3).magnitude < radius then
				if diagnostic then diagnostic.area+=1 end
				return true
			end

			if not v72 and not (radius ~= 24 or not (2.2 - (os.time() - timestamp) < magnitude / getHumanoid().WalkSpeed)) then
				if diagnostic then diagnostic.timer+=1 end
				return true
			end

			if v71 then
				if not ((v73 and radius - 6 or radius) < (position2 - position3).magnitude) then
					continue
				end
			end

			if not ((position3 - (position2 + offset * math.clamp((position3 - position2):Dot(unit) / magnitude, 0, 1))).magnitude < radius) then
				continue
			end
			if diagnostic then diagnostic.cross+=1 end
			return true
		end
	end

	randomFieldPosition = function(constraints, widen, v71, diagnostic)
		local x = vector.X
		local z = vector.Z

		if not constraints.avoid and not constraints.range then
			local y = position.Y
			local z2 = position.Z
			if diagnostic then diagnostic.tried=1 end
			return Vector3.new(position.X + math.random(-x / 2, x / 2), y, z2 + math.random(-z / 2, z / 2))
		end

		if widen then
			x += 20
			z += 20
		end

		local attempts = 0
		local vector3, vector4, vector5

		while true do
			if not (attempts < 100) then
				if not constraints.avoid or not constraints.range then
					if v71 then
						local attempts2 = 0

						while true do
							if not (attempts2 < 100) then
								task.wait(0.1)
								return
							else
								local y = position.Y
								local z2 = position.Z
								vector3 = Vector3.new(position.X + math.random(-x / 2, x / 2), y, z2 + math.random(-z / 2, z / 2))
								attempts2 += 1
								if diagnostic then diagnostic.tried+=1 diagnostic.fallback+=1 end
								if not isPathClear(vector3, constraints.avoid, true, true, nil, diagnostic) then
									break
								end
							end
						end

						return vector3
					end
				else
					local attempts2 = 0

					while true do
						if not (attempts2 < 100) then
							task.wait(0.1)
							return
						else
							local y = position.Y
							local z2 = position.Z
							vector4 = Vector3.new(position.X + math.random(-x / 2, x / 2), y, z2 + math.random(-z / 2, z / 2))
							attempts2 += 1
							if diagnostic then diagnostic.tried+=1 diagnostic.fallback+=1 end
							if not isPathClear(vector4, constraints.avoid, true, constraints.rbc, nil, diagnostic) then
								break
							end
						end
					end

					return vector4
				end

				task.wait(0.1)
				return
			else
				local y = position.Y
				local z2 = position.Z
				vector5 = Vector3.new(position.X + math.random(-x / 2, x / 2), y, z2 + math.random(-z / 2, z / 2))
				attempts += 1
				if diagnostic then diagnostic.tried+=1 end

				if not constraints.avoid then
					if not constraints.avoid and (constraints.origin - vector5).magnitude < constraints.range then
						return vector5
					end
					if diagnostic then diagnostic.range+=1 end
					continue
				end

				if not constraints.range then
					if not isPathClear(vector5, constraints.avoid, true, constraints.rbc, nil, diagnostic) then
						return vector5
					end

					if not constraints.avoid and (constraints.origin - vector5).magnitude < constraints.range then
						return vector5
					end
					continue
				end

				if not ((constraints.origin - vector5).magnitude < constraints.range) then
					if not constraints.avoid and (constraints.origin - vector5).magnitude < constraints.range then
						return vector5
					end
					if diagnostic then diagnostic.range+=1 end
					continue
				end

				if not isPathClear(vector5, constraints.avoid, true, constraints.rbc, nil, diagnostic) then
					return vector5
				end

				if not constraints.avoid and (constraints.origin - vector5).magnitude < constraints.range then
					break
				end
			end
		end

		return vector5
	end

	updateAvailableFields = function(forceUpdate)
		local autoquest = cfg.autoquest
		local bees = state.bees
		local rbc = cfg.rbc

		for _, fieldName in ipairs({ "Blue Flower Field", "Clover Field", "Dandelion Field", "Sunflower Field", "Mushroom Field" }) do
			availableFields[fieldName] = true

			if fieldName ~= "Clover Field" then
				local flowerZone = workspace.FlowerZones[fieldName]

				if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Blue" then
					if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Red" then
						state.whitefields[fieldName] = 0
					else
						state.redfields[fieldName] = 0
					end
				else
					state.bluefields[fieldName] = 0
				end
			end
		end

		if bees >= 5 then
			for _, fieldName in ipairs({ "Bamboo Field", "Spider Field", "Strawberry Field" }) do
				availableFields[fieldName] = true
				local flowerZone = workspace.FlowerZones[fieldName]

				if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Blue" then
					if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Red" then
						state.whitefields[fieldName] = 5
					else
						state.redfields[fieldName] = 5
					end
				else
					state.bluefields[fieldName] = 5
				end
			end
		end

		if bees >= 10 then
			for _, fieldName in ipairs({ "Pineapple Patch", "Stump Field" }) do
				availableFields[fieldName] = true
				local flowerZone = workspace.FlowerZones[fieldName]

				if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Blue" then
					if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Red" then
						state.whitefields[fieldName] = 10
					else
						state.redfields[fieldName] = 10
					end
				else
					state.bluefields[fieldName] = 10
				end
			end
		end

		if bees >= 15 then
			for _, fieldName in ipairs({ "Pine Tree Forest", "Rose Field", "Cactus Field", "Pumpkin Patch" }) do
				availableFields[fieldName] = true

				if fieldName ~= "Cactus Field" then
					local flowerZone = workspace.FlowerZones[fieldName]

					if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Blue" then
						if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Red" then
							state.whitefields[fieldName] = 15
						else
							state.redfields[fieldName] = 15
						end
					else
						state.bluefields[fieldName] = 15
					end
				end
			end
		end

		if bees >= 25 then
			for _, fieldName in ipairs({ "Mountain Top Field" }) do
				availableFields[fieldName] = true
			end
		end

		if bees == 35 then
			for _, fieldName in ipairs({ "Coconut Field", "Pepper Patch" }) do
				availableFields[fieldName] = true
				local flowerZone = workspace.FlowerZones[fieldName]

				if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Blue" then
					if not flowerZone:FindFirstChild("ColorGroup") or flowerZone.ColorGroup.Value ~= "Red" then
						state.whitefields[fieldName] = 35
					else
						state.redfields[fieldName] = 35
					end
				else
					state.bluefields[fieldName] = 35
				end
			end
		end

		for _, colorName in ipairs({ "blue", "red", "white" }) do
			if not (not forceUpdate and not (not autoquest["best" .. colorName .. "field"] or not availableFields[autoquest["best" .. colorName .. "field"]])) then
				local fieldList = {}

				for k, beeCount in pairs(state[colorName .. "fields"]) do
					table.insert(fieldList, { name = k, bees = beeCount })
				end

				table.sort(fieldList, function(fieldA, fieldB)
					return fieldA.bees > fieldB.bees
				end)

				autoquest["best" .. colorName .. "field"] = fieldList[1].name
			end

			if not (not forceUpdate and not (not rbc["best" .. colorName .. "field"] or not availableFields[rbc["best" .. colorName .. "field"]])) then
				local fieldList = {}

				for k, beeCount in pairs(state[colorName .. "fields"]) do
					table.insert(fieldList, { name = k, bees = beeCount })
				end

				table.sort(fieldList, function(fieldA, fieldB)
					return fieldA.bees > fieldB.bees
				end)

				rbc["best" .. colorName .. "field"] = fieldList[1].name
			end
		end
	end

	tracked = {
		antfire = {},
		aphids = {},
		avoid = {},
		balloons = {},
		blooms = {},
		bubbles = {},
		clouds = {},
		cococrab = {},
		coconuts = {},
		combococonuts = {},
		commando = {},
		crabcoconuts = {},
		dupedbear = {},
		dupedsmiley = {},
		dupedtokens = {},
		fireflies = {},
		flames = {},
		fuzzbombs = {},
		guiding = {},
		grenades = {},
		kingbeetle = {},
		leaves = {},
		marks = {},
		meteors = {},
		mobs = {},
		petals = {},
		planters = {},
		precise = {},
		precise2 = {},
		precisegroup = {},
		precisemark = {},
		puffshrooms = {},
		puppyball = {},
		showers = {},
		lobs = {},
		slots = {},
		snowbear = {},
		sprinklers = {},
		sprouts = {},
		stickers = {},
		runes = {},
		treasures = {},
		stumpsnail = {},
		triangulate = {},
		tunnelbear = {},
		totems = {},
		tokenlink = {},
		tokens = {},
		stickbug = {},
		stickbugtext = {},
		giftedvicious = {},
		vicious = {},
		windy = {},
		windymob = {},
		cogs = {},
		mech = {},
		cogturrets = {},
		cogsaws = {},
		goldcogs = {},
		megamech = {},
		partycog = {},
		partymech = {},
		partycogturret = {},
		partymegamech = {},
	}

	if workspace:FindFirstChild("Collectibles") then
		-- Tokens are tracked from CollectibleEvent (tokenSys.install). These listeners are only a fallback for when that hook fails.
		connections:Add("collectibles", workspace.Collectibles.ChildAdded:Connect(function(n)
			tokenSys.fallbackAdded(n)
		end))

		connections:Add("collectibles2", workspace.Collectibles.ChildRemoved:Connect(function(n)
			tokenSys.fallbackRemoved(n)
		end))
	end

	local slotIcons = {
		["rbxassetid://3690982763"] = "sprinkler",
		["rbxassetid://3012679515"] = "coconut",
		["rbxassetid://2863122826"] = "microconverter",
		["rbxassetid://2863468407"] = "fielddice",
		["rbxassetid://1838129169"] = "gumdrops",
		["rbxassetid://2314214749"] = "stinger",
	}

	for _, child in ipairs(localPlayer.PlayerGui.ScreenGui.PlayerActivesGui:GetChildren()) do
		threadCount += 1

		connections:Add(threadCount, child.ChildAdded:Connect(function(n)
			if n.Name == "ProtoTile" then
				local H = slotIcons[n.Stage.IconLabel.Image]

				if H then
					tracked.slots[H] = child
				end
			end
		end))

		threadCount += 1

		connections:Add(threadCount, child.ChildRemoved:Connect(function(n)
			if n.Name == "ProtoTile" then
				local l = slotIcons[n.Stage.IconLabel.Image]

				if l then
					tracked.slots[l] = nil
				end
			end
		end))

		local ProtoTile = child:FindFirstChild("ProtoTile")

		if ProtoTile then
			local slotName = slotIcons[ProtoTile.Stage.IconLabel.Image]

			if slotName then
				tracked.slots[slotName] = child
			end
		end
	end

	connections:Add("planters", workspace.Planters.ChildAdded:Connect(function(child)
		if child.Name == "PlanterBulb" then
			if child:FindFirstChild("Gui Attach") then
				local textLabel = child["Gui Attach"]["Planter Gui"].Bar.TextLabel

				table.insert(tracked.planters, {
					field = getFieldAt(child.Position).Name,
					position = child.Position,
					name = string.match(textLabel.Text, "(.+)%s%("),
					puffshrooms = child.PuffshroomSpores,
					percent = child.GrowthPercent,
					textLabel = textLabel,
				})
			end
		end
	end))

	connections:Add("planters2", workspace.Planters.ChildRemoved:Connect(function(child)
		if child.Name == "PlanterBulb" then
			if child:FindFirstChild("Gui Attach") then
				local planterName = string.match(child["Gui Attach"]["Planter Gui"].Bar.TextLabel.Text, "(.+)%s%(")

				for i, planter in ipairs(tracked.planters) do
					if planter.name == planterName then
						table.remove(tracked.planters, i)
						break
					end
				end
			end
		end
	end))

	for _, child in ipairs(workspace.Planters:GetChildren()) do
		if not (child.Name ~= "PlanterBulb" or not child:FindFirstChild("Gui Attach")) then
			local textLabel = child["Gui Attach"]["Planter Gui"].Bar.TextLabel
			local field = getFieldAt(child.Position)

			if field then
				table.insert(tracked.planters, {
					field = field.Name,
					position = child.Position,
					name = string.match(textLabel.Text, "(.+)%s%("),
					puffshrooms = child.PuffshroomSpores,
					percent = child.GrowthPercent,
					textLabel = textLabel,
				})
			end
		end
	end

	do
		-- @include src/treasures/treasures.lua

		-- @include src/runes/tracker.lua

		-- @include src/anomalies/recorder.lua

		-- @include src/anomalies/state.lua
	end

	-- @include src/farming/lobs_fx.lua

	do
		local bossMobKeys = {
			["Coconut Crab (Lvl 12)"] = "cococrab",
			["King Beetle (Lvl 7)"] = "kingbeetle",
			["Stump Snail (Lvl 6)"] = "stumpsnail",
			["Tunnel Bear (Lvl 9)"] = "tunnelbear",
		}

		local mobTrackers = {
			Aphid = tracked.aphids,
			Stick = tracked.stickbug,
			Snowbear = tracked.snowbear,
			["Windy Bee"] = tracked.windymob,
			["Commando Chick"] = tracked.commando,
			["Gifted Vicious"] = tracked.giftedvicious,
			Vicious = tracked.vicious,
		}

		connections:Add("monsters", workspace.Monsters.ChildAdded:Connect(function(child)
			local name = child.Name
			local bossKey = bossMobKeys[name]

			if not bossKey then
				if name ~= "Mondo Chick (Lvl 8)" then
					for k, mobTable in pairs(mobTrackers) do
						if not string.find(name, k, 1, true) then
							continue
						end
						mobTable[child] = true
						return
					end

					tracked.mobs[child] = true
				else
					tracked.mondo = child
				end
			else
				tracked[bossKey][child] = true
			end
		end))

		connections:Add("monsters2", workspace.Monsters.ChildRemoved:Connect(function(child)
			local name = child.Name
			local bossKey = bossMobKeys[name]

			if not bossKey then
				if name ~= "Mondo Chick (Lvl 8)" then
					for k, mobTable in pairs(mobTrackers) do
						if not string.find(name, k, 1, true) then
							continue
						end
						mobTable[child] = nil
						return
					end

					tracked.mobs[child] = nil
				else
					tracked.mondo = nil
				end
			else
				tracked[bossKey][child] = nil
			end
		end))

		for _, child in ipairs(workspace.Monsters:GetChildren()) do
			local name = child.Name
			local bossKey = bossMobKeys[name]

			if not bossKey then
				if name ~= "Mondo Chick (Lvl 8)" then
					local matched = nil

					for k, mobTable in pairs(mobTrackers) do
						UIPadding2 = k

						if string.find(name, UIPadding2, 1, true) then
							mobTable[child] = true
							matched = true
							break
						end
					end

					if not matched then
						tracked.mobs[child] = true
					end
				else
					tracked.mondo = child
				end
			else
				tracked[bossKey][child] = true
			end
		end
	end

	connections:Add("disconnect", getService("GuiService").ErrorMessageChanged:Connect(function(kickMessage)
		if not state.disconnect then
			if not (not cfg.webhook.enabled or cfg.webhook.url == "") then
				threadCount += 1

				threads:Add(threadCount, function()
					if not (not cfg.webhook.enabled or cfg.webhook.url == "") then
						httprequest({
							Method = "POST",
							Url = cfg.webhook.url,
							Headers = { ["Content-Type"] = "application/json" },
							Body = HttpService:JSONEncode({
								username = "Atlas BSS",
								avatar_url = getUrl("icon.png"),
								content = cfg.webhook.disconnectid ~= "" and "<@!" .. cfg.webhook.disconnectid .. "> " .. kickMessage or kickMessage,
							}),
						}, "Failed to send webhook:")
					end

					if not (not cfg.webhook.dashboard or cfg.webhook.key == "") then
						local logEntries = {}
						table.insert(logEntries, { log_level = "error", content = "Kick message: " .. kickMessage })

						httprequest({
							Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = cfg.webhook.key },
							Method = "POST",
							Url = "https://api.gumtune.net/logs/batch_new",
							Body = HttpService:JSONEncode({ roblox_account_id = tostring(localPlayer.UserId), logs = logEntries }),
						}, "Failed to send logs to dashboard:")
					end
				end)
			elseif cfg.webhook.dashboard then
				if cfg.webhook.key ~= "" then
					threadCount += 1

					threads:Add(threadCount, function()
						if not (not cfg.webhook.enabled or cfg.webhook.url == "") then
							httprequest({
								Method = "POST",
								Url = cfg.webhook.url,
								Headers = { ["Content-Type"] = "application/json" },
								Body = HttpService:JSONEncode({
									username = "Atlas BSS",
									avatar_url = getUrl("icon.png"),
									content = cfg.webhook.disconnectid ~= "" and "<@!" .. cfg.webhook.disconnectid .. "> " .. kickMessage or kickMessage,
								}),
							}, "Failed to send webhook:")
						end

						if not (not cfg.webhook.dashboard or cfg.webhook.key == "") then
							local logEntries = {}
							table.insert(logEntries, { log_level = "error", content = "Kick message: " .. kickMessage })

							httprequest({
								Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = cfg.webhook.key },
								Method = "POST",
								Url = "https://api.gumtune.net/logs/batch_new",
								Body = HttpService:JSONEncode({ roblox_account_id = tostring(localPlayer.UserId), logs = logEntries }),
							}, "Failed to send logs to dashboard:")
						end
					end)
				end
			end
		end

		local stats = discord.stats
		stats.Disconnects = stats.Disconnects + 1
		state.disconnect = true

		if cfg.misc.autorejoin2 and not (state.serverHop and state.serverHop.anyEnabled()) then
			task.wait(3)
			TeleportService:TeleportCancel()
			TeleportService:Teleport(game.PlaceId, localPlayer)
		end
	end))

	connections:Add("reconnect", TeleportService.TeleportInitFailed:Connect(function()
		if state.serverHop and state.serverHop.anyEnabled() then
			return -- server hopping handles its own failed teleports
		end

		task.wait(3)
		TeleportService:TeleportCancel()
		TeleportService:Teleport(game.PlaceId, localPlayer)
	end))

	connections:Add("particles", workspace.Particles.ChildAdded:Connect(function(n)
		local L = n.Name

		if L == "WarningDisk" then
			if cfg.autofarm.farmmeteorshowers and RunService.Heartbeat:Wait() and n.BrickColor.Name == "Royal purple" then
				tracked.meteors[n] = true
			end

			if n.Size.X < 10 and cfg.autofarm.farmshowers then
				tracked.showers[n] = os.time()
			elseif n.Size.X > 38 then
				tracked.crabcoconuts[n] = os.time()

				if state.coconuts then
					state.coconuts += 1
				end
			elseif n.Size.X > 20 and n.Size.X < 40 and (cfg.autofarm.farmcoconuts or cfg.autofarm.farmcombococonuts or cfg.convert.coconut) then
				if n:FindFirstChild("GuiAttach") then
					tracked.combococonuts[n] = true
				else
					tracked.coconuts[n] = os.time()
					local P

					P = n.ChildAdded:Connect(function(l)
						if l.Name == "GuiAttach" then
							tracked.coconuts[n] = nil
							tracked.combococonuts[n] = true
							P:Disconnect()
						end
					end)

					task.wait(0.25)

					if P then
						P:Disconnect()
					end
				end
			elseif n.Size.X == 10 and cfg.combat.killvicious then
				tracked.avoid[n] = 8
			end
		elseif L == "AreaRing" and cfg.autofarm.farmmarks then
			tracked.marks[n] = true
		elseif L == "Bubble" and (cfg.autofarm.farmbubbles or cfg.autofarm.autopopstar or cfg.face.bubbles or cfg.face.gbubbles) then
			tracked.bubbles[n] = true
		elseif L == "Crosshair" and not state.precise and (cfg.autofarm.farmprecise or cfg.autofarm.farmprecisemark or cfg.convert.standInPrecise) then
			tracked.precise[n] = true
		elseif L == "DustBunnyInstance" and cfg.autofarm.farmfuzzbombs then
			tracked.fuzzbombs[n] = true
		elseif L == "Guiding Star" and cfg.autofarm.autoguidingstar then
			tracked.guiding[n] = true
		elseif L == "Grenade" and (cfg.combat.killcommando or cfg.combat.commandohelp) then
			tracked.grenades[n] = true
		elseif L == "Triangle" and cfg.autofarm.farmtriangulate then
			tracked.triangulate[n] = true
		elseif L == "Spinner" and cfg.stickbug.enabled then
			if n:FindFirstChild("Part") then
				tracked.avoid[n.Part] = 20
			else
				local P

				P = n.ChildAdded:Connect(function(l)
					if l.Name == "Part" then
						tracked.avoid[n.Part] = 20
						P:Disconnect()
					end
				end)

				task.wait(0.25)

				if P then
					P:Disconnect()
				end
			end
		elseif L == "StickBugTotem" and cfg.stickbug.enabled then
			tracked.totems[n] = true
		elseif L == "PollenHealthBar" and cfg.stickbug.enabled then
			tracked.stickbugtext[n] = true
		elseif (L == "Gust" or L == "TornadoInstance") and cfg.combat.killwindy then
			tracked.avoid[n] = 22
		elseif L == "PetalPart" and (cfg.autofarm.farmpetals or cfg.autoquest.blooms) then
			tracked.petals[n] = true
		elseif L == "ShadowDisc" and cfg.autofarm.farmlobs then
			tracked.lobs[n] = { start = os.clock(), kind = "disc" }
		elseif L == "Ball" and cfg.autofarm.farmlobs then
			task.defer(function()
				if n and n.Parent and tracked and tracked.lobs and (n:FindFirstChild("FrontDecal") or n:FindFirstChild("BackDecal")) then
					tracked.lobs[n] = { start = os.clock(), kind = "ball" }
				end
			end)
		elseif cfg.autofarm.farmlobs and (n:IsA("Model") or n:IsA("Folder")) then
			task.defer(function()
				if not n or not n.Parent or not tracked or not tracked.lobs then
					return
				end
				local disc = n:FindFirstChild("ShadowDisc", true)
				if disc and disc:IsA("BasePart") then
					tracked.lobs[disc] = { start = os.clock(), kind = "disc", owner = n }
				end
			end)
		end
	end))

	connections:Add("particles2", workspace.Particles.ChildRemoved:Connect(function(n)
		local H = n.Name

		if H == "WarningDisk" then
			if n.BrickColor.Name == "Royal purple" then
				tracked.meteors[n] = nil
			end

			if n.Size.X < 10 then
				tracked.showers[n] = nil
			elseif n.Size.X > 38 then
				tracked.crabcoconuts[n] = nil
			elseif n.Size.X > 20 and n.Size.X < 40 then
				tracked.combococonuts[n] = nil
				tracked.coconuts[n] = nil
			elseif n.Size.X == 10 then
				task.wait(2)

				if tracked then
					tracked.avoid[n] = nil
				end
			end
		elseif H == "AreaRing" then
			tracked.marks[n] = nil
		elseif H == "Bubble" then
			tracked.bubbles[n] = nil
		elseif H == "Crosshair" and not state.precise then
			tracked.precise[n] = nil
		elseif H == "DustBunnyInstance" then
			tracked.fuzzbombs[n] = nil
		elseif H == "Guiding Star" then
			tracked.guiding[n] = nil
		elseif H == "Grenade" then
			tracked.grenades[n] = nil
		elseif H == "Triangle" then
			tracked.triangulate[n] = nil
		elseif H == "Spinner" then
			tracked.avoid[n.Part] = nil
		elseif H == "StickBugTotem" then
			tracked.totems[n] = nil
		elseif H == "PollenHealthBar" then
			tracked.stickbugtext[n] = nil
		elseif H == "Gust" or H == "TornadoInstance" then
			tracked.avoid[n] = nil
		elseif H == "PetalPart" then
			tracked.petals[n] = nil
		elseif H == "ShadowDisc" or H == "Ball" then
			tracked.lobs[n] = nil
		elseif n:IsA("Model") or n:IsA("Folder") then
			for k, meta in pairs(tracked.lobs) do
				if type(meta) == "table" and meta.owner == n then
					tracked.lobs[k] = nil
				end
			end
		end
	end))

	watchBalloons = function(enable)
		if not enable or connections:Get("balloons") then
			if not enable and not cfg.autofarm.farmballoons2 and not cfg.face.balloons and not cfg.face.gballoons then
				connections:Cancel("balloons")
				connections:Cancel("balloons2")
			end
		else
			local FieldBalloons = workspace.Balloons:FindFirstChild("FieldBalloons")
			if not FieldBalloons then
				return
			end

			connections:Add("balloons", FieldBalloons.ChildAdded:Connect(function(child)
				tracked.balloons[child] = true
			end))

			connections:Add("balloons2", FieldBalloons.ChildRemoved:Connect(function(child)
				tracked.balloons[child] = nil
			end))

			for _, child in ipairs(FieldBalloons:GetChildren()) do
				tracked.balloons[child] = true
			end
		end
	end

	watchClouds = function(enable)
		if not enable or connections:Get("clouds") then
			if not enable and not cfg.combat.killwindy and not cfg.autofarm.farmclouds then
				connections:Cancel("clouds")
				connections:Cancel("clouds2")
			end
		else
			connections:Add("clouds", workspace.Clouds.ChildAdded:Connect(function(child)
				tracked.clouds[child] = true
			end))

			connections:Add("clouds2", workspace.Clouds.ChildRemoved:Connect(function(child)
				tracked.clouds[child] = nil
			end))

			for _, child in ipairs(workspace.Clouds:GetChildren()) do
				tracked.clouds[child] = true
			end
		end
	end

	watchDupedTokens = function(enable)
		if not enable or connections:Get("dupedtokens") then
			if not enable and not cfg.autoquest.dupedtokens and not cfg.autofarm.farmdupedtokens and (cfg.autofarm.smileyminduped or 0) <= 0 then
				connections:Cancel("dupedtokens")
				connections:Cancel("dupedtokens2")
			end
		else
			local DupedTokens = workspace.Camera:FindFirstChild("DupedTokens")
			if not DupedTokens then
				return
			end

			local function trackDupedChild(child)
				if tracked.dupedbear[child] or tracked.dupedsmiley[child] or tracked.dupedtokens[child] then
					return
				end

				local FrontDecal = child:FindFirstChild("FrontDecal")

				if not FrontDecal or not (FrontDecal.Texture == "rbxassetid://1472425802" or FrontDecal.Texture == "rbxassetid://1472580249" or FrontDecal.Texture == "rbxassetid://1472532912" or FrontDecal.Texture == "rbxassetid://2032949183" or FrontDecal.Texture == "rbxassetid://1472491940" or FrontDecal.Texture == "rbxassetid://1489734171" or FrontDecal.Texture == "rbxassetid://1837410537") then
					if not FrontDecal or string.match(FrontDecal.Texture, "%d+") ~= "5877939956" then
						tracked.dupedtokens[child] = { decal = FrontDecal, time = os.clock() }
					else
						tracked.dupedsmiley[child] = os.clock()
					end
				else
					tracked.dupedbear[child] = os.clock()
				end
			end

			connections:Add("dupedtokens", DupedTokens.ChildAdded:Connect(trackDupedChild))

			connections:Add("dupedtokens2", DupedTokens.ChildRemoved:Connect(function(child)
				tracked.dupedbear[child] = nil
				tracked.dupedsmiley[child] = nil
				tracked.dupedtokens[child] = nil
			end))

			for _, child in ipairs(DupedTokens:GetChildren()) do
				trackDupedChild(child)
			end
		end
	end

	watchStations = function(enable)
		if not enable or connections:Get("stations") then
			if not enable and not cfg.autofarm.farmprecise and not cfg.autofarm.farmprecisemark and not cfg.convert.standInPrecise then
				connections:Cancel("stations")
				connections:Cancel("stations2")
			end
		else
			local Stations = workspace:FindFirstChild("Stations")
			if not Stations then
				return
			end

			connections:Add("stations", Stations.ChildAdded:Connect(function(child)
				local Sign = child:FindFirstChild("Sign")

				if not Sign then
					local connection = nil

					connection = child.ChildAdded:Connect(function(child2)
						if child2.Name == "Sign" then
							local FrontDecal = child2:FindFirstChild("FrontDecal")

							if not FrontDecal or FrontDecal.Texture ~= "http://www.roblox.com/asset/?id=8173559749" then
								local connection2 = nil

								connection2 = child2.ChildAdded:Connect(function(child3)
									if child3.Name == "FrontDecal" then
										if child3.Texture == "http://www.roblox.com/asset/?id=8173559749" then
											tracked.precisemark[child] = true
										end

										connection2:Disconnect()
									end
								end)
							else
								tracked.precisemark[child] = true
							end

							connection:Disconnect()
						end
					end)
				else
					local FrontDecal = Sign:FindFirstChild("FrontDecal")

					if not (not FrontDecal or FrontDecal.Texture ~= "http://www.roblox.com/asset/?id=8173559749") then
						tracked.precisemark[child] = true
					end
				end
			end))

			connections:Add("stations2", Stations.ChildRemoved:Connect(function(child)
				tracked.precisemark[child] = nil
			end))
		end
	end

	watchAlerts = function(enable)
		if not (not enable or connections:Get("alert")) then
			connections:Add("alert", localPlayer.PlayerGui.ScreenGui.Alerts.ChildAdded:Connect(function(child)
				RunService.Heartbeat:Wait()
				local text = child.Text

				if not (not state.disconnect and cfg.webhook.enabled) or not cfg.webhook.stickers or cfg.webhook.url == "" or not string.find(text, "Sticker") or not (not string.find(text, "Sticker Sprout") and not string.find(text, "Sticker Stacker") and not string.find(text, "Ticket (from Hidden Sticker)") and not string.find(text, "Badge") and not string.find(text, "Oh!") and not string.find(text, "🖨️")) then
					if not cfg.beesmas.gummybeacon or not string.find(text, "Sights set on") then
						local now, now2, text2, ticketAmount, stats, secondDiceField, time, firstDiceField

						if not cfg.autoquest.dupedtokens or not string.find(text, "Science Bear") then
							if string.find(text, "The dice boosted") then
								firstDiceField = findMatch(availableFields, text, true)

								if firstDiceField then
									cache.Materials.dice1field = { field = firstDiceField, time = os.time() }
									saveConfig(true)
								end
							elseif not string.find(text, "...and") then
								if not (not cfg.webhook.graph and not cfg.webhook.dashboard or not string.find(text, " Tickets ") or not string.find(text, "+")) then
									now = os.clock()
									now2 = os.clock()
									text2 = text

									while not (not (os.clock() - now < 6) or not (os.clock() - now2 < 2)) do
										local heartbeat = RunService.Heartbeat
										if not heartbeat:Wait() then
											break
										end

										if child.Text ~= text2 then
											now2 = os.clock()
											text2 = child.Text
										end
									end

									ticketAmount = tonumber(string.match(child.Text, "%d+"))

									if ticketAmount then
										stats = discord.stats
										stats["Collected Tickets"] = stats["Collected Tickets"] + ticketAmount
									end
								end
							else
								secondDiceField = findMatch(availableFields, text, true)
								local ok = not secondDiceField or not cache.Materials.dice2field

								if ok then
									if secondDiceField then
										cache.Materials.dice2field = { field1 = secondDiceField, time = os.time() }
										saveConfig(true)
									end
								else
									time = cache.Materials.dice2field.time
									ok = not (os.time() - time < 5)

									if ok then
										if secondDiceField then
											cache.Materials.dice2field = { field1 = secondDiceField, time = os.time() }
											saveConfig(true)
										end
									else
										cache.Materials.dice2field.field2 = secondDiceField
										saveConfig(true)
									end
								end
							end
						elseif string.find(text, "I've managed to corrupt") or not (not string.find(text, "It seems I was able to corrupt") and not string.find(text, "Ah ha! My device is glitching out")) then
							local match = findMatch(availableFields, text, true)

							if match then
								tracked.corruptedfield = match
								task.wait(240)

								if tracked then
									tracked.corruptedfield = nil
								end
							end
						elseif string.find(text, "The dice boosted") then
							firstDiceField = findMatch(availableFields, text, true)

							if firstDiceField then
								cache.Materials.dice1field = { field = firstDiceField, time = os.time() }
								saveConfig(true)
							end
						elseif not string.find(text, "...and") then
							if not (not cfg.webhook.graph and not cfg.webhook.dashboard or not string.find(text, " Tickets ") or not string.find(text, "+")) then
								now = os.clock()
								now2 = os.clock()
								text2 = text

								while not (not (os.clock() - now < 6) or not (os.clock() - now2 < 2)) do
									if not RunService.Heartbeat:Wait() then
										break
									end

									if child.Text ~= text2 then
										now2 = os.clock()
										text2 = child.Text
									end
								end

								ticketAmount = tonumber(string.match(child.Text, "%d+"))

								if ticketAmount then
									stats = discord.stats
									stats["Collected Tickets"] = stats["Collected Tickets"] + ticketAmount
								end
							end
						else
							secondDiceField = findMatch(availableFields, text, true)

							if not secondDiceField or not cache.Materials.dice2field then
								if secondDiceField then
									cache.Materials.dice2field = { field1 = secondDiceField, time = os.time() }
									saveConfig(true)
								end
							else
								time = cache.Materials.dice2field.time

								if not (os.time() - time < 5) then
									if secondDiceField then
										cache.Materials.dice2field = { field1 = secondDiceField, time = os.time() }
										saveConfig(true)
									end
								else
									cache.Materials.dice2field.field2 = secondDiceField
									saveConfig(true)
								end
							end
						end
					else
						local match = findMatch(availableFields, text, true)

						if match then
							tracked.gummybeacon = match
							task.wait(62)

							if not (not tracked or tracked.gummybeacon ~= match) then
								tracked.gummybeacon = nil
							end
						end
					end
				else
					discord.Send("Collected Sticker", string.gsub(string.gsub(text, "%(Sent To Sticker Inbox%)", ""), "%(from Sprout%)", "") .. "\nTimestamp: <t:" .. os.time() .. ":R>")
				end
			end))
		elseif not enable and not cfg.beesmas.gummybeacon and not cfg.autoquest.dupedtokens then
			if not cfg.boosters.enabled2 and not cfg.webhook.stickers and not cfg.webhook.graph and not cfg.webhook.dashboard then
				connections:Cancel("alert")
			end
		end
	end

	watchFlames = function(enable)
		if not enable or connections:Get("flames") then
			if not enable and not cfg.face.fires and not cfg.autofarm.farmfires and not cfg.autofarm.autoscorchingstar then
				connections:Cancel("flames")
				connections:Cancel("flames2")
			end
		else
			connections:Add("flames", workspace.PlayerFlames.ChildAdded:Connect(function(child)
				tracked.flames[child] = os.clock()
			end))

			connections:Add("flames2", workspace.PlayerFlames.ChildRemoved:Connect(function(child)
				tracked.flames[child] = nil
			end))
		end
	end

	watchFlowers = function(enable)
		if not enable or connections:Get("flowers") then
			if not enable and not cfg.autofarm.farmleaves and not cfg.autoquest.ants and not (questData and questData.needLeaves) then
				connections:Cancel("flowers")
				connections:Cancel("flowers2")
			end
		else
			local Flowers = workspace:FindFirstChild("Flowers")
			if not Flowers then
				return
			end

			connections:Add("flowers", Flowers.DescendantAdded:Connect(function(descendant)
				if descendant.Name == "LeafBurst" or descendant.Name == "Sparkles" then
					tracked.leaves[descendant.Parent] = true
				elseif descendant.Name == "FireParticles" then
					tracked.antfire[descendant.Parent] = true
				end
			end))

			connections:Add("flowers2", Flowers.DescendantRemoving:Connect(function(descendant)
				if descendant.Name == "LeafBurst" or descendant.Name == "Sparkles" then
					tracked.leaves[descendant.Parent] = nil
				elseif descendant.Name == "FireParticles" then
					tracked.antfire[descendant.Parent] = nil
				end
			end))
		end
	end

	watchBlooms = function(enable)
		if not enable or connections:Get("blooms") then
			if not enable and not cfg.autofarm.farmblooms and not cfg.face.blooms then
				connections:Cancel("blooms")
				connections:Cancel("blooms2")
			end
		else
			connections:Add("blooms", workspace.Happenings.PoppablePlants.ChildAdded:Connect(function(child)
				tracked.blooms[child] = true
			end))

			connections:Add("blooms2", workspace.Happenings.PoppablePlants.ChildRemoved:Connect(function(child)
				tracked.blooms[child] = nil
			end))
		end
	end

	watchNpcBees = function(enable)
		if not enable or connections:Get("npcbees") then
			if not enable and not cfg.combat.killwindy and not cfg.autofarm.farmfireflies then
				connections:Cancel("npcbees")
				connections:Cancel("npcbees2")
			end
		else
			connections:Add("npcbees", workspace.NPCBees.ChildAdded:Connect(function(child)
				if child.Name ~= "Windy" or not cfg.combat.killwindy then
					if not (child.Name ~= "Firefly" or not cfg.autofarm.farmfireflies) then
						tracked.fireflies[child] = true
					end
				else
					tracked.windy[child] = true
				end
			end))

			connections:Add("npcbees2", workspace.NPCBees.ChildRemoved:Connect(function(child)
				if child.Name ~= "Windy" or not cfg.combat.killwindy then
					if not (child.Name ~= "Firefly" or not cfg.autofarm.farmfireflies) then
						tracked.fireflies[child] = nil
					end
				else
					tracked.windy[child] = nil
				end
			end))

			for _, child in ipairs(workspace.NPCBees:GetChildren()) do
				if child.Name ~= "Windy" or not cfg.combat.killwindy then
					if not (child.Name ~= "Firefly" or not cfg.autofarm.farmfireflies) then
						tracked.fireflies[child] = true
					end
				else
					tracked.windy[child] = true
				end
			end
		end
	end

	watchRbcMobs = function(enable)
		if not enable or connections:Get("rbcmobs") then
			if not enable and not cfg.rbc.enabled and not cfg.beesmas.roboparty then
				connections:Cancel("rbcmobs")
				connections:Cancel("rbcmobs2")
			end
		else
			local mobKeys = {
				["Gold Cogmower"] = "goldcogs",
				Cogturret = "cogturrets",
				["Party Mechsquito"] = "partymech",
				["Party Cogmower"] = "partycog",
				["Party Cogturret"] = "partycogturret",
				["Party Mega Mechsquito"] = "partymegamech",
				["Mega Mechsquito"] = "megamech",
				Mechsquito = "mech",
				Cogmower = "cogs",
			}

			connections:Add("rbcmobs", workspace.ChildAdded:Connect(function(n)
				local l = mobKeys[n.Name]

				if l then
					tracked[l][n] = true
				end
			end))

			connections:Add("rbcmobs2", workspace.ChildRemoved:Connect(function(n)
				local l = mobKeys[n.Name]

				if l then
					tracked[l][n] = nil
				end
			end))

			for _, child in ipairs(workspace:GetChildren()) do
				local mobKey = mobKeys[child.Name]

				if mobKey then
					tracked[mobKey][child] = true
				end
			end
		end
	end

	findMeteor = function(anyField)
		local bestMeteor = nil

		for k in pairs(tracked.meteors) do
			local field = getFieldAt(k.Position)

			if field then
				if availableFields[field.Name] then
					if not (not anyField and field ~= currentField) then
						if not bestMeteor or k.Size.X < bestMeteor.s then
							bestMeteor = { s = k.Size.X, v = k, field = field }
						end
					end
				end
			end
		end

		if not bestMeteor then
			return
		end
		return bestMeteor.v, bestMeteor.field
	end

	input.prepareInput = function()
		VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, localPlayer, 1)
		VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, localPlayer, 1)
		RunService.Heartbeat:Wait()
	end

	input.pressKey = function(key, hold)
		VirtualInputManager:SendKeyEvent(true, key, false, localPlayer)

		if hold then
			RunService.Heartbeat:Wait()
			RunService.Heartbeat:Wait()
		end

		VirtualInputManager:SendKeyEvent(false, key, false, localPlayer)
		RunService.Heartbeat:Wait()
	end
end

input.getButtonPosition = function(button)
	local absolutePos = button.AbsolutePosition + (localPlayer.PlayerGui.ScreenGui.AbsolutePosition - ScreenGui.AbsolutePosition) + button.AbsoluteSize / 2
	return absolutePos.X, absolutePos.Y
end

input.pressButton = function(owner, button, v63, v64, useActivated)
	if not useActivated then
		secureCall(firesignal, button.MouseButton1Click)
	else
		secureCall(firesignal, button.Activated)
	end

	RunService.Heartbeat:Wait()
end

input.pressActivateButton = function(owner, shouldPress, throwIfBlocked)
	waitForLanding()
	local activateButton = gameGui.ActivateButton
	local now = os.clock()

	while not (not (activateButton.Position.Y.Offset < 0) or not (os.clock() - now < 2)) do
		RunService.Heartbeat:Wait()
	end

	if activateButton.Position.Y.Offset < 0 then
		if not throwIfBlocked then
			return
		end
		error("return", 0)
	end

	if not shouldPress then
		return activateButton.TextBox.Text
	end
	owner.prepareInput()
	owner.pressKey(Enum.KeyCode.E)
	return true
end

input.open = function(owner, menu, menuName, apiName, apiArg)
	for i = 1, 2 do
		if not menu.Visible then
			owner:pressActivateButton()
			secureCall(gameApi[apiName], localPlayer, apiArg)
			local now = os.clock()

			while not menu.Visible do
				if not (os.clock() - now < 2) then
					break
				end
				RunService.Heartbeat:Wait()
			end
		end
	end

	if not menu.Visible then
		logger.warn("Failed to open", menuName)
		getHumanoid().Health = 0
		localPlayer.CharacterAdded:Wait()
		task.wait(1)
		error("return", 0)
	end
end

input.questionBox = function(owner, answerYes, timeout)
	local questionBox = localPlayer.PlayerGui.ScreenGui.QuestionBox
	local now = os.clock()

	while not questionBox.Visible and os.clock() - now < timeout do
		RunService.Heartbeat:Wait()
	end

	if not questionBox.Visible then
		return
	end
	local yesButton = answerYes and questionBox.Box.YesButton or questionBox.Box.NoButton
	local now2 = os.clock()

	while not (not questionBox.Visible or not (os.clock() - now2 < 2)) do
		owner:pressButton(yesButton, true, true)
	end

	return true
end

input.handleShiftLock = function(owner)
	if UserInputService.MouseIcon ~= "rbxasset://textures/MouseLockedCursor.png" then
		owner.prepareInput()
		owner.pressKey(Enum.KeyCode.LeftShift)
		local sldirection = cfg.face.sldirection
		local vector2 = sldirection == "North" and Vector2.new(1, 0) or sldirection == "South" and Vector2.new(-1, 0) or sldirection == "East" and Vector2.new(0, 1) or sldirection == "West" and Vector2.new(0, -1) or Vector2.new(1, 0)
		local currentCamera = workspace.CurrentCamera
		local cframe = CFrame.Angles
		currentCamera.CFrame = CFrame.new(currentCamera.CFrame.Position) * cframe(0, math.atan2(vector2.X, vector2.Y), 0) * CFrame.Angles(-0.52359877559829882, 0, 0)
	end
end

input.closeEggMenu = function(owner)
	local menus = localPlayer.PlayerGui.ScreenGui.Menus
	local content = menus.Children.Eggs.Content

	if content:FindFirstChild("EggRows") then
		owner:pressButton(menus.ChildTabs["Eggs Tab"])
		local now = os.clock()

		while not (not content:FindFirstChild("EggRows") or not (os.clock() - now < 2)) do
			RunService.Heartbeat:Wait()
		end
	end
end

inventory.GetName = function(owner, eggKey)
	if not owner.names then
		local eggTypes = secureCall(gameApi.EggTypes)
		owner.names = {}

		for k, eggType in pairs(eggTypes) do
			owner.names[k] = eggType.DisplayName
		end
	end

	return owner.names[eggKey]
end

inventory.Fetch = function(owner)
	local Eggs = gameApi:Cache("Eggs")
	local owned = {}

	for k, Egg in pairs(Eggs) do
		local name = owner:GetName(k)

		if name then
			if Egg > 0 then
				owned[name] = Egg
			end
		end
	end

	return owned
end

inventory.Has = function(owner, required, v63, v64)
	for k, requirement in pairs(required) do
		local timeKey = requirement == "lessthan10" and k .. "lessthan10" or k
		if not owner.time[timeKey] then
			continue
		end
		local lastCheck = owner.time[timeKey]
		if not (os.clock() - lastCheck < 30) then
			continue
		end
		return
	end

	local ownedItems = owner:Fetch(v63, v64)

	if not ownedItems then
		for k in pairs(required) do
			owner.time[k] = os.clock()
		end

		return
	end

	local hasAll = true

	for k, neededAmount in pairs(required) do
		if neededAmount == "lessthan10" then
			if (ownedItems[k] or 0) >= 10 then
				owner.time[k .. "lessthan10"] = os.clock()
				hasAll = nil
				continue
			end
		end

		if neededAmount ~= "lessthan10" then
			if (ownedItems[k] or 0) < neededAmount then
				owner.time[k] = os.clock()
				hasAll = nil
			end
		end
	end

	return hasAll
end

inventory.Get = function(owner, itemName, v63)
	if owner.time[itemName] then
		local lastChecked = owner.time[itemName]
		if os.clock() - lastChecked < 30 then
			return
		end
	end

	local ownedItems = owner:Fetch(v63)
	if not ownedItems then
		owner.time[itemName] = os.clock()
		return
	end
	local itemCount = ownedItems[itemName]
	if not itemCount then
		owner.time[itemName] = os.clock()
		return
	end
	return itemCount
end

inventory.Use = function(owner, itemName)
	if owner.time[itemName] then
		local lastChecked = owner.time[itemName]
		if os.clock() - lastChecked < 30 then
			return
		end
	end

	local ownedItems, v64 = owner:Fetch(true, true)
	if not ownedItems then
		owner.time[itemName] = os.clock()
		return
	end

	if not ownedItems[itemName] then
		owner.time[itemName] = os.clock()
		return
	end
	gameApi:Event("PlayerActivesCommand", { Name = itemName })
	return true
end

local function getTimer(name)
	return cache[string.gsub(string.gsub(name, " ", ""), "'", "")]
end

local function setTimer(name, value)
	cache[string.gsub(string.gsub(name, " ", ""), "'", "")] = value
	saveConfig(true)
end

local mobCooldown

mobCooldown = function(spawner, asText)
	if not getTimer(spawner.Name) then
		local respawnDelay = 20

		if spawner.MonsterType == "Spider" then
			respawnDelay = 150
		elseif spawner.MonsterType == "Mantis" then
			respawnDelay = 150
		elseif spawner.MonsterType == "Scorpion" then
			respawnDelay = 150
		elseif spawner.MonsterType == "Werewolf" or spawner.MonsterType == "Commando Chick" then
			respawnDelay = 240
		elseif spawner.MonsterType == "King Beetle" or spawner.MonsterType == "Tunnel Bear" or spawner.MonsterType == "Stump Snail" then
			respawnDelay = 960
		end

		local v67 = gameApi:Cache({ "MonsterTimes", spawner.Name })
		local v68 = secureCall(gameApi.ClientMonsterTools, spawner.Name)
		if not (not v67 or not v68 or not (workspace:GetServerTimeNow() - v67 <= v68 + respawnDelay)) then
			setTimer(spawner.Name, os.time() + (v68 + respawnDelay - (workspace:GetServerTimeNow() - v67)))
			return mobCooldown(spawner, asText)
		end
	else
		local now = os.time()

		if not (getTimer(spawner.Name) < now) then
			if not asText then
				return true
			end
			local secondsLeft = getTimer(spawner.Name) - os.time()

			if secondsLeft < 0 then
				secondsLeft = 0
			end

			if secondsLeft / 60 >= 60 then
				return string.format("%02i:%02i:%02i", math.floor(secondsLeft / 60 / 60), math.floor(secondsLeft / 60 % 60), math.floor(secondsLeft % 60))
			end

			if secondsLeft > 60 then
				return string.format("%02i:%02i", math.floor(secondsLeft / 60), math.floor(secondsLeft % 60))
			end
			return secondsLeft .. "s"
		end

		if spawner.timer.Visible then
			setTimer(spawner.Name, nil)
			return mobCooldown(spawner, asText)
		end
		setTimer(spawner.Name, nil)
	end
end

local function planterTimeLeft(planter, withName, v67)
	if not planter then
		return
	end
	local harvestSeconds = nil
	local holdForReward = nil

	if v67 then
		local remainingHours = cfg.planters.nectar.timetoharvest - planter.percent.Value * planterInfo[planter.name]
		local remainingSeconds

		if not (remainingHours < 0) then
			remainingSeconds = remainingHours * 3600
		else
			remainingSeconds = 0
		end

		if remainingSeconds / 60 >= 60 then
			return string.format("%dh %02dm %02ds", math.floor(remainingSeconds / 3600), math.floor(remainingSeconds / 60 % 60), math.floor(remainingSeconds % 60))
		end

		if remainingSeconds > 60 then
			return string.format("%dm %02ds", math.floor(remainingSeconds / 60), math.floor(remainingSeconds % 60))
		end
		return math.floor(remainingSeconds) .. "s"
	end

	if cfg.planters.rewards.enabled then
		local swirledInfo = planterInfo.swirled[planter.name]

		if not (not swirledInfo or swirledInfo.field ~= planter.field) then
			local swirled = planterInfo.timers.swirled
			swirled = swirled and swirled[planter.name]

			if not swirled or swirledInfo.cooldown < os.time() - swirled then
				holdForReward = true
			end
		end

		if not holdForReward then
			local causticInfo = planterInfo.caustic[planter.name]

			if not (not causticInfo or causticInfo.field ~= planter.field) then
				local caustic = planterInfo.timers.caustic
				caustic = caustic and caustic[planter.name]

				if not caustic or causticInfo.cooldown < os.time() - caustic then
					holdForReward = true
				end
			end
		end
	end

	if not (not cfg.autoquest.enabled or not cfg.autoquest.planters or not planterInfo.data) then
		for _, questItem in ipairs(planterInfo.data) do
			if not ((questItem.Type ~= "Planter Items" or not isPlanterItemConflict(planter.name, planter.field, questItem.Item)) and (questItem.Type ~= "Planter Tokens" or not (not questItem.Field or questItem.Field == planter.field))) then
				holdForReward = true
			end
		end
	end

	if not holdForReward and not (cfg.planters.method ~= "Nectar" or not cfg.planters.nectar.harvestaftertime or not planterInfo[planter.name]) then
		local remainingHours = cfg.planters.nectar.timetoharvest - planter.percent.Value * planterInfo[planter.name]

		if not (remainingHours < 0) then
			harvestSeconds = remainingHours * 3600
		else
			harvestSeconds = 0
		end
	elseif not holdForReward and not (cfg.planters.method ~= "Cycles" or not cfg.planters.cycles.lastcycle) then
		local cycleConfig = cfg.planters.cycles["cycle" .. cfg.planters.cycles.lastcycle]

		if not (not cycleConfig.harvestaftertime or not cfg.planters.cycles.started) then
			local started = cfg.planters.cycles.started
			harvestSeconds = cycleConfig.timetoharvest * 3600 - (os.time() - started)

			if harvestSeconds < 0 then
				harvestSeconds = 0
			end
		end
	end

	if not harvestSeconds then
		if not withName then
			return math.floor(planter.percent.Value * 100) .. "%"
		end
		local fieldSuffix = " (" .. planter.field .. ")"
		return string.gsub(string.gsub(planter.textLabel.Text, " %(", ": "), "%)", "") .. fieldSuffix
	end

	local timeText

	if harvestSeconds / 60 >= 60 then
		timeText = string.format("%02i:%02i:%02i", math.floor(harvestSeconds / 60 / 60), math.floor(harvestSeconds / 60 % 60), math.floor(harvestSeconds % 60))
	elseif harvestSeconds > 60 then
		timeText = string.format("%02i:%02i", math.floor(harvestSeconds / 60), math.floor(harvestSeconds % 60))
	else
		timeText = math.floor(harvestSeconds) .. "s"
	end

	if not withName then
		return timeText .. " left"
	end
	return planter.name .. ": " .. timeText .. " left" .. " (" .. planter.field .. ")"
end

local pathNodes = nil
local pathLinks = nil
local cannonLinks = nil
local jumpLinks = nil
local handlers = {}

-- @include src/movement/find_path.lua

local tweenTo
local goTo, goToField, buffs, pickBoostedField, tokenFilter, memoryMatch, handleAmuletPopup, autoStarAmulet, autoMoonAmulet, skipDialog, progStarAmulet
local closePopups, claimHive, autoGiftedBasic, autoMutations, autoRoyalJelly, reportStatus, useToyTimed, farmState, nextMoveTime, tokenPriority
local patterns, pickTarget, collectObject, collectTarget, farmStep, walkPattern, farmFor, setFacing, equipAccessory, equipCollector
local getAggroMobs, findPlanter, planterRewards, useItems, doAntChallenge, windShrine, useBlender, useDispensers, bagPercent, shouldConvert
local convertHoney, nightMemoryMatch

-- @include src/farming/tokens.lua

do
	tweenTo = function(position2, gentle, skipCaveCheck)
		if state.tweenLocked then
			logger.warn("Tween is temporarily locked (Walk-only safety mode)")
			error("return", 0)
		end

		if getHumanoid().Health == 0 then
			error("return", 0)
		end

		local character = localPlayer.Character
		local rootPart = getRootPart()
		local humanoid = getHumanoid()

		if not state.bees or not (not not (state.bees >= 15) and distanceTo(locations.GummyBearShop) < 500) then
			if not skipCaveCheck and state.bees then
				local raycastParams = RaycastParams.new()
				raycastParams.FilterDescendantsInstances = { workspace.Cave }
				raycastParams.FilterType = Enum.RaycastFilterType.Include
				local toTarget = position2 - rootPart.Position

				if workspace:Raycast(rootPart.Position, toTarget.unit * toTarget.magnitude, raycastParams) then
					tweenTo(workspace.FlowerZones[state.bees >= 25 and "Mountain Top Field" or "Spider Field"].Position + Vector3.new(0, state.bees >= 25 and -20 or 60, 0), nil, true)
				end
			end
		else
			getHumanoid().Health = 0
			localPlayer.CharacterAdded:Wait()
			task.wait(1)
			error("return", 0)
		end

		if cfg.vars.tweenspeed > 40 and _G.unlocktween ~= true then
			cfg.vars.tweenspeed = 40
		elseif cfg.vars.tweenspeed < 1 then
			cfg.vars.tweenspeed = 1
		end

		stopMovement()
		local maxVelocity = cfg.vars.tweenspeed * 10
		local travelTime = distanceTo(position2) / maxVelocity
		local AlignPosition = Instance.new("AlignPosition")
		AlignPosition.Mode = Enum.PositionAlignmentMode.OneAttachment
		AlignPosition.Attachment0 = rootPart.RootAttachment
		AlignPosition.Responsiveness = gentle and 10 or 20
		AlignPosition.MaxForce = math.huge
		AlignPosition.MaxVelocity = maxVelocity
		AlignPosition.Position = position2
		AlignPosition.Parent = rootPart
		local AlignOrientation = Instance.new("AlignOrientation")
		AlignOrientation.Attachment0 = rootPart.RootAttachment
		AlignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
		AlignOrientation.RigidityEnabled = true
		AlignOrientation.CFrame = rootPart.CFrame
		AlignOrientation.Parent = rootPart
		humanoid:ChangeState(Enum.HumanoidStateType.Physics)

		if state.tweennoclip then
			state.tweennoclip:Disconnect()
			state.tweennoclip = nil
		end

		-- Cache the character's parts and refresh every 10 frames instead of building a new
		-- GetDescendants() table every single frame.
		local noclipParts = nil
		local noclipFrame = 0

		state.tweennoclip = RunService.PreSimulation:Connect(function()
			noclipFrame += 1

			if not noclipParts or noclipFrame % 10 == 0 then
				noclipParts = {}

				for _, descendant in ipairs(character:GetDescendants()) do
					if descendant:IsA("BasePart") then
						table.insert(noclipParts, descendant)
					end
				end
			end

			for _, part in ipairs(noclipParts) do
				if part.CanCollide then
					part.CanCollide = false
				end
			end
		end)

		local tweennoclip = state.tweennoclip
		local now = os.clock()

		while not (tweennoclip ~= state.tweennoclip or not (os.clock() - now < travelTime + 2) or not (os.clock() - now < 30) or not (not not (getHumanoid().Health > 0) and not not (distanceTo(position2) > 4))) do
			RunService.Heartbeat:Wait()
		end

		if tweennoclip == state.tweennoclip then
			stopMovement()
		end
	end

	-- @include src/movement/glider_nav.lua

	-- @include src/movement/pathfinding.lua

	-- @include src/movement/mesh/links.lua

	-- @include src/movement/mesh/nodes.lua

	buffs = {}

	do
		local fieldByImage = {
			["rbxassetid://2908769047"] = "Dandelion Field",
			["rbxassetid://2908769405"] = "Sunflower Field",
			["rbxassetid://2908769124"] = "Mushroom Field",
			["rbxassetid://2908768973"] = "Clover Field",
			["rbxassetid://2908768899"] = "Blue Flower Field",
			["rbxassetid://2908768829"] = "Bamboo Field",
			["rbxassetid://2908769301"] = "Spider Field",
			["rbxassetid://2908769330"] = "Strawberry Field",
			["rbxassetid://2908769153"] = "Pineapple Patch",
			["rbxassetid://2908769372"] = "Stump Field",
			["rbxassetid://2908768937"] = "Cactus Field",
			["rbxassetid://2908769220"] = "Pumpkin Patch",
			["rbxassetid://2908769190"] = "Pine Tree Forest",
			["rbxassetid://2908818982"] = "Rose Field",
			["rbxassetid://2908769086"] = "Mountain Top Field",
			["rbxassetid://2908769010"] = "Coconut Field",
			["http://www.roblox.com/asset/?id=3835712489"] = "Pepper Patch",
		}

		local buffIcons = {}

		for _, child in ipairs(localPlayer.PlayerGui.ScreenGui:GetChildren()) do
			if child.Name == "TileGrid" then
				table.insert(buffIcons, child)
			end
		end

		table.sort(buffIcons, function(entryA, entryB)
			return entryA.AbsolutePosition.Y < entryB.AbsolutePosition.Y
		end)

		state.boostsgrid = buffIcons[1]
		state.passivesgrid = buffIcons[3] or buffIcons[2]
		buffs.Materials = {}
		buffs.Fields = {}
		buffs.Nectar = {}
		buffs.Graph = {}
		buffs.Winds = {}

		local buffKeys = {
			["1442863423"] = "blueboost",
			["1442859163"] = "redboost",
			["65867881"] = "haste",
			["1629649299"] = "focus",
			["1442725244"] = "bombcombo",
			["8083447646"] = "balloonaura",
			["2000457501"] = "inspire",
			["2499514197"] = "honeymark",
			["2499540966"] = "pollenmark",
			["6077288982"] = "festivemark",
			["253828517"] = "melody",
			["3080919019"] = "jbshare",
			["5101691186"] = "guiding",
			["247421299"] = "clock",
			["7052520309"] = "tideblessing",
			["4866023853"] = "mondo",
			["8173559749"] = "precisemark",
		}

		local materialKeys = {
			["3835877932"] = "TropicalDrink",
			["2495936060"] = "BlueExtract",
			["2495935291"] = "RedExtract",
			["2314214749"] = "Stinger",
			["2584584968"] = "Enzymes",
			["2504978518"] = "Glue",
			["2545746569"] = "Oil",
		}

		local nectarKeys = {
			["8137322789"] = "Comforting",
			["8137317537"] = "Motivating",
			["8137320184"] = "Satisfying",
			["8137318809"] = "Refreshing",
			["8137321630"] = "Invigorating",
		}

		local ignoredBuffIds = {
			"1472425802",
			"1472580249",
			"1472532912",
			"1472491940",
			"1837410537",
			"2032949183",
			"1489734171",
		}

		connections:Add("boosts", state.boostsgrid.ChildAdded:Connect(function(child)
			if child:FindFirstChild("BG") then
				if child.BG:FindFirstChild("Icon") then
					local image = child.BG.Icon.Image
					local iconId = string.match(image, "%d+")
					local buffKey = buffKeys[iconId]
					local materialKey = materialKeys[iconId]
					local nectarKey = nectarKeys[iconId]

					if not (iconId ~= "7052520309" or not string.find(child.BG.Text.Text, "%", 1, true)) then
						buffs["Tidal Surge"] = true
					elseif iconId == "5144723635" then
						buffs.BubbleBloat = child.BG.Bar
						buffs.Graph.bloat = child.BG.Text
					elseif table.find(ignoredBuffIds, iconId) then
						buffs.Bear = true
						buffs.Graph.bear = child.BG.Text
					elseif iconId == "5101328809" then
						tokenSys.sawAuras.Pop=os.clock()
						buffs["Pop Star Aura"] = true
						buffs.Graph.popstar = child.BG.Text
					elseif iconId == "5101329167" then
						tokenSys.noteAura("Scorching",os.clock(),"icon")
						buffs["Scorching Star Aura"] = child.BG.Text
						buffs.Graph.scorchingstar = child.BG.Text
					elseif iconId == "5101329457" then
						tokenSys.sawAuras.Gummy=os.clock()
						buffs["Gummy Star Aura"] = true
						buffs.Graph.gummystar = child.BG.Text
					elseif iconId == "1472256444" then
						buffs.BabyLove = true
						buffs.Graph.babylove = child.BG.Text
					elseif iconId == "8172818074" then
						buffs.Precision = { Text = child.BG.Text, Percent = child.BG.Bar }
						buffs.Graph.precision = child.BG.Text
					elseif iconId == "15460474729" then
						buffs.PuffBlessing = { Text = child.BG.Text, Percent = child.BG.Bar }
					elseif iconId == "6299503651" then
						buffs.NymphBlessing = { Text = child.BG.Text, Percent = child.BG.Bar }
					elseif iconId == "8083443467" then
						buffs.Balloon = { Text = child.BG.Text, Percent = child.BG.Bar }
						buffs.Graph.blessing = child.BG.Text
					elseif iconId == "6077286858" then
						buffs.ReindeerFetch = { Text = child.BG.Text, Percent = child.BG.Bar }
						buffs.Graph.reindeerfetch = child.BG.Text
					elseif iconId == "247422112" then
						buffs.PolarBear = child.BG.Text
					elseif iconId == "3809516302" or iconId == "3582501342" then
						buffs.Cloud = child.BG.Bar
					elseif not (iconId ~= "4097473201" or not string.find(child.BG.Text.Text, ".", 1, true)) then
						buffs.Flame = child.BG.Bar
						buffs.Graph.flameheat = child.BG.Text
					elseif iconId == "15943639398" then
						buffs["Sticker Stacker"] = true
					elseif iconId == "1838129169" then
						buffs.UnlimitedGumdrops = true
					elseif iconId == "2652424740" then
						buffs.FestiveBlessing = true
					elseif iconId == "2060626811" then
						buffs.AntChallenge = true
					elseif iconId == "6087969886" then
						buffs.CoolBreeze = true
					elseif buffKey then
						buffs.Graph[buffKey] = child.BG.Text
					elseif materialKey then
						buffs.Materials[materialKey] = true
					elseif nectarKey then
						buffs.Nectar[nectarKey] = child.BG.Bar
					elseif child.BG.Bar.BackgroundColor3 ~= Color3.fromRGB(255, 228, 81) then
						if child.BG.Bar.BackgroundColor3 == Color3.fromRGB(231, 248, 255) then
							local winds = buffs.Winds
							local windField = fieldByImage[image]
							local tonumber_ = tonumber
							local amountText = string.gsub(child.BG.Text.Text, "x", "")
							winds[windField] = tonumber_(amountText) or 1
						end
					else
						buffs.Fields[fieldByImage[image]] = { Text = child.BG.Text, Percent = child.BG.Bar }
					end
				end
			end
		end))

		connections:Add("boosts2", state.boostsgrid.ChildRemoved:Connect(function(child)
			if child:FindFirstChild("BG") then
				if child.BG:FindFirstChild("Icon") then
					local image = child.BG.Icon.Image
					local iconId = string.match(image, "%d+")
					local buffKey = buffKeys[iconId]
					local materialKey = materialKeys[iconId]
					local nectarKey = nectarKeys[iconId]

					if not (iconId ~= "7052520309" or not string.find(child.BG.Text.Text, "%", 1, true)) then
						buffs["Tidal Surge"] = nil
					elseif iconId == "5144723635" then
						buffs.BubbleBloat = nil
						buffs.Graph.bloat = nil
					elseif table.find(ignoredBuffIds, iconId) then
						buffs.Bear = nil
						buffs.Graph.bear = nil
					elseif iconId == "5101328809" then
						tokenSys.sawAuras.Pop=nil
						buffs["Pop Star Aura"] = nil
						buffs.Graph.popstar = nil
					elseif iconId == "5101329167" then
						-- Icon removal clears visibility only. Keep the activation time.
						if buffs["Scorching Star Aura"]~=child.BG:FindFirstChild("Text") then return end
						buffs["Scorching Star Aura"] = nil
						buffs.Graph.scorchingstar = nil
					elseif iconId == "5101329457" then
						tokenSys.sawAuras.Gummy=nil
						buffs["Gummy Star Aura"] = nil
						buffs.Graph.gummystar = nil
					elseif iconId == "1472256444" then
						buffs.BabyLove = nil
						buffs.Graph.babylove = nil
					elseif iconId == "8172818074" then
						buffs.Precision = nil
						buffs.Graph.precision = nil
					elseif iconId == "15460474729" then
						buffs.PuffBlessing = nil
					elseif iconId == "6299503651" then
						buffs.NymphBlessing = nil
					elseif iconId == "8083443467" then
						buffs.Balloon = nil
						buffs.Graph.blessing = nil
					elseif iconId == "6077286858" then
						buffs.ReindeerFetch = nil
						buffs.Graph.reindeerfetch = nil
					elseif iconId == "247422112" then
						buffs.PolarBear = nil
					elseif iconId == "3809516302" or iconId == "3582501342" then
						buffs.Cloud = nil
					elseif not (iconId ~= "4097473201" or not string.find(child.BG.Text.Text, ".", 1, true)) then
						buffs.Flame = nil
						buffs.Graph.flameheat = nil
					elseif iconId == "15943639398" then
						buffs["Sticker Stacker"] = nil
					elseif iconId == "1838129169" then
						buffs.UnlimitedGumdrops = nil
					elseif iconId == "2652424740" then
						buffs.FestiveBlessing = nil
					elseif iconId == "2060626811" then
						buffs.AntChallenge = nil
					elseif iconId == "6087969886" then
						buffs.CoolBreeze = nil
					elseif buffKey then
						buffs.Graph[buffKey] = nil
					elseif materialKey then
						buffs.Materials[materialKey] = nil
					elseif nectarKey then
						buffs.Nectar[nectarKey] = nil
					elseif child.BG.Bar.BackgroundColor3 ~= Color3.fromRGB(255, 228, 81) then
						if child.BG.Bar.BackgroundColor3 == Color3.fromRGB(231, 248, 255) then
							buffs.Winds[fieldByImage[image]] = nil
						end
					else
						buffs.Fields[fieldByImage[image]] = nil
					end
				end
			end
		end))

		for _, child in ipairs(state.boostsgrid:GetChildren()) do
			if child:FindFirstChild("BG") then
				if child.BG:FindFirstChild("Icon") then
					local image = child.BG.Icon.Image
					local iconId = string.match(image, "%d+")
					local buffKey = buffKeys[iconId]
					local materialKey = materialKeys[iconId]
					local nectarKey = nectarKeys[iconId]

					if not (iconId ~= "7052520309" or not string.find(child.BG.Text.Text, "%", 1, true)) then
						buffs["Tidal Surge"] = true
					elseif iconId == "5144723635" then
						buffs.BubbleBloat = child.BG.Bar
						buffs.Graph.bloat = child.BG.Text
					elseif table.find(ignoredBuffIds, iconId) then
						buffs.Bear = true
						buffs.Graph.bear = child.BG.Text
					elseif iconId == "5101328809" then
						buffs["Pop Star Aura"] = true
						buffs.Graph.popstar = child.BG.Text
					elseif iconId == "5101329167" then
						buffs["Scorching Star Aura"] = child.BG.Text
						buffs.Graph.scorchingstar = child.BG.Text
					elseif iconId == "5101329457" then
						buffs["Gummy Star Aura"] = true
						buffs.Graph.gummystar = child.BG.Text
					elseif iconId == "1472256444" then
						buffs.BabyLove = true
						buffs.Graph.babylove = child.BG.Text
					elseif iconId == "8172818074" then
						buffs.Precision = { Text = child.BG.Text, Percent = child.BG.Bar }
						buffs.Graph.precision = child.BG.Text
					elseif iconId == "15460474729" then
						buffs.PuffBlessing = { Text = child.BG.Text, Percent = child.BG.Bar }
					elseif iconId == "6299503651" then
						buffs.NymphBlessing = { Text = child.BG.Text, Percent = child.BG.Bar }
					elseif iconId == "8083443467" then
						buffs.Balloon = { Text = child.BG.Text, Percent = child.BG.Bar }
						buffs.Graph.blessing = child.BG.Text
					elseif iconId == "6077286858" then
						buffs.ReindeerFetch = { Text = child.BG.Text, Percent = child.BG.Bar }
						buffs.Graph.reindeerfetch = child.BG.Text
					elseif iconId == "247422112" then
						buffs.PolarBear = child.BG.Text
					elseif iconId == "3809516302" or iconId == "3582501342" then
						buffs.Cloud = child.BG.Bar
					elseif not (iconId ~= "4097473201" or not string.find(child.BG.Text.Text, ".", 1, true)) then
						buffs.Flame = child.BG.Bar
						buffs.Graph.flameheat = child.BG.Text
					elseif iconId == "15943639398" then
						buffs["Sticker Stacker"] = true
					elseif iconId == "1838129169" then
						buffs.UnlimitedGumdrops = true
					elseif iconId == "2652424740" then
						buffs.FestiveBlessing = true
					elseif iconId == "2060626811" then
						buffs.AntChallenge = true
					elseif iconId == "6087969886" then
						buffs.CoolBreeze = true
					elseif buffKey then
						buffs.Graph[buffKey] = child.BG.Text
					elseif materialKey then
						buffs.Materials[materialKey] = true
					elseif nectarKey then
						buffs.Nectar[nectarKey] = child.BG.Bar
					elseif child.BG.Bar.BackgroundColor3 ~= Color3.fromRGB(255, 228, 81) then
						if child.BG.Bar.BackgroundColor3 == Color3.fromRGB(231, 248, 255) then
							local imageField = fieldByImage[image]

							if imageField then
								local winds = buffs.Winds
								local amountText = string.gsub(child.BG.Text.Text, "x", "")
								winds[imageField] = tonumber(amountText) or 1
							end
						end
					else
						local imageField = fieldByImage[image]

						if imageField then
							buffs.Fields[imageField] = { Text = child.BG.Text, Percent = child.BG.Bar }
						end
					end
				end
			end
		end
	end

	local function getBoostedFields()
		local boostedList = {}

		for k, field in pairs(buffs.Fields) do
			if (not cfg.boosters.fieldsblacklist or not cfg.boosters.fieldsblacklist[k]) and (k ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) then
				local insert = table.insert
				local v120 = boostedList
				local fieldEntry = { field = k, percent = field.Percent.Size.Y.Scale }
				local tonumber_ = tonumber
				local amountText = string.gsub(field.Text.Text, "x", "")
				fieldEntry.amount = tonumber_(amountText) or 1
				insert(v120, fieldEntry)
			end
		end

		table.sort(boostedList, function(entryA, entryB)
			local amount = entryA.amount
			local amount2 = entryB.amount

			if not entryA.wind then
				amount += 10
			end

			if not entryB.wind then
				amount2 += 10
			end

			if amount == amount2 then
				if entryA.field == "Strawberry Field" or entryA.field == "Coconut Field" or entryA.field == "Pine Tree Forest" then
					amount += 3
				elseif entryA.field ~= "Pepper Patch" then
					if entryA.field == "Rose Field" then
						amount += 1
					end
				else
					amount += 2
				end

				if entryB.field == "Strawberry Field" or entryB.field == "Coconut Field" or entryB.field == "Pine Tree Forest" then
					amount2 += 3
				elseif entryB.field ~= "Pepper Patch" then
					if entryB.field == "Rose Field" then
						amount2 += 1
					end
				else
					amount2 += 2
				end
			end

			return amount > amount2
		end)

		local topField = boostedList[1]
		local wanted = cfg.boosters.wanted

		if topField then
			wanted -= topField.amount
		end

		return topField, wanted
	end

	pickBoostedField = function(v119, v120)
		if not v119 then
			if not v120 then
				local candidates = {}

				if cfg.toys.farmwinds then
					for k, wind in pairs(buffs.Winds) do
						if not cfg.toys.windsblacklist or not cfg.toys.windsblacklist[k] then
							table.insert(candidates, { field = k, amount = wind, wind = true })
						end
					end
				end

				if cfg.boosters.enabled2 then
					for k, field in pairs(buffs.Fields) do
						local tonumber_ = tonumber
						local amountText = string.gsub(field.Text.Text, "x", "")
						local boostAmount = tonumber_(amountText) or 1

						if cfg.boosters.min <= boostAmount and (not cfg.boosters.fieldsblacklist or not cfg.boosters.fieldsblacklist[k]) and (k ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) then
							table.insert(candidates, { field = k, amount = boostAmount })
						end
					end
				end

				table.sort(candidates, function(entryA, entryB)
					local amount = entryA.amount
					local amount2 = entryB.amount

					if not entryA.wind then
						amount += 10
					end

					if not entryB.wind then
						amount2 += 10
					end

					if amount == amount2 then
						if entryA.field == "Pepper Patch" or entryA.field == "Coconut Field" or entryA.field == "Pine Tree Forest" then
							amount += 3
						elseif entryA.field ~= "Rose Field" then
							if entryA.field == "Strawberry Field" then
								amount += 1
							end
						else
							amount += 2
						end

						if entryB.field == "Pepper Patch" or entryB.field == "Coconut Field" or entryB.field == "Pine Tree Forest" then
							amount2 += 3
						elseif entryB.field ~= "Rose Field" then
							if entryB.field == "Strawberry Field" then
								amount2 += 1
							end
						else
							amount2 += 2
						end
					end

					return amount > amount2
				end)

				local bestCandidate = candidates[1]

				if bestCandidate then
					setField(bestCandidate.field)
				end
			else
				local loadedDice = cfg.boosters.allowed["Loaded Dice"]
				local fieldDice = cfg.boosters.allowed["Field Dice"]
				local glitter = cfg.boosters.allowed.Glitter
				local topBoostField, remainingBoost = getBoostedFields()

				if remainingBoost > 0 and not (not cfg.boosters.allowed["Blue Field Booster"] or not state.bluehq or pickBoostedField(true)) then
					toyUse:Do("Blue Field Booster")
					topBoostField, remainingBoost = getBoostedFields()
				end

				if remainingBoost > 0 and not (not cfg.boosters.allowed["Field Booster"] or not (not not (state.bees >= 25) and not pickBoostedField(true))) then
					toyUse:Do("Field Booster")
					topBoostField, remainingBoost = getBoostedFields()
				end

				if remainingBoost > 0 and not (not cfg.boosters.allowed["Red Field Booster"] or not (not not (state.bees >= 15) and not (not state.redhq or pickBoostedField(true)))) then
					toyUse:Do("Red Field Booster")
					topBoostField, remainingBoost = getBoostedFields()
				end

				if not (not loadedDice and not fieldDice and not glitter) then
					local glitter2 = cache.Materials.glitter
					local usedice = cache.Materials.usedice
					local loaded = cache.Materials.loaded
					local chosenBooster = nil
					local dice1field = cache.Materials.dice1field
					local dice2field = cache.Materials.dice2field
					local field = topBoostField and topBoostField.field or cfg.autofarm.field1

					if cfg.boosters.wanted > 2 and not (not topBoostField or topBoostField.amount ~= 1 or not glitter2) then
						local time = glitter2.time

						if os.time() - time < 900 then
							field = glitter2.field
						end
					end

					if not (remainingBoost ~= 0 or not topBoostField) then
						local ok7, time

						if not fieldDice or not (not loadedDice and not (not (topBoostField.percent < 0.3) or not (topBoostField.percent > 0.1)) or not (not loadedDice or not (topBoostField.percent * 15 < 2) or not (topBoostField.percent * 15 > 0.5))) then
							if not (not glitter or not (not loadedDice and topBoostField.percent < 0.1 or not (not loadedDice or not (topBoostField.percent * 15 < 0.5)))) then
								ok7 = not glitter2 or glitter2.field ~= field

								if ok7 then
									if not usedice or os.time() - usedice > 2 then
										chosenBooster = "Glitter"
									end
								else
									time = glitter2.time
									ok7 = not not (os.time() - time > 905)

									if ok7 then
										if not usedice or os.time() - usedice > 2 then
											chosenBooster = "Glitter"
										end
									end
								end
							end
						else
							local ok8 = not dice1field

							if not ok8 then
								local time2 = dice1field.time
								ok8 = os.time() - time2 > 720
							end

							if ok8 then
								if not usedice or os.time() - usedice > 2 then
									chosenBooster = "Field Dice"
								elseif not (not glitter or not (not loadedDice and topBoostField.percent < 0.1 or not (not loadedDice or not (topBoostField.percent * 15 < 0.5)))) then
									ok7 = not glitter2 or glitter2.field ~= field

									if ok7 then
										if not usedice or os.time() - usedice > 2 then
											chosenBooster = "Glitter"
										end
									else
										time = glitter2.time
										ok7 = not not (os.time() - time > 905)

										if ok7 then
											if not usedice or os.time() - usedice > 2 then
												chosenBooster = "Glitter"
											end
										end
									end
								end
							elseif dice1field.field ~= field then
								local ok9 = not dice2field

								if not ok9 then
									local time2 = dice2field.time
									ok9 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
								end

								if ok9 then
									if not usedice or os.time() - usedice > 2 then
										chosenBooster = "Field Dice"
									elseif not (not glitter or not (not loadedDice and topBoostField.percent < 0.1 or not (not loadedDice or not (topBoostField.percent * 15 < 0.5)))) then
										ok7 = not glitter2 or glitter2.field ~= field

										if ok7 then
											if not usedice or os.time() - usedice > 2 then
												chosenBooster = "Glitter"
											end
										else
											time = glitter2.time
											ok7 = not not (os.time() - time > 905)

											if ok7 then
												if not usedice or os.time() - usedice > 2 then
													chosenBooster = "Glitter"
												end
											end
										end
									end
								elseif not (not glitter or not (not loadedDice and topBoostField.percent < 0.1 or not (not loadedDice or not (topBoostField.percent * 15 < 0.5)))) then
									ok7 = not glitter2 or glitter2.field ~= field

									if ok7 then
										if not usedice or os.time() - usedice > 2 then
											chosenBooster = "Glitter"
										end
									else
										time = glitter2.time
										ok7 = not not (os.time() - time > 905)

										if ok7 then
											if not usedice or os.time() - usedice > 2 then
												chosenBooster = "Glitter"
											end
										end
									end
								end
							elseif not (not glitter or not (not loadedDice and topBoostField.percent < 0.1 or not (not loadedDice or not (topBoostField.percent * 15 < 0.5)))) then
								if not glitter2 or glitter2.field ~= field then
									if not usedice or os.time() - usedice > 2 then
										chosenBooster = "Glitter"
									end
								else
									time = glitter2.time

									if os.time() - time > 905 then
										if not usedice or os.time() - usedice > 2 then
											chosenBooster = "Glitter"
										end
									end
								end
							end
						end
					elseif remainingBoost > 0 and (not cfg.boosters.required or remainingBoost < cfg.boosters.wanted) then
						if not loadedDice or not (not fieldDice and not glitter and (not usedice or not not (os.time() - usedice > 2)) and not (not (cfg.boosters.wanted < 4) or not inventory:Has({ ["Loaded Dice"] = 1 }, true, true))) then
							if not loadedDice and not (not fieldDice or not (not glitter and (not usedice or not not (os.time() - usedice > 2)) and (cfg.boosters.wanted == 1 or not (not topBoostField or not (topBoostField.percent < 0.3))))) then
								chosenBooster = "Field Dice"
							else
								local ok2, time, ok3, time2, ok4, time3, time4, ok6, time5

								if not loadedDice and not fieldDice and glitter then
									local ok = not glitter2

									if not ok then
										local time6 = glitter2.time
										ok = not not (os.time() - time6 > 905)
									end

									if ok then
										chosenBooster = "Glitter"
									elseif not (not loadedDice or not (not not (remainingBoost > 2) and (not usedice or not not (os.time() - usedice > 2)))) then
										local ok5 = not dice1field

										if not ok5 then
											time4 = dice1field.time
											ok5 = os.time() - time4 > 780

											if ok5 then
												if inventory:Has({ ["Loaded Dice"] = 1 }, true) then
													chosenBooster = "Loaded Dice"
												elseif not glitter or not ((not usedice or not not (os.time() - usedice > 2)) and (not loaded or not not (os.time() - loaded > 120)) and not (not fieldDice and not loadedDice)) then
													if not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
														ok2 = not dice1field

														if ok2 then
															chosenBooster = "Field Dice"
														else
															time = dice1field.time
															ok2 = os.time() - time > 720

															if ok2 then
																chosenBooster = "Field Dice"
															elseif dice1field.field ~= field then
																ok3 = not dice2field

																if not ok3 then
																	time2 = dice2field.time
																	ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
																end

																if ok3 then
																	chosenBooster = "Field Dice"
																end
															end
														end
													end
												else
													ok4 = not glitter2 or glitter2.field ~= field

													if ok4 then
														chosenBooster = "Glitter"
													else
														time3 = glitter2.time
														ok4 = not not (os.time() - time3 > 905)

														if ok4 then
															chosenBooster = "Glitter"
														elseif not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
															ok2 = not dice1field

															if ok2 then
																chosenBooster = "Field Dice"
															else
																time = dice1field.time
																ok2 = os.time() - time > 720

																if ok2 then
																	chosenBooster = "Field Dice"
																elseif dice1field.field ~= field then
																	ok3 = not dice2field

																	if not ok3 then
																		time2 = dice2field.time
																		ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
																	end

																	if ok3 then
																		chosenBooster = "Field Dice"
																	end
																end
															end
														end
													end
												end
											elseif dice1field.field ~= field then
												ok6 = not dice2field

												if not ok6 then
													time5 = dice2field.time
													ok6 = os.time() - time5 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
												end

												if ok6 then
													if inventory:Has({ ["Loaded Dice"] = 1 }, true) then
														chosenBooster = "Loaded Dice"
													elseif not glitter or not ((not usedice or not not (os.time() - usedice > 2)) and (not loaded or not not (os.time() - loaded > 120)) and not (not fieldDice and not loadedDice)) then
														if not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
															ok2 = not dice1field

															if ok2 then
																chosenBooster = "Field Dice"
															else
																time = dice1field.time
																ok2 = os.time() - time > 720

																if ok2 then
																	chosenBooster = "Field Dice"
																elseif dice1field.field ~= field then
																	ok3 = not dice2field

																	if not ok3 then
																		time2 = dice2field.time
																		ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
																	end

																	if ok3 then
																		chosenBooster = "Field Dice"
																	end
																end
															end
														end
													else
														ok4 = not glitter2 or glitter2.field ~= field

														if ok4 then
															chosenBooster = "Glitter"
														else
															time3 = glitter2.time
															ok4 = not not (os.time() - time3 > 905)

															if ok4 then
																chosenBooster = "Glitter"
															elseif not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
																ok2 = not dice1field

																if ok2 then
																	chosenBooster = "Field Dice"
																else
																	time = dice1field.time
																	ok2 = os.time() - time > 720

																	if ok2 then
																		chosenBooster = "Field Dice"
																	elseif dice1field.field ~= field then
																		ok3 = not dice2field

																		if not ok3 then
																			time2 = dice2field.time
																			ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
																		end

																		if ok3 then
																			chosenBooster = "Field Dice"
																		end
																	end
																end
															end
														end
													end
												elseif not glitter or not ((not usedice or not not (os.time() - usedice > 2)) and (not loaded or not not (os.time() - loaded > 120)) and not (not fieldDice and not loadedDice)) then
													if not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
														ok2 = not dice1field

														if ok2 then
															chosenBooster = "Field Dice"
														else
															time = dice1field.time
															ok2 = os.time() - time > 720

															if ok2 then
																chosenBooster = "Field Dice"
															elseif dice1field.field ~= field then
																ok3 = not dice2field

																if not ok3 then
																	time2 = dice2field.time
																	ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
																end

																if ok3 then
																	chosenBooster = "Field Dice"
																end
															end
														end
													end
												else
													ok4 = not glitter2 or glitter2.field ~= field

													if ok4 then
														chosenBooster = "Glitter"
													else
														time3 = glitter2.time
														ok4 = not not (os.time() - time3 > 905)

														if ok4 then
															chosenBooster = "Glitter"
														elseif not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
															ok2 = not dice1field

															if ok2 then
																chosenBooster = "Field Dice"
															else
																time = dice1field.time
																ok2 = os.time() - time > 720

																if ok2 then
																	chosenBooster = "Field Dice"
																elseif dice1field.field ~= field then
																	ok3 = not dice2field

																	if not ok3 then
																		time2 = dice2field.time
																		ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
																	end

																	if ok3 then
																		chosenBooster = "Field Dice"
																	end
																end
															end
														end
													end
												end
											elseif not glitter or not ((not usedice or not not (os.time() - usedice > 2)) and (not loaded or not not (os.time() - loaded > 120)) and not (not fieldDice and not loadedDice)) then
												if not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
													ok2 = not dice1field

													if ok2 then
														chosenBooster = "Field Dice"
													else
														time = dice1field.time
														ok2 = os.time() - time > 720

														if ok2 then
															chosenBooster = "Field Dice"
														elseif dice1field.field ~= field then
															ok3 = not dice2field

															if not ok3 then
																time2 = dice2field.time
																ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
															end

															if ok3 then
																chosenBooster = "Field Dice"
															end
														end
													end
												end
											else
												ok4 = not glitter2 or glitter2.field ~= field

												if ok4 then
													chosenBooster = "Glitter"
												else
													time3 = glitter2.time
													ok4 = not not (os.time() - time3 > 905)

													if ok4 then
														chosenBooster = "Glitter"
													elseif not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
														ok2 = not dice1field

														if ok2 then
															chosenBooster = "Field Dice"
														else
															time = dice1field.time
															ok2 = os.time() - time > 720

															if ok2 then
																chosenBooster = "Field Dice"
															elseif dice1field.field ~= field then
																ok3 = not dice2field

																if not ok3 then
																	time2 = dice2field.time
																	ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
																end

																if ok3 then
																	chosenBooster = "Field Dice"
																end
															end
														end
													end
												end
											end
										elseif inventory:Has({ ["Loaded Dice"] = 1 }, true) then
											chosenBooster = "Loaded Dice"
										elseif not glitter or not ((not usedice or not not (os.time() - usedice > 2)) and (not loaded or not not (os.time() - loaded > 120)) and not (not fieldDice and not loadedDice)) then
											if not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
												ok2 = not dice1field

												if ok2 then
													chosenBooster = "Field Dice"
												else
													time = dice1field.time
													ok2 = os.time() - time > 720

													if ok2 then
														chosenBooster = "Field Dice"
													elseif dice1field.field ~= field then
														ok3 = not dice2field

														if not ok3 then
															time2 = dice2field.time
															ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
														end

														if ok3 then
															chosenBooster = "Field Dice"
														end
													end
												end
											end
										else
											ok4 = not glitter2 or glitter2.field ~= field

											if ok4 then
												chosenBooster = "Glitter"
											else
												time3 = glitter2.time
												ok4 = not not (os.time() - time3 > 905)

												if ok4 then
													chosenBooster = "Glitter"
												elseif not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
													ok2 = not dice1field

													if ok2 then
														chosenBooster = "Field Dice"
													else
														time = dice1field.time
														ok2 = os.time() - time > 720

														if ok2 then
															chosenBooster = "Field Dice"
														elseif dice1field.field ~= field then
															ok3 = not dice2field

															if not ok3 then
																time2 = dice2field.time
																ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
															end

															if ok3 then
																chosenBooster = "Field Dice"
															end
														end
													end
												end
											end
										end
									elseif not glitter or not ((not usedice or not not (os.time() - usedice > 2)) and (not loaded or not not (os.time() - loaded > 120)) and not (not fieldDice and not loadedDice)) then
										if not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
											ok2 = not dice1field

											if ok2 then
												chosenBooster = "Field Dice"
											else
												time = dice1field.time
												ok2 = os.time() - time > 720

												if ok2 then
													chosenBooster = "Field Dice"
												elseif dice1field.field ~= field then
													ok3 = not dice2field

													if not ok3 then
														time2 = dice2field.time
														ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
													end

													if ok3 then
														chosenBooster = "Field Dice"
													end
												end
											end
										end
									else
										ok4 = not glitter2 or glitter2.field ~= field

										if ok4 then
											chosenBooster = "Glitter"
										else
											time3 = glitter2.time
											ok4 = not not (os.time() - time3 > 905)

											if ok4 then
												chosenBooster = "Glitter"
											elseif not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
												ok2 = not dice1field

												if ok2 then
													chosenBooster = "Field Dice"
												else
													time = dice1field.time
													ok2 = os.time() - time > 720

													if ok2 then
														chosenBooster = "Field Dice"
													elseif dice1field.field ~= field then
														ok3 = not dice2field

														if not ok3 then
															time2 = dice2field.time
															ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
														end

														if ok3 then
															chosenBooster = "Field Dice"
														end
													end
												end
											end
										end
									end
								elseif not loadedDice or not (not not (remainingBoost > 2) and (not usedice or not not (os.time() - usedice > 2))) then
									if not glitter or not ((not usedice or not not (os.time() - usedice > 2)) and (not loaded or not not (os.time() - loaded > 120)) and not (not fieldDice and not loadedDice)) then
										if not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
											ok2 = not dice1field

											if ok2 then
												chosenBooster = "Field Dice"
											else
												time = dice1field.time
												ok2 = os.time() - time > 720

												if ok2 then
													chosenBooster = "Field Dice"
												elseif dice1field.field ~= field then
													ok3 = not dice2field

													if not ok3 then
														time2 = dice2field.time
														ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
													end

													if ok3 then
														chosenBooster = "Field Dice"
													end
												end
											end
										end
									else
										ok4 = not glitter2 or glitter2.field ~= field

										if ok4 then
											chosenBooster = "Glitter"
										else
											time3 = glitter2.time
											ok4 = not not (os.time() - time3 > 905)

											if ok4 then
												chosenBooster = "Glitter"
											elseif not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
												ok2 = not dice1field

												if ok2 then
													chosenBooster = "Field Dice"
												else
													time = dice1field.time
													ok2 = os.time() - time > 720

													if ok2 then
														chosenBooster = "Field Dice"
													elseif dice1field.field ~= field then
														ok3 = not dice2field

														if not ok3 then
															time2 = dice2field.time
															ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
														end

														if ok3 then
															chosenBooster = "Field Dice"
														end
													end
												end
											end
										end
									end
								elseif dice1field then
									time4 = dice1field.time

									if os.time() - time4 > 780 then
										if inventory:Has({ ["Loaded Dice"] = 1 }, true) then
											chosenBooster = "Loaded Dice"
										elseif not glitter or not ((not usedice or not not (os.time() - usedice > 2)) and (not loaded or not not (os.time() - loaded > 120)) and not (not fieldDice and not loadedDice)) then
											if not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
												ok2 = not dice1field

												if ok2 then
													chosenBooster = "Field Dice"
												else
													time = dice1field.time
													ok2 = os.time() - time > 720

													if ok2 then
														chosenBooster = "Field Dice"
													elseif dice1field.field ~= field then
														ok3 = not dice2field

														if not ok3 then
															time2 = dice2field.time
															ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
														end

														if ok3 then
															chosenBooster = "Field Dice"
														end
													end
												end
											end
										else
											ok4 = not glitter2 or glitter2.field ~= field

											if ok4 then
												chosenBooster = "Glitter"
											else
												time3 = glitter2.time
												ok4 = not not (os.time() - time3 > 905)

												if ok4 then
													chosenBooster = "Glitter"
												elseif not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
													ok2 = not dice1field

													if ok2 then
														chosenBooster = "Field Dice"
													else
														time = dice1field.time
														ok2 = os.time() - time > 720

														if ok2 then
															chosenBooster = "Field Dice"
														elseif dice1field.field ~= field then
															ok3 = not dice2field

															if not ok3 then
																time2 = dice2field.time
																ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
															end

															if ok3 then
																chosenBooster = "Field Dice"
															end
														end
													end
												end
											end
										end
									elseif dice1field.field ~= field then
										ok6 = not dice2field

										if not ok6 then
											time5 = dice2field.time
											ok6 = os.time() - time5 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
										end

										if ok6 then
											if inventory:Has({ ["Loaded Dice"] = 1 }, true) then
												chosenBooster = "Loaded Dice"
											elseif not glitter or not ((not usedice or not not (os.time() - usedice > 2)) and (not loaded or not not (os.time() - loaded > 120)) and not (not fieldDice and not loadedDice)) then
												if not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
													ok2 = not dice1field

													if ok2 then
														chosenBooster = "Field Dice"
													else
														time = dice1field.time
														ok2 = os.time() - time > 720

														if ok2 then
															chosenBooster = "Field Dice"
														elseif dice1field.field ~= field then
															ok3 = not dice2field

															if not ok3 then
																time2 = dice2field.time
																ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
															end

															if ok3 then
																chosenBooster = "Field Dice"
															end
														end
													end
												end
											else
												ok4 = not glitter2 or glitter2.field ~= field

												if ok4 then
													chosenBooster = "Glitter"
												else
													time3 = glitter2.time
													ok4 = not not (os.time() - time3 > 905)

													if ok4 then
														chosenBooster = "Glitter"
													elseif not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
														ok2 = not dice1field

														if ok2 then
															chosenBooster = "Field Dice"
														else
															time = dice1field.time
															ok2 = os.time() - time > 720

															if ok2 then
																chosenBooster = "Field Dice"
															elseif dice1field.field ~= field then
																ok3 = not dice2field

																if not ok3 then
																	time2 = dice2field.time
																	ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
																end

																if ok3 then
																	chosenBooster = "Field Dice"
																end
															end
														end
													end
												end
											end
										elseif not glitter or not ((not usedice or not not (os.time() - usedice > 2)) and (not loaded or not not (os.time() - loaded > 120)) and not (not fieldDice and not loadedDice)) then
											if not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
												ok2 = not dice1field

												if ok2 then
													chosenBooster = "Field Dice"
												else
													time = dice1field.time
													ok2 = os.time() - time > 720

													if ok2 then
														chosenBooster = "Field Dice"
													elseif dice1field.field ~= field then
														ok3 = not dice2field

														if not ok3 then
															time2 = dice2field.time
															ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
														end

														if ok3 then
															chosenBooster = "Field Dice"
														end
													end
												end
											end
										else
											ok4 = not glitter2 or glitter2.field ~= field

											if ok4 then
												chosenBooster = "Glitter"
											else
												time3 = glitter2.time
												ok4 = not not (os.time() - time3 > 905)

												if ok4 then
													chosenBooster = "Glitter"
												elseif not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
													ok2 = not dice1field

													if ok2 then
														chosenBooster = "Field Dice"
													else
														time = dice1field.time
														ok2 = os.time() - time > 720

														if ok2 then
															chosenBooster = "Field Dice"
														elseif dice1field.field ~= field then
															ok3 = not dice2field

															if not ok3 then
																time2 = dice2field.time
																ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
															end

															if ok3 then
																chosenBooster = "Field Dice"
															end
														end
													end
												end
											end
										end
									elseif not glitter or not ((not usedice or not not (os.time() - usedice > 2)) and (not loaded or not not (os.time() - loaded > 120)) and not (not fieldDice and not loadedDice)) then
										if not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
											ok2 = not dice1field

											if ok2 then
												chosenBooster = "Field Dice"
											else
												time = dice1field.time
												ok2 = os.time() - time > 720

												if ok2 then
													chosenBooster = "Field Dice"
												elseif dice1field.field ~= field then
													ok3 = not dice2field

													if not ok3 then
														time2 = dice2field.time
														ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
													end

													if ok3 then
														chosenBooster = "Field Dice"
													end
												end
											end
										end
									elseif not glitter2 or glitter2.field ~= field then
										chosenBooster = "Glitter"
									else
										time3 = glitter2.time

										if os.time() - time3 > 905 then
											chosenBooster = "Glitter"
										elseif not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
											if not dice1field then
												chosenBooster = "Field Dice"
											else
												time = dice1field.time

												if os.time() - time > 720 then
													chosenBooster = "Field Dice"
												elseif dice1field.field ~= field then
													ok3 = not dice2field

													if not ok3 then
														time2 = dice2field.time
														ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
													end

													if ok3 then
														chosenBooster = "Field Dice"
													end
												end
											end
										end
									end
								elseif inventory:Has({ ["Loaded Dice"] = 1 }, true) then
									chosenBooster = "Loaded Dice"
								elseif not glitter or not ((not usedice or not not (os.time() - usedice > 2)) and (not loaded or not not (os.time() - loaded > 120)) and not (not fieldDice and not loadedDice)) then
									if not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
										ok2 = not dice1field

										if ok2 then
											chosenBooster = "Field Dice"
										else
											time = dice1field.time
											ok2 = os.time() - time > 720

											if ok2 then
												chosenBooster = "Field Dice"
											elseif dice1field.field ~= field then
												ok3 = not dice2field

												if not ok3 then
													time2 = dice2field.time
													ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
												end

												if ok3 then
													chosenBooster = "Field Dice"
												end
											end
										end
									end
								else
									ok4 = not glitter2 or glitter2.field ~= field

									if ok4 then
										chosenBooster = "Glitter"
									else
										time3 = glitter2.time
										ok4 = not not (os.time() - time3 > 905)

										if ok4 then
											chosenBooster = "Glitter"
										elseif not (not fieldDice or not (not usedice or not not (os.time() - usedice > 2))) then
											ok2 = not dice1field

											if ok2 then
												chosenBooster = "Field Dice"
											else
												time = dice1field.time
												ok2 = os.time() - time > 720

												if ok2 then
													chosenBooster = "Field Dice"
												elseif dice1field.field ~= field then
													ok3 = not dice2field

													if not ok3 then
														time2 = dice2field.time
														ok3 = os.time() - time2 > 720 or dice2field.field1 ~= field and dice2field.field2 ~= field
													end

													if ok3 then
														chosenBooster = "Field Dice"
													end
												end
											end
										end
									end
								end
							end
						else
							chosenBooster = "Loaded Dice"
						end
					end

					if chosenBooster == "Loaded Dice" or not (not chosenBooster or not inventory:Has({ Glitter = 1, ["Field Dice"] = 1 }, true, true)) then
						if chosenBooster == "Glitter" or chosenBooster == "Loaded Dice" then
							setField(field)
							goToField()
						end

						logger.log("Using item:", chosenBooster)

						if inventory:Use(chosenBooster) then
							if chosenBooster == "Field Dice" then
								cache.Materials.usedice = os.time()
								saveConfig(true)
							elseif chosenBooster ~= "Loaded Dice" then
								if chosenBooster == "Glitter" or remainingBoost < 1 then
									cache.Materials.glitter = { field = field, time = os.time() }
									saveConfig(true)
									task.wait(1)
								end
							else
								cache.Materials.usedice = os.time()
								cache.Materials.loaded = os.time()
								saveConfig(true)
								task.wait(1)
							end
						end
					end
				end
			end
		else
			for k, field in pairs(buffs.Fields) do
				local tonumber_ = tonumber
				local amountText = string.gsub(field.Text.Text, "x", "")
				if cfg.boosters.wanted <= (tonumber_(amountText) or 1) and (not cfg.boosters.fieldsblacklist or not cfg.boosters.fieldsblacklist[k]) and (k ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) then
					return true
				end
			end
		end
	end

	tokenFilter = {
		ignored = {
			AquaWave = true,
			BeamShot = true,
			BeesmasLightsFallingStar = true,
			Bubble = true,
			BubbleBloatCollect = true,
			CCRocket = true,
			CCRocketCrosshairs = true,
			CCRocketCrosshairsOld = true,
			DiamondDrain = true,
			EggShield = true,
			FallingCoal = true,
			FallingCoconut = true,
			FallingSnowflake = true,
			FallingStar = true,
			FieldRectPulses = true,
			FieldStar = true,
			GoldenRake = true,
			GummyStar = true,
			Gummyball = true,
			HoneyHammer = true,
			InspireStar = true,
			JellyBeanToss = true,
			KickableCoconut = true,
			KickedComboCoconut = true,
			LocalFlames = true,
			MechsquitoShot = true,
			MythicMeteor = true,
			OrbExplode = true,
			PartyPopper = true,
			PetalShuriken = true,
			PluckedPetal = true,
			PopStar = true,
			PorcelainDipperAbility = true,
			PuffshroomSporeThrow = true,
			RectPulse = true,
			RingPulse = true,
			ScorchingStar = true,
			SnowballThrow = true,
			SnowflakeBreeze = true,
			SpotlightBeam = true,
			StarSaw = true,
			StarShowerGuide = true,
			StickerTokenBeam = true,
			SweepArch = true,
			Triangulate = true,
			WaterRipple = true,
		},
		dupedmap = {
			["rbxassetid://1472425802"] = "dupedbear",
			["rbxassetid://1472580249"] = "dupedbear",
			["rbxassetid://1472532912"] = "dupedbear",
			["rbxassetid://2032949183"] = "dupedbear",
			["rbxassetid://1472491940"] = "dupedbear",
			["rbxassetid://1489734171"] = "dupedbear",
			["rbxassetid://1837410537"] = "dupedbear",
			["rbxassetid://5877939956"] = "dupedsmiley",
		["http://www.roblox.com/asset/?id=5877939956"] = "dupedsmiley",
		},
		list = {},
		LocalFX = function(owner, effectName, effectData)
			if logger and logger.damage and logger.damage.on and (effectName=="MechsquitoShot" or effectName=="CogSawProjectile" or effectName=="MegaMechsquitoShot") then
				pcall(logger.damage.fx,effectName,effectData)
			end
			if effectName ~= "LocalTargetPracticeBeam" or effectData.Action ~= "Make" or effectData.Player ~= localPlayer then
				if effectName ~= "LocalTargetPracticeBeam" or effectData.Action ~= "Touch" then
					if not ((effectName ~= "LocalTargetPracticeBeam" or effectData.Action ~= "TurnPurple") and (effectName ~= "PrecisionPopUp" or effectData.Player ~= localPlayer) or cfg.antilag.precise) then
						return true
					end

					if effectName == "CogSawProjectile" then
						local sawEntry = { Start = effectData.Pos1, End = effectData.Pos2 }
						threadCount += 1
						tracked.cogsaws[sawEntry] = true

						threads.list[threadCount] = task.delay(effectData.EndTime - workspace.ServerTime.Value, function()
							if tracked then
								tracked.cogsaws[sawEntry] = nil
							end
						end)

						return true
					end

					if not (effectName == "LocalTargetPracticeBeam" or effectName == "Precise Shot" or effectName == "PrecisionPopUp") then
						if not cfg.antilag.particles then
							return true
						end

						if not (effectName ~= "Bubble" or effectData.Action ~= "Spawn") then
							local bubbleEntry = { Name = true, ID = effectData.ID, Position = effectData.Pos, Gold = effectData.Gold }
							threadCount += 1
							tracked.bubbles[effectData.ID] = bubbleEntry

							threads.list[threadCount] = task.delay(effectData.Dur, function()
								if tracked then
									tracked.bubbles[effectData.ID] = nil
								end
							end)
						elseif not (effectName ~= "Bubble" or effectData.Action ~= "Pop") then
							tracked.bubbles[effectData.ID] = nil
						elseif effectName ~= "FallingCoconut" or effectData.Target ~= localPlayer and not effectData.Combo then
							if (effectName == "FallingStar" or effectName == "BeesmasLightsFallingStar") and effectData.Target == localPlayer then
								local showerEntry = { Name = true, Position = effectData.Pos, Start = os.time() }
								threadCount += 1
								tracked.showers[showerEntry] = true

								threads.list[threadCount] = task.delay(2, function()
									if tracked then
										tracked.showers[showerEntry] = nil
									end
								end)
							elseif not (effectName ~= "LocalFlames" or effectData.A ~= "N" or effectData.PID ~= localPlayer.UserId) then
								local flameEntry = tracked.flames[effectData.P]

								if not flameEntry then
									local flameData = {
										Name = true,
										Position = effectData.P,
										Size = 1.4 + 0.35 * (math.min(effectData.T, 6) - 1) / 5,
										T = math.min(effectData.T, 6),
										Dark = effectData.D,
									}

									tracked.flames[effectData.P] = flameData
									threadCount += 1

									threads.list[threadCount] = task.delay(flameData.T, function()
										if not (not tracked or flameData.Dark) then
											tracked.flames[effectData.P] = nil
										end
									end)

									threadCount += 1

									threads:Add(threadCount, function()
										while not (not task.wait(1) or not tracked) do
											if not tracked.flames[effectData.P] then
												break
											end
											flameData.T = flameData.T - 1
											flameData.Size = 1.4 + 0.35 * (flameData.T - 1) / 5
										end
									end)
								else
									threadCount += 1
									flameEntry.Dark = effectData.D
									flameEntry.T = math.min(effectData.T, 6)

									threads.list[threadCount] = task.delay(flameEntry.T, function()
										if tracked then
											tracked.flames[effectData.P] = nil
										end
									end)
								end
							elseif effectName == "MythicMeteor" then
								local meteorEntry = { Name = true, Position = effectData.Pos, Size = Vector2.new(effectData.Radius, 0) }
								threadCount += 1
								tracked.meteors[meteorEntry] = true

								threads.list[threadCount] = task.delay(effectData.FallDuration, function()
									if tracked then
										tracked.meteors[meteorEntry] = nil
									end
								end)
							elseif not (effectName ~= "FieldStar" or not ((effectData.Action == "Make" or effectData.Action == "Destroy") and effectData.Type == "Guiding Star")) then
								tracked.guiding[effectData.Zone] = effectData.Action == "Make" and 1 or nil
							elseif effectName ~= "PluckedPetal" then
								if not owner.ignored[effectName] then
									return true
								end
							else
								local petalEntry = { Name = true, ZoneName = effectData.ZoneName, Position = effectData.GoalPos }
								threadCount += 1
								tracked.petals[petalEntry] = true

								threads.list[threadCount] = task.delay(effectData.Duration, function()
									if tracked then
										tracked.petals[petalEntry] = nil
									end
								end)
							end
						elseif effectData.Radius == 20 then
							local trackedEntry = { Name = true, Position = effectData.Pos }

							if state.coconuts then
								state.coconuts = state.coconuts + 1
							end

							threadCount += 1
							tracked.crabcoconuts[trackedEntry] = os.time()

							threads.list[threadCount] = task.delay(2.6, function()
								if tracked then
									tracked.crabcoconuts[trackedEntry] = nil
								end
							end)
						elseif effectData.Radius ~= 13 or not effectData.Friendly or not effectData.Combo or not cfg.autofarm.farmcombococonuts then
							if not (effectData.Radius ~= 13 or not effectData.Friendly) then
								local coconutEntry = { Name = true, Position = effectData.Pos, Start = os.time() }
								threadCount += 1
								tracked.coconuts[coconutEntry] = true

								threads.list[threadCount] = task.delay(effectData.Dur, function()
									if tracked then
										tracked.coconuts[coconutEntry] = nil
									end
								end)
							end
						else
							local comboCoconutEntry = { Name = true, Position = effectData.Pos, Points = effectData.Points }
							threadCount += 1
							tracked.combococonuts[comboCoconutEntry] = true

							threads.list[threadCount] = task.delay(effectData.Dur, function()
								if tracked then
									tracked.combococonuts[comboCoconutEntry] = nil
								end
							end)
						end
					end
				else
					local preciseEntry = tracked.precise2[effectData.ID]

					if preciseEntry then
						preciseEntry.Touched = true
					end

					if not cfg.antilag.precise then
						return true
					end
				end
			else
				tracked.precise2[effectData.ID] = { Name = true, ID = effectData.ID, Position = effectData.Pos, Mark = effectData.Mark }
				tracked.precisegroup[effectData.ID] = effectData.FEID
				threadCount += 1

				threads.list[threadCount] = task.delay(2.5, function()
					if tracked then
						tracked.precise2[effectData.ID] = nil
						tracked.precisegroup[effectData.ID] = nil
					end
				end)

				if not cfg.antilag.precise then
					return true
				end
			end
		end,
		ClientCall = function(callName, callArg)
			if callName == "CompleteQuest" or callName == "CompleteQuestFromPool" then
				setthreadidentity(8)
				local stats = discord.stats
				stats["Quests Done"] = stats["Quests Done"] + 1
				local questInfo = callName == "CompleteQuest" and secureCall(gameApi.Quests.Get, nil, callArg)
				local displayName = callName == "CompleteQuest" and questInfo and questInfo.DisplayName or callArg
				local npc = callName == "CompleteQuest" and questInfo and questInfo.NPC or callArg
				local v122 = callName == "CompleteQuestFromPool" and gameApi:Cache({ "Totals", "QuestPoolCounts", npc }) or npc == "Black Bear" and table.find(questData.blackbear, displayName) or npc == "Mother Bear" and table.find(questData.motherbear, displayName) or npc == "Panda Bear" and table.find(questData.pandabear, displayName) or npc == "Science Bear" and table.find(questData.sciencebear, displayName) or npc == "Dapper Bear" and table.find(questData.dapperbear, displayName) or npc == "Spirit Bear" and table.find(questData.spiritbear, displayName) or 0

				if callName == "CompleteQuestFromPool" then
					local lastQuestName = gameApi:Cache({ "Quests", "PoolLastQuests", npc })
					local lastQuest = secureCall(gameApi.Quests.Get, nil, lastQuestName)
					displayName = lastQuest.DisplayName or lastQuest.Name
				end

				discord.Send(string.gsub(string.gsub(displayName, npc .. ": ", ""), "Bear 2", "Bear"), (npc == "Polar Bear" and "Polar Power: " .. string.gsub(buffs.PolarBear.Text, "x", "") .. " <:PolarPower:1290695100439072798>" or "Total " .. string.gsub(npc, "Bear 2", "Bear") .. " Quests: " .. v122) .. "\nTimestamp: <t:" .. os.time() .. ":R>")
			end
		end,
		StationSpawn = function(stationData)
			if type(stationData) ~= "table" or stationData.Id == nil then
				return
			end
			local model = stationData.Model
			local base = model and model:FindFirstChild("Base")
			local pos = (base and base.Position) or stationData.Position or stationData.Pos
			if not pos then
				return
			end
			local now = os.clock()
			local expires = now + 25
			local serverTime = workspace:FindFirstChild("ServerTime")
			if type(stationData.EndTime) == "number" and serverTime then
				local left = stationData.EndTime - serverTime.Value
				if left > 0 and left < 120 then
					expires = now + left + 2
				end
			elseif type(stationData.Duration) == "number" and stationData.Duration > 0 then
				expires = now + stationData.Duration + 2
			elseif type(stationData.Dur) == "number" and stationData.Dur > 0 then
				expires = now + stationData.Dur + 2
			end
			-- AreaRing.Size.X is diameter (2 * Radius); store diameter here so overlap and questTasks:check match.
			local diameter = (tonumber(stationData.Radius) or 10) * 2
			tracked.marks[stationData.Id] = { Position = pos, Size = Vector2.new(diameter, 0), Expires = expires }

			if model then
				while not model:FindFirstChild("Sign") and os.clock() - now < 1 do
					RunService.Heartbeat:Wait()
				end
				local sign = model:FindFirstChild("Sign")
				local decal = sign and sign:FindFirstChild("FrontDecal")
				if tracked and decal and decal.Texture == "http://www.roblox.com/asset/?id=8173559749" then
					tracked.precisemark[stationData.Id] = true
				end
			end
		end,
		TokenSpawn = function(tokenData)
			-- Rare token fast tween (Teleport To Rares). Normal tokens are tracked by tokenSys.
			if state.tweenLocked then
				return
			end
			local distance = distanceTo(tokenData.Pos)
			local tween = TweenService:Create(getRootPart(), TweenInfo.new(distance / 200, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { CFrame = CFrame.new(tokenData.Pos) })
			stopMovement()
			state.fasttween = true
			tween:Play()
			threadCount += 1

			threads:Add(threadCount, function()
				tween.Completed:Wait()
				task.wait(distance > 200 and 0.3 or 0.1)
				state.fasttween = nil
			end)
		end,
		DupedTokenSpawn = function(owner, tokenData)
			local tokenEntry = { Name = true, ID = tokenData.ID, Position = tokenData.Pos, Icon = tokenData.Icon, Start = os.clock(), EndTime = tokenData.EndTime }
			local listName = owner.dupedmap[tokenData.Icon] or "dupedtokens"
			tracked[listName][tokenData.ID] = tokenEntry
			threadCount += 1

			threads.list[threadCount] = task.delay(tokenData.EndTime - workspace.ServerTime.Value, function()
				if tracked then
					tracked[listName][tokenData.ID] = nil
				end
			end)
		end,
		DupedTokenDestroy = function(tokenId)
			tracked.dupedbear[tokenId] = nil
			tracked.dupedsmiley[tokenId] = nil
			tracked.dupedtokens[tokenId] = nil
		end,
		DupedTokenCharge = function(tokenId)
			local tokenEntry = tracked.dupedbear[tokenId] or tracked.dupedsmiley[tokenId] or tracked.dupedtokens[tokenId]

			if tokenEntry then
				tokenEntry.ChargeStart = os.clock()
			end
		end,
		DupedTokenUncharge = function(tokenId)
			local tokenEntry = tracked.dupedbear[tokenId] or tracked.dupedsmiley[tokenId] or tracked.dupedtokens[tokenId]

			if tokenEntry then
				tokenEntry.ChargeStart = nil
			end
		end,
	}

	memoryMatch = {
		blacklist = {},
		Get = function(tiles, matchedFlags, imageId, targetCount, requireFlipped)
			local firstMatch = nil
			local secondMatch = nil
			local matchCount = 0

			for i, tile in ipairs(tiles) do
				if not matchedFlags[i] then
					local objCard = tile.StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
					local TextCount = objCard.ObjContent.ObjImage:FindFirstChild("TextCount")

					if TextCount then
						local tonumber_ = tonumber
						local countText = string.gsub(objCard.ObjContent.ObjImage.TextCount.Text, "x", "")
						TextCount = tonumber_(countText)
					end

					TextCount = TextCount or 1
					local cardImageId = string.match(objCard.ObjContent.ObjImage.Image, "%d+")

					if imageId ~= "3690982763" then
						if imageId == cardImageId then
							if targetCount == TextCount then
								if not requireFlipped or objCard.ObjBorder.Visible then
									matchCount += 1

									if not firstMatch then
										firstMatch = { tile, i }
									else
										secondMatch = { tile, i }
										break
									end
								end
							end
						end
					end
				end
			end

			return matchCount, firstMatch, secondMatch
		end,
		Do = function(matcher, gameFrame, slotFrame, tileList)
			local countLabel = gameFrame.ChancesFrame.CountLabel
			local attempts = 0
			local matchedFlags = {}

			for _, tile in ipairs(tileList) do
				local objCard = tile.StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
				local TextCount = objCard.ObjContent.ObjImage:FindFirstChild("TextCount")

				if TextCount then
					local tonumber_ = tonumber
					local countText = string.gsub(objCard.ObjContent.ObjImage.TextCount.Text, "x", "")
					TextCount = tonumber_(countText)
				end

				TextCount = TextCount or 1
				local cardImageId = string.match(objCard.ObjContent.ObjImage.Image, "%d+")

				if cardImageId ~= "3690982763" then
					local matchCount, firstMatch, secondMatch = matcher.Get(tileList, matchedFlags, cardImageId, TextCount, true)

					if matchCount == 2 then
						matchedFlags[firstMatch[2]] = true
						matchedFlags[secondMatch[2]] = true
					end
				end
			end

			local now = os.clock()
			local matchGame = debug.getupvalue(gameApi.MemoryMatchManager, 2)
			if not matchGame then
				logger.warn("Active memory match game is nil")
				return
			end

			while not matchGame.Grid.InputActive and os.clock() - now < 4 do
				RunService.Heartbeat:Wait()
			end

			while not (not (attempts < 20) or countLabel.Text == "0" or not (#tileList > 0)) do
				attempts += 1
				local pairA = nil
				local pairB = nil
				local skipTiles = {}

				for i, tile in ipairs(tileList) do
					if not matchedFlags[i] then
						local objCard = tile.StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
						local TextCount = objCard.ObjContent.ObjImage:FindFirstChild("TextCount")

						if TextCount then
							local tonumber_ = tonumber
							local countText = string.gsub(objCard.ObjContent.ObjImage.TextCount.Text, "x", "")
							TextCount = tonumber_(countText)
						end

						TextCount = TextCount or 1
						local cardImageId = string.match(objCard.ObjContent.ObjImage.Image, "%d+")

						if cardImageId ~= "3690982763" then
							local matchCount, firstMatch, secondMatch = matcher.Get(tileList, matchedFlags, cardImageId, TextCount, false)

							if countLabel.Text == "1" or not (matchCount == 1 or matcher.blacklist[cardImageId]) then
								if matchCount == 2 then
									pairA = firstMatch
									pairB = secondMatch
								end
							else
								skipTiles[tile] = true
							end
						end
					end
				end

				if not pairA or not pairB then
					local randomIndex = math.random(#tileList)
					local randomTile = tileList[randomIndex]
					local retries = 0

					while not (not skipTiles[randomTile] and not matchedFlags[randomIndex]) do
						if retries > 100 then
							error("return", 0)
						end

						retries += 1
						randomIndex = math.random(#tileList)
						randomTile = tileList[randomIndex]
					end

					local now2 = os.clock()
					secureCall(gameApi.MemoryMatch, matchGame, secureCall(matchGame.Grid.GetTileAtIndex, matchGame.Grid, randomIndex))

					while not matchGame.Grid.InputActive and not matchGame.Finished and os.clock() - now2 < 2 do
						RunService.Heartbeat:Wait()
					end

					task.wait(0.15)
				else
					local objCard = pairA[1].StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
					local objCard2 = pairB[1].StageGrow.StagePop.StageFlip.ObjCard.ObjContent.GuiTile.StageGrow.StagePop.StageFlip.ObjCard
					local now2 = os.clock()

					if not objCard.ObjBorder.Visible then
						secureCall(gameApi.MemoryMatch, matchGame, secureCall(matchGame.Grid.GetTileAtIndex, matchGame.Grid, pairA[2]))

						while not matchGame.Grid.InputActive and not matchGame.Finished and os.clock() - now2 < 2 do
							RunService.Heartbeat:Wait()
						end

						task.wait(0.15)
					end

					if not objCard2.ObjBorder.Visible then
						secureCall(gameApi.MemoryMatch, matchGame, secureCall(matchGame.Grid.GetTileAtIndex, matchGame.Grid, pairB[2]))

						while not matchGame.Grid.InputActive and not matchGame.Finished and os.clock() - now2 < 2 do
							RunService.Heartbeat:Wait()
						end

						task.wait(0.15)
					end

					matchedFlags[pairA[2]] = true
					matchedFlags[pairB[2]] = true
				end
			end

			local now2 = os.clock()

			while not (not gameGui.MinigameLayer.Visible or not (os.clock() - now2 < 6)) do
				RunService.Heartbeat:Wait()
			end

			task.wait(0.1)
		end,
	}

	do
		local function amuletStatKind(statText)
			if string.find(statText, "+Passive:") then
				return "+Passive:"
			end

			if string.find(statText, "-%d*%%") then
				return "-%"
			end

			if string.find(statText, "%%") then
				return "+%"
			end

			if not string.find(statText, "+") then
				return "x"
			end
			return "+"
		end

		local function amuletMatches(modConfig, amuletTitle, farmPopup)
			local popupLines = {}

			for match in string.gmatch(localPlayer.PlayerGui.ScreenGui.RewardsPopUp.AmuletFrame.InfoNew.Text, "[^\r\n]+") do
				table.insert(popupLines, (string.gsub(match, "<[^>]+>", "")))
			end

			if not state.amulets then
				local okAmulets, decodedAmulets = pcall(function()
					return HttpService:JSONDecode(game:HttpGet(getUrl("amulets.json")))
				end)
				if not okAmulets or type(decodedAmulets) ~= "table" then
					ui.Notify("Auto " .. tostring(amuletTitle), "Failed to load amulets.json")
					return
				end
				state.amulets = decodedAmulets
			end

			local amuletPools = state.amulets[amuletTitle]
			if not amuletPools then
				ui.Notify("Auto " .. tostring(amuletTitle), "Missing amulet data")
				return
			end
			local hasMods = nil

			for _, modGroup in pairs(modConfig) do
				for k, modEntry in pairs(modGroup) do
					if not (k == "Amount" or not modEntry[1]) then
						hasMods = true
						break
					end
				end
			end

			if not hasMods then
				ui.Notify("Auto " .. tostring(amuletTitle), "No mods configured")
				return
			end

			for k, groupMods in pairs(modConfig) do
				local poolInfo = amuletPools[tonumber(string.match(k, "%d+"))]
				if farmPopup and not poolInfo then return nil end
				local select = poolInfo and poolInfo.Select or 1
				local wantedCount = 0
				local requiredCount = 0
				local matchedCount = 0

				for k2, modOption in pairs(groupMods) do
					if not (k2 == "Amount" or not modOption[1]) then
						wantedCount += 1

						if modOption[2] then
							requiredCount += 1
						end
					end
				end

				if select < requiredCount then
					ui.Notify("Auto " .. tostring(amuletTitle), "Required mods exceed pool amount")
					return
				end

				if not (wantedCount > 0) then
					continue
				end
				local neededMatches = wantedCount

				if select < neededMatches then
					neededMatches = select
				end

				for k2, wantedMod in pairs(groupMods) do
					if not (k2 == "Amount" or not wantedMod[1]) then
						local before = matchedCount
						for _, popupLine in ipairs(popupLines) do
							if string.lower(string.match(popupLine, "%s(.+)") or "") ~= string.lower(string.match(k2, "%s(.+)") or "") or amuletStatKind(popupLine) ~= amuletStatKind(k2) then
								continue
							end
							local amountText, percentSign, statName = string.match(string.gsub(popupLine, ",", ""), "([x+%-]?%d+%.?%d*)(%%?) (.+)")

							if not amountText then
								if not string.match(popupLine, "%+Passive: (.+)") then
									continue
								end
								matchedCount += 1
								break
							end

							local lineValue = tonumber(string.sub(amountText, 2)) or tonumber(amountText)

							if string.find(popupLine, "%", 1, true) then
								lineValue /= 100
							end

							if wantedMod[3] <= lineValue then
								matchedCount += 1
								break
							end

							if not wantedMod[2] then
								continue
							end
							return false
						end
						if farmPopup and wantedMod[2] and matchedCount == before then return false end
					end

					if farmPopup or matchedCount ~= neededMatches then
						continue
					end
					break
				end

				if farmPopup and matchedCount < neededMatches or not farmPopup and matchedCount ~= neededMatches then
					return false
				end
			end

			return true
		end

		local farmAmulets = {
			["Ant Amulet"] = "ant", ["King Beetle Amulet"] = "kb",
			["Cog Amulet"] = "rbc", ["Stick Bug Amulet"] = "sb", ["Shell Amulet"] = "snail",
		}

		-- nil means wait for the player. Only an explicit decision may press a button.
		local function farmDecision(key, name, title, stats)
			local settings = cfg.amulet
			if settings[key .. "2"] then return false end
			if not settings[key] then return nil end
			local mods, tier = settings[key .. "4"], settings[key .. "3"]
			if type(mods) ~= "table" or not next(mods) or not stats:find("%S") then return nil end
			local expected = name
			if key ~= "kb" then
				if type(tier) ~= "string" or tier == "" then return nil end
				expected = tier .. " " .. name
			end
			local matches = amuletMatches(mods, expected, true)
			if matches == nil then return nil end
			return title == expected and matches
		end

		handleAmuletPopup = function(blockingGui)
			local gui = localPlayer.PlayerGui.ScreenGui
			local rewardsPopUp = gui.RewardsPopUp
			if not rewardsPopUp.Visible or (blockingGui and blockingGui.Visible) then return end
			local frame = rewardsPopUp.AmuletFrame
			local text, stats = frame.Title.Text, frame.InfoNew.Text
			local kind, name
			for label, key in pairs(farmAmulets) do
				if text:find(label, 1, true) then kind, name = key, label break end
			end
			if not kind then return end
			local question = gui.QuestionBox
			local function current()
				return state and not state.disconnect and not (blockingGui and blockingGui.Visible)
					and localPlayer.PlayerGui.ScreenGui == gui and gui.RewardsPopUp == rewardsPopUp
					and gui.QuestionBox == question and rewardsPopUp.AmuletFrame == frame
			end
			local function unchanged()
				return current() and rewardsPopUp.Visible and frame.Title.Text == text and frame.InfoNew.Text == stats
			end
			local function manual(reason)
				if not current() or not ((rewardsPopUp.Visible and frame.Title.Text == text) or question.Visible) then return true end
				logger.log("Waiting for manual choice:", text, reason)
				while current() and ((rewardsPopUp.Visible and frame.Title.Text == text) or question.Visible) do
					RunService.Heartbeat:Wait()
				end
				return true
			end

			if question.Visible then return manual("Confirmation already open") end
			local ok, replace = pcall(farmDecision, kind, name, text, stats)
			if not unchanged() or question.Visible then return manual("Popup changed") end
			if not ok or replace == nil then return manual("Check settings or choose manually") end

			-- A delayed response is not proof that the game accepted either choice.
			-- Send each click once. Never force the reward closed or hide a new roll.
			local button = rewardsPopUp[replace and "YesButton" or "NoButton"]
			if not button or not pcall(input.pressButton, input, button, true, true) then
				return manual("Choice unavailable")
			end
			if replace then
				local deadline = os.clock() + 2
				while unchanged() and not question.Visible and os.clock() < deadline do
					RunService.Heartbeat:Wait()
				end
				if not unchanged() or not question.Visible then return manual("Replace not confirmed") end
				local settings = cfg.amulet
				if not settings[kind] or settings[kind .. "2"] then return manual("Settings changed") end
				local confirm = question.Box and question.Box.YesButton
				if not confirm or not pcall(input.pressButton, input, confirm, true, true) then
					return manual("Confirmation unavailable")
				end
			end
			local deadline = os.clock() + 3
			while current() and (unchanged() or question.Visible) and os.clock() < deadline do
				RunService.Heartbeat:Wait()
			end
			if current() and (rewardsPopUp.Visible or question.Visible) then
				return manual("Waiting for the game to close the reward")
			end
			return true
		end

		autoStarAmulet = function()
			local finished = nil

			while not (not RunService.Heartbeat:Wait() or finished) do
				local ok, result = pcall(function()
					if not cfg.amulet.star3 or not cfg.amulet.star4 then
						ui.Notify("Auto Star Amulet", "No amulet config set")
						controls["Auto Star Amulet"].Set(false)
						finished = true
						return
					end

					logger.log("Doing", cfg.amulet.star3, "Star Amulet Generator")
					local label = cfg.amulet.star3 .. " Star Amulet Generator"
					local generator = workspace.Toys[label]
					goTo(generator.Platform.Position, label)
					local rewardsPopUp = localPlayer.PlayerGui.ScreenGui.RewardsPopUp
					local activateButton = gameGui.ActivateButton

					while true do
						if localPlayer.CoreStats.Honey.Value > 1e10 then
							if not RunService.Heartbeat:Wait() then
								return
							end

							if not rewardsPopUp.Visible or not string.find(rewardsPopUp.AmuletFrame.Title.Text, "Supreme Star Amulet") then
								local now = os.clock()

								while activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) and os.clock() - now < 2 do
									RunService.Heartbeat:Wait()
								end

								secureCall(gameApi.Toys, localPlayer, generator)

								if not (cfg.amulet.star3 ~= "Supreme" or not (localPlayer.CoreStats.Honey.Value > 5e11)) then
									input:questionBox(cfg.misc.rolldouble, 2)
								end
							end

							local now = os.clock()

							while not rewardsPopUp.Visible and os.clock() - now < 2 do
								RunService.Heartbeat:Wait()
							end

							task.wait(0.5)
							if not rewardsPopUp.Visible then
								break
							end

							if not (not string.find(rewardsPopUp.AmuletFrame.Title.Text, "Star Amulet") or not amuletMatches(cfg.amulet.star4, rewardsPopUp.AmuletFrame.Title.Text)) then
								logger.log("Found", cfg.amulet.star4, "Star Amulet")

								while rewardsPopUp.Visible do
									task.wait(1)
								end
							end

							if rewardsPopUp.Visible then
								local noButton = rewardsPopUp.NoButton

								while rewardsPopUp.Visible do
									input:pressButton(noButton, true, true)
								end
							end
						else
							return
						end
					end

					logger.warn("Failed to get info for Star Amulet")
				end)

				if not ok and result ~= "return" then
					task.wait()
					logger.warn(result)
					task.wait(1)
				end
			end
		end

		-- Auto Progression: generate a Star Amulet from the best unlocked generator tier.
		-- Bronze-Diamond: a higher tier than the one equipped is always accepted. With "Reroll Star Amulet" on
		-- and a mod config for the equipped tier, new gifted discoveries trigger a few rerolls (matches only).
		-- Supreme: you pick the passive(s) you want. It keeps rolling while you have the honey, keeps only an
		-- amulet with one of those passives, and when honey runs out it returns so normal farming continues.
		progStarAmulet = function(playerData)
			if not cfg.toys.progamulet or not playerData then
				return
			end

			local tiers = { "Bronze", "Silver", "Gold", "Diamond", "Supreme" }
			local giftedCount = secureCall(gameApi.StatTools.GetDiscoveredGiftedTypesCount, playerData) or 0
			local equippedAmulet = playerData.Amulets and playerData.Amulets.Star
			local equipped = equippedAmulet and equippedAmulet.Type
			local equippedRank = 0

			for i, tier in ipairs(tiers) do
				if equipped == tier .. " Star Amulet" then
					equippedRank = i
				end
			end

			local bestRank, generator, nextTier

			for i, tier in ipairs(tiers) do
				local toy = workspace.Toys:FindFirstChild(tier .. " Star Amulet Generator")
				local giftedReq = toy and toy:FindFirstChild("GiftedReq")

				if giftedReq then
					if giftedCount >= giftedReq.Value then
						bestRank, generator = i, toy
					elseif not nextTier then
						nextTier = tier .. " at " .. giftedReq.Value
					end
				end
			end

			local function setStatus(text)
				if controls["Star Amulet Status"] then
					controls["Star Amulet Status"].Text = "Star amulet: " .. text
				end
			end

			setStatus((equipped or "none") .. (nextTier and (" | next: " .. nextTier) or ""))

			if not bestRank then
				return
			end

			local tierName = tiers[bestRank]
			local amuletTitle = tierName .. " Star Amulet"
			local wantedPassives = {}

			if tierName == "Supreme" and type(cfg.toys.progpassive) == "table" then
				for passive, selected in pairs(cfg.toys.progpassive) do
					if selected then
						table.insert(wantedPassives, passive)
					end
				end
			end

			local function hasWantedPassive(passives)
				for _, wanted in ipairs(wantedPassives) do
					if passives[wanted] then
						return wanted
					end
				end
			end

			local mode

			if tierName == "Supreme" then
				if #wantedPassives == 0 then
					setStatus((equipped or "none") .. " | select a Supreme passive")
					return
				end

				local equippedPassives = {}

				if equippedRank == 5 then
					for _, mod in ipairs(equippedAmulet.Mods or {}) do
						if mod.Type == "PlayerAbility" and mod.Params and mod.Params.Ability then
							equippedPassives[mod.Params.Ability] = true
						end
					end

					local found = hasWantedPassive(equippedPassives)

					if found then
						setStatus("Supreme with " .. found .. " (done)")
						return
					end
				end

				mode = "passive"
			elseif bestRank > equippedRank then
				mode = "upgrade"
			elseif bestRank == equippedRank and cfg.toys.progamuletreroll and cfg.amulet.star3 == tierName and type(cfg.amulet.star4) == "table" and next(cfg.amulet.star4) ~= nil and (cfg.toys.progamuletcount or 0) < giftedCount then
				mode = "reroll"
			else
				return
			end

			local cost = generator.CostAmount.Value

			if localPlayer.CoreStats.Honey.Value < cost then
				if mode == "passive" then
					setStatus("saving for Supreme roll (" .. formatNumber(cost) .. " honey)")
				end
				return
			end

			local rewardsPopUp = localPlayer.PlayerGui.ScreenGui.RewardsPopUp
			local activateButton = gameGui.ActivateButton

			local function closePopup(accept)
				local deadline = os.clock() + 5

				if accept then
					local questionBox = localPlayer.PlayerGui.ScreenGui.QuestionBox

					while rewardsPopUp.Visible and not questionBox.Visible and os.clock() < deadline do
						input:pressButton(rewardsPopUp.YesButton, true, true)
					end

					while questionBox.Visible and os.clock() < deadline do
						input:pressButton(questionBox.Box.YesButton, true, true)
					end
				else
					while rewardsPopUp.Visible and os.clock() < deadline do
						input:pressButton(rewardsPopUp.NoButton, true, true)
					end
				end
			end

			local function popupPassives()
				local passives = {}

				for line in string.gmatch(rewardsPopUp.AmuletFrame.InfoNew.Text, "[^\r\n]+") do
					local passive = string.match(line, "Passive:%s*(.-)%s*$")

					if passive then
						passive = string.gsub(passive, "<[^>]+>", "")
						passives[passive] = true
					end
				end

				return passives
			end

			local function generateOnce()
				if localPlayer.CoreStats.Honey.Value < cost then
					return
				end

				if distanceTo(generator.Platform.Position, true) > 10 then
					goTo(generator.Platform.Position, generator.Name)
				end

				local now = os.clock()

				while activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) and os.clock() - now < 2 do
					RunService.Heartbeat:Wait()
				end

				secureCall(gameApi.Toys, localPlayer, generator)

				if tierName == "Supreme" and localPlayer.CoreStats.Honey.Value > 5e11 then
					input:questionBox(cfg.misc.rolldouble, 2)
				end

				now = os.clock()

				while not rewardsPopUp.Visible and os.clock() - now < 3 do
					RunService.Heartbeat:Wait()
				end

				task.wait(0.5)
				return rewardsPopUp.Visible and string.find(rewardsPopUp.AmuletFrame.Title.Text, "Star Amulet", 1, true) ~= nil
			end

			if mode == "upgrade" then
				logger.log("Auto Progression: Upgrading Star Amulet to", amuletTitle, "(" .. giftedCount .. " gifted types)")

				if not generateOnce() then
					logger.warn("Auto Progression: Failed to generate", amuletTitle)
					closePopup(false)
					return
				end

				closePopup(true)
				cfg.toys.progamuletcount = giftedCount
				saveConfig()

				if not state.disconnect and not (not cfg.webhook.enabled or cfg.webhook.url == "") then
					discord.Send("Atlas Progression", "Equipped " .. amuletTitle .. " (" .. giftedCount .. " gifted types)\nTimestamp: <t:" .. os.time() .. ":R>")
				end
			elseif mode == "passive" then
				logger.log("Auto Progression: Rolling Supreme Star Amulet for", table.concat(wantedPassives, " / "))
				local rolls = 0

				-- Cap per pass so the rest of progression still gets a turn; the next pass picks up where this left off.
				while rolls < 25 and localPlayer.CoreStats.Honey.Value >= cost do
					if not generateOnce() then
						closePopup(false)
						break
					end

					rolls += 1
					local found = hasWantedPassive(popupPassives())

					if found then
						logger.log("Auto Progression: Got Supreme Star Amulet with", found, "after", rolls, "roll(s)")
						closePopup(true)

						if not state.disconnect and not (not cfg.webhook.enabled or cfg.webhook.url == "") then
							discord.Send("Atlas Progression", "Equipped Supreme Star Amulet with " .. found .. "\nTimestamp: <t:" .. os.time() .. ":R>")
						end

						setStatus("Supreme with " .. found .. " (done)")
						break
					end

					closePopup(false)
					setStatus("rolling Supreme for " .. table.concat(wantedPassives, " / ") .. " (" .. rolls .. " this session)")
				end

				if localPlayer.CoreStats.Honey.Value < cost then
					logger.log("Auto Progression: Out of honey for Supreme rolls, back to farming")
				end
			else
				local rolls = math.max(1, tonumber(cfg.toys.progamuletrolls) or 5)
				logger.log("Auto Progression: Rerolling", amuletTitle, "for new gifted types (up to", rolls, "rolls)")

				for i = 1, rolls do
					if not generateOnce() then
						closePopup(false)
						break
					end

					if amuletMatches(cfg.amulet.star4, rewardsPopUp.AmuletFrame.Title.Text) then
						logger.log("Auto Progression: Found a better", amuletTitle)
						closePopup(true)
						break
					end

					closePopup(false)
				end

				cfg.toys.progamuletcount = giftedCount
				saveConfig()
			end

			gameApi:CacheUpdate()
		end

		autoMoonAmulet = function()
			local finished = nil

			while not (not RunService.Heartbeat:Wait() or finished) do
				local ok, result = pcall(function()
					if not cfg.amulet.moon4 then
						ui.Notify("Auto Moon Amulet", "No amulet config set")
						controls["Auto Moon Amulet"].Set(false)
						finished = true
						return
					end

					logger.log("Doing", "Moon Amulet Generator")
					local moonAmuletGenerator = workspace.Toys["Moon Amulet Generator"]
					goTo(moonAmuletGenerator.Platform.Position, "Moon Amulet Generator")
					local rewardsPopUp = localPlayer.PlayerGui.ScreenGui.RewardsPopUp
					local activateButton = gameGui.ActivateButton

					while true do
						if not string.find(input:pressActivateButton(), "You need") then
							if not RunService.Heartbeat:Wait() then
								return
							end

							if not rewardsPopUp.Visible or not string.find(rewardsPopUp.AmuletFrame.Title.Text, "Moon Amulet") then
								local now = os.clock()

								while activateButton.BackgroundColor3 ~= Color3.fromRGB(50, 131, 255) and os.clock() - now < 2 do
									RunService.Heartbeat:Wait()
								end

								secureCall(gameApi.Toys, localPlayer, moonAmuletGenerator)
							end

							local now = os.clock()

							while not rewardsPopUp.Visible and os.clock() - now < 2 do
								RunService.Heartbeat:Wait()
							end

							task.wait(0.5)
							if not rewardsPopUp.Visible then
								break
							end

							if not (not string.find(rewardsPopUp.AmuletFrame.Title.Text, "Moon Amulet") or not amuletMatches(cfg.amulet.moon4, "Moon Amulet")) then
								logger.log("Found Moon Amulet")

								while rewardsPopUp.Visible do
									task.wait(1)
								end
							end

							if rewardsPopUp.Visible then
								local noButton = rewardsPopUp.NoButton

								while rewardsPopUp.Visible do
									input:pressButton(noButton, true, true)
								end
							end
						else
							return
						end
					end

					logger.warn("Failed to get info for Moon Amulet")
				end)

				if not ok and result ~= "return" then
					task.wait()
					logger.warn(result)
					task.wait(1)
				end
			end
		end
	end

	skipDialog = function(dialog, v120, pickFirstOption)
		local optionFrame = dialog.OptionFrame
		local now = os.clock()

		while not (not dialog.Visible or not (os.clock() - now < 20)) do
			if not optionFrame.Visible then
				local incrementDialogue = localPlayer.PlayerGui.Camera.Controllers.NPC.IncrementDialogue
				secureCall(incrementDialogue.Invoke, incrementDialogue)
				RunService.Heartbeat:Wait()
			else
				input:pressButton(pickFirstOption and optionFrame.Option1 or optionFrame.Option3.Visible and optionFrame.Option3 or optionFrame.Option2.Visible and optionFrame.Option2 or optionFrame.Option1, true, true)
			end
		end
	end

	closePopups = function()
		local dialog = gameGui.Dialog
		local beeStats = localPlayer.PlayerGui.ScreenGui.BeeStats
		local beePopUp = localPlayer.PlayerGui.ScreenGui.BeePopUp
		local windShrineGui = localPlayer.PlayerGui.ScreenGui.WindShrineGui
		local questionBox = localPlayer.PlayerGui.ScreenGui.QuestionBox
		local quantityBox = localPlayer.PlayerGui.ScreenGui.QuantityBox

		if dialog.Visible then
			skipDialog(dialog)
		end

		if windShrineGui.Visible then
			local cancelButton = windShrineGui.Box.CancelButton

			while windShrineGui.Visible do
				input:pressButton(cancelButton, true, true)
			end

			local now = os.clock()

			while not dialog.Visible and os.clock() - now < 2 do
				RunService.Heartbeat:Wait()
			end

			if dialog.Visible then
				skipDialog(dialog)
			end
		end

		-- Do not let generic popup cleanup cancel an amulet confirmation.
		local handledAmulet = localPlayer.PlayerGui.ScreenGui.RewardsPopUp.Visible and handleAmuletPopup()
		if not handledAmulet and questionBox.Visible then
			local noButton = questionBox.Box.NoButton

			while questionBox.Visible do
				input:pressButton(noButton, true, true)
			end
		end

		if quantityBox.Visible then
			local cancelButton = quantityBox.Box.CancelButton

			while quantityBox.Visible do
				input:pressButton(cancelButton, true, true)
			end
		end

		if beeStats.Visible then
			local inspectorMod = secureCall(require, ReplicatedStorage.Gui.BeeInspector)
			if type(inspectorMod) == "table" and inspectorMod.Close then
				secureCall(inspectorMod.Close)
			end

			while not (not beeStats.Visible or not (beeStats.AbsoluteSize.X > 10)) do
				RunService.Heartbeat:Wait()
			end
		end

		if beePopUp.Visible then
			local popUpMod = secureCall(require, ReplicatedStorage.Gui.BeePopUp)
			if type(popUpMod) == "table" and popUpMod.Close then
				secureCall(popUpMod.Close)
			end

			while not (not beePopUp.Visible or not (beePopUp.AbsoluteSize.X > 10)) do
				RunService.Heartbeat:Wait()
			end
		end


		local minigameLayer = gameGui.MinigameLayer

		if buffs.AntChallenge then
			getHumanoid().Health = 0
			localPlayer.CharacterAdded:Wait()
			task.wait(1)
		end

		if minigameLayer.Visible then
			for _, child in ipairs(minigameLayer:GetChildren()) do
				local GuiGrid = child:FindFirstChild("GuiGrid")

				if not (not GuiGrid or child.Position.Y.Scale == 1 or not child:FindFirstChild("ChancesFrame") or child.ChancesFrame.CountLabel.Text == "0") then
					for _, child2 in ipairs(GuiGrid:GetChildren()) do
						if child2:FindFirstChild("MemoryMatchGuiSlot") then
							memoryMatch:Do(child, child2, child2:GetChildren())
							break
						end
					end
				end
			end
		end
	end

	local function claimHiveSlot(slotIndex)
		local hive = workspace.Honeycombs:FindFirstChild("Hive" .. slotIndex)

		if not (not hive or hive.Owner.Value) then
			for i = 1, 4 do
				if pcall(goTo, hive.patharrow.Base.Position, "Hive") then
					break
				end

				if i ~= 4 then
					continue
				end
				return
			end

			if input:pressActivateButton() == "Claim Hive" then
				input:pressActivateButton(true)
				local now = os.clock()

				while not localPlayer:FindFirstChild("Honeycomb") and os.clock() - now < 2 do
					RunService.Heartbeat:Wait()
				end
			end
		end
	end

	claimHive = function()
		if _G.disablehive then
			state.bees = 35
			return
		end

		while not localPlayer:FindFirstChild("Honeycomb") and cfg do
			if not RunService.Heartbeat:Wait() then
				break
			end

			if not _G.hive then
				for i = 6, 1, -1 do
					if not localPlayer:FindFirstChild("Honeycomb") then
						claimHiveSlot(i)
						continue
					end
					break
				end
			else
				claimHiveSlot(_G.hive)

				if not localPlayer:FindFirstChild("Honeycomb") then
					for i = 1, 6 do
						if not localPlayer:FindFirstChild("Honeycomb") then
							claimHiveSlot(i)
							continue
						end
						break
					end
				end
			end
		end

		while localPlayer.SpawnPos.Value.Position.Y < 0 do
			RunService.Heartbeat:Wait()
		end

		if not cfg then
			return
		end
		state.hive = localPlayer.Honeycomb.Value
		state.isGateUnlocked = function(gateName)
			local ok, unlocked = pcall(function()
				local gu = gameApi:Cache("GatesUnlocked")
				return type(gu) == "table" and gu[gateName] == true
			end)
			if ok and unlocked then
				return true
			end
			local gatesFolder = workspace:FindFirstChild("Gates")
			if gatesFolder then
				for _, g in ipairs(gatesFolder:GetChildren()) do
					if g.Name == gateName then
						local door = g:FindFirstChild("Door")
						if door and not door.CanCollide then
							return true
						end
					end
				end
			end
			return false
		end

		if state.isGateUnlocked("Dapper Shop") then
			state.dapper = true
		end

		if state.isGateUnlocked("Blue HQ Gate") then
			state.bluehq = true
		end

		if state.isGateUnlocked("Red HQ Gate") then
			state.redhq = true
		end

		if state.isGateUnlocked("35 Bee Gate") then
			state.bees = 35
		elseif state.isGateUnlocked("30 Bee Gate") then
			state.bees = 30
		elseif state.isGateUnlocked("25 Bee Gate") then
			state.bees = 25
		elseif state.isGateUnlocked("20 Bee Gate") then
			state.bees = 20
		elseif state.isGateUnlocked("15 Bee Gate") then
			state.bees = 15
		elseif state.isGateUnlocked("10 Bee Gate") then
			state.bees = 10
		elseif state.isGateUnlocked("5 Bee Gate") then
			state.bees = 5
		else
			state.bees = 0
		end
	end

	autoGiftedBasic = function()
		local finished = nil

		while not finished do
			if not RunService.Heartbeat:Wait() then
				break
			end

			local ok, result = pcall(function()
				local cellX = tonumber(string.match(cfg.hive.bee, "(%d+),"))
				local cellY = tonumber(string.match(cfg.hive.bee, ",(%d+)"))
				local cell = state.hive.Cells:FindFirstChild("C" .. cfg.hive.bee)

				if not cell or not cellX or not cellY then
					controls["Auto Gifted Basic Bee"].Set(false)
					ui.Notify("Auto Gifted Basic Bee", "No bee selected")
					cfg.hive.bee = false
					finished = true
					return
				end

				gameApi:Event("PlayerSettingsEvent", "RollToLegendary", false)
				gameApi:Event("PlayerSettingsEvent", "RollToMythic", false)
				gameApi:Event("PlayerSettingsEvent", "RollToMutation", false)
				gameApi:Event("PlayerSettingsEvent", "RollToGifted", false)
				if not (cell.CellType.Value ~= "BasicBee" or not cell:FindFirstChild("GiftedCell")) then
					finished = true
					return
				end
				inventory.time["Royal Jelly"] = nil
				inventory.time["Basic Egg"] = nil

				while true do
					if not inventory:Has({ ["Basic Egg"] = 1, ["Royal Jelly"] = 1 }) then
						if not inventory:Has({ ["Royal Jelly"] = 10 }) or not (localPlayer.CoreStats.Honey.Value > 10000000) then
							finished = true
						else
							logger.log("Buying basic eggs")
							goTo(locations.BasicEggShop, "Basic Egg Shop")

							for i = 1, 10 do
								if localPlayer.CoreStats.Honey.Value < 10000000 then
									break
								end
								task.wait(0.25)
								gameApi:Event("ItemPackageEvent", "Purchase", { Type = "Basic", Category = "Eggs", Amount = 1 })
								gameApi:CacheUpdate()
							end
						end

						return
					else
						if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
							goTo(localPlayer.SpawnPos.Value.Position, "Hive")
							task.wait(0.5)
						end

						local eggType = cell.CellType.Value == "BasicBee" and "RoyalJelly" or "Basic"
						local ConstructHiveCellFromEgg, success, honeycombData, discoveredBees, eggUses = gameApi:Event("ConstructHiveCellFromEgg", cellX, cellY, eggType, 1, false)

						if not success then
							logger.warn(cell.CellType.Value == "BasicBee" and "Failed to use royal jelly" or "Failed to use basic egg")
							finished = true
							return
						end

						gameApi:CacheSet({ "Eggs", eggType }, ConstructHiveCellFromEgg)
						gameApi:CacheSet("Honeycomb", honeycombData)
						gameApi:CacheSet("DiscoveredBees", discoveredBees)
						gameApi:CacheSet({ "Totals", "EggUses" }, eggUses)
						task.wait(0.3)
						if cell.CellType.Value ~= "BasicBee" or not cell:FindFirstChild("GiftedCell") then
							continue
						end
						break
					end
				end

				finished = true
			end)

			if not ok and result ~= "return" then
				task.wait()
				logger.warn(result)
				task.wait(1)
			end
		end
	end

	autoMutations = function()
		local finished = nil

		while not finished do
			if not RunService.Heartbeat:Wait() then
				break
			end

			local ok, result = pcall(function()
				local selectedMutaCount = 0

				if cfg.hive.mutas3 then
					for _, mutaEntry in pairs(cfg.hive.mutas3) do
						if not (not mutaEntry[1] or not mutaEntry[2]) then
							selectedMutaCount += 1
						end
					end
				end

				if selectedMutaCount == 0 then
					controls["Auto Mutations"].Set(false)
					ui.Notify("Auto Mutations", "No mutations selected")
					finished = true
					return
				end

				if cfg.hive.feedtype == "Royal Jelly" then
					gameApi:Event("PlayerSettingsEvent", "RollToMutation", true)
				end

				if cfg.hive.feedtype == "Royal Jelly" then
					local beeTypeCount = 0

					if cfg.hive.beetypes then
						for k in pairs(cfg.hive.beetypes) do
							beeTypeCount += 1
						end
					end

					if beeTypeCount == 0 then
						controls["Auto Mutations"].Set(false)
						ui.Notify("Auto Mutations", "No bees selected")
						finished = true
						return
					end
				end

				local cellX = tonumber(string.match(cfg.hive.bee, "(%d+),"))
				local cellY = tonumber(string.match(cfg.hive.bee, ",(%d+)"))
				local Honeycomb = gameApi:Cache("Honeycomb")

				if not cellX or not cellY then
					controls["Auto Mutations"].Set(false)
					ui.Notify("Auto Mutations", "No bee selected")
					cfg.hive.bee = false
					finished = true
					return
				end

				if Honeycomb["x" .. cellX] then
					if Honeycomb["x" .. cellX]["y" .. cellY] then
						inventory.time.Neonberry = nil
						inventory.time.Bitterberry = nil
						inventory.time["Royal Jelly"] = nil
						local beeData = Honeycomb["x" .. cellX]["y" .. cellY]
						local inventoryRef = inventory
						local has = inventory.Has
						local requiredItems = {}
						requiredItems[cfg.hive.feedtype] = cfg.hive.feedtype == "Bitterberry" and cfg.hive.amount or 10

						if not has(inventoryRef, requiredItems) then
							controls["Auto Mutations"].Set(false)
							ui.Notify("Auto Mutations", "Not enough " .. cfg.hive.feedtype)
							finished = true
							return
						end

						if not (not beeData.Mutas or not (cfg.hive.feedtype == "Bitterberry" or cfg.hive.beetypes[beeData.Type])) then
							for k, muta in pairs(beeData.Mutas) do
								local mutaCfg = cfg.hive.mutas3[k]
								if not mutaCfg or not mutaCfg[1] then
									continue
								end
								local mutaDescription = secureCall(gameApi.BeeMutations.Description, k, muta)
								local isPercent = string.find(mutaDescription, "%", 1, true) ~= nil
								local effectiveValue = muta

								if not isPercent or not string.find(mutaDescription, "%-%d") then
									if not (not isPercent or not (effectiveValue > 1)) then
										effectiveValue -= 1
									end
								elseif effectiveValue < 1 then
									effectiveValue = 1 - effectiveValue
								end

								if mutaCfg[2] <= effectiveValue then
									finished = true
									return
								end
							end
						end

						if not beeData.Radiation then
							if not cfg.hive.neonberry then
								controls["Auto Mutations"].Set(false)
								ui.Notify("Auto Mutations", "Bee is not radioactive")
								finished = true
								return
							end

							if not inventory:Has({ Neonberry = 1 }) then
								controls["Auto Mutations"].Set(false)
								ui.Notify("Auto Mutations", "Bee is not radioactive and no neonberries")
								finished = true
								return
							end

							if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
								goTo(localPlayer.SpawnPos.Value.Position, "Hive")
								task.wait(0.5)
							end

							local ConstructHiveCellFromEgg, neonSuccess, neonHoneycomb, neonDiscovered, neonEggUses = gameApi:Event("ConstructHiveCellFromEgg", cellX, cellY, "Neonberry", 1, false)

							if not neonSuccess then
								logger.warn("Failed to feed bee")
								finished = true
								return
							end

							gameApi:CacheSet({ "Eggs", "Neonberry" }, ConstructHiveCellFromEgg)
							gameApi:CacheSet("Honeycomb", neonHoneycomb)
							gameApi:CacheSet("DiscoveredBees", neonDiscovered)
							gameApi:CacheSet({ "Totals", "EggUses" }, neonEggUses)
							task.wait(0.3)
							return
						end

						while true do
							local inventoryRef2 = inventory
							local has2 = inventory.Has
							local requiredItems2 = {}
							requiredItems2[cfg.hive.feedtype] = cfg.hive.feedtype == "Bitterberry" and cfg.hive.amount or 1

							if not has2(inventoryRef2, requiredItems2) then
								ui.Notify("Auto Mutations", "Not enough " .. cfg.hive.feedtype)
								finished = true
								return
							end

							if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
								goTo(localPlayer.SpawnPos.Value.Position, "Hive")
								task.wait(0.5)
							end

							if not (not beeData.Mutas or not (cfg.hive.feedtype == "Bitterberry" or cfg.hive.beetypes[beeData.Type])) then
								for k, muta in pairs(beeData.Mutas) do
									local mutaCfg2 = cfg.hive.mutas3[k]
									if not mutaCfg2 then
										continue
									end

									if not mutaCfg2[1] then
										continue
									end
									local mutaDescription2 = secureCall(gameApi.BeeMutations.Description, k, muta)
									local isPercent2 = string.find(mutaDescription2, "%", 1, true) ~= nil
									local effectiveValue2 = muta

									if not isPercent2 or not string.find(mutaDescription2, "%-%d") then
										if not (not isPercent2 or not (effectiveValue2 > 1)) then
											effectiveValue2 -= 1
										end
									elseif effectiveValue2 < 1 then
										effectiveValue2 = 1 - effectiveValue2
									end

									if mutaCfg2[2] <= effectiveValue2 then
										finished = true
										return
									end
								end
							end

							if not beeData.Radiation then
								if not cfg.hive.neonberry or not inventory:Has({ Neonberry = 1 }) then
									finished = true
									return
								end
								local ConstructHiveCellFromEgg, neonSuccess, neonHoneycomb, neonDiscovered, neonEggUses = gameApi:Event("ConstructHiveCellFromEgg", cellX, cellY, "Neonberry", 1, false)

								if not neonSuccess then
									logger.warn("Failed to feed bee")
									finished = true
									return
								end

								gameApi:CacheSet({ "Eggs", "Neonberry" }, ConstructHiveCellFromEgg)
								gameApi:CacheSet("Honeycomb", neonHoneycomb)
								gameApi:CacheSet("DiscoveredBees", neonDiscovered)
								gameApi:CacheSet({ "Totals", "EggUses" }, neonEggUses)
								task.wait(0.3)
								return
							end

							local feedItem = string.gsub(cfg.hive.feedtype, " ", "")
							local ConstructHiveCellFromEgg, feedSuccess, feedHoneycomb, feedDiscovered, feedEggUses = gameApi:Event("ConstructHiveCellFromEgg", cellX, cellY, feedItem, cfg.hive.feedtype == "Bitterberry" and cfg.hive.amount or 1, false)

							if not feedSuccess then
								logger.warn("Failed to feed bee")
								finished = true
								return
							end

							gameApi:CacheSet({ "Eggs", feedItem }, ConstructHiveCellFromEgg)
							gameApi:CacheSet("Honeycomb", feedHoneycomb)
							gameApi:CacheSet("DiscoveredBees", feedDiscovered)
							gameApi:CacheSet({ "Totals", "EggUses" }, feedEggUses)
							beeData = feedHoneycomb["x" .. cellX]["y" .. cellY]
							task.wait(0.3)
						end
					end
				end

				controls["Auto Mutations"].Set(false)
				logger.warn("Hive data is nil")
				finished = true
			end)

			if not ok and result ~= "return" then
				task.wait()
				logger.warn(result)
				task.wait(1)
			end
		end
	end

	local function rarityMatches(cellType, rarities)
		for k in pairs(rarities) do
			if (k ~= "Any Common" or cellType ~= "BasicBee") and (k ~= "Any Rare" or not (cellType == "BomberBee" or cellType == "BraveBee" or cellType == "BumbleBee" or cellType == "CoolBee" or cellType == "HastyBee" or cellType == "LookerBee" or cellType == "RadBee" or cellType == "RascalBee" or cellType == "StubbornBee")) and (k ~= "Any Epic" or not (cellType == "BubbleBee" or cellType == "BuckoBee" or cellType == "CommanderBee" or cellType == "DemoBee" or cellType == "ExhaustedBee" or cellType == "FireBee" or cellType == "FrostyBee" or cellType == "HoneyBee" or cellType == "RageBee" or cellType == "RileyBee" or cellType == "ShockedBee")) and (k ~= "Any Legendary" or not (cellType == "BabyBee" or cellType == "CarpenterBee" or cellType == "DemonBee" or cellType == "DiamondBee" or cellType == "LionBee" or cellType == "MusicBee" or cellType == "NinjaBee" or cellType == "ShyBee")) and (k ~= "Any Mythic" or not (cellType == "BuoyantBee" or cellType == "FuzzyBee" or cellType == "PreciseBee" or cellType == "SpicyBee" or cellType == "TadpoleBee" or cellType == "VectorBee")) then
				continue
			end
			return true
		end
	end

	autoRoyalJelly = function()
		local finished = nil

		while not finished do
			if not RunService.Heartbeat:Wait() then
				break
			end

			local ok, result = pcall(function()
				local selectionCount = 0

				if cfg.hive.rjbeetypes then
					for k in pairs(cfg.hive.rjbeetypes) do
						selectionCount += 1
					end
				end

				if cfg.hive.rjrarity then
					for k in pairs(cfg.hive.rjrarity) do
						selectionCount += 1
					end
				end

				if selectionCount == 0 then
					controls["Auto Royal Jelly"].Set(false)
					ui.Notify("Auto Royal Jelly", "No bees or rarities selected")
					finished = true
					return
				end

				local cellX = tonumber(string.match(cfg.hive.bee, "(%d+),"))
				local cellY = tonumber(string.match(cfg.hive.bee, ",(%d+)"))
				local cell = state.hive.Cells:FindFirstChild("C" .. cfg.hive.bee)

				if not cell or not cellX or not cellY then
					controls["Auto Royal Jelly"].Set(false)
					ui.Notify("Auto Royal Jelly", "No bee selected")
					cfg.hive.bee = false
					finished = true
					return
				end

				if not (not cfg.hive.stoprjgifted or not cell:FindFirstChild("GiftedCell")) then
					finished = true
					return
				end
				local value = cell.CellType.Value

				if cfg.hive.rjbeetypes then
					for k in pairs(cfg.hive.rjbeetypes) do
						if value ~= k .. "Bee" then
							continue
						end
						finished = true
						return
					end
				end

				if not (not cfg.hive.rjrarity or not rarityMatches(cell.CellType.Value, cfg.hive.rjrarity)) then
					finished = true
					return
				end
				inventory.time["Royal Jelly"] = nil
				if not inventory:Has({ ["Royal Jelly"] = 1 }) then
					finished = true
					return
				end

				while true do
					if not inventory:Has({ ["Royal Jelly"] = 1 }) then
						return
					else
						if distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9 then
							goTo(localPlayer.SpawnPos.Value.Position, "Hive")
							task.wait(0.5)
						end

						local ConstructHiveCellFromEgg, success, honeycombData, discoveredBees, eggUses = gameApi:Event("ConstructHiveCellFromEgg", cellX, cellY, "RoyalJelly", 1, false)

						if not success then
							logger.warn("Failed to hatch bee")
							finished = true
							return
						end

						gameApi:CacheSet({ "Eggs", "RoyalJelly" }, ConstructHiveCellFromEgg)
						gameApi:CacheSet("Honeycomb", honeycombData)
						gameApi:CacheSet("DiscoveredBees", discoveredBees)
						gameApi:CacheSet({ "Totals", "EggUses" }, eggUses)
						task.wait(0.3)
						if not (not cfg.hive.stoprjgifted or not cell:FindFirstChild("GiftedCell")) then
							break
						end
						local value2 = cell.CellType.Value

						if cfg.hive.rjbeetypes then
							for k in pairs(cfg.hive.rjbeetypes) do
								if value2 ~= k .. "Bee" then
									continue
								end
								finished = true
								return
							end
						end

						if not cfg.hive.rjrarity or not rarityMatches(cell.CellType.Value, cfg.hive.rjrarity) then
							continue
						end
						finished = true
						return
					end
				end

				finished = true
			end)

			if not ok and result ~= "return" then
				task.wait()
				logger.warn(result)
				task.wait(1)
			end
		end
	end

	discord.Send = function(title, message, showExecutor)
		httprequest({
			Method = "POST",
			Url = cfg.webhook.url,
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode({
				username = "Atlas BSS",
				avatar_url = getUrl("icon.png"),
				embeds = {
					{
						description = message,
						author = {
							name = title .. (showExecutor and identifyexecutor and " - " .. identifyexecutor() or ""),
							icon_url = getUrl("icon.png"),
						},
					},
				},
			}),
		}, "Failed to send webhook:")
	end

	discord.Split = function(payload, extraEmbeds, text, title)
		local charCount = 0
		local existingLength = 0

		for _, embed in ipairs(payload.embeds) do
			if embed.description then
				existingLength += #embed.description
			end
		end

		for _, embed in ipairs(payload.embeds) do
			for _, field in ipairs(embed.fields) do
				existingLength += #field.value
			end
		end

		local parts = text:split("\n")
		local embedIndex = #payload.embeds + 1
		local partIndex = 1
		local chunk = {}

		while partIndex <= #parts do
			if not (existingLength + charCount + #parts[partIndex] + 1 < 3800) then
				table.insert(extraEmbeds, {
					description = "```" .. table.concat(chunk, "\n") .. "```",
					author = { name = title, icon_url = getUrl("icon.png") },
				})

				return
			end

			table.insert(chunk, parts[partIndex])
			charCount += #parts[partIndex]
			partIndex += 1
		end

		if #chunk > 0 then
			payload.embeds[embedIndex] = {
				description = "```" .. table.concat(chunk, "\n") .. "```",
				author = { name = title, icon_url = getUrl("icon.png") },
			}
		end
	end

	discord.SendHoney = function(v121, isTest)
		if not cfg.webhook.enabled or cfg.webhook.url == "" or state.disconnect then
			return
		end
		local start = state.start
		local uptime = os.clock() - start

		if uptime == 0 then
			uptime = 1
		end

		local number2 = localPlayer.CoreStats.Honey.Value - state.honeyatstart
		local number3 = number2 / uptime * 3600

		local statsPayload = {
			honey = math.floor(localPlayer.CoreStats.Honey.Value),
			pollen = math.floor(localPlayer.CoreStats.Pollen.Value),
			backpack = math.floor(localPlayer.CoreStats.Capacity.Value),
			honeypersec = localPlayer.PlayerGui.ScreenGui.MeterHUD.HoneyMeter.Bar.PerSecLabel.Text,
			pollenpersec = localPlayer.PlayerGui.ScreenGui.MeterHUD.PollenMeter.Bar.PerSecLabel.Text,
		}

		local identifyexecutor_ = identifyexecutor and identifyexecutor()
		local honeyImage = nil

		if not isTest and _G.serverurl and not (not identifyexecutor_ or not string.find(identifyexecutor_, "Delta") and not string.find(identifyexecutor_, "VegaX") and not string.find(identifyexecutor_, "Codex") and not string.find(identifyexecutor_, "Volt") and not string.find(identifyexecutor_, "Velocity") and not string.find(identifyexecutor_, "Swift")) then
			honeyImage = httprequest({
				Method = "POST",
				Url = getUrl("honey", true),
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode(statsPayload),
			}, "Failed to get honey image:")
		end

		local message = { username = "Atlas BSS", avatar_url = getUrl("icon.png"), webhook = cfg.webhook.url }
		local embeds = {}
		local embed = {}
		local fields = {}
		local fieldHoneyPerHour = { name = "Honey Per Hour:", value = formatNumber(number3), inline = true }
		local fieldSessionHoney = { name = "Session Honey:", value = formatNumber(number2), inline = true }
		local fieldUptime = { name = "Uptime:", value = formatTime(uptime), inline = true }
		fields[1] = fieldHoneyPerHour
		fields[2] = fieldSessionHoney
		fields[3] = fieldUptime
		embed.fields = fields

		embed.author = {
			name = (isTest and "Webhook Test" or "Honey Update") .. (identifyexecutor_ and " - " .. identifyexecutor_ or ""),
			icon_url = getUrl("icon.png"),
		}

		embed.image = { url = "attachment://image.png" }
		embeds[1] = embed
		message.embeds = embeds
		local fields2 = message.embeds[1].fields
		local extraEmbeds = {}
		local response = nil

		if cfg.webhook.nectars then
			local nectarLines = {}
			local nectars = v121.emojis.nectars

			pcall(function()
				for k, nectarBuff in pairs(buffs.Nectar) do
					table.insert(nectarLines, (nectars[k] or k) .. " " .. formatTime(nectarBuff.Size.Y.Scale * 24 * 60 * 60))
				end
			end)

			if #nectarLines > 0 then
				table.insert(fields2, { name = "Nectars:", value = table.concat(nectarLines, "\n"), inline = true })
			end
		end

		if cfg.webhook.planters then
			local planterLines = {}
			local emojis = v121.emojis
			local fields3 = emojis.fields
			local planters = emojis.planters
			local nectars = emojis.nectars

			pcall(function()
				for _, planter in ipairs(tracked.planters) do
					local planterLine = fields3[planter.field] or planter.field .. " "

					if cfg.planters.method == "Nectar" then
						for _, nectarName in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
							local field = planter.field

							if table.find(planterInfo[string.lower(nectarName)], field) then
								local nectarEmoji = nectars[nectarName]

								if nectarEmoji then
									planterLine ..= nectarEmoji
								end

								break
							end
						end
					end

					table.insert(planterLines, planterLine .. (planters[planter.name] or " " .. planter.name) .. " " .. planterTimeLeft(planter))
				end
			end)

			if #planterLines > 0 then
				table.insert(fields2, { name = "Planters:", value = table.concat(planterLines, "\n"), inline = true })
			end
		end

		if cfg.webhook.balloon then
			local number = 0

			pcall(function()
				for n, n in ipairs(workspace.Balloons.HiveBalloons:GetChildren()) do
					if n.BalloonRoot.Position.X == localPlayer.SpawnPos.Value.Position.X then
						number = tonumber((string.gsub(n.BalloonBody.GuiAttach.Gui.Bar.TextLabel.Text, ",", ""))) or 0
					end
				end
			end)

			table.insert(fields2, {
				name = "Balloon:",
				value = "Pollen: " .. (number and formatNumber(number) or "0") .. "\nBlessing: " .. (buffs.Balloon and buffs.Balloon.Text.Text or "x0"),
				inline = true,
			})
		end

		if cfg.webhook.drives then
			local driveLines = {}
			local drives = v121.emojis.drives

			pcall(function()
				for k, driveCount in pairs(gameApi:Cache({ "MiscInfo", "DBDrives", "Counts" })) do
					table.insert(driveLines, drives[k] .. " x" .. (driveCount > 500 and 500 or driveCount))
				end
			end)

			if #driveLines > 0 then
				table.insert(fields2, { name = "Drives:", value = table.concat(driveLines, "\n"), inline = true })
			end
		end

		if not mobCooldown(monsterSpawners.StumpSnail) then
			local ok, result = pcall(function()
				for k in pairs(tracked.stumpsnail) do
					local Target = k:FindFirstChild("Target")
					if not Target then
						continue
					end

					if not Target.Value then
						continue
					end

					if Target.Value.Name ~= localPlayer.Name then
						continue
					end
					return formatNumber(k.Humanoid.Health)
				end
			end)

			if not (not ok or not result) then
				table.insert(fields2, { name = "Stump Snail:", value = result, inline = true })
			end
		end

		if cfg.webhook.dappershop then
			local shopLines = {}
			local nextUpdate = nil
			local bq = v121.emojis.bq

			pcall(function()
				for k, shopItem in pairs(secureCall(gameApi.CyclingShopTools.GetCache)) do
					if string.match(k, "%d") == "1" then
						nextUpdate = shopItem.NextUpdate
					end

					local displayName = shopItem.DisplayName
					local quality = shopItem.Packs[1].Quality
					local qualityEmoji = bq[displayName]
					shopLines[tonumber(string.match(k, "%d"))] = (qualityEmoji and qualityEmoji .. " " or "") .. displayName .. " - " .. math.round(quality * 5 * 10) / 10 .. " potential"
				end
			end)

			if #shopLines > 0 then
				table.insert(fields2, {
					name = "Dapper Shop:",
					value = nextUpdate and "Resets in <t:" .. nextUpdate .. ":R>\n" .. table.concat(shopLines, "\n") or table.concat(shopLines, "\n"),
					inline = true,
				})
			end
		end

		if #fields2 == 5 or #fields2 == 8 then
			table.insert(fields2, { name = utf8.char(8203), value = utf8.char(8203), inline = true })
		end

		if cfg.webhook.items then
			local ok, result = pcall(function()
				local itemsText = v121.Items(true)

				if not itemsText or not (#itemsText > 1000) then
					if itemsText then
						table.insert(fields2, { name = "Items:", value = "```" .. itemsText .. "```", inline = false })
					end
				else
					discord.Split(message, extraEmbeds, itemsText, "Items")
				end
			end)

			if not ok then
				task.wait()
				logger.warn(result)
			end
		end

		local ok, result = pcall(function()
			if not honeyImage then
				for k, payloadValue in pairs(statsPayload) do
					message[k] = payloadValue
				end

				if not isTest and _G.serverurl then
					response = http_request({
						Method = "POST",
						Url = getUrl("honey/message", true),
						Headers = { ["Content-Type"] = "application/json" },
						Body = HttpService:JSONEncode(message),
					})
				else
					-- FIX: no render server configured -> no image gets attached, so drop the dangling attachment:// ref
					-- and let the direct-to-Discord fallback below send the embed.
					embed.image = nil
				end
			else
				local bodyTail = "\n" .. [[--boundary
Content-Disposition: form-data; name="file[0]"; filename="image.png"
]] .. "Content-Type: image/png\n\n" .. honeyImage .. "\n--boundary--"

				response = http_request({
					Method = "POST",
					Url = cfg.webhook.url,
					Headers = { ["Content-Type"] = "multipart/form-data; boundary=boundary" },
					Body = [[--boundary
Content-Disposition: form-data; name="payload_json"

]] .. HttpService:JSONEncode({ username = message.username, avatar_url = message.avatar_url, embeds = message.embeds }) .. bodyTail,
				})
			end

			if not response or not response.Success or not (response.StatusCode == 200 or response.StatusCode == 204) then
				response = httprequest({
					Method = "POST",
					Url = cfg.webhook.url,
					Headers = { ["Content-Type"] = "application/json" },
					Body = HttpService:JSONEncode({ username = message.username, avatar_url = message.avatar_url, embeds = message.embeds }),
				}, "Failed to send webhook:")
			end

			if response then
				for _, extraEmbed in ipairs(extraEmbeds) do
					httprequest({
						Method = "POST",
						Url = cfg.webhook.url,
						Headers = { ["Content-Type"] = "application/json" },
						Body = HttpService:JSONEncode({ username = message.username, avatar_url = message.avatar_url, embeds = { extraEmbed } }),
					}, "Failed to send webhook2:")
				end
			end
		end)

		if not ok then
			task.wait()
			logger.warn(result)
		end
	end

	-- The dashboard expects a dense JSON array. Keep the webhook's string keys intact.
	function discord.honeySeries(history)
		local values={}
		for i=0,180 do
			local value=history[tostring(i)]
			if type(value)=="number" then table.insert(values,value) end
		end
		return values
	end

discord.authWarnings={}
	discord.statusLabels={}
	function discord.status(service,value)
		local label=discord.statusLabels[service]
		if label then label.Text=service.." | "..value end
	end
	function discord.statusResult(sent,reason)
		if sent then return "Sent" end
		return (reason or ""):match("HTTP %d+") or "Failed"
	end
	function discord.dashboardWarning(context,reason)
		if reason and reason:sub(1,8)=="HTTP 401" then
			if discord.authWarnings[context]==reason then return end
			discord.authWarnings[context]=reason
		else
			discord.authWarnings[context]=nil
		end
		if reason then logger.warn(context,reason) end
	end
	
	function discord.dashboardPost(request,context)
local ok,response=pcall(http_request,request)
		if request.Headers["X-API-Key"]~=cfg.webhook.key or not cfg.webhook.dashboard then return false,"Settings changed" end
		local code=ok and type(response)=="table" and tonumber(response.StatusCode)
		if code and code>=200 and code<300 and response.Success~=false then
			discord.dashboardWarning(context,nil)
			return true
		end
		local reason=code and ("HTTP "..code) or "Network error"
		if code==429 and request.Url=="https://api.gumtune.net/graph" then
			local retry
			for name,value in pairs(response.Headers or {}) do
				if string.lower(tostring(name))=="retry-after" then retry=tonumber(value) end
			end
			local waitTime=math.max(10,math.ceil(retry or 60))
			discord.graphNext=os.clock()+waitTime
			reason=reason.." (wait "..waitTime.."s)"
		end
		discord.dashboardWarning(context,reason)
		return false,reason
	end

	-- Manual sends target one destination. Scheduled graphs can use both.
	function discord.postGraph(request,context,manual)
		local key=request.Headers["X-API-Key"]
		if discord.graphBusy or os.clock()<(discord.graphNext or 0) then
			if manual then
				if discord.graphBusy then return false,"Graph send in progress" end
				return false,"Wait "..math.ceil(discord.graphNext-os.clock()).."s before sending again"
			end
			-- Keep the hourly snapshot without blocking the sampling loop.
			task.spawn(function()
				while discord.graphBusy or os.clock()<(discord.graphNext or 0) do
					task.wait(0.5)
					if state.disconnect or not cfg.webhook.dashboard or cfg.webhook.key~=key then return end
				end
				discord.postGraph(request,context,true)
			end)
			return true
		end
		discord.graphBusy=true
		discord.graphNext=os.clock()+10
discord.status("GumTune graph","Sending")
		local ok,sent,reason=pcall(discord.dashboardPost,request,context)
		if key==cfg.webhook.key and cfg.webhook.dashboard then
			discord.status("GumTune graph",discord.statusResult(ok and sent,reason))
		end
		discord.graphBusy=false
		if not ok then return false,"Graph request failed" end
		return sent,reason
	end
	
	-- Local indexed PNG. A scanline starts with filter byte zero.
	function discord.renderGraph(p,seconds)
		local W,H=960,848
		local floor,round,min,max=math.floor,math.round,math.min,math.max
		local stride=W+1
		local pixels=buffer.create(stride*H)
		local function rect(x,y,w,h,c)
			x,y,w,h=round(x),round(y),round(w),round(h)
			local l,r=max(0,x),min(W,x+w)
			if r<=l then return end
			for row=max(0,y),min(H,y+h)-1 do buffer.fill(pixels,row*stride+1+l,c,r-l) end
		end
		local function card(x,y,w,h)
			rect(x+2,y,w-4,h,1)
			rect(x,y+2,w,h-4,1)
		end
		-- Five-column bitmap alphabet, columns packed from top to bottom.
		local font={
			A="7E0909097E",B="7F49494936",C="3E41414122",D="7F4141221C",E="7F49494941",F="7F09090901",
			G="3E41495132",H="7F0808087F",I="00417F4100",J="2040413F01",K="7F08142241",L="7F40404040",
			M="7F020C027F",N="7F0408107F",O="3E4141413E",P="7F09090906",Q="3E4151215E",R="7F09192946",
			S="2649494932",T="01017F0101",U="3F4040403F",V="1F2040201F",W="7F2018207F",X="6314081463",
			Y="0304780403",Z="6151494543",["0"]="3E4549513E",["1"]="00427F4000",["2"]="6251494946",
			["3"]="2241494936",["4"]="1814127F10",["5"]="2745454539",["6"]="3C4A494930",["7"]="0171090503",
			["8"]="3649494936",["9"]="064949291E",["."]="0060600000",[":"]="0036360000",["-"]="0808080808",
			["+"]="08083E0808",["/"]="2010080402",["%"]="2313086462",["?"]="0201510906",[" "]="0000000000"
		}
		for k,v in pairs(font) do
			local cols={}
			for j=1,9,2 do table.insert(cols,tonumber(v:sub(j,j+1),16)) end
			font[k]=cols
		end
		local function text(x,y,s,c,z,right)
			z=z or 2
			s=string.upper(tostring(s))
			if right then x-=#s*6*z-z end
			for i=1,#s do
				local glyph=font[s:sub(i,i)] or font["?"]
				for j,bits in ipairs(glyph) do
					for k=0,6 do
						if bit32.btest(bits,2^k) then rect(x+(j-1)*z,y+k*z,z,z,c) end
					end
				end
				x+=6*z
			end
		end
		local function fmt(n)
			if not n then return "-" end
			local a=math.abs(n)
			for i,s in ipairs({"K","M","B","T","Q","QT","SX"}) do
				if a<1000 then break end
				n/=1000
				a/=1000
				if a<1000 or i==7 then return string.format(a>=100 and "%.1f%s" or "%.2f%s",n,s) end
			end
			return tostring(round(n))
		end
		local function duration(n)
			n=floor(max(0,n))
			return string.format("%02d:%02d:%02d",floor(n/3600),floor(n/60)%60,n%60)
		end
		local function hex(x,y,r,c)
			for i=-r,r do
				local n=round(r-math.abs(i)*0.5)
				rect(x-n,y+i,2*n+1,1,c)
			end
		end
		hex(37,26,9,4) hex(54,36,9,4) hex(37,46,9,6)
		text(80,23,p.hidebranding and "STATS" or "ATLAS",4,4)
		text(220,30,"HONEY REPORT",2)
		text(928,30,os.date("%Y-%m-%d  %H:%M",p.time),3,2,true)
		for i,item in ipairs({{"HONEY / HOUR",fmt(p.honey_average),4},{"SESSION HONEY",fmt(p.session_total),5},{"UPTIME",duration(p.session_time),2}}) do
			local x=24+(i-1)*308
			card(x,78,296,94)
			rect(x,88,4,74,item[3])
			text(x+20,95,item[1],3)
			text(x+20,126,item[2],item[3],4)
		end
		local function plot(x,y,title,values,last,unit,color,shade,bag)
			local w,h=450,184
			card(x,y,w,h)
			text(x+16,y+16,title,2)
			local low,high,current,first,final
			local samples={}
			for i=0,last do
				local v=tonumber(values[tostring(i)])
				if v then
					low=min(low or v,v)
					high=max(high or v,v)
					current=v
					first=first or i
					final=i
					samples[i]=v
				end
			end
			if not first then text(x+108,y+91,"WAITING FOR SAMPLES",3) return end
			if bag then low,high=0,100 end
			local function label(n) return bag and round(n).."%" or fmt(n) end
			text(x+w-16,y+16,label(current),color,2,true)
			local left,top,width,height=x+108,y+54,w-128,92
			local base=top+height
			text(left-14,top-6,label(high),3,2,true)
			if low~=high then text(left-14,base-7,label(low),3,2,true) end
			for i=0,2 do rect(left,top+i*height/2,width,1,7) end
			local previousX,previousY
			for i=first,final do
				local v=samples[i]
				if v then
					local px=left+round(width*(i-first)/max(1,final-first))
					local py=base-round(height*(high==low and 0.5 or (v-low)/(high-low)))
					if previousX then
						local d=px-previousX
						local old=previousY
						for k=1,max(1,d) do
							local lineY=round(previousY+(py-previousY)*k/max(1,d))
							local xx=previousX+min(d,k)
							if not bag then rect(xx,lineY,1,base-lineY,shade) end
							rect(xx,min(old,lineY)-1,1,math.abs(old-lineY)+3,color)
							old=lineY
						end
					end
					previousX,previousY=px,py
				end
			end
			rect(previousX-3,previousY-3,7,7,color)
			if final==first then
				text(left,base+15,"FIRST SAMPLE",3)
			else
				local minutes=(final-first)*unit
				local span=minutes<1 and round(minutes*60).."S" or floor(minutes/60).."H "..floor(minutes%60).."M"
				text(left,base+15,span.." AGO",3)
				text(left+width,base+15,"NOW",3,2,true)
			end
		end
		plot(24,184,"HONEY / CURRENT HOUR",p.honey_values,60,1,4,8)
		plot(486,184,"HONEY / UP TO 12H",p.honey_12h,180,4,5,9)
		plot(24,380,"BACKPACK / HOUR",p.backpack_values,3600,1/60,6,9,true)
		card(486,380,450,184)
		text(504,396,"ACTIVITY / HOUR",2)
		text(918,396,duration(seconds),3,2,true)
		local cursor=504
		rect(cursor,430,414,16,7)
		for i,item in ipairs({{"GATHER",p.hourGatherTime,5},{"CONVERT",p.hourConvertTime,4},{"OTHER",p.hourOtherTime,6}}) do
			local size=math.clamp(round(414*item[2]/max(1,seconds)),0,918-cursor)
			rect(cursor,430,size,16,item[3])
			cursor+=size
			local y=436+i*30
			rect(504,y,12,12,item[3])
			text(530,y,item[1],2)
			text(918,y,duration(item[2]),item[3],2,true)
		end
		card(24,576,380,200)
		text(42,593,"NECTAR",2)
		for i,name in ipairs({"Comforting","Motivating","Satisfying","Refreshing","Invigorating"}) do
			local y=604+i*29
			local v=tonumber(p.static_buff_values[name:lower()])
			text(42,y,name,3)
			rect(202,y+2,116,10,7)
			if v then rect(202,y+2,1.16*math.clamp(v,0,100),10,5) end
			text(386,y,v and v.."%" or "-",2,2,true)
		end
		card(416,576,520,200)
		text(434,593,"PLANTERS",2)
		text(917,593,"TIME LEFT",3,2,true)
		if not p.planters[1] then text(434,640,"NO ACTIVE PLANTERS",3) end
		for i=1,min(3,#p.planters) do
			local item=p.planters[i]
			local y=630+(i-1)*46
			text(434,y,tostring(item.name):sub(1,22),4)
			text(917,y,tostring(item.time):sub(1,16),2,2,true)
			text(434,y+19,tostring(item.field):sub(1,36),3)
		end
		text(26,803,"BLESSING X"..fmt(p.static_buff_values.blessing),6)
		text(312,803,"BLOAT X"..fmt(p.static_buff_values.bloat),6)
		text(540,803,"TICKETS +"..fmt(p.stats["Collected Tickets"]),4)
		text(932,803,"QUESTS "..fmt(p.stats["Quests Done"]),5,2,true)
	
		-- PNG chunks with CRC32, stored DEFLATE blocks and Adler32.
		local function be(n) return string.char(floor(n/16777216)%256,floor(n/65536)%256,floor(n/256)%256,n%256) end
		local bxor,rshift,band=bit32.bxor,bit32.rshift,bit32.band
		local crc={}
		for i=0,255 do
			local n=i
			for j=1,8 do n=bxor(rshift(n,1),n%2==1 and 0xedb88320 or 0) end
			crc[i]=n
		end
		local function chunk(kind,data)
			local hash=4294967295
			local function update(s)
				for i=1,#s do
					hash=bxor(rshift(hash,8),crc[band(bxor(hash,string.byte(s,i)),255)])
					if i%131072==0 then task.wait() end
				end
			end
			update(kind)
			update(data)
			return be(#data)..kind..data..be(bit32.bnot(hash))
		end
		local palette={}
		for _,c in ipairs({0x0c1220,0x182339,0xf3f6ff,0xaabbd3,0xffc75b,0x51dfc1,0x99aaff,0x33435f,0x44372e,0x144044}) do
			table.insert(palette,be(c):sub(2))
		end
		local parts={string.char(120,1)}
		local total=buffer.len(pixels)
		local a,b=1,0
		for start=0,total-1,65535 do
			local len=min(total-start,65535)
			local lo,hi=len%256,floor(len/256)
			table.insert(parts,string.char(start+len==total and 1 or 0,lo,hi,255-lo,255-hi))
			table.insert(parts,buffer.readstring(pixels,start,len))
			for i=start,start+len-1 do
				a+=buffer.readu8(pixels,i)
				b+=a
			end
			a,b=a%65521,b%65521
			if start%131070==0 then task.wait() end
		end
		table.insert(parts,be(b*65536+a))
		return "\137PNG\r\n\26\n"..chunk("IHDR",be(W)..be(H)..string.char(8,3,0,0,0))
			..chunk("PLTE",table.concat(palette))..chunk("IDAT",table.concat(parts))..chunk("IEND","")
	end
	
	-- Only JSON is read remotely. The renderer below is embedded from graph/renderer.luau.
	function discord.chartAssets()
		if discord.chartCache then return discord.chartCache end
		if os.clock()<(discord.nextChartLoad or 0) then return nil end
		discord.nextChartLoad=os.clock()+60
		local bases={
			getUrl("graph/"),
			"https://raw.githubusercontent.com/zilimallo/testing_codex/6d5955f5c71d53cedaaf764be57142a2e21b4b34/graph/",
		}
		local function fetch(base,name)
			local okReq,response=pcall(http_request,{Method="GET",Url=base..name..".json"})
			if not okReq or type(response)~="table" or tonumber(response.StatusCode)~=200 or type(response.Body)~="string" or #response.Body>500000 then return nil end
			local okDec,decoded=pcall(HttpService.JSONDecode,HttpService,response.Body)
			if okDec and type(decoded)=="table" then return decoded end
		end
		for _,base in ipairs(bases) do
			if type(base)=="string" and base~="" then
				local config=fetch(base,"graph")
				if config and config.version==1 then
					local icons=fetch(base,"icons")
					if icons and icons.version==1 and icons.size==48 then
						local fonts=fetch(base,"fonts")
						if fonts and fonts["14"] then
							discord.chartCache={config=config,icons=icons,fonts=fonts}
							return discord.chartCache
						end
					end
				end
			end
		end
		return nil
	end

	discord.renderReport = function(config,glyphs,icons,p,seconds,series)
	local W,H=1600,1552
	local stride=W+1
	local pixels=buffer.create(stride*H)
	local floor,round,max,min,abs=math.floor,math.round,math.max,math.min,math.abs
	local paletteRGB,lookup={},{}
	local function color(rgb)
		if lookup[rgb] then return lookup[rgb] end
		local i=#paletteRGB
		assert(i<256,"palette overflow")
		lookup[rgb]=i
		paletteRGB[i+1]=rgb
		return i
	end
	local function tone(k) return color(tonumber(config.colors[k]:sub(2),16)) end
	local bg,card,inner,plot,grid,white,ink,muted,green,slate,gold,blue,red,pink,purple,aqua,orange,teal,dim,black= tone("bg"),tone("card"),tone("inner"),tone("plot"),tone("grid"),tone("white"),tone("ink"),tone("muted"),tone("green"),tone("slate"),tone("gold"),tone("blue"),tone("red"),tone("pink"),tone("purple"),tone("aqua"),tone("orange"),tone("teal"),tone("dim"),tone("black")
	local function mix(a,b,t)
		local x,y=paletteRGB[a+1],paletteRGB[b+1]
		local value=0
		for _,base in ipairs({65536,256,1}) do
			value+=round(floor(x/base)%256*(1-t)+floor(y/base)%256*t)*base
		end
		return color(value)
	end
	local function box(x,y,w,h,c)
		x,y,w,h=round(x),round(y),round(w),round(h)
		if w<1 or h<1 then return end
		assert(x>=0 and y>=0 and x+w<=W and y+h<=H, "bounds "..x..","..y)
		for row=y,y+h-1 do buffer.fill(pixels,row*stride+1+x,c,w) end
	end
	local function panel(x,y,w,h,r,c)
		box(x,y+r,w,h-2*r,c)
		for i=0,r-1 do
			local pad=round(r-math.sqrt(r*r-(r-i-.5)^2))
			box(x+pad,y+i,w-2*pad,1,c)
			box(x+pad,y+h-1-i,w-2*pad,1,c)
		end
	end
	local function disk(x,y,r,c)
		for j=-r,r do
			local a=round(math.sqrt(r*r-j*j))
			box(x-a,y+j,a*2+1,1,c)
		end
	end
	local function line(x,y,u,v,c,width)
		local n=max(abs(u-x),abs(v-y),1)
		for i=0,n do box(x+(u-x)*i/n,y+(v-y)*i/n,width or 1,width or 1,c) end
	end
	local function len(s,size)
		local w=0
		for i=1,#s do w+=glyphs[tostring(size)][s:byte(i)-31][1] end
		return w
	end
	local function txt(x,y,s,size,c,align,under)
		s=tostring(s):gsub("[^ -~]","?")
		local w=len(s,size)
		if align=="c" then x-=round(w/2) elseif align=="r" then x-=w end
		local ramp={}
		for a=1,15 do ramp[a]=mix(under or card,c,round(a*7/15)/7) end
		for i=1,#s do
			local g=glyphs[tostring(size)][s:byte(i)-31]
			local step=g[1]+5
			for k=1,#g[2] do
				local ch=g[2]:byte(k)
				if ch~=48 then
					local a=ch>57 and ch-87 or ch-48
					buffer.writeu8(pixels,(y+floor((k-1)/step))*stride+x-1+(k-1)%step,ramp[a])
				end
			end
			x+=g[1]
		end
	end
	local function star(x,y,r,c)
		for i=-r,r do
			local a=round(r*(1-abs(i)/r)^2)
			box(x-a,y+i,a*2+1,1,c)
		end
	end
	local function petal(x,y,r,c)
		for j=0,4 do
			local a=j*math.pi*2/5-1.57
			disk(x+round(r*.58*math.cos(a)),y+round(r*.58*math.sin(a)),round(.4*r),c)
		end
		disk(x,y,round(r*.32),gold)
	end
	local function up(x,y,c)
		for k=0,7 do box(x-floor(k*.65),y+k,2*floor(k*.65)+1,1,c) end
	end
	local function finish()
		-- PNG chunks with CRC32, stored DEFLATE blocks and Adler32.
		local function be(n) return string.char(floor(n/16777216)%256,floor(n/65536)%256,floor(n/256)%256,n%256) end
		local bxor,rshift,band=bit32.bxor,bit32.rshift,bit32.band
		local crc={}
		for i=0,255 do
			local n=i
			for j=1,8 do n=bxor(rshift(n,1),n%2==1 and 0xedb88320 or 0) end
			crc[i]=n
		end
		local function chunk(kind,data)
			local hash=4294967295
			local function update(s)
				for i=1,#s do
					hash=bxor(rshift(hash,8),crc[band(bxor(hash,string.byte(s,i)),255)])
					if i%131072==0 then task.wait() end
				end
			end
			update(kind)
			update(data)
			return be(#data)..kind..data..be(bit32.bnot(hash))
		end
		local palette={}
		for _,c in ipairs(paletteRGB) do
			table.insert(palette,be(c):sub(2))
		end
		local parts={string.char(120,1)}
		local total=buffer.len(pixels)
		local a,b=1,0
		for start=0,total-1,65535 do
			local len=min(total-start,65535)
			local lo,hi=len%256,floor(len/256)
			table.insert(parts,string.char(start+len==total and 1 or 0,lo,hi,255-lo,255-hi))
			table.insert(parts,buffer.readstring(pixels,start,len))
			for i=start,start+len-1 do
				a+=buffer.readu8(pixels,i)
				b+=a
			end
			a,b=a%65521,b%65521
			if start%131070==0 then task.wait() end
		end
		table.insert(parts,be(b*65536+a))
		return "\137PNG\r\n\26\n"..chunk("IHDR",be(W)..be(H)..string.char(8,3,0,0,0))
			..chunk("PLTE",table.concat(palette))..chunk("IDAT",table.concat(parts))..chunk("IEND","")
	end

	local pal={}
	for i,rgb in ipairs(icons.palette) do pal[i+34]=color(rgb) end
	local function icon(group,key,x,y,sz)
		local id=icons.groups[group][key]
		local img=icons.images[id]
		if not img then star(x,y,9,gold) return end
		local side=icons.size
		local left,top=x-floor(sz/2),y-floor(sz/2)
		for j=0,sz-1 do
			local row=floor((j+.5)*side/sz)*side
			for i=0,sz-1 do
				local index=pal[img:byte(row+1+floor((i+.5)*side/sz))]
				if index then buffer.writeu8(pixels,(top+j)*stride+1+left+i,index) end
			end
		end
	end
	local function fmt(n)
		if not n then return "-" end
		local unit=1
		while abs(n)>=1000 and unit<7 do n/=1000 unit+=1 end
		if unit==1 then return tostring(round(n)) end
		return string.format(abs(n)>=100 and "%.1f %s" or "%.2f %s",n,({"","K","M","B","T","Q","Qt"})[unit])
	end
	local function duration(n)
		n=max(0,floor(n))
		return string.format("%02d:%02d:%02d",floor(n/3600),floor(n/60)%60,n%60)
	end
	local function stamp(offset) return os.date("%H:%M",p.time-round(offset)) end
	local times={}
	for i=0,6 do times[i+1]=seconds<360 and os.date("%H:%M:%S",p.time-round(seconds*(6-i)/6)) or stamp(seconds*(6-i)/6) end
	local function samples(src,k)
		local list,peak={},0
		for i=0,k do
			local v=tonumber(src[tostring(i)]) or 0
			list[i+1]=max(0,v)
			peak=max(peak,v)
		end
		return list,max(peak,1)
	end
	local function axis(y,x,w,labels)
		for i=0,6 do
			local px=x+round(w*i/6)
			box(px,y-9,1,7,dim)
			txt(px,y,labels[i+1],14,ink,"c")
		end
	end
	local function gridlines(x,y,w,h)
		box(x,y,w+1,h,plot)
		for i=0,6 do box(x+w*i/6,y,1,h,grid) end
	end
	local function frame(y,h,title)
		panel(30,y,1090,h,title.radius,card)
		txt(575,y+6,title.title,21,white,"c")
	end
	local x,w=148,936

	local statuses={}
	for t,v in pairs(p.status_changes) do table.insert(statuses,{tonumber(t),v}) end
	table.sort(statuses,function(a,b)return a[1]<b[1] end)
	local function activity(t)
		for i=#statuses,1,-1 do if statuses[i][1]<=seconds*t then return statuses[i][2]==1 end end
		return false
	end
	local honey,peak=samples(series.rates,min(59,floor(seconds/60)))
	local function curve(x,y,w,h,arr,limit,c,fill,second)
		local prev
		for i=0,w do
			local f=i*(#arr-1)/w
			local j=floor(f)+1
			local value=arr[j]+((arr[j+1] or arr[j])-arr[j])*(f%1)
			local py=y+h-round(math.clamp(value/limit,0,1)*h)
			if fill then
				local body=second and not activity(i/w) and second or fill
				box(x+i,py,1,y+h-py,body)
				if i%3==0 then
					for l=1,3 do
						local gy=round(y+h*l/4)
						if gy>=py then box(x+i,gy,1,1,dim) end
					end
				end
			end
			box(x+i,min(py,prev or py),1,abs(py-(prev or py))+2,c)
			prev=py
		end
	end
	frame(30,292,config.panels.rate)
	gridlines(x,72,w,206)

	for i=0,4 do
		local y=round(72+206*i/4)
		box(x,y,w,1,grid)
		txt(128,y-10,fmt(peak*(4-i)/4),14,ink,"r")
	end
	curve(x,72,w,206,honey,peak,green,color(0x537944),color(0x505860))
	axis(292,x,w,times)
	frame(346,186,config.panels.bag)
	gridlines(x,386,w,104)
	for i,v in ipairs({"100%","50%","0%"}) do
		local y=386+(i-1)*52
		box(x,y,w,1,grid)
		txt(128,y-10,v,14,ink,"r")
	end
	local bagColors={}
	for j=0,19 do
		bagColors[j+1]=j<11 and mix(teal,green,j/11) or (j<15 and mix(green,gold,(j-11)/4) or mix(gold,red,(j-15)/4))
	end

	local prev=0
	for i=0,w do
		local v=tonumber(p.backpack_values[tostring(round(i*seconds/w))])
		if v then prev=math.clamp(v,0,100) end
		local n=round(prev*1.04)
		box(x+i,490-n,1,n,color(0x265037))
		for j=1,n do
			if j>n-3 or i%2==0 and j>50 then
				box(x+i,490-j,1,1,bagColors[math.ceil(j/5.2)])
			end
		end
	end
	axis(502,x,w,times)
	frame(556,966,config.panels.uptime)

	local top=600
	for k,item in ipairs(config.buffs) do
		local h=k<=7 and 88 or 30
		local mid=top+floor(h/2)
		gridlines(x,top,w,h-3)
		local key,label=item.key,item.label
		if key=="scorchingstar" then
			key=p.passive
			label=({scorchingstar="Scorch",gummystar="Gummy",popstar="Pop"})[key] or "Star"
		end
		local c=key=="popstar" and blue or key=="gummystar" and pink or tone(item.color)
		if key=="bear" then icon("bearVariants","bear1",53,mid,27)
		else icon("buffs",key,53,mid,k<=7 and 34 or 26) end
		txt(77,mid-10,label,14,ink)
		local count=floor(seconds/6)
		local arr,limit=samples(p.buff_values[key] or series.extra[key] or {},count)
		if k<=7 then
			if k==1 then
				local blueData,bluePeak=samples(p.buff_values.blueboost or {},count)
				limit=max(limit,bluePeak)
				curve(x,top+5,w,h-12,arr,limit,c,mix(plot,c,.18))
				curve(x,top+5,w,h-12,blueData,limit,blue)
				icon("buffs","blueboost",53,mid+23,18)
			else
				curve(x,top+5,w,h-12,arr,limit,c,mix(plot,c,.18))
			end
		else
			local shade=mix(plot,c,.72)
			for i=0,w-1 do
				if arr[1+round(i*count/w)]>0 then box(x+i,top+2,1,h-7,shade) end
			end
		end
		top+=h
	end
	axis(1494,x,w,times)
	local sx=1144
	panel(sx,30,426,1492,10,card)
	local function rightPanel(y,h,title)
		panel(1166,y,382,h,title.radius,inner)
		txt(1357,y+8,title.title,21,white,"c",inner)
	end
	local function pie(cx,cy,r,percent,conv)
		for j=-r,r do
			local lim=floor(math.sqrt(r*r-j*j))
			for i=-lim,lim do
				local p=(math.atan2(i,-j)/(math.pi*2)+1)%1
				box(cx+i,cy+j,1,1,p<percent and green or (p<percent+conv and gold or slate))
			end
		end
	end
	local function stat(y,a,b)
		txt(1342,y,a,18,ink,"r",inner)
		txt(1362,y,b,18,white,nil,inner)
	end
	local function breakdown(y,g,c,times)
		pie(1240,y,47,g/100,c/100)
		for i,v in ipairs({"Gather","Convert","Other"}) do
			local yy=y-40+(i-1)*30
			box(1311,yy+5,12,12,({green,gold,slate})[i])
			txt(1331,yy,v,16,ink,nil,inner)
			txt(1476,yy,times[i],16,white,"r",inner)
			txt(1531,yy,({g,c,100-g-c})[i].."%",16,ink,"r",inner)
		end
	end

	local function splitTime(y,g,c,o)
		local total=max(1,g+c+o)
		local gp=round(100*g/total)
		breakdown(y,gp,min(100-gp,round(100*c/total)),{duration(g),duration(c),duration(o)})
	end
	local function mini(y,session)
		local xx,ww,hh=1251,276,119
		gridlines(xx,y,ww,hh)
		local arr={}
		local maxIndex=session and 180 or floor(seconds/60)
		local src=session and p.honey_12h or p.honey_values
		local high,low
		for i=0,maxIndex do
			local n=tonumber(src[tostring(i)])
			if n then
				if not session then n-=p.honey_values["0"] end
				table.insert(arr,n)
				high=max(high or n,n)
				low=min(low or n,n)
			end
		end
		if #arr==0 then txt(xx+ww/2,y+45,"No history",16,ink,"c",plot) return end
		if low==high then low=min(0,low) high=max(low+1,high) end
		for i,v in ipairs(arr) do arr[i]=v-low end
		for i=0,4 do
			local yy=y+round(i*hh/4)
			box(xx,yy,ww,1,grid)
			txt(1240,yy-10,fmt(high-(high-low)*i/4),14,ink,"r",inner)
		end
		if #arr==1 then disk(xx+ww,y+hh-round(arr[1]/(high-low)*hh),3,blue)
		else curve(xx,y,ww,hh,arr,high-low,session and blue or green,session and color(0x114773) or color(0x476636),not session and dim or nil) end
		local span=session and min(p.session_time,(#arr-1)*240) or seconds
		for i=0,3 do txt(xx+ww*i/3,y+125,stamp(span*(3-i)/3),14,ink,"c",inner) end
	end
	rightPanel(52,402,config.panels.hour)
	stat(96,"Honey Earned",fmt(p.honey_earned))
	stat(124,"Session / hour",fmt(p.honey_average))
	splitTime(210,p.hourGatherTime,p.hourConvertTime,p.hourOtherTime)
	mini(286,false)
	rightPanel(474,426,config.panels.session)
	stat(519,"Current Honey",fmt(series.current))
	stat(546,"Session Honey",fmt(p.session_total))
	stat(573,"Session Time",duration(p.session_time))
	splitTime(660,p.gatherTime,p.convertTime,p.otherTime)
	mini(734,true)
	rightPanel(920,206,config.panels.buffs)
	for i,key in ipairs({"clock","blessing","bloat","tideblessing","mondo"}) do
		local xx=1205+(i-1)*76
		local c=({gold,blue,aqua,teal,orange})[i]
		panel(xx-30,961,60,50,6,i==1 and gold or mix(inner,c,.24))
		icon("buffs",key,xx-3,984,43)
		panel(xx+2,989,29,21,3,plot)
		txt(xx+28,989,"x"..(p.static_buff_values[key] or 0),14,white,"r",plot)
		local name=({"Comforting","Motivating","Satisfying","Refreshing","Invigorating"})[i]
		local v=math.clamp(round(p.static_buff_values[name:lower()] or 0),0,100)
		disk(xx,1055,27,dim)
		if v>0 then
			for j=0,round(v*2) do
				local a=j*math.pi/100
				disk(xx+round(24*math.sin(a)),1055-round(24*math.cos(a)),3,c)
			end
		end
		disk(xx,1055,20,inner)
		txt(xx,1045,v.."%",14,white,"c",inner)

		icon("nectars",name,xx-19,1099,20)
		txt(xx+8,1089,name:sub(1,3):upper(),14,ink,"c",inner)
	end
	rightPanel(1146,151,config.panels.planters)
	if not p.planters[1] then txt(1357,1220,"No active planters",18,ink,"c",inner) end
	for i=1,min(3,#p.planters) do
		local item=p.planters[i]
		local xx=1231+(i-1)*126
		local planterName=tostring(item.name)
		if not icons.groups.planters[planterName] then
			for name in pairs(icons.groups.planters) do
				if name:lower():gsub("[^a-z]","")==planterName:lower():gsub("[^a-z]","") then planterName=name break end
			end
		end
		icon("planters",planterName,xx,1214,49)
		local field=tostring(item.field):gsub(" Field$",""):gsub(" Patch$",""):gsub(" Forest$","")
		txt(xx,1240,field:sub(1,12),14,white,"c",inner)
		txt(xx,1264,tostring(item.time):sub(1,12),14,ink,"c",inner)
	end
	rightPanel(1317,183,config.panels.stats)
	local stats={"Collected Tickets","Total Boss Kills","Quests Done","Total Bug Kills","Total Planters","Total Sprouts","Total Vicious Kills","Total Windy Kills"}
	for i,name in ipairs(stats) do
		local total=tonumber(p.stats[name]) or 0
		local row={({"Tickets","Boss kills","Quests","Bug kills","Planters","Sprouts","Vicious","Windy"})[i]}
		row[2]=fmt(total)
		row[3]=p.statsold and total-(tonumber(p.statsold[name]) or 0) or 0
		local xx=1181+floor((i-1)/4)*185
		local yy=1362+((i-1)%4)*30
		txt(xx,yy,row[1],16,ink,nil,inner)
		txt(xx+118,yy,row[2],16,white,"r",inner)
		if row[3]>0 then
			up(xx+128,yy+8,green)
			txt(xx+166,yy,fmt(row[3]),14,green,"r",inner)
		else txt(xx+150,yy,"-",16,ink,"r",inner) end
	end
	return finish()
	end

	function discord.makeChart(payload,seconds,series)
		local assets=discord.chartAssets()
		if not assets then return nil end
		return discord.renderReport(assets.config,assets.fonts,assets.icons,payload,seconds,series)
	end

	discord.SendGraph = function(v121,isTest,dashboardOnly)
		local toDashboard=(not isTest or dashboardOnly) and cfg.webhook.dashboard and cfg.webhook.key~=""
		local toDiscord=not dashboardOnly and cfg.webhook.graph and cfg.webhook.graphurl~=""
		if state.disconnect then return false,"Disconnected" end
		if not toDiscord and not toDashboard then return false,"Enable the destination and check its settings" end
		if not v121.graph or not v121.hourstart then return false,"Waiting for graph samples" end
		local graph=isTest and deepCopy(v121.graph) or v121.graph
		local value = localPlayer.CoreStats.Honey.Value

		if not graph.honey_values["0"] then
			graph.honey_values["0"] = value
		end

		if not graph.status_changes["0"] then
			graph.status_changes["0"] = 3
		end

		local now = os.time()
		local start = v121.start
		local sessionSeconds = math.max(1,now - (start or now))
		local sessionHoney = value - state.honeyatstart
		local improved = value - graph.honey_values["0"] > (state.honey_earned or 0)
		local averageDelta = state.honey_average and state.honey_average~=0 and sessionHoney / sessionSeconds * 3600 - state.honey_average or 0
		local changeText = averageDelta == 0 and "(+0%)" or averageDelta > 0 and "(+" .. math.floor(averageDelta * 100 / math.abs(state.honey_average)) .. "%)" or "(" .. math.floor(averageDelta * 100 / math.abs(state.honey_average)) .. "%)"
		local earned=value-graph.honey_values["0"]
		local average=sessionHoney/sessionSeconds*3600
		if not isTest then
			state.honey_earned=earned
			state.honey_average=average
		end

		local planterList = {}

		for _, planter in ipairs(tracked.planters) do
			local nectarType = nil

			for _, nectarName in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
				local field = planter.field
				if table.find(planterInfo[string.lower(nectarName)], field) then
					nectarType = nectarName
					break
				end
			end

			table.insert(planterList, {
				name = planter.name,
				field = planter.field,
				nectar = nectarType or "Unknown",
				time = string.gsub(planterTimeLeft(planter, nil, cfg.webhook.natro), " left", ""),
			})
		end

		local payload = {
			time = os.time(),
			status_changes = graph.status_changes,
			hidebranding = cfg.webhook.natro,
			honey_12h = graph.honey_12h,
			honey_values = graph.honey_values,
			backpack_values = graph.backpack_values,
			static_buff_values = graph.static_buff_values,
			buff_values = table.clone(graph.buff_values),
			gatherTime = graph.gatherTime,
			convertTime = graph.convertTime,
			otherTime = graph.otherTime,
			hourGatherTime = graph.hourGatherTime,
			hourConvertTime = graph.hourConvertTime,
			hourOtherTime = graph.hourOtherTime,
			session_total = sessionHoney,
			session_time = sessionSeconds,
			hour_increase = improved,
			honey_change = changeText,
			honey_earned = earned,
			honey_average = average,
			statsold = discord.statsold,
			stats = discord.stats,
			planters = planterList,
		}

		local passive = "popstar"

		for _, starName in ipairs({ "scorchingstar", "gummystar" }) do
			if passive == "popstar" then
				for _, starValue in pairs(payload.buff_values[starName]) do
					if starValue > 0 then
						passive = starName
						break
					end
				end
			end
		end

		if passive ~= "scorchingstar" then
			if passive ~= "gummystar" then
				payload.buff_values.scorchingstar = nil
				payload.buff_values.gummystar = nil
			else
				payload.buff_values.popstar = nil
				payload.buff_values.scorchingstar = nil
			end
		else
			payload.buff_values.popstar = nil
			payload.buff_values.gummystar = nil
		end

		payload.passive = passive
		local statusTimes = {}

		for k in pairs(payload.status_changes) do
			table.insert(statusTimes, tonumber(k))
		end

		table.sort(statusTimes)

		local intervalEnd=isTest and math.clamp(now-v121.hourstart,0,3600) or 3600
		for i, statusTime in ipairs(statusTimes) do
			local status = payload.status_changes[tostring(statusTime)]
			local nextTime = statusTimes[i + 1] or intervalEnd

			if status ~= 1 then
				if status ~= 2 then
					payload.hourOtherTime = payload.hourOtherTime + (nextTime - statusTime)
					payload.otherTime = payload.otherTime + (nextTime - statusTime)
				else
					payload.hourConvertTime = payload.hourConvertTime + (nextTime - statusTime)
					payload.convertTime = payload.convertTime + (nextTime - statusTime)
				end
			else
				payload.hourGatherTime = payload.hourGatherTime + (nextTime - statusTime)
				payload.gatherTime = payload.gatherTime + (nextTime - statusTime)
			end
		end

		if not isTest then
			graph.hourGatherTime = payload.hourGatherTime
			graph.hourConvertTime = payload.hourConvertTime
			graph.hourOtherTime = payload.hourOtherTime
			graph.gatherTime = payload.gatherTime
			graph.convertTime = payload.convertTime
			graph.otherTime = payload.otherTime
		end

		if toDashboard then
			local ok, result, reason = pcall(function()
				local copy = deepCopy(payload)
				copy.honey_12h=discord.honeySeries(graph.honey_12h)
				copy.roblox_account_id = tostring(localPlayer.UserId)
				copy.hidebranding = nil

				if not copy.statsold then
					copy.statsold = discord.stats
				end

				local hasField

				for k in pairs(graph.field) do
					hasField = true
					break
				end

				if hasField then
					copy.field = graph.field
				end

				for _, buffName in ipairs({ "balloonpollen", "fieldcorruption", "flameheat", "precision", "precisemark" }) do
					copy.buff_values[buffName] = deepCopy(graph.buff_values2[buffName] or {})
				end

				for k, buffValue in pairs(copy.buff_values) do
					local hasValue = nil

					for k2, sampleValue in pairs(buffValue) do
						if sampleValue ~= 0 then
							hasValue = true
						else
							buffValue[k2] = nil
						end
					end

					if not hasValue then
						copy.buff_values[k] = nil
					end
				end

				return discord.postGraph({
					Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = cfg.webhook.key },
					Method = "POST",
					Url = "https://api.gumtune.net/graph",
					Body = HttpService:JSONEncode(copy),
				}, "Failed to send graph to dashboard:",dashboardOnly)
			end)

			if dashboardOnly then
				if not ok then return false,"Could not prepare graph" end
				return result,reason
			end
			if not ok then
				task.wait()
				discord.status("GumTune graph","Data error")
				local errMsg = tostring(result or "unknown"):gsub("%s+", " ")
				if #errMsg > 120 then errMsg = errMsg:sub(1, 120) .. "..." end
				logger.warn("Dashboard graph: Could not prepare data (" .. errMsg .. ")")
			end
		end

		if not toDiscord then return end
		local function failed(message)
discord.status("Discord graph",discord.statusResult(false,message))
			if not isTest then logger.warn("Discord graph:",message) end
			return false,message
		end
		local function post(request)
			local ok,response=pcall(http_request,request)
			local code=ok and type(response)=="table" and tonumber(response.StatusCode)
			if not code or code<200 or code>=300 or response.Success==false then
				return false,code and "HTTP "..code or "Network error"
			end
			return true,response.Body
		end
		if discord.renderingGraph then return failed("Graph already rendering") end
		discord.renderingGraph=true
local destination=cfg.webhook.graphurl
		discord.status("Discord graph","Rendering")
		local series={current=value,extra=graph.buff_values2,rates=graph.honeyRates or {}}
		local rendered,graphImage=pcall(discord.makeChart,payload,intervalEnd,series)
		local basic=not rendered or type(graphImage)~="string"
		if basic then
			discord.chartCache=nil
			rendered,graphImage=pcall(discord.renderGraph,payload,intervalEnd)
		end
		discord.renderingGraph=false
		if not rendered then return failed("Local PNG generation failed. Check Luau buffer support.") end
		if state.disconnect or not cfg.webhook.graph or cfg.webhook.graphurl~=destination then return false,"Discord settings changed" end
		if type(graphImage)~="string" or graphImage:sub(1,8)~="\137PNG\r\n\26\n" then
			return failed("Renderer did not return a PNG")
		end
			local message = {
				username = "Atlas BSS",
				embeds = {
					{
						author = {
							name = (isTest and "Graph Test" or "Honey Report")..(basic and " (Basic)" or ""),
						},
						image = { url = "attachment://image.png" },
					},
				},
			}
local boundary="AtlasGraph"..tostring(os.time())
local crlf="\r\n"
local body=table.concat({
	"--"..boundary,
	'Content-Disposition: form-data; name="payload_json"',
	"Content-Type: application/json","",HttpService:JSONEncode(message),
	"--"..boundary,
	'Content-Disposition: form-data; name="files[0]"; filename="image.png"',
	"Content-Type: image/png","",graphImage,"--"..boundary.."--",""
},crlf)
discord.status("Discord graph","Sending")
local sent,reason=post({
	Method="POST",Url=destination,
	Headers={["Content-Type"]="multipart/form-data; boundary="..boundary},
	Body=body,
})
if cfg.webhook.graphurl~=destination or not cfg.webhook.graph then return false,"Discord settings changed" end
if not sent then return failed("Discord: "..reason) end
discord.status("Discord graph",basic and "Basic HTTP OK" or "HTTP OK")
return true
	end

	discord.GraphStart = function(v121, enabled)
		if not enabled or threads:Get("webhookgraph") then
			if not enabled then
				threads:Cancel("webhookgraph")
			end
		else
			v121.graph = deepCopy(v121.default_graph)

			threads:Add("webhookgraph", function()
				v121.hourstart = os.time()
				v121.start = os.time()
				local lastBucket = -1

				while true do
					local hourstart = v121.hourstart
					local elapsedSeconds = os.time() - hourstart
					local elapsedMinutes = math.floor(elapsedSeconds / 60)
					local graph = v121.graph
					local value = localPlayer.CoreStats.Honey.Value
					local pollenPercent = math.floor(localPlayer.CoreStats.Pollen.Value / localPlayer.CoreStats.Capacity.Value * 100)

					if pollenPercent > 100 then
						pollenPercent = 100
					end

					-- Average observed honey gain per second in each minute. Never send this series to GumTune.
					if not graph.honeyRates then
						graph.honeyRates={}
						graph.minuteBase=value
						graph.minuteStart=elapsedSeconds
						graph.rateIndex=0
					end
					local minute=math.min(59,elapsedMinutes)
					local dt=elapsedSeconds-graph.minuteStart
					if dt>0 then
						graph.honeyRates[tostring(graph.rateIndex)]=math.max(0,(value-graph.minuteBase)/dt)
					end
					if minute~=graph.rateIndex then
						graph.minuteBase=value
						graph.minuteStart=elapsedSeconds
						graph.rateIndex=minute
						graph.honeyRates[tostring(minute)]=graph.honeyRates[tostring(minute-1)] or 0
					end
					graph.honey_values[tostring(elapsedMinutes)] = value
					graph.backpack_values[tostring(elapsedSeconds)] = pollenPercent
					local bucket = math.floor(elapsedMinutes / 4)

					if math.floor(lastBucket / 4) < bucket then
						lastBucket = elapsedMinutes

						for i = 1, 180 do
							local honey12h = graph.honey_12h
							graph.honey_12h[tostring(i - 1)] = honey12h[tostring(i)]
						end
					end

					graph.honey_12h["180"] = value
					local bucketKey = tostring(math.floor(elapsedSeconds / 6))

					for k, buffValue in pairs(graph.buff_values) do
						local buffTile = buffs.Graph[k]
						if not buffTile then
							buffValue[bucketKey] = 0
							continue
						end
						local tonumber_ = tonumber
						local buffText = string.gsub(buffTile.Text, "x", "")
						buffValue[bucketKey] = tonumber_(buffText) or 1
					end

					for k, buffValues in pairs(graph.buff_values2) do
						local buffTile = buffs.Graph[k]
						if not buffTile then
							buffValues[bucketKey] = 0
							continue
						end
						local tonumber_ = tonumber
						local buffText = string.gsub(buffTile.Text, "x", "")
						buffValues[bucketKey] = tonumber_(buffText) or 1
					end

					pcall(function()
						local n = secureCall(gameApi.BuffTile, "Field Corruption")
						graph.buff_values2.fieldcorruption[bucketKey] = n and math.floor((n.Mods[1].MinValue + n.Mods[1].ValuePerStack * (n.Combo - 1)) * 1000) / 10 or nil

						for n, n in ipairs(workspace.Balloons.HiveBalloons:GetChildren()) do
							if n.BalloonRoot.Position.X == localPlayer.SpawnPos.Value.Position.X then
								graph.buff_values2.balloonpollen[bucketKey] = tonumber((string.gsub(n.BalloonBody.GuiAttach.Gui.Bar.TextLabel.Text, ",", ""))) or nil
							end
						end
					end)

					for _, buffName in ipairs({ "clock", "blessing", "bloat", "tideblessing", "mondo" }) do
						local buffTile = buffs.Graph[buffName]
						local staticBuffValues = graph.static_buff_values
						local buffNumber = buffTile

						if buffNumber then
							local tonumber_ = tonumber
							local buffText = string.gsub(buffTile.Text, "x", "")
							buffNumber = tonumber_(buffText)
						end

						staticBuffValues[buffName] = buffNumber or 0
					end

					for _, nectarName in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
						local nectarBuff = buffs.Nectar[nectarName]
						graph.static_buff_values[string.lower(nectarName)] = nectarBuff and math.floor(nectarBuff.Size.Y.Scale * 100) or 0
					end

					if not (elapsedMinutes > 59) then
						task.wait(1)
						continue
					end
					v121:SendGraph()
					v121.hourstart = os.time()
					v121.statsold = {}
					lastBucket = -1

					for k, stat in pairs(discord.stats) do
						v121.statsold[k] = stat
					end

					local copy = deepCopy(v121.default_graph)
					copy.honey_12h = graph.honey_12h
					copy.gatherTime = graph.gatherTime
					copy.convertTime = graph.convertTime
					copy.otherTime = graph.otherTime
					v121.graph = copy
				end
			end)
		end
	end

discord.syncAccount = function(ticket)
	if state.disconnect or not cfg.webhook.dashboard then return false,"Dashboard disabled" end
	local key=cfg.webhook.key
	if type(key)~="string" or not key:find("%S") then return false,"Missing API key" end
	if key:find("^%s") or key:find("%s$") then
		return false,"Remove spaces around the API key"
	end
	local stage="GET /accounts/{id}"
	local failures={}
	local function recordFailure(reason)
		local message=stage.." - "..reason
		table.insert(failures,message)
		discord.dashboardWarning("Dashboard sync: "..stage,reason)
		return false,table.concat(failures," | ")
	end
	local function sendPart(request)
if discord.syncTicket~=ticket or state.disconnect or not cfg.webhook.dashboard or cfg.webhook.key~=key then
			return recordFailure("Settings changed")
		end
		local sent,reason=discord.dashboardPost(request,"Dashboard "..stage)
		if not sent then table.insert(failures,stage.." - "..reason) end
		return sent,reason
	end
	-- Never include a user ID, key, raw response or transport exception in diagnostics.
	local ok,response=pcall(http_request,{
		Method="GET",
		Url="https://api.gumtune.net/accounts/"..tostring(localPlayer.UserId),
		Headers={["X-API-Key"]=key},
	})
if discord.syncTicket~=ticket or cfg.webhook.key~=key or not cfg.webhook.dashboard or state.disconnect then return false,"Settings changed" end
	local code=ok and type(response)=="table" and tonumber(response.StatusCode)
	if not code then return recordFailure("Network error") end
	-- Atlas account registration uses the same API key. Never upload stats on a rejected registration.
	if code==401 or code==404 then
		discord.status("GumTune account","Registering")
		stage="POST /accounts"
		local encoded,body=pcall(function()
			return HttpService:JSONEncode({roblox_account_id=tostring(localPlayer.UserId),roblox_account_name=localPlayer.Name})
		end)
		if not encoded then return recordFailure("Could not prepare account") end
		if not sendPart({
			Headers={["Content-Type"]="application/json",["X-API-Key"]=key},
			Method="POST",Url="https://api.gumtune.net/accounts",Body=body,
		}) then return false,table.concat(failures," | ") end
		if discord.syncTicket~=ticket or cfg.webhook.key~=key or not cfg.webhook.dashboard or state.disconnect then return false,"Settings changed" end
	elseif code<200 or code>=300 or response.Success==false then
		local reason="HTTP "..code
		if code==403 then reason=reason.." (access denied)"
		elseif code==429 then reason=reason.." (rate limited)" end
		return recordFailure(reason)
	end
	discord.status("GumTune account","Syncing")
	stage="POST /macro-stats"
	local uidStr = tostring(localPlayer.UserId)
	local function sanitizePrepError(err)
		local msg = tostring(err or "unknown"):gsub("%s+", " ")
		if type(key) == "string" and #key > 0 then
			msg = string.gsub(msg, key:gsub("(%W)", "%%%1"), "[key]")
		end
		if #uidStr > 0 then
			msg = string.gsub(msg, uidStr, "[id]")
		end
		if #msg > 140 then
			msg = msg:sub(1, 140) .. "..."
		end
		return msg
	end
	local function safeSection(label, fn)
		local okSec, errSec = pcall(fn)
		if not okSec then
			local msg = sanitizePrepError(errSec)
			discord.prepWarnings = discord.prepWarnings or {}
			local warnKey = stage .. "/" .. label .. ":" .. msg
			if not discord.prepWarnings[warnKey] then
				discord.prepWarnings[warnKey] = true
				logger.warn("Dashboard sync (" .. stage .. "/" .. label .. "):", msg)
			end
		end
	end
	local function serializeBeequip(beequip)
		if type(beequip) ~= "table" or type(beequip.GetTypeDef) ~= "function" then
			return nil
		end
		local typeDef = secureCall(beequip.GetTypeDef, beequip)
		if type(typeDef) ~= "table" then
			return nil
		end
		local mods, hiveMods, abilities
		if type(beequip.GenerateModifiers) == "function" then
			mods, hiveMods, abilities = secureCall(beequip.GenerateModifiers, beequip)
		end
		local waxes = {}
		local stats = {}
		local qVal = type(beequip.Q) == "number" and beequip.Q or 0
		local potential = math.round(qVal * 5 * 1000) / 1000

		if type(beequip.W) == "table" then
			for _, waxEntry in ipairs(beequip.W) do
				if type(waxEntry) == "table" and waxEntry[1] ~= nil then
					local waxDef = secureCall(gameApi.WaxTypes, waxEntry[1])
					if type(waxDef) == "table" and waxDef.Name then
						table.insert(waxes, { wax_type = tostring(waxDef.Name) .. " Wax", success = waxEntry[2] })
					end
				end
			end
		end

		if type(mods) == "table" then
			for _, mod in pairs(mods) do
				if type(mod) == "table" and mod.Stat ~= nil and type(mod.Value) == "number" then
					local statDef = secureCall(gameApi.BeeStatMods, mod.Stat)
					local modText = (type(statDef) == "table" and type(statDef.Desc) == "function") and secureCall(statDef.Desc, mod) or nil
					if type(modText) == "string" then
						local isPercent = string.find(modText, "%", 1, true) ~= nil
						local value = mod.Value
						local modifier = "+"

						if isPercent and string.find(modText, "%-%d") then
							if value < 1 then
								value = 1 - value
							end
							modifier = "-%"
							value *= 100
						elseif not isPercent then
							if statDef.Op == "Mul" then
								modifier = "x"
							end
						else
							if value > 1 then
								value -= 1
							end
							modifier = "+%"
							value *= 100
						end

						table.insert(stats, {
							stat_name = string.match(modText, "%s(.+)") or modText,
							value = math.round(value * 1000) / 1000,
							modifier = modifier,
						})
					end
				end
			end
		end

		if type(abilities) == "table" then
			for _, ability in ipairs(abilities) do
				local abilityName = type(ability) == "table" and ability[1] or ability
				if abilityName ~= nil then
					table.insert(stats, { stat_name = "+Ability: " .. tostring(abilityName), value = 0, modifier = "+" })
				end
			end
		end

		if type(hiveMods) == "table" then
			for _, hiveMod in ipairs(hiveMods) do
				if type(hiveMod) == "table" and type(hiveMod.Value) == "number" then
					local modText = secureCall(gameApi.StatModifiers, hiveMod)
					if type(modText) == "string" then
						local isPercent = string.find(modText, "%", 1, true) ~= nil
						local value = hiveMod.Value
						local modifier = "+"

						if isPercent and string.find(modText, "%-%d") then
							if value < 1 then
								value = 1 - value
							end
							modifier = "-%"
							value *= 100
						elseif not isPercent then
							if hiveMod.Op == "Mul" then
								modifier = "x"
							end
						else
							if value > 1 then
								value -= 1
							end
							modifier = "+%"
							value *= 100
						end

						table.insert(stats, {
							hive_bonus = true,
							stat_name = string.match(modText, "%s(.+)") or modText,
							value = math.round(value * 1000) / 1000,
							modifier = modifier,
						})
					end
				end
			end
		end

		return {
			name = typeDef.DisplayName,
			level = (type(typeDef.Requirements) == "table" and typeDef.Requirements.Lvl) or 1,
			limit = typeDef.EquipLimit or 1,
			potential = potential > 5 and 5 or potential,
			stats = stats,
			waxes = waxes,
		}
	end

	local ok2, result2 = pcall(function()
		local start = state.start or os.clock()
		local elapsed = math.max(1, os.clock() - start)
		local currentHoney = localPlayer.CoreStats.Honey.Value
		local sessionHoney = currentHoney - (state.honeyatstart or currentHoney)

		local payload = {
			dapper_bear_shop = { items = {} },
			roblox_account_id = uidStr,
			honey = currentHoney,
			honey_per_hour = math.floor(sessionHoney / elapsed * 3600),
			macro_uptime_seconds = math.floor(elapsed),
			planter_states = {},
			badges = {},
		}

		for _, nectarName in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
			local nectarBuff = buffs.Nectar[nectarName]
			local scaleY = (nectarBuff and nectarBuff.Parent and nectarBuff.Size and nectarBuff.Size.Y.Scale) or 0
			payload["nectar_" .. string.lower(nectarName) .. "_seconds"] = math.floor(scaleY * 24 * 60 * 60)
		end

		safeSection("planters", function()
			for _, planter in ipairs(tracked.planters or {}) do
				local timeLeft = nil
				local rewardPending = nil
				local pctVal = (planter.percent and planter.percent.Value) or 0

				if cfg.planters.rewards.enabled then
					local swirledInfo = planterInfo.swirled[planter.name]

					if not (not swirledInfo or swirledInfo.field ~= planter.field) then
						local swirled = planterInfo.timers.swirled
						swirled = swirled and swirled[planter.name]

						if not swirled or swirledInfo.cooldown < os.time() - swirled then
							rewardPending = true
						end
					end

					if not rewardPending then
						local causticInfo = planterInfo.caustic[planter.name]

						if not (not causticInfo or causticInfo.field ~= planter.field) then
							local caustic = planterInfo.timers.caustic
							caustic = caustic and caustic[planter.name]

							if not caustic or causticInfo.cooldown < os.time() - caustic then
								rewardPending = true
							end
						end
					end
				end

				if not (not cfg.autoquest.enabled or not cfg.autoquest.planters or not planterInfo.data) then
					for _, questEntry in ipairs(planterInfo.data) do
						if not ((questEntry.Type ~= "Planter Items" or not isPlanterItemConflict(planter.name, planter.field, questEntry.Item)) and (questEntry.Type ~= "Planter Tokens" or not (not questEntry.Field or questEntry.Field == planter.field))) then
							rewardPending = true
						end
					end
				end

				if not rewardPending and not (cfg.planters.method ~= "Nectar" or not cfg.planters.nectar.harvestaftertime or not planterInfo[planter.name]) then
					local hoursLeft = cfg.planters.nectar.timetoharvest - pctVal * planterInfo[planter.name]

					if not (hoursLeft < 0) then
						timeLeft = hoursLeft * 3600
					else
						timeLeft = 0
					end
				elseif not rewardPending and not (cfg.planters.method ~= "Cycles" or not cfg.planters.cycles.lastcycle) then
					local cycleCfg = cfg.planters.cycles["cycle" .. tostring(cfg.planters.cycles.lastcycle)]

					if cycleCfg and cycleCfg.harvestaftertime and cfg.planters.cycles.started then
						local started = cfg.planters.cycles.started
						timeLeft = cycleCfg.timetoharvest * 3600 - (os.time() - started)

						if timeLeft < 0 then
							timeLeft = 0
						end
					end
				end

				if not timeLeft then
					table.insert(payload.planter_states, { field = planter.field, name = planter.name, percent_complete = math.floor(pctVal * 100) })
				else
					table.insert(payload.planter_states, { field = planter.field, name = planter.name, time_left_seconds = math.floor(timeLeft) })
				end
			end
		end)

		local playerCache = gameApi:Cache()
		if type(playerCache) ~= "table" then
			error("Player cache unavailable")
		end

		safeSection("amulets", function()
			local amulets = {}
			local hasAmulets = nil

			for k, amulet in pairs(playerCache.Amulets or {}) do
				if type(amulet) == "table" then
					local desc = secureCall(gameApi.Amulets, amulet)
					if type(desc) == "string" then
						local passives = {}
						local stats = {}
						hasAmulets = true
						local modIndex = 1
						local modsList = type(amulet.Mods) == "table" and amulet.Mods or {}

						for match in string.gmatch(desc, "[^\r\n]+") do
							if not string.find(match, "Passive:") then
								local amuletMod = modsList[modIndex]
								modIndex += 1
								if type(amuletMod) == "table" and type(amuletMod.Value) == "number" then
									local isPercent = string.find(match, "%", 1, true) ~= nil
									local modifier = "+"
									local value = amuletMod.Value

									if isPercent and string.find(match, "%-%d") then
										if value < 1 then
											value = 1 - value
										end

										modifier = "-%"
										value *= 100
									elseif not isPercent then
										if amuletMod.Op == "Mul" then
											modifier = "x"
										end
									else
										if value > 1 then
											value -= 1
										end

										modifier = "+%"
										value *= 100
									end

									table.insert(stats, { name = string.match(match, "%s(.+)") or match, value = math.round(value * 1000) / 1000, modifier = modifier })
								end
							else
								local passiveName = string.match(match, "Passive:%s(.+)")
								if passiveName then
									table.insert(passives, passiveName)
								end
							end
						end

						local aType = tostring(amulet.Type or "")
						amulets[string.gsub(string.lower(tostring(k)), " ", "_")] = {
							tier = string.find(aType, "Silver") and "Silver" or string.find(aType, "Gold") and "Gold" or string.find(aType, "Diamond") and "Diamond" or string.find(aType, "Supreme") and "Supreme" or "Bronze",
							passives = passives,
							stats = stats,
						}
					end
				end
			end

			if hasAmulets then
				payload.amulets = amulets
			end
		end)

		safeSection("badges", function()
			local badgeSets = secureCall(gameApi.Badges.GetSets)

			if type(badgeSets) == "table" then
				local tierNames = { "Cadet", "Hotshot", "Ace", "Master", "Grandmaster" }

				for k in pairs(badgeSets) do
					local setData = secureCall(gameApi.Badges.GetSetData, k, playerCache)
					if type(setData) == "table" and type(setData.CurrentAmount) == "number" then
						table.insert(payload.badges, {
							name = k,
							tier = setData.LastTier and tierNames[setData.LastTier] or "Junior",
							value = math.floor(setData.CurrentAmount),
							goal = setData.GoalAmount,
						})
					end
				end
			end
		end)

		safeSection("beequips", function()
			local beequips = { case = {}, storage = {}, inbox = {} }
			local hasBeequips = nil
			local bqCache = type(playerCache.Beequips) == "table" and playerCache.Beequips or nil

			if bqCache then
				for _, category in ipairs({ "Case", "Storage", "Inbox" }) do
					for _, beequipSlot in ipairs(type(bqCache[category]) == "table" and bqCache[category] or {}) do
						local beequip = beequipSlot
						if category == "Case" and type(beequipSlot) == "table" and type(beequipSlot.FetchBeequip) == "function" then
							beequip = secureCall(beequipSlot.FetchBeequip, beequipSlot, playerCache)
						end
						local serialized = serializeBeequip(beequip)
						if serialized then
							hasBeequips = true
							table.insert(beequips[category:lower()], serialized)
						end
					end
				end
			end

			if hasBeequips then
				payload.beequips = beequips
			end
		end)

		safeSection("blender", function()
			local blenderState = playerCache.BlenderState

			if type(blenderState) == "table" and blenderState.Recipe and type(blenderState.Count) == "number" and blenderState.Count > 0 then
				local recipeInfo = secureCall(gameApi.Blender, blenderState.Recipe)
				if type(recipeInfo) == "table" and type(recipeInfo.Time) == "number" and recipeInfo.Time > 0 then
					local blenderData = { amount = blenderState.Count, item = blenderState.Recipe }
					local floor = math.floor
					local clamp = math.clamp
					local playtime = (playerCache.PlaytimeAtLoad or 0) + (playerCache.OfflineProgressTime or 0)
					local loadTime = playerCache.LoadTime or workspace:GetServerTimeNow()
					local startTime = blenderState.StartTime or playtime
					blenderData.ready = floor(clamp((playtime + (workspace:GetServerTimeNow() - loadTime) - startTime) / (blenderState.Count * recipeInfo.Time), 0, 1) * blenderState.Count)
					payload.blender_data = blenderData
				end
			end
		end)

		safeSection("dapper_shop", function()
			local shopCache = secureCall(gameApi.CyclingShopTools.GetCache)
			if type(shopCache) == "table" then
				for k, shopTool in pairs(shopCache) do
					if type(shopTool) == "table" then
						local pack1 = type(shopTool.Packs) == "table" and shopTool.Packs[1] or nil
						local qual = (type(pack1) == "table" and type(pack1.Quality) == "number") and pack1.Quality or 0
						local req1 = type(shopTool.Requirements) == "table" and shopTool.Requirements[1] or nil
						table.insert(payload.dapper_bear_shop.items, {
							index = tonumber(string.match(tostring(k), "%d+")),
							name = shopTool.DisplayName,
							potential = math.round(qual * 5 * 100) / 100,
							quest_requirement = (type(req1) == "table" and req1.Amount) or 0,
							resets_at = shopTool.NextUpdate,
						})
					end
				end
			end
		end)

		safeSection("stickers", function()
			local stickers = { book = {}, inbox = {} }
			local hasStickers = nil
			local stCache = type(playerCache.Stickers) == "table" and playerCache.Stickers or nil

			if stCache then
				local stackedIds = (type(stCache.Stack) == "table" and type(stCache.Stack.IDs) == "table") and stCache.Stack.IDs or {}
				for _, stickerCategory in ipairs({ "Book", "Inbox" }) do
					for _, sticker in ipairs(type(stCache[stickerCategory]) == "table" and stCache[stickerCategory] or {}) do
						if type(sticker) == "table" and type(sticker.GetTypeDef) == "function" then
							local stickerDef = secureCall(sticker.GetTypeDef, sticker)
							if type(stickerDef) == "table" then
								local isStacked = false
								hasStickers = true

								for _, stackedId in ipairs(stackedIds) do
									if stickerDef.ID == stackedId then
										isStacked = true
										break
									end
								end

								table.insert(stickers[stickerCategory:lower()], { name = stickerDef.Name, stacked = isStacked })
							end
						end
					end
				end
			end

			if hasStickers then
				payload.stickers = stickers
			end
		end)

		safeSection("quests_completed", function()
			local questsCompleted = {}
			local hasQuestCounts = nil
			local totals = type(playerCache.Totals) == "table" and playerCache.Totals or {}

			for k, questPoolCount in pairs(type(totals.QuestPoolCounts) == "table" and totals.QuestPoolCounts or {}) do
				if k ~= "Sticker-Seeker" and type(questPoolCount) == "number" then
					hasQuestCounts = true
					questsCompleted[string.gsub(tostring(k), " 2", " ")] = questPoolCount + (k == "Polar Bear" and 1 or 0)
				end
			end

			if totals.DBQuests then
				hasQuestCounts = true
				questsCompleted["Dapper Bear"] = totals.DBQuests
			end

			if hasQuestCounts then
				payload.quests_completed = questsCompleted
			end
		end)

		safeSection("quests", function()
			local serverTimeNow = workspace:GetServerTimeNow()
			local questList = {}
			local totals = type(playerCache.Totals) == "table" and playerCache.Totals or {}
			local poolCounts = type(totals.QuestPoolCounts) == "table" and totals.QuestPoolCounts or {}
			local questsCache = type(playerCache.Quests) == "table" and playerCache.Quests or {}

			for _, activeQuest in ipairs(type(questsCache.Active) == "table" and questsCache.Active or {}) do
				local questDef = type(activeQuest) == "table" and activeQuest.Name and secureCall(gameApi.Quests.Get, nil, activeQuest.Name) or nil

				if type(questDef) == "table" and not questDef.Hidden and (not questDef.Expiration or serverTimeNow < questDef.Expiration) then
					local nodes = {}
					local dbQuests = nil
					local questProgress = secureCall(gameApi.Quests.Progress, nil, questDef.Name, playerCache)

					if type(questProgress) == "table" then
						local displayName = questDef.DisplayName or questDef.Name

						if type(displayName) == "function" then
							local okName, resolvedName = pcall(secureCall, displayName, playerCache)
							displayName = (okName and type(resolvedName) == "string") and resolvedName or questDef.Name
						end

						local tasks = questDef.Tasks

						if type(tasks) == "function" then
							local okTasks, resolvedTasks = pcall(secureCall, tasks, playerCache)
							tasks = okTasks and resolvedTasks or nil
						end

						local npcName = type(questDef.NPC) == "string" and questDef.NPC or nil

						if questDef.Theme ~= "Xmas" and npcName then
							if npcName == "Dapper Bear" then
								dbQuests = totals.DBQuests
							elseif npcName == "Black Bear" and questDef.Repeatable then
								dbQuests = poolCounts["Black Bear 2"]
							elseif npcName == "Brown Bear" and questDef.Repeatable then
								dbQuests = poolCounts["Brown Bear 2"]
							else
								dbQuests = poolCounts[npcName]
								if npcName == "Polar Bear" and type(dbQuests) == "number" then
									dbQuests += 1
								end
							end

							if not dbQuests then
								local npcKeys = {
									["Black Bear"] = "blackbear",
									["Mother Bear"] = "motherbear",
									["Panda Bear"] = "pandabear",
									["Science Bear"] = "sciencebear",
									["Dapper Bear"] = "dapperbear",
									["Spirit Bear"] = "spiritbear",
								}

								local questChain = npcKeys[npcName] and questData[npcKeys[npcName]] or nil
								if type(questChain) == "table" and type(questsCache.Completed) == "table" then
									for i = #questChain, 1, -1 do
										if dbQuests then
											break
										end
										local chainQuest = questChain[i]

										for _, completedQuest in ipairs(questsCache.Completed) do
											if completedQuest == chainQuest then
												dbQuests = i
												break
											end
										end
									end
								end
							end
						end

						if type(tasks) == "table" then
							for i, task_ in ipairs(tasks) do
								local taskProgress = questProgress[i]
								if type(task_) == "table" and type(taskProgress) == "table" then
									local description = task_.Description

									if type(description) == "function" then
										local okDesc, resolvedDesc = pcall(secureCall, description, playerCache)
										description = (okDesc and type(resolvedDesc) == "string") and resolvedDesc or nil
									end

									local ratio = type(taskProgress[1]) == "number" and taskProgress[1] or 0
									local progVal = type(taskProgress[2]) == "number" and taskProgress[2] or (ratio >= 1 and 1 or 0)
									local goalVal = type(taskProgress[3]) == "number" and taskProgress[3] or 1

									table.insert(nodes, {
										index = i,
										description = description or task_.Type or ("Task " .. tostring(i)),
										completed = ratio >= 1,
										progress = math.floor(progVal),
										goal = math.floor(goalVal),
									})
								end
							end
						end

						table.insert(questList, {
							name = tostring(displayName or activeQuest.Name),
							giver = npcName and string.gsub(npcName, "%s*%d+$", "") or "",
							previous_completed_quests = dbQuests,
							is_main_questline = not questDef.Repeatable,
							is_beesmas = questDef.Theme == "Xmas",
							nodes = nodes,
						})
					end
				end
			end

			payload.quests = { quests_list = questList, current_quest = nil, current_node_index = nil }
		end)

		safeSection("ticket_and_items", function()
			local ticketCost = secureCall(gameApi.ItemPackages.GetCost, { Category = "Eggs", Type = "Ticket", Amount = 1 }, playerCache)

			if type(ticketCost) == "table" and ticketCost.Amount then
				payload.next_ticket_price = ticketCost.Amount
			end

			local boughtItems = {}

			for _, itemCategory in ipairs({ "Accessories", "Backpacks", "Parachutes", "Collectors", "Sprinklers" }) do
				for _, boughtItem in ipairs(type(playerCache[itemCategory]) == "table" and playerCache[itemCategory] or {}) do
					if boughtItem ~= "" then
						table.insert(boughtItems, boughtItem)
					end
				end
			end

			local purchasesEggs = (type(playerCache.Totals) == "table" and type(playerCache.Totals.Purchases) == "table" and type(playerCache.Totals.Purchases.Eggs) == "table") and playerCache.Totals.Purchases.Eggs or {}
			for k in pairs(purchasesEggs) do
				if type(k) == "string" and string.find(k, "Planter") then
					for _, planter in ipairs(remoteData.items.planters) do
						if planter == k then
							table.insert(boughtItems, k)
							break
						end
					end
				end
			end

			payload.bought_items = boughtItems
		end)

		safeSection("auto_progression", function()
			local routeList = {}
			local v133 = nil
			local stopSearching = nil
			local purchases = (type(playerCache.Totals) == "table" and type(playerCache.Totals.Purchases) == "table") and playerCache.Totals.Purchases or {}
			local purchasesEggs = type(purchases.Eggs) == "table" and purchases.Eggs or {}
			local eggsReceived = (type(playerCache.Totals) == "table" and type(playerCache.Totals.EggsReceived) == "table") and playerCache.Totals.EggsReceived or {}
			local hiveSlots = 26 + math.floor(purchases.HiveSlots or 0)

			if hiveSlots == 51 then
				hiveSlots = nil
			end

			local route = cfg.toys.route or remoteData.default

			for _, routeStep in ipairs(type(route) == "table" and route or {}) do
				table.insert(routeList, routeStep)

				if not stopSearching and type(routeStep) == "table" and routeStep.Type == "Purchase" and (not routeStep.Bees or routeStep.Bees <= state.bees) then
					local data = type(routeStep.Data) == "table" and routeStep.Data or { routeStep.Data }

					for i = #data, 1, -1 do
						local purchaseItem = data[i]
						local itemKind = nil
						local itemList = nil

						for k, item in pairs(remoteData.items) do
							for _, listItem in ipairs(item) do
								if listItem == purchaseItem then
									if k == "tools" then
										itemKind = "Collector"
									elseif k == "sprinklers" then
										itemKind = "Sprinkler"
									elseif k ~= "gliders" then
										if k ~= "planters" then
											itemKind = "Accessory"
										else
											itemKind = "Eggs"
										end
									else
										itemKind = "Parachute"
									end

									itemList = item
									break
								end
							end
						end

						if not itemList then
							stopSearching = true
							break
						else
							local itemIndex = table.find(itemList, purchaseItem)
							local ownedIndex = nil
							local name = nil
							local v142 = nil

							if itemKind ~= "Eggs" then
								local inventoryKey = itemKind == "Accessory" and "Accessories" or itemKind .. "s"

								for _, ownedItem in ipairs(type(playerCache[inventoryKey]) == "table" and playerCache[inventoryKey] or {}) do
									local ownedItemIndex = table.find(itemList, ownedItem)

									if ownedItemIndex and (not ownedIndex or ownedIndex < ownedItemIndex) then
										ownedIndex = ownedItemIndex
									end

									if ownedItem == "Petal Belt" then
										v142 = true
									end
								end
							else
								for i2, eggName in ipairs(itemList) do
									if purchasesEggs[eggName] or eggsReceived[eggName] then
										ownedIndex = i2
									end
								end
							end

							if purchaseItem ~= "HydroponicPlanter" then
								if purchaseItem ~= "PetalPlanter" then
									local shopsFolder = workspace:FindFirstChild("Shops")
									if shopsFolder then
										for _, child in ipairs(shopsFolder:GetChildren()) do
											local shopItems = child:FindFirstChild("Items")
											if shopItems then
												for _, child2 in ipairs(shopItems:GetChildren()) do
													if child2.Name == purchaseItem then
														name = child.Name
														break
													end
												end
											end
										end
									end
								else
									name = "Petal Shop"
								end
							else
								name = "BlueHQ"
							end

							if name and (not ownedIndex or ownedIndex < itemIndex) and (purchaseItem ~= "Petal Wand" or v142) then
								v133 = purchaseItem
							end
						end
					end
				end
			end

			payload.auto_progression = {
				enabled = cfg.toys.prog,
				next_item = v133,
				next_hive_slot = hiveSlots,
				auto_progression_route = routeList,
			}
		end)

		sendPart({
			Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = key },
			Method = "POST",
			Url = "https://api.gumtune.net/macro-stats",
			Body = HttpService:JSONEncode(payload),
		})

		stage="POST /inventory"
		local currentInventory = inventory:Fetch()
		if not currentInventory then
			return recordFailure("Inventory unavailable")
		end

		if not inventory.start then
			inventory.start = inventory:Fetch()
		end

		local changes = {}
		local inventorySnapshot = {}
		local unchanged = true

		for k, amount in pairs(currentInventory) do
			if not string.find(k, "Planter") and not string.find(k, "Token") and not string.find(k, "Beequip") and not string.find(k, "Quest Tracker") and not string.find(k, "The Games") and not string.find(k, "Xmas") and not string.find(k, "Cheater Flag") and not string.find(string.lower(k), "roblox") and not string.find(string.lower(k), "plastic egg") then
				if inventory.start[k] ~= amount then
					changes[k] = amount - (inventory.start[k] or 0)
					unchanged = nil
				end

				inventorySnapshot[k] = amount
			end
		end

		for k, amount in pairs(inventory.start) do
			if not currentInventory[k] and not string.find(k, "Planter") and not string.find(k, "Token") and not string.find(k, "Beequip") and not string.find(k, "Quest Tracker") and not string.find(k, "The Games") and not string.find(k, "Xmas") and not string.find(k, "Cheater Flag") and not string.find(string.lower(k), "roblox") and not string.find(string.lower(k), "plastic egg") then
				changes[k] = -amount
				unchanged = nil
			end
		end

		local inventoryPayload = { roblox_account_id = uidStr, inventory = inventorySnapshot }

		if not unchanged then
			inventoryPayload.changes = changes
		end

		sendPart({
			Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = key },
			Method = "POST",
			Url = "https://api.gumtune.net/inventory",
			Body = HttpService:JSONEncode(inventoryPayload),
		})

		stage="POST /hive-state"
		local hivePayload = { roblox_account_id = uidStr, slots = {} }
		local Honeycomb = gameApi:Cache("Honeycomb")
		local driveCounts = gameApi:Cache({ "MiscInfo", "DBDrives", "Counts" })

		for k, col in pairs(type(Honeycomb) == "table" and Honeycomb or {}) do
			if type(col) == "table" then
				for k2, hiveBee in pairs(col) do
					if type(hiveBee) == "table" then
						local beequipInfo = nil
						local mutationInfo = nil
						local driveInfo = nil

						if type(hiveBee.Equips) == "table" then
							for _, equip in ipairs(hiveBee.Equips) do
								local serialized = serializeBeequip(equip)
								if serialized then
									beequipInfo = serialized
								end
							end
						end

						if type(hiveBee.Mutas) == "table" then
							for k3, muta in pairs(hiveBee.Mutas) do
								if type(muta) == "number" then
									local mutationType = secureCall(gameApi.BeeMutations.GetType, k3)
									local mutationDesc = secureCall(gameApi.BeeMutations.Description, k3, muta)
									if type(mutationDesc) == "string" then
										local mutationIsPercent = string.find(mutationDesc, "%", 1, true) ~= nil
										local mutationSign = "+"
										local mutationValue = muta

										if mutationIsPercent and string.find(mutationDesc, "%-%d") then
											if mutationValue < 1 then
												mutationValue = 1 - mutationValue
											end

											mutationSign = "-%"
											mutationValue *= 100
										elseif not mutationIsPercent then
											if type(mutationType) == "table" and mutationType.Op == "Mul" then
												mutationSign = "x"
											end
										else
											if mutationValue > 1 then
												mutationValue -= 1
											end

											mutationSign = "+%"
											mutationValue *= 100
										end

										mutationInfo = {
											stat_name = string.match(mutationDesc, "%s(.+)") or mutationDesc,
											value = math.round(mutationValue * 1000) / 1000,
											modifier = mutationSign,
										}
									end
								end
							end
						end

						if type(driveCounts) == "table" and hiveBee.Type == "Digital" then
							driveInfo = {}

							for i, driveCount in ipairs(driveCounts) do
								driveInfo[i] = {
									name = i == 1 and "Red Drive" or i == 2 and "White Drive" or i == 3 and "Blue Drive" or i == 4 and "Glitched Drive",
									count = driveCount > 500 and 500 or driveCount,
								}
							end
						end

						table.insert(hivePayload.slots, {
							bee_type = tostring(hiveBee.Type or "Basic") .. " Bee",
							is_gifted = type(hiveBee.Traits) == "table" and hiveBee.Traits[1] == "Gifted" or false,
							mutation = mutationInfo,
							beequip = beequipInfo,
							drives = driveInfo,
							level = hiveBee.Lvl,
							x = tonumber(string.sub(tostring(k), 2)),
							y = tonumber(string.sub(tostring(k2), 2)),
						})
					end
				end
			end
		end

		sendPart({
			Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = key },
			Method = "POST",
			Url = "https://api.gumtune.net/hive-state",
			Body = HttpService:JSONEncode(hivePayload),
		})

		stage="POST /sticker-index"
		local stickerPayload = { roblox_account_id = uidStr, stickers = {} }
		local stickerCache = gameApi:Cache()
		local stickerMap = secureCall(gameApi.StickerStack.GetStickerStackMap, stickerCache)
		local stickerTypesMod = secureCall(require, ReplicatedStorage.Stickers.StickerTypes)
		local stickerTypes = (type(stickerTypesMod) == "table" and type(stickerTypesMod.GetTypes) == "function") and secureCall(stickerTypesMod.GetTypes) or {}

		for k, stickerType in pairs(type(stickerTypes) == "table" and stickerTypes or {}) do
			if type(stickerType) == "table" then
				local cType = tostring(stickerType.CosmeticType or "Sticker")
				table.insert(stickerPayload.stickers, {
					name = k,
					stacked = type(stickerMap) == "table" and stickerMap[k] ~= nil or false,
					category = cType == "Sticker" and "Hive Stickers" or cType .. "s",
				})
			end
		end

		sendPart({
			Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = key },
			Method = "POST",
			Url = "https://api.gumtune.net/sticker-index",
			Body = HttpService:JSONEncode(stickerPayload),
		})
		return true
	end)

	if not ok2 then return recordFailure("Could not prepare data (" .. sanitizePrepError(result2) .. ")") end
	if not result2 or #failures>0 then return false,table.concat(failures," | ") end
	return true
	end
function discord.SendDashboard()
	local key=cfg.webhook.key
	if not cfg.webhook.dashboard or state.disconnect then return false,"Dashboard disabled" end
	if type(key)~="string" or not key:find("%S") then
		discord.status("GumTune account","Missing key")
		return false,"Missing API key"
	end
	discord.pendingKey=nil
	if discord.syncTicket then return false,"Sync in progress" end
	local ticket={}
	discord.syncTicket=ticket
	discord.status("GumTune account","Checking")
	local ok,sent,reason=pcall(discord.syncAccount,ticket)
	if discord.syncTicket~=ticket then return false,"Settings changed" end
	discord.syncTicket=nil
	if cfg.webhook.key~=key or not cfg.webhook.dashboard or state.disconnect then return false,"Settings changed" end
	if not ok then sent,reason=false,"Sync failed" end
	local result=sent and "Synced" or discord.statusResult(false,reason)
	if reason and reason:find("spaces around",1,true) then result="Key has spaces" end
	discord.status("GumTune account",result)
	return sent,reason
end

function discord.updateKey(value)
	local settings=cfg.webhook
	if settings.key==value then return end
	settings.key=value
	discord.authWarnings={}
	discord.syncTicket=nil
	local revision={}
	discord.pendingKey=revision
	if not settings.dashboard then return end
	discord.status("GumTune graph","Idle")
	if not value:find("%S") then discord.status("GumTune account","Missing key") return end
	discord.status("GumTune account","Pending")
	task.delay(1,function()
		if discord.pendingKey==revision and settings.key==value and settings.dashboard and not state.disconnect then
			discord:SendDashboard()
		end
	end)
end
	discord.Items = function(reportChanges)
		if not inventory.start then
			inventory.start = inventory:Fetch()
		elseif reportChanges then
			local currentInventory = inventory:Fetch()
			if not currentInventory then
				return
			end
			local eggLines = {}
			local treatLines = {}
			local waxLines = {}
			local rareLines = {}
			local otherLines = {}
			local sections = {}

			local treatNames = {
				"Treat",
				"Sunflower Seed",
				"Strawberry",
				"Pineapple",
				"Blueberry",
				"Bitterberry",
				"Neonberry",
				"Moon Charm",
			}

			local rareNames = {
				"Gingerbread Bear",
				"Tropical Drink",
				"Marshmallow Bee",
				"Super Smoothie",
				"Purple Potion",
				"Loaded Dice",
				"Blue Extract",
				"Red Extract",
				"Atomic Treat",
				"Star Treat",
				"Magic Bean",
				"Enzymes",
				"Glitter",
				"Glue",
				"Oil",
			}

			for k, count in pairs(currentInventory) do
				if inventory.start[k] ~= count and not string.find(k, "Planter") and not string.find(k, "Token") and not string.find(k, "Beequip") and not string.find(k, "Quest Tracker") and not string.find(k, "The Games") and not string.find(k, "Xmas") and not string.find(k, "Cheater Flag") and not string.find(string.lower(k), "roblox") and not string.find(string.lower(k), "plastic egg") then
					if not (not string.find(k, "Egg") and (not string.find(k, "Jelly") or string.find(k, "Bean"))) then
						table.insert(eggLines, k .. ": " .. count - (inventory.start[k] or 0))
					elseif table.find(treatNames, k) then
						table.insert(treatLines, k .. ": " .. count - (inventory.start[k] or 0))
					elseif not string.find(k, "Wax") and not string.find(k, "Turpentine") then
						if not table.find(rareNames, k) then
							table.insert(otherLines, k .. ": " .. count - (inventory.start[k] or 0))
						else
							table.insert(rareLines, k .. ": " .. count - (inventory.start[k] or 0))
						end
					else
						table.insert(waxLines, k .. ": " .. count - (inventory.start[k] or 0))
					end
				end
			end

			for k, count in pairs(inventory.start) do
				if not currentInventory[k] and not string.find(k, "Planter") and not string.find(k, "Token") and not string.find(k, "Beequip") and not string.find(k, "Quest Tracker") and not string.find(k, "The Games") and not string.find(k, "Xmas") and not string.find(k, "Cheater Flag") and not string.find(string.lower(k), "roblox") and not string.find(string.lower(k), "plastic egg") then
					if not (not string.find(k, "Egg") and (not string.find(k, "Jelly") or string.find(k, "Bean"))) then
						table.insert(eggLines, k .. ": -" .. count)
					elseif table.find(treatNames, k) then
						table.insert(treatLines, k .. ": -" .. count)
					elseif not string.find(k, "Wax") and not string.find(k, "Turpentine") then
						if not table.find(rareNames, k) then
							table.insert(otherLines, k .. ": -" .. count)
						else
							table.insert(rareLines, k .. ": -" .. count)
						end
					else
						table.insert(waxLines, k .. ": -" .. count)
					end
				end
			end

			if #eggLines > 0 then
				table.sort(eggLines)
				table.insert(sections, "Eggs:\n" .. table.concat(eggLines, "\n"))
			end

			if #treatLines > 0 then
				table.sort(treatLines)
				table.insert(sections, "Treats:\n" .. table.concat(treatLines, "\n"))
			end

			if #waxLines > 0 then
				table.sort(waxLines)
				table.insert(sections, "Waxes:\n" .. table.concat(waxLines, "\n"))
			end

			if #rareLines > 0 then
				table.sort(rareLines)
				table.insert(sections, "Rares:\n" .. table.concat(rareLines, "\n"))
			end

			if #otherLines > 0 then
				table.sort(otherLines)
				table.insert(sections, "Others:\n" .. table.concat(otherLines, "\n"))
			end

			if #sections > 0 then
				return table.concat(sections, "\n\n")
			end
		end
	end

	reportStatus = function(laststatus, lastfield)
		if logger.setHudMode and laststatus then
			local modeLabel = laststatus == 1 and "Farming" or laststatus == 2 and "Converting at Hive" or laststatus == 3 and "Doing Task / Toy" or ""
			logger.setHudMode(modeLabel)
		end
		if not (not cfg.webhook.graph and not cfg.webhook.dashboard or not discord.hourstart) then
			if not (not laststatus or discord.laststatus == laststatus) then
				local hourstart = discord.hourstart
				discord.graph.status_changes[tostring(os.time() - hourstart)] = laststatus
				discord.laststatus = laststatus
			end

			if not (not lastfield or discord.lastfield == lastfield) then
				local hourstart = discord.hourstart
				discord.graph.field[tostring(os.time() - hourstart)] = lastfield
				discord.lastfield = lastfield
			end
		end
	end

	local function findEggTile(eggGui, eggImage)
		for _, child in ipairs(eggGui.EggsBox.EggsFrame:GetChildren()) do
			if child.Name ~= "GuiTile" then
				continue
			end
			local objCard = child.StageGrow.StagePop.StageFlip.ObjCard
			if objCard.ObjContent.ObjImage.Image ~= eggImage then
				continue
			end

			if objCard.ObjContent.ObjImage.ImageTransparency ~= 0 then
				continue
			end
			return objCard.ObjButton
		end
	end

	do
		local function stickerPrinter(name)
			if not getTimer(name) then
				local printerTime = gameApi:Cache({ "SystemTimes", "StickerPrinter" })
				if not (not printerTime or not (workspace:GetServerTimeNow() - printerTime <= 3600)) then
					setTimer(name, os.time() + (3600 - (workspace:GetServerTimeNow() - printerTime)))
					return
				end
			end

			local selectedCount = 0
			local eggType = nil

			if cfg.toys.printereggs then
				for k in pairs(cfg.toys.printereggs) do
					selectedCount += 1
				end
			end

			if selectedCount == 0 then
				controls["Auto Sticker Printer"].Set(false)
				ui.Notify("Auto Sticker Printer", "No egg types selected")
				return
			end

			local inventoryItems = inventory:Fetch()

			for k in pairs(cfg.toys.printereggs) do
				if inventoryItems[k] then
					eggType = k
					break
				end
			end

			if not eggType then
				setTimer(name, os.time() + 300)
				return
			end
			reportStatus(3)
			logger.log("Doing Sticker Printer (" .. eggType .. ")")
			goTo(workspace.Toys[name].Platform.Position, name)
			gameApi:Event("StickerPrinterActivate", eggType)
			task.wait(0.5)
			setTimer(name, os.time() + 3608)
			task.wait(8)
			input:closeEggMenu()
		end

		useToyTimed = function(label)
			local ok = not toyUse.time[label]

			if not ok then
				local lastUse = toyUse.time[label]
				ok = not (os.clock() - lastUse < 300)
			end

			if ok then
				if cfg.toys.stackmethod ~= "Tickets" or inventory:Has({ Ticket = 25 }) then
					if cfg.toys.stackmethod ~= "Stickers" then
						reportStatus(3)
						logger.log("Doing Sticker Stacker")
						goTo(workspace.Toys[label].Platform.Position, label)
						toyUse.time[label] = os.clock()
						gameApi:Event("StickerStackActivate", "Tickets")
					else
						local selectedCount = 0

						if cfg.toys.stackselect then
							for k in pairs(cfg.toys.stackselect) do
								selectedCount += 1
							end
						end

						if selectedCount == 0 then
							controls["Auto Sticker Stacker"].Set(false)
							ui.Notify("Auto Sticker Stacker", "No stickers selected")
							return
						end

						local stickerFile = nil
						local stickerName = nil
						local donatableFiles = secureCall(gameApi.StickerStack.GetDonatableStickerFiles, gameApi:Cache())
						if not donatableFiles then
							toyUse.time[label] = os.clock()
							return
						end

						for _, file in ipairs(donatableFiles) do
							local typeName = secureCall(file.GetTypeName, file)

							if typeName then
								if not string.find(typeName, "Star Sign") then
									if not string.find(typeName, "Cub Skin") then
										if cfg.toys.stackselect[typeName] then
											stickerName = typeName
											stickerFile = file
											break
										end
									end
								end
							end
						end

						if not stickerFile then
							toyUse.time[label] = os.clock()
							return
						end
						reportStatus(3)
						logger.log("Doing Sticker Stacker (" .. stickerName .. ")")
						goTo(workspace.Toys[label].Platform.Position, label)
						toyUse.time[label] = os.clock()
						gameApi:Event("StickerStackActivate", stickerFile)
					end

					return
				end
			end
		end

		local function discardStickers()
			local selectedCount = 0

			if cfg.toys.discardselect then
				for k in pairs(cfg.toys.discardselect) do
					selectedCount += 1
				end
			end

			if selectedCount == 0 then
				controls["Auto Delete Stickers"].Set(false)
				ui.Notify("Auto Delete Stickers", "No stickers selected")
				return
			end

			inventory.time.discardstickers = os.clock()
			local Stickers = gameApi:Cache("Stickers")

			for _, source in ipairs({"Book", "Inbox"}) do
				for _, sticker in ipairs(Stickers[source] or {}) do
					local name = secureCall(sticker.GetTypeName, sticker)
					if not name or not cfg.toys.discardselect[name] then continue end
					if name:find("Star Sign", 1, true) or name:find("Cub Skin", 1, true) then continue end
					logger.log("Discarding", name)
					gameApi:Event("StickerDiscard", sticker)
					task.wait(0.25)
				end
			end
		end

		farmState = {}

		connections:Add("died", getHumanoid().Died:Connect(function()
			farmState.field = nil
		end))

		connections:Add("char", localPlayer.CharacterAdded:Connect(function()
			-- Leftovers from the previous character
			if state.tweennoclip then
				state.tweennoclip:Disconnect()
				state.tweennoclip = nil
			end

			if state.gyro then
				pcall(function()
					state.gyro:Destroy()
				end)
				state.gyro = nil
			end

			connections:Cancel("chardied")
			connections:Add("chardied", getHumanoid().Died:Connect(function()
				farmState.field = nil
			end))
		end))

		farmState.Place = function(farm, positions, sprinklerName)
			if sprinklerName then
				for k in pairs(tracked.sprinklers) do
					if not (k.Name ~= sprinklerName or not k:FindFirstChild("Base") or getFieldAt(k.Base.Position) ~= currentField) then
						break
					end
				end
			end

			for i, spot in ipairs(positions) do
				if getFieldAt(getRootPart().Position) ~= currentField then
					farm.field = nil
					return
				end
				local ok = nil

				for i2 = 1, 4 do
					ok = ok or pcall(walkTo, spot, true)
				end

				if not ok then
					error("return", 0)
				end

				if i > 1 then
					task.wait(0.1)
					disableJumpRequests()
					task.wait(0.2)
				else
					task.wait(0.1)
				end

				gameApi:Event("PlayerActivesCommand", { Name = "Sprinkler Builder" })

				if #positions > 1 and i < #positions then
					task.wait(0.8)
				end
			end
		end

		farmState.Handle = function(farm)
			local EquippedSprinkler = gameApi:Cache("EquippedSprinkler")

			if EquippedSprinkler == "The Supreme Saturator" or EquippedSprinkler == "Basic Sprinkler" then
				farm:Place({
					cfg.autofarm.sprinklerpos == "Top" and position + Vector3.new(0, 0, -vector.Z / 4) or cfg.autofarm.sprinklerpos == "Bottom" and position + Vector3.new(0, 0, vector.Z / 4) or position,
				}, EquippedSprinkler)
			elseif EquippedSprinkler == "Silver Soakers" then
				local place = farm.Place
				local spots = {}
				local spotA = position + Vector3.new(-12, 0, -12)
				local spotB = position + Vector3.new(12, 0, 12)
				spots[1] = spotA
				spots[2] = spotB
				place(farm, spots, EquippedSprinkler)
			elseif EquippedSprinkler ~= "Golden Gushers" then
				if EquippedSprinkler == "Diamond Drenchers" then
					local place = farm.Place
					local spots = {}
					local spotA = position + Vector3.new(-16, 0, 0)
					local spotB = position + Vector3.new(16, 0, 0)
					local spotC = position + Vector3.new(0, 0, 16)
					local spotD = position + Vector3.new(0, 0, -16)
					spots[1] = spotA
					spots[2] = spotB
					spots[3] = spotC
					spots[4] = spotD
					place(farm, spots, EquippedSprinkler)
				end
			else
				local place = farm.Place
				local spots = {}
				local spotA = position + Vector3.new(12, 0, -12)
				local spotB = position + Vector3.new(-16, 0, -12)
				local spotC = position + Vector3.new(0, 0, 12)
				spots[1] = spotA
				spots[2] = spotB
				spots[3] = spotC
				place(farm, spots, EquippedSprinkler)
			end

			farm.field = currentFieldName
		end

		questTasks.check = function(quest, queryPosition)
			if not quest.items then
				return true
			end

			for _, item in ipairs(quest.items) do
				local radius = quest.itemtype == "marks" and math.max(4, item.Size.X / 2 - 2) or 10
				if not (math.abs(queryPosition.X - item.Position.X) < radius) then
					continue
				end

				if not (math.abs(queryPosition.Z - item.Position.Z) < radius) then
					continue
				end
				return true
			end
		end

		questTasks.task = function(quest, enable)
			if not enable or threads:Get("overlap") then
				if not enable and not cfg.autofarm.farmballoons2 and not cfg.autofarm.farmmarks then
					threads:Cancel("overlap")
				end
			else
				threads:Add("overlap", function()
					while task.wait(1) do
						local items = {}

						if cfg.autofarm.farmballoons2 then
							for k in pairs(tracked.balloons) do
								local BalloonBody = k:FindFirstChild("BalloonBody")
								local PlayerName = k:FindFirstChild("PlayerName")

								if BalloonBody then
									if PlayerName then
										if PlayerName.Value == localPlayer.Name then
											if getFieldAt(BalloonBody.Position) == currentField then
												local group = {}

												for k2 in pairs(tracked.balloons) do
													local BalloonBody2 = k2:FindFirstChild("BalloonBody")
													local PlayerName2 = k2:FindFirstChild("PlayerName")

													if not (not BalloonBody2 or not PlayerName2 or PlayerName2.Value ~= localPlayer.Name or getFieldAt(BalloonBody2.Position) ~= currentField) then
														if (BalloonBody.Position - BalloonBody2.Position).magnitude < 10 then
															table.insert(group, BalloonBody2)
														end
													end
												end

												if not (#items < #group) then
													if #group == #items then
														local nearestNew = nil
														local nearestOverlap = nil

														for _, candidate in ipairs(group) do
															local BalloonBody2 = candidate:FindFirstChild("BalloonBody")
															local PlayerName2 = candidate:FindFirstChild("PlayerName")

															if not (not BalloonBody2 or not PlayerName2 or PlayerName2.Value ~= localPlayer.Name) then
																local distance = distanceTo(BalloonBody2.Position, true)

																if not nearestNew or distance < nearestNew.d then
																	nearestNew = { d = distance, v = BalloonBody2 }
																end
															end
														end

														for _, item in ipairs(items) do
															local BalloonBody2 = item:FindFirstChild("BalloonBody")
															local PlayerName2 = item:FindFirstChild("PlayerName")

															if not (not BalloonBody2 or not PlayerName2 or PlayerName2.Value ~= localPlayer.Name) then
																local distance = distanceTo(BalloonBody2.Position, true)

																if nearestOverlap then
																	if not (distance < nearestOverlap.d) then
																		continue
																	end
																end

																nearestOverlap = { d = distance, v = BalloonBody2 }
															end
														end

														if nearestNew then
															if nearestOverlap then
																if nearestNew.d < nearestOverlap.d then
																	items = group
																end
															end
														end
													end
												else
													items = group
												end
											end
										end
									end
								end
							end
						end

						if #items > 0 then
							quest.items = items
							quest.itemtype = "balloons"
						elseif not cfg.autofarm.farmmarks then
							quest.items = nil
						else
							local now = os.clock()
							local activeMarks = {}
							local staleKeys = {}

							for k, mark in pairs(tracked.marks) do
								local entry = type(mark) == "table" and mark or k
								local alive = entry ~= nil and ((typeof(entry) == "Instance" and entry.Parent ~= nil) or (type(entry) == "table" and (not entry.Expires or now < entry.Expires)))
								if not alive then
									table.insert(staleKeys, k)
								elseif entry.Position and entry.Size and getFieldAt(entry.Position) == currentField then
									table.insert(activeMarks, entry)
								end
							end

							for _, staleKey in ipairs(staleKeys) do
								tracked.marks[staleKey] = nil
								tracked.precisemark[staleKey] = nil
							end

							for _, m1 in ipairs(activeMarks) do
								local group = {}

								for _, m2 in ipairs(activeMarks) do
									if (m1.Position - m2.Position).magnitude < m1.Size.X / 2 + m2.Size.X / 2 then
										table.insert(group, m2)
									end
								end

								if #items < #group then
									items = group
								elseif #group == #items and #group > 0 then
									local nearestNew = nil
									local nearestOverlap = nil

									for _, candidate in ipairs(group) do
										local distance = distanceTo(candidate.Position, true)

										if not nearestNew or distance < nearestNew.d then
											nearestNew = { d = distance, v = candidate }
										end
									end

									for _, item in ipairs(items) do
										local distance = distanceTo(item.Position, true)

										if not nearestOverlap or distance < nearestOverlap.d then
											nearestOverlap = { d = distance, v = item }
										end
									end

									if nearestNew and nearestOverlap and nearestNew.d < nearestOverlap.d then
										items = group
									end
								end
							end

							if #items > 0 then
								quest.items = items
								quest.itemtype = "marks"
							else
								quest.items = nil
							end
						end
					end
				end)
			end
		end

		nextMoveTime = nil
		local touchedMarks = {}

		tokenPriority = {
			autofarm = {
				["2319083910"] = true,
				["1674871631"] = true,
				["5877939956"] = true,
				["2000457501"] = true,
				["1104415222"] = true,
				["1472425802"] = true,
				["1472580249"] = true,
				["1472532912"] = true,
				["2032949183"] = true,
				["1472491940"] = true,
				["1489734171"] = true,
				["1837410537"] = true,
				["2652364563"] = true,
				["2652424740"] = true,
				["6077288982"] = true,
			},
			duped = { ["2000457501"] = true, ["1104415222"] = true, ["6077288982"] = true },
			lobs = { ["__ITEM__"] = true, ["2000457501"] = true, ["1104415222"] = true, ["6077288982"] = true },
			lobPriority = { ["__ITEM__"] = true },
			lobKnown = {},
			quest = {},
			sprout = {
				["1471848094"] = true,
				["1471849394"] = true,
				["1471850677"] = true,
				["4520739302"] = true,
				["1987253833"] = true,
				["1987257040"] = true,
				["1987255318"] = true,
				["6134473023"] = true,
				["8277780065"] = true,
				["8277781666"] = true,
				["8277783113"] = true,
				["8310376128"] = true,
				["2319943273"] = true,
				["2495935291"] = true,
				["2495936060"] = true,
				["4483267595"] = true,
				["4483236276"] = true,
				["3030569073"] = true,
				["2028603146"] = true,
				["2545746569"] = true,
				["2529092020"] = true,
				["2504978518"] = true,
				["2584584968"] = true,
				["2542899798"] = true,
				["8054996680"] = true,
				["3027672238"] = true,
				["6299503651"] = true,
				["2306224708"] = true,
				["1674871631"] = true,
				["104576490572761"] = true,
				["109523888477729"] = true,
				["102919124614648"] = true,
				["131089799487446"] = true,
				["136537739343771"] = true,
			},
		}

		tokenSys.install()

		-- @include src/farming/on_field.lua

		equipAccessory = function(label, skipRespawn)
			local isOwned = nil

			for _, ownedItem in ipairs(gameApi:Cache("Accessories")) do
				if ownedItem == label then
					isOwned = true
					break
				end
			end

			if not isOwned then
				controls["Auto Honey Mask"].Set(false)
				controls["Auto RBC Mask"].Set(false)

				if label == "Demon Mask" then
					controls["Auto Demon Mask"].Set(false)
				end

				logger.warn(label, "is not owned")
				return
			end

			reportStatus(3)
			logger.log("Getting", label)
			local succeeded = false

			for i = 1, 4 do
				succeeded = succeeded or pcall(function()
					if label == "Bubble Mask" then
						goTo(locations.BlueHQ, tool)
					elseif label == "Diamond Mask" then
						goTo(locations.DiamondMaskShop, label)
					elseif label == "Fire Mask" then
						goTo(locations.RedHQ, label)
					elseif label == "Demon Mask" then
						goTo(locations.LavaShop, label)
					elseif label ~= "Honey Mask" then
						if label == "Gummy Mask" then
							handlers["Glue Dispenser"](locations.GummyBearShop)
						end
					else
						goTo(locations.Ace, label)
					end
				end)
			end

			if not succeeded then
				task.wait(1)
				error("return", 0)
			end

			task.wait(0.25)
			gameApi:Event("ItemPackageEvent", "Equip", { Type = label, Category = "Accessory" })

			if not skipRespawn and label == "Gummy Mask" then
				getHumanoid().Health = 0
				localPlayer.CharacterAdded:Wait()
				task.wait(1)
			end
		end

		equipCollector = function(label, skipRespawn)
			local isOwned = nil

			for _, ownedItem in ipairs(gameApi:Cache("Collectors")) do
				if ownedItem == label then
					isOwned = true
					break
				end
			end

			if not isOwned then
				logger.warn(label, "is not owned")
				controls["Auto RBC Tool"].Set(false)
				return
			end

			reportStatus(3)
			logger.log("Getting", label)
			local succeeded = false

			for i = 1, 4 do
				succeeded = succeeded or pcall(function()
					if label == "Tide Popper" then
						goTo(locations.BlueHQ, label)
					elseif label == "Dark Scythe" then
						goTo(locations.RedHQ, label)
					elseif label ~= "Petal Wand" then
						if label == "Gummyballer" then
							handlers["Glue Dispenser"](locations.GummyBearShop)
						end
					else
						goTo(locations["Petal Shop"], label)
					end
				end)
			end

			if not succeeded then
				task.wait(1)
				error("return", 0)
			end

			task.wait(0.25)
			gameApi:Event("ItemPackageEvent", "Equip", { Type = label, Category = "Collector" })

			if not skipRespawn and label == "Gummyballer" then
				getHumanoid().Health = 0
				localPlayer.CharacterAdded:Wait()
				task.wait(1)
			end
		end

		getAggroMobs = function()
			local aggroPositions = {}

			for k in pairs(tracked.mobs) do
				local Target = k:FindFirstChild("Target")
				local name = k.Name
				if not Target or not Target.Value or Target.Value.Name ~= localPlayer.Name or not string.find(name, "Ladybug") and not string.find(name, "Rhino") and not string.find(name, "Spider") and not string.find(name, "Mantis") and not string.find(name, "Scorpion") and not string.find(name, "Werewolf") then
					continue
				end
				local now = os.clock()
				local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

				while not HumanoidRootPart and not (not k.Parent or not (os.clock() - now < 1)) do
					HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")
					RunService.Heartbeat:Wait()
				end

				if not HumanoidRootPart or not k.Parent then
					continue
				end
				local field = getFieldAt(HumanoidRootPart.Position)
				local now2, pineSide = os.clock()
				if not field or field ~= getFieldAt(getRootPart().Position) then
					continue
				end
				walkTo(position, true, 8)
				aggroPositions[k] = HumanoidRootPart.Position

				while not (not k.Parent or not (os.clock() - now2 < 30)) do
					if not RunService.Heartbeat:Wait() then
						break
					end

					if getFieldAt(getRootPart().Position) ~= field then
						return
					end

					if field.Name == "Pine Tree Forest" then
						if not pineSide or pineSide == "left" then
							walkTo(position - Vector3.new(0, 0, 15), true, 8)
							pineSide = "right"
						else
							walkTo(position + Vector3.new(0, 0, 15), true, 8)
							pineSide = "left"
						end
					end

					task.wait(0.5)
					disableJumpRequests()
					task.wait(1)
					aggroPositions[k] = HumanoidRootPart.Position
				end
			end

			for _, mobPosition in pairs(aggroPositions) do
				local stats = discord.stats
				stats["Total Bug Kills"] = stats["Total Bug Kills"] + 1
				farmFor({ ignoreprio = true, ignorefield = true, checkheight = true, loot2 = true, loot = true, origin = mobPosition, range = 34 }, 9)
			end
		end

		-- @include src/planters/planters.lua

		-- @include src/toys/toys.lua
	end

	-- @include src/farming/convert.lua

	-- @include src/events/world_events.lua

	-- @include src/combat/bosses.lua

	local v127, v128, v129

	do
		-- @include src/combat/mobs_loop.lua

		-- @include src/quests/auto_quest.lua
	end

	-- @include src/rbc/rbc.lua

	-- @include src/progression/progression.lua

	-- @include src/anomalies/runner.lua

	local function v134()
		if state.beesmas and cfg.beesmas.roboparty then
			doRoboParty()
		end

		if state.beesmas26 and state.beesmas26.tryActivateRune then
			state.beesmas26.tryActivateRune()
		end

		if state.beesmas26 and state.beesmas26.runAnomaly then
			state.beesmas26.runAnomaly()
		end

		if cfg.autofarm.farmmeteorshowers then
			local object, v136 = findMeteor(true)
			local now = os.clock()

			while not (not object or not (os.clock() - now < 180)) do
				if not RunService.Heartbeat:Wait() then
					break
				end
				logger.log("Meteor Shower: Found in", v136.Name)
				local now2 = os.clock()
				reportStatus(1, v136.Name)
				setField(v136.Name)
				goToField()

				while os.clock() - now2 < 10 do
					if not RunService.Heartbeat:Wait() then
						break
					end

					if cfg.combat.avoidmobs then
						getAggroMobs()
					end

					if object then
						now2 = os.clock()

						if distanceTo(object.Position, true) > 5 then
							collectObject(object, "meteors", 5, true)
						end
					end

					for i = 1, 2 do
						farmStep({ loot = true })
					end

					object = findMeteor()
				end

				object, v136 = findMeteor(true)
			end
		end

		if not (not cfg.toys.enabled or not cfg.boosters.enabled2 or not cfg.boosters.allowed) then
			pickBoostedField(nil, true)
		end

		if state.beesmas26 and state.beesmas26.runAnomaly then
			state.beesmas26.runAnomaly()
		end

		if cfg.puffshrooms.enabled then
			farmPuffshroom()
		end

		local autofarm = cfg.autofarm
		local toys = cfg.toys

		if toys.enabled and remoteData.queue.manual then
			local q=remoteData.queue
			if os.clock()>=(q.checkAt or 0) then
				q.checkAt=os.clock()+3
				remoteData:RunQueue(nil,state.bees>=15 and state.isGateUnlocked and state.isGateUnlocked("Badge Build Gate"))
			end
		end

		if toys.prog and not toys.enabled and controls["Next Item"] then
			controls["Next Item"].Text = "Next item: ? (turn on the Toys switch)"
		end

		if (not autofarm.autopopstar or not buffs["Pop Star Aura"] and not buffs["Tidal Surge"]) and (not autofarm.autoscorchingstar or not buffs["Scorching Star Aura"]) and (not autofarm.autogummystar or not buffs["Gummy Star Aura"]) then
			if not (not autofarm.farmfireflies or not (Lighting.ClockTime >= 19 or not not (Lighting.ClockTime <= 5))) then
				nightMemoryMatch()
			end

			if cfg.sprouts.enabled then
				farmSprouts()
			end

			local interrupt = toys.interrupt or state.conversions >= toys.conversions
			local intwhitelist = toys.intwhitelist

			if not interrupt and not intwhitelist then
				if toys.enabled then
					if toys.prog then
						remoteData:Handle()
					end

					if toys.wealthclock then
						toyUse:Do("Wealth Clock")
					end
				end
			else
				if not (not interrupt and not intwhitelist.Combat) then
					v128()
				end

				if not (not toys.enabled or not toys.prog) then
					remoteData:Handle()
				end

				if not (not cfg.planters.enabled or not interrupt and not intwhitelist.Planters) then
					planterRewards()
				end

				if not (not toys.enabled or not interrupt and not intwhitelist.Toys) then
					useDispensers()
				end

				if interrupt then
					state.conversions = 0
				end
			end
		end

		if state.beesmas26 and state.beesmas26.runAnomaly then
			state.beesmas26.runAnomaly()
		end

		if not cfg.convert.convertHoney and not cfg.convert.convertHiveBalloon or not shouldConvert(true) then
			reportStatus(1)

			if not (not cfg.combat.snail or not (state.bees >= 15)) then
				killStumpSnail()
			end

			if not (not cfg.convert.autoHoneyMask and not cfg.combat.demonmask or not (cfg.vars.movement == "Tween" or cfg.convert.defaultMask ~= "Demon Mask")) then
				if not localPlayer.Character:FindFirstChild(cfg.convert.defaultMask) then
					equipAccessory(cfg.convert.defaultMask)
				end
			end

			local materialField=remoteData:GatherField()
			setField(materialField or autofarm.field1)
			local options = { blooms = autofarm.farmblooms }
			if not materialField then
			if not cfg.misc.follow or cfg.misc.follow == "None" then
				if cfg.misc.farmmultiplefields then
					local v136 = nil

					if not state.field1start then
						state.field1start = os.clock()
					end

					local field1start = state.field1start

					if os.clock() - field1start < autofarm.fieldinterval * 60 then
						setField(autofarm.field1)
						v136 = true
					end

					if not v136 and autofarm.field2 ~= "None" then
						if not state.field2start then
							state.field2start = os.clock()
						end

						local field2start = state.field2start

						if os.clock() - field2start < autofarm.fieldinterval * 60 then
							setField(autofarm.field2)
							v136 = true
						end
					end

					if not v136 and autofarm.field3 ~= "None" then
						if not state.field3start then
							state.field3start = os.clock()
						end

						local field3start = state.field3start

						if not (os.clock() - field3start < autofarm.fieldinterval * 60) then
							state.field1start = os.clock()
							state.field2start = nil
							state.field3start = nil
							setField(autofarm.field1)
						else
							setField(autofarm.field3)
						end
					end
				end

				if autofarm.farmbadges then
					local badge = state.badge

					if badge then
						local time = badge.time

						if os.clock() - time > 3 then
							local v136 = secureCall(gameApi.Badges.GetSetData, badge.name, gameApi:Cache())

							if not v136 or not (v136.PercentProgress < 1) then
								badge = nil
							elseif (v136.LastTier or 0) ~= badge.Tier then
								badge = nil
							else
								badge.time = os.clock()
							end
						end
					end

					if not badge then
						local v136 = nil
						local v137 = gameApi:Cache()

						for k in pairs(availableFields) do
							if not autofarm.badgebl or not autofarm.badgebl[k] then
								local v138 = string.gsub(string.gsub(string.gsub(k, " Field", ""), " Patch", ""), " Forest", "")
								local v139 = secureCall(gameApi.Badges.GetSetData, v138, v137)

								if not (not v139 or not (v139.PercentProgress < 1)) then
									local v140, lastTier

									if v136 then
										if autofarm.badgep == "Highest Level" then
											if v136.Tier < (v139.LastTier or 0) then
												v140 = {}
												lastTier = v139.LastTier or 0
												v140.Tier = lastTier
												v140.Current = v139.CurrentAmount
												v140.Goal = v139.GoalAmount
												v140.field = k
												v140.name = v138
												v136 = v140
												continue
											end
										end

										if autofarm.badgep == "Lowest Level" then
											if (v139.LastTier or 0) < v136.Tier then
												v140 = {}
												lastTier = v139.LastTier or 0
												v140.Tier = lastTier
												v140.Current = v139.CurrentAmount
												v140.Goal = v139.GoalAmount
												v140.field = k
												v140.name = v138
												v136 = v140
												continue
											end
										end

										if autofarm.badgep ~= "Lowest Pollen Needed" or not (v139.GoalAmount - v139.CurrentAmount < v136.Goal - v136.Current) then
											continue
										end
									end

									v140 = {}
									lastTier = v139.LastTier or 0
									v140.Tier = lastTier
									v140.Current = v139.CurrentAmount
									v140.Goal = v139.GoalAmount
									v140.field = k
									v140.name = v138
									v136 = v140
								end
							end
						end

						if not v136 then
							controls["Farm Badges"].Set(false)
							ui.Notify("Farm Badges", "No badges found")
						else
							logger.log("Farming badge in", v136.field)
							setField(v136.field)
							v136.time = os.clock()
							state.badge = v136
						end
					else
						setField(badge.field)
					end
				end

				if autofarm.badgesclaim then
					local ok = not toyUse.time.Badges

					if not ok then
						local badges = toyUse.time.Badges
						ok = not not (os.clock() - badges > 10)
					end

					if ok then
						toyUse.time.Badges = os.clock()
						local v136 = gameApi:Cache()
						local v137 = secureCall(gameApi.Badges.GetSets)

						if v137 then
							for k in pairs(v137) do
								local v138 = secureCall(gameApi.Badges.GetSetData, k, v136)

								if not (not v138 or not v138.NextTier or v138.PercentProgress ~= 1) then
									logger.log("Claiming", v138.TierName)
									gameApi:Event("BadgeEvent", "Collect", k)
									task.wait(0.5)
								end
							end
						end
					end
				end

				if not (not cfg.planters.enabled or cfg.planters.method ~= "Nectar" or not cfg.planters.nectar.farmfield) then

					for _, v139 in ipairs(tracked.planters) do
						setField(v139.field)
						break
					end
				end

				if not (not cfg.planters.enabled or cfg.planters.method ~= "Manual" or not cfg.planters.manual.farmfield) then
					local planter = findPlanter(cfg.planters.manual.planter1.planter)

					if planter then
						setField(planter.field)
					end
				end

				if cfg.autoquest.enabled then
					v129(options)
				end

				if state.beesmas and not (not cfg.beesmas.gummybeacon or not tracked.gummybeacon or not (not cfg.beesmas.gummybeacon3 or not cfg.beesmas.gummybeacon3[tracked.gummybeacon])) then
					setField(tracked.gummybeacon)
				end

				if not options.gooquest then
					if autofarm.autoguidingstar then
						local exitTo = nil
						local guidingKey = nil
						local v136, v137

						for k, v138 in pairs(tracked.guiding) do
							v136 = v138 ~= true
							v137 = not v136 and getFieldAt(k.Position)

							if (not v136 or not availableFields[k]) and not (not v136 and not (not v137 or not availableFields[v137.Name])) or (not v136 or k == "Coconut Field") and not (not v136 and v137.Name ~= "Coconut Field" or mobCooldown(monsterSpawners.CoconutCrab)) then
								tracked.guiding[k] = nil
							elseif not autofarm.guidingfieldblacklist then
								exitTo = 1
								guidingKey = k
								break
							elseif not autofarm.guidingfieldblacklist[v136 and k or v137.Name] then
								exitTo = 1
								guidingKey = k
								break
							else
								tracked.guiding[k] = nil
							end
						end

						if exitTo == 1 then
							setField(v136 and guidingKey or v137.Name)
						end
					end

					if not ((not toys.enabled or not cfg.boosters.enabled2 or not cfg.boosters.allowed) and not toys.farmwinds) then
						pickBoostedField()
					end
				end
			else
				local v136 = workspace:FindFirstChild(cfg.misc.follow)

				if v136 then
					local field = getFieldAt(v136.HumanoidRootPart.Position)

					if not (not field or not (field ~= state.followfield and not (not availableFields[field.Name] or not (not cfg.misc.followfieldblacklist or not cfg.misc.followfieldblacklist[field.Name])))) then
						state.followfield = field
					end
				end

				if state.followfield then
					setField(state.followfield.Name)
				end

				if cfg.autoquest.enabled then
					v129(options)
				end
			end

			if not (not autofarm.farmcombococonuts or not autofarm.combofield) then
				for k in pairs(tracked.combococonuts) do
					if (k.Name == true and k.Points or tonumber(string.match(k.GuiAttach.Gui.TextLabel.Text, "%d+")) or 0) > 0 then
						state.combococonut = os.clock()
						break
					end
				end

				local ok2 = not state.combococonut

				if not ok2 then
					local combococonut = state.combococonut
					ok2 = not (os.clock() - combococonut > 5)
				end

				if ok2 then
					if state.combococonut then
						if not state.combofield then
							local v136 = nil

							for k in pairs(availableFields) do
								if k ~= currentFieldName then
									local distance = distanceTo(workspace.FlowerZones[k].Position, true)

									if not v136 or distance < v136.d then
										v136 = { d = distance, v = k }
									end
								end
							end

							if v136 then
								state.combofield = v136.v
							end
						end

						if state.combofield then
							options.loot = true
							options.combo = true
							setField(state.combofield)
						end
					end
				else
					state.combofield = nil
				end
			end

			end -- normal field selection
			if currentFieldName == "Stump Field" then
				killStumpSnail(true)
			end

			reportStatus(1, currentFieldName)
			goToField()

			if currentFieldName ~= "Mountain Top Field" or not tracked.mondo then
				if cfg.combat.avoidmobs then
					getAggroMobs()
				end

				if cfg.combat.killAphid then
					for k in pairs(tracked.aphids) do
						local now = os.clock()
						local HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")

						while not HumanoidRootPart and not (not k.Parent or not (os.clock() - now < 1)) do
							HumanoidRootPart = k:FindFirstChild("HumanoidRootPart")
							RunService.Heartbeat:Wait()
						end

						if not (not HumanoidRootPart or not k.Parent) then
							local field = getFieldAt(HumanoidRootPart.Position)
							local now2 = os.clock()

							if field == currentField then
								while not (not k.Parent or not (os.clock() - now2 < 30)) do
									if not RunService.Heartbeat:Wait() then
										break
									end

									if getFieldAt(getRootPart().Position) ~= field then
										error("return", 0)
									end

									farmStep({ avoid = { [HumanoidRootPart.Position] = 20 }, loot = true })
								end

								farmFor({
									ignoreprio = true,
									ignorefield = true,
									checkheight = true,
									loot2 = true,
									loot = true,
									origin = HumanoidRootPart.Position,
									range = 34,
								}, 9)
							end
						end
					end
				end

				if not (not autofarm.autosprinkler or farmState.field == currentFieldName) then
					farmState:Handle()
				end

				logger.stingerRoute(cfg.toys.materials and cfg.toys.materials2 and cfg.toys.materials2.Stinger and cfg.toys.materials2.Stinger[1] and "Toys" or "Toys (Off)")
				if not (not cfg.toys.materials and not options.gooquest) then
					useItems({ Gumdrops = options.gooquest })
				end

				if cfg.face.shiftlock then
					input:handleShiftLock(true)
				end

				if not autofarm.patternenabled or not (not autofarm.patternblacklist or not autofarm.patternblacklist[currentFieldName]) then
					if not autofarm.farmposenabled then
						farmStep(options)
					else
						local farmposition = autofarm.farmposition
						local x = vector.X
						local z = vector.Z
						local v136 = x > z
						local origin = farmposition == "Left" and v136

						if origin then
							local z2 = position.Z
							origin = Vector3.new(position.X - x / 2, getRootPart().Position.Y, z2)
						end

						if not origin then
							origin = farmposition == "Left" and not v136

							if origin then
								local v137 = position.Z - z / 2
								origin = Vector3.new(position.X, getRootPart().Position.Y, v137)
							end
						end

						if not origin then
							origin = farmposition == "Right" and v136

							if origin then
								local z2 = position.Z
								origin = Vector3.new(position.X + x / 2, getRootPart().Position.Y, z2)
							end
						end

						if not origin then
							origin = farmposition == "Right" and not v136

							if origin then
								local v137 = position.Z + z / 2
								origin = Vector3.new(position.X, getRootPart().Position.Y, v137)
							end
						end

						if not origin then
							local z2 = position.Z
							origin = Vector3.new(position.X, getRootPart().Position.Y, z2)
						end

						options.origin = origin
						options.range = 40
						farmStep(options)
					end
				else
					walkPattern()
				end
			else
				local v136 = { [tracked.mondo.HumanoidRootPart.Position] = 40 }

				for k, v137 in pairs(tracked.avoid) do
					v136[k] = v137
				end

				farmStep({ avoid = v136, skipoverlap = true })
			end
		elseif shouldConvert() then
			convertHoney()
		end
	end

	-- @include src/ui/themes.lua

	-- =====================================================================
	-- @include src/automation/server_hop.lua

	autofarmLoop = function()
		while RunService.Heartbeat:Wait() do
			if setthreadidentity and getthreadidentity and getthreadidentity() < 8 then
				pcall(setthreadidentity, 8)
			end
			if not state.stop and not state.fasttween then
				if getHumanoid().Health == 0 then
					localPlayer.CharacterAdded:Wait()
					task.wait(1)
					state.stopface = nil
				else
					state.stopface = nil
					state.stopfasttween = nil
				end

				local n, O = pcall(function()
					if cfg.rbc.enabled then
						rbcAmuletCheck()
					end

					closePopups()
					v127()
					v134()
				end)

				if not n then
					if logger.clearNav then logger.clearNav() end
					logger.endAction("Travel / ")
					logger.endAction("Glide > ")
					logger.endAction("Cannon > ")
					logger.endAction("Air > ")
				end
				if not n and O ~= "return" and not string.find(O, "invalid key to 'next'", 1, true) then
					logger.observe("Autofarm / Error wait", 1)
					task.wait()
					logger.warn(O)
					task.wait(1)
				end
			end
		end
	end
end

function boot.onStop()
	-- A character may be missing during respawn. Do not wait for it during teardown.
	if state and state.tweennoclip then
		pcall(function() state.tweennoclip:Disconnect() end)
		state.tweennoclip = nil
	end
	local character = localPlayer.Character
	if _G.atlas == ScreenGui and character and character:FindFirstChild("Humanoid")
		and character:FindFirstChild("HumanoidRootPart") then
		pcall(stopMovement)
	end
	if tokenFilter and tokenFilter.list then
		for k in pairs(tokenFilter.list) do pcall(restorefunction, k) end
	end
	if state and state.platform then pcall(function() state.platform:Destroy() end) end

	monsterSpawners = nil
	inventory = nil
	gameApi = nil
	buffs = nil
	tracked = nil
	cfg = nil
	state = nil
	toyUse = nil
	pathNodes = nil
	pathLinks = nil
	cannonLinks = nil
	jumpLinks = nil
	handlers = nil
	ui = nil
	logger = nil
	mobileToggleButton = nil
end

connections:Add("robloxmenu", getService("GuiService").MenuOpened:Connect(function()
	ScreenGui.Enabled = false
end))

connections:Add("robloxmenu2", getService("GuiService").MenuClosed:Connect(function()
	ScreenGui.Enabled = true
end))

do
	local function onMacrowareAdded(descendant)
		if descendant.Name == "Macroware" then
			collectObject = nil
			ScreenGui:Destroy()
		end
	end

	local CoreGui = getService("CoreGui")
	connections:Add("scriptsCore", CoreGui.DescendantAdded:Connect(onMacrowareAdded))
	local guiParents = { CoreGui }

	if gethui then
		local hui = gethui()
		table.insert(guiParents, hui)
		connections:Add("scriptsHui", hui.ChildAdded:Connect(onMacrowareAdded))
	end

	for _, guiParent in ipairs(guiParents) do
		if guiParent:FindFirstChild("Macroware") then
			collectObject = nil
			ScreenGui:Destroy()
		end
	end
end

coroutine.running()

connections:Add("antiafk", localPlayer.Idled:Connect(function()
	VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
	task.wait(1)
	VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end))

threads:Add("antistuck", function()
	local position2 = nil

	while task.wait(60) do
		if not cfg.autofarm.enabled or not (not state.stop and not not (distanceTo(localPlayer.SpawnPos.Value.Position, true) > 9) and not getFieldAt(getRootPart().Position) and (not cfg.combat.killcrab or not not (distanceTo(Vector3.new(-258, 106, 483)) > 30)) and (not cfg.combat.killcommando or not not (distanceTo(Vector3.new(530, 68, 160)) > 50)) and (not cfg.toys.windshrine and not cfg.combat.donatevials and not cfg.autoquest.windshrine or not not (distanceTo(workspace.NPCs["Wind Shrine"].Platform.Position) > 15)) and (not cfg.toys.enabled or not gameGui.MinigameLayer.Visible) and (not cfg.combat.commandohelp or not not (distanceTo(Vector3.new(470, 49, 165)) > 15))) then
			position2 = nil
		elseif not position2 or not (distanceTo(position2) < 8) then
			position2 = getRootPart().Position
		else
			logger.warn("Character is stuck, resetting")
			getHumanoid().Health = 0
			position2 = nil

			if threads:Get("Autofarm") then
				threads:Cancel("Autofarm")
				stopMovement()

				if not state.stop and not (not cfg.autofarm.enabled or threads:Get("Autofarm")) then
					threads:Add("Autofarm", autofarmLoop)
				end
			end
		end
	end
end)

do
	local Home = controls.home.AddFolder("Home")
	local uptimeLabel = Home.AddLabel("Uptime: 00:00:00")
	local serverUptimeLabel = Home.AddLabel("Server Uptime: " .. formatTime(workspace.ServerTime.Value))
	Home.AddHorizontalAlignment()
	local sessionHoneyLabel = Home.AddLabel("Session Honey: 0?")
	local honeyPerHourLabel = Home.AddLabel("Honey per Hour: 0?")

	threads:Add("Stats", function()
		while task.wait(1) do
			local n = os.clock() - state.start
			local P = localPlayer.CoreStats.Honey.Value - state.honeyatstart
			local H = P / n * 3600
			uptimeLabel.Text = "Uptime: " .. formatTime(n)
			serverUptimeLabel.Text = "Server Uptime: " .. formatTime(workspace.ServerTime.Value)
			sessionHoneyLabel.Text = "Session Honey: " .. formatNumber(P)
			honeyPerHourLabel.Text = "Honey per Hour: " .. formatNumber(H)
		end
	end)

	controls["Stop Everything"] = Home.AddSwitch("Stop Everything", function(stop)
		if not stop or not threads:Get("Autofarm") then
			if not stop then
				for _, amuletName in ipairs({ "Moon Amulet", "Star Amulet", "Mutations", "Royal Jelly", "Gifted Basic", "Hive Leveler" }) do
					if not threads:Get("Auto " .. amuletName) then
						continue
					end
					ui.Notify("Warning", "Auto " .. amuletName .. " is still running")
					controls["Stop Everything"].Set(true)
					return
				end

				if not (not cfg.autofarm.enabled or threads:Get("Autofarm")) then
					threads:Add("Autofarm", autofarmLoop)
				end
			end
		else
			threads:Cancel("Autofarm")
			stopMovement()
		end

		state.stop = stop or nil
	end)

	Home.Toggle(true)
end

logger.log("Started")

if not isfolder("atlas") then
	makefolder("atlas")
end

writefile("atlas/default.json", HttpService:JSONEncode(cfg))

if isfile("atlas-" .. localPlayer.Name .. ".json") then
	local lastConfigName = readfile("atlas-" .. localPlayer.Name .. ".json")

	if isfile("atlas/" .. lastConfigName) then
		local ok, result = pcall(HttpService.JSONDecode, HttpService, readfile("atlas/" .. lastConfigName))

		if not ok then
			warn(result)
			ui.Notify("Config Error", "Failed to load config")
		else
			state.config = string.gsub(lastConfigName, ".json", "")
			mergeTable(cfg, result)
		end
	end
end

if not state.config then
	state.config = "Preset 1"

	if not isfile("atlas/Preset 1.json") then
		saveConfig()
	else
		local ok, result = pcall(HttpService.JSONDecode, HttpService, readfile("atlas/Preset 1.json"))

		if not ok then
			warn(result)
			ui.Notify("Config Error", "Failed to load config")
		else
			mergeTable(cfg, result)
		end
	end
end

if isfile("atlascache-" .. localPlayer.Name .. ".json") then
	local ok, result = pcall(HttpService.JSONDecode, HttpService, readfile("atlascache-" .. localPlayer.Name .. ".json"))

	if not ok then
		warn(result)
		ui.Notify("Timers Error", "Failed to load timers")
	else
		cache = result
		cache.WealthClock = nil
	end
end

if isfile("atlasplanters-" .. localPlayer.Name .. ".json") then
	local ok, timers = pcall(HttpService.JSONDecode, HttpService, readfile("atlasplanters-" .. localPlayer.Name .. ".json"))

	if not ok then
		warn(timers)
		ui.Notify("Timers Error", "Failed to load planter monthly timers")
	else
		planterInfo.timers = timers
	end
end

local setupAttempts = 0

while not (not (setupAttempts < 5) or not (not pcall(gameApi.SetupSecureCall) or not pcall(gameApi.Setup, gameApi))) do
	task.wait(0.1)
	setupAttempts += 1
end

if setupAttempts == 5 then
	local StarterGui = getService("StarterGui")
	return StarterGui:SetCore("SendNotification", { Title = "Warning", Text = "Your executor is not supported.", Duration = 10 })
end

do
	local playerStats = gameApi:Cache()
	local userId = playerStats.UserId
	local loadTime = playerStats.LoadTime
	if not userId or tonumber(tostring(userId)) ~= userId or not (not (userId <= 0) and not (not loadTime or tonumber(tostring(loadTime)) ~= loadTime or not (not (loadTime < 1.7e9) and not (loadTime > 2e9 or not (not isfunctionhooked(os.time) and not isfunctionhooked(os.date) and not isfunctionhooked(gameApi.ClientStatCache.Get)))))) then
		return
	end
	local userFlag = userIdFlags[userId]

	if userFlag == true then
		task.wait(60)

		local function decoyMain()
			local decoyKey = string.rep(" ", 8)

			local function bitCombine(operandLeft, operandRight)
				local placeValue = 1
				local combined = 0

				while operandLeft > 0 and operandRight > 0 do
					local leftBit = operandLeft % 2
					local rightBit = operandRight % 2

					if leftBit ~= rightBit then
						combined += placeValue
					end

					operandLeft = (operandLeft - leftBit) / 2
					operandRight = (operandRight - rightBit) / 2
					placeValue *= 2
				end

				if operandLeft < operandRight then
					operandLeft = operandRight
				end

				while operandLeft > 0 do
					local remainingBit = operandLeft % 2

					if remainingBit > 0 then
						combined += placeValue
					end

					operandLeft = (operandLeft - remainingBit) / 2
					placeValue *= 2
				end

				return combined
			end

			local function extractBits(sourceValue, lowBit, highBit)
				if highBit then
					local extracted = sourceValue / 2 ^ (lowBit - 1) % 2 ^ (highBit - 1 - (lowBit - 1) + 1)
					return extracted - extracted % 1
				end
				local bitMask = 2 ^ (lowBit - 1)
				return sourceValue % (bitMask + bitMask) >= bitMask and 1 or 0
			end

			local function readUint32()
				local byteA, byteB, byteC, byteD = string.byte(decoyKey, 1, 4)
				return bitCombine(byteD, 64) * 16777216 + bitCombine(byteC, 32) * 65536 + bitCombine(byteB, 16) * 256 + bitCombine(byteA, 8)
			end

			local function readDouble()
				local lowWord = readUint32()
				local highWord = readUint32()
				local implicitBit = 1
				local mantissa = extractBits(highWord, 1, 20) * 4294967296 + lowWord
				local exponent = extractBits(highWord, 21, 31)
				local sign = -1 ^ extractBits(highWord, 32)

				if exponent ~= 0 then
					if exponent == 2047 then
						return mantissa == 0 and sign * 1 / 0 or sign * 0 / 0
					end
				else
					if mantissa == 0 then
						return sign * 0
					end
					exponent = 1
					implicitBit = 0
				end

				return sign * 2 ^ (exponent - 1023) * (implicitBit + mantissa / 4503599627370496)
			end

			local function decoyLoop()
				local startIndex = 1
				local entryCount = readUint32()
				local decodedTable, v134, v135, v136, v137, v138, v139

				if not (1 <= 0) then
					if startIndex <= entryCount then
						while true do
							decodedTable = {}

							for i = 0, 255 do
								v134 = bitCombine
								decodedTable[bitCombine(readUint32(), readUint32())] = v134(readUint32(), readUint32())
								v135 = bitCombine
								decodedTable[bitCombine(readUint32(), readUint32())] = v135(readUint32(), readUint32())
							end

							for i = 1, readUint32() do
								for i2 = 0, 255 do
									v136 = readDouble() and readUint32()
									v137 = decodedTable[readDouble()] or bitCombine(readDouble(), readDouble())
									decodedTable[v136] = v137
									v138 = readUint32()
									v139 = readDouble() and readDouble()
									decodedTable[v138] = v139
									decodedTable[extractBits(readDouble(), readUint32())] = { readDouble(), readUint32() }
								end
							end
						end
					end
				elseif startIndex >= entryCount then
					while true do
						decodedTable = {}

						for i = 0, 255 do
							v134 = bitCombine
							decodedTable[bitCombine(readUint32(), readUint32())] = v134(readUint32(), readUint32())
							v135 = bitCombine
							decodedTable[bitCombine(readUint32(), readUint32())] = v135(readUint32(), readUint32())
						end

						for i = 1, readUint32() do
							for i2 = 0, 255 do
								v136 = readDouble() and readUint32()
								v137 = decodedTable[readDouble()] or bitCombine(readDouble(), readDouble())
								decodedTable[v136] = v137
								v138 = readUint32()
								v139 = readDouble() and readDouble()
								decodedTable[v138] = v139
								decodedTable[extractBits(readDouble(), readUint32())] = { readDouble(), readUint32() }
							end
						end
					end
				end

				return bitCombine(readDouble(), readUint32())
			end

			while decoyLoop() do
				decoyLoop()
			end
		end

		decoyMain()
		toyUse = nil
		inventory = nil
		ui = nil
		mobileToggleButton = nil
		currentField = nil
		position = nil
		currentFieldName = nil
		vector = nil
		tracked = nil
		pathNodes = nil
		pathLinks = nil
		cannonLinks = nil
		jumpLinks = nil
		handlers = nil
		buffs = nil
		handleAmuletPopup = nil
		nextMoveTime = nil
		collectObject = nil
		cfg = nil
		cache = nil
		state = nil
		threadCount = nil
		secureCall = nil
		remoteData = nil
		questData = nil
		logger = nil
		monsterSpawners = nil
		gameApi = nil
		toyUse = nil
		LPH_CRASH()
	end

	if not (userFlag == false or not localPlayer.UserId or not (not (localPlayer.UserId <= 0) and userId == localPlayer.UserId)) then
		local userId2 = localPlayer.UserId

		if tonumber(tostring(localPlayer.UserId)) == userId2 then
			if not cache.Materials then
				cache.Materials = {}
			end

			-- Re-check Beesmas after game UI finishes loading; never wipe saved cfg.beesmas on disk if Toys streamed late.
			state.beesmas = workspace.Toys:FindFirstChild("Beesmas Tree") ~= nil
			if type(cfg.beesmas) ~= "table" then
				cfg.beesmas = {}
			end

			-- Keep re-execution available while waiting for a hive.
			releaseLoad()
			if state.serverHop and state.serverHop.anyEnabled() then
				-- Hopping: leave straight away (without claiming a hive) if this server has no target
				state.serverHop.precheck()
			end

			claimHive()

			if not cfg then
				return
			end
			updateAvailableFields()
			local patternFolder, faceFolder, Puffshrooms, followFolder, Badges

			do
				local farming = controls.farming
				local Farming = farming.AddFolder("Farming")
				local farmFolder = farming.AddFolder("Farm Settings")
				local convertFolder = farming.AddFolder("Convert Settings")
				local guidingStarFolder = farming.AddFolder("Guiding Star Settings")
				local sproutFolder = farming.AddFolder("Sprout Settings", true)
				patternFolder = farming.AddFolder("Natro Patterns")
				faceFolder = farming.AddFolder("Face Settings")
				Puffshrooms = farming.AddFolder("Puffshrooms", true)
				followFolder = farming.AddFolder("Follow Player", true)
				Badges = farming.AddFolder("Badges", true)

				controls.Field = Farming.AddDropdown("Field", availableFields, true, function(n, l)
					if l ~= n and threads:Get("Autofarm") then
						threads:Cancel("Autofarm")
						stopMovement()
						threads:Add("Autofarm", autofarmLoop)
					end
				end, "autofarm", "field1", { Field = true })

				local field2Dropdown = Farming.AddDropdown("Field 2", availableFields, true, function(n, l)
					if l ~= n and threads:Get("Autofarm") then
						threads:Cancel("Autofarm")
						stopMovement()
						threads:Add("Autofarm", autofarmLoop)
					end
				end, "autofarm", "field2", { Field = true, Start = "None" })

				field2Dropdown.SetVisible(false)
				controls["Field 2"] = field2Dropdown

				local field3Dropdown = Farming.AddDropdown("Field 3", availableFields, true, function(n, l)
					if l ~= n and threads:Get("Autofarm") then
						threads:Cancel("Autofarm")
						stopMovement()
						threads:Add("Autofarm", autofarmLoop)
					end
				end, "autofarm", "field3", { Field = true, Start = "None" })

				field3Dropdown.SetVisible(false)
				controls["Field 3"] = field3Dropdown
				local fieldIntervalSlider = Farming.AddSlider("Field Interval (minutes)", nil, 1, 60, "autofarm", "fieldinterval", { Left = true })
				controls["Field Interval"] = fieldIntervalSlider
				fieldIntervalSlider.SetVisible(false)

				Farming.AddSwitch("Autofarm", function(n)
					if n and not state.stop and not threads:Get("Autofarm") then
						threads:Add("Autofarm", autofarmLoop)
					elseif not n and threads:Get("Autofarm") then
						threads:Cancel("Autofarm")
						stopMovement()
					end
				end, "autofarm", "enabled")

				controls["Auto Sprinkler"] = Farming.AddSwitch("Auto Sprinkler", function(n)
					if n and not connections:Get("sprinklers") then
						connections:Add("sprinklers", workspace.Gadgets.ChildAdded:Connect(function(G)
							tracked.sprinklers[G] = true
						end))

						connections:Add("sprinklers2", workspace.Gadgets.ChildRemoved:Connect(function(G)
							tracked.sprinklers[G] = nil
						end))

						for G, G in ipairs(workspace.Gadgets:GetChildren()) do
							tracked.sprinklers[G] = true
						end
					elseif not n then
						connections:Cancel("sprinklers")
						connections:Cancel("sprinklers2")
					end
				end, "autofarm", "autosprinkler")

				Farming.AddSwitch("Auto Dig", function(n)
					if n and not threads:Get("autodig") then
						threads:Add("autodig", function()
							while RunService.Heartbeat:Wait() do
								if not state.stop and not state.stopdig then
									secureCall(gameApi.LocalCollect)
									task.wait(0.1)
								end
							end
						end)
					elseif not n then
						threads:Cancel("autodig")
					end
				end, "autofarm", "autodig")

				Farming.Toggle(true)
				controls.Farming = Farming
				farmFolder.AddSwitch("Auto Pop Star", nil, "autofarm", "autopopstar")

				farmFolder.AddSwitch("Auto Scorching Star", function(n)
					watchFlames(n)
				end, "autofarm", "autoscorchingstar")

				farmFolder.AddSlider("Maximum Scorching Score", nil, 0, 250, "autofarm", "scorchingscore", { Left = true })
				farmFolder.AddSwitch("Auto Line Up X-Flame", function(n)
					tokenSys.watchAbilities(n)
				end, "autofarm", "autoxflame")

				farmFolder.AddSlider("Minimum Scorching Tokens To Line Up", nil, 0, 29, "autofarm", "xflametokens", { Left = true })
				farmFolder.AddSwitch("Auto Gummy Star", nil, "autofarm", "autogummystar")

				farmFolder.AddSwitch("Farm Blooms", function(n)
					watchBlooms(n)
				end, "autofarm", "farmblooms")

				farmFolder.AddSwitch("Farm Petals", nil, "autofarm", "farmpetals")
				farmFolder.AddSwitch("Farm Bubbles", nil, "autofarm", "farmbubbles")
				farmFolder.AddSwitch("Farm Coconuts", nil, "autofarm", "farmcoconuts")
				farmFolder.AddSwitch("Farm Combo Coconuts", nil, "autofarm", "farmcombococonuts", { Tooltip = "Maximum Combo 0 = No Limit" })
				farmFolder.AddSlider("Maximum Combo Amount", nil, 0, 20, "autofarm", "comboamount", { Left = true })
				farmFolder.AddSwitch("Change Field During Combo (Alt)", nil, "autofarm", "combofield")

				farmFolder.AddSwitch("Farm Duped Tokens", function(n)
					watchDupedTokens(n)
				end, "autofarm", "farmdupedtokens")

				farmFolder.AddSwitch("Adaptive Smiley", nil, "autofarm", "smileyadaptive", { Tooltip = "Pick when the count is met or remaining time reaches travel time plus the emergency buffer.\nNo expiry data: Wait = 0 waits for the count only.\nWait > 0 sets a fallback timeout.\nTurn off for the original wait + count rule." })
				cfg.autofarm.smileybuffer=math.clamp(tonumber(cfg.autofarm.smileybuffer) or 2.5,1,5)
				farmFolder.AddSlider("Smiley Emergency Buffer (secs)", nil, 1, 5, "autofarm", "smileybuffer", { Left = true, Decimal = true })
				farmFolder.AddSlider("Smiley Token Wait Duration (secs)", nil, 0, 8, "autofarm", "smileytime", { Left = true })
				farmFolder.AddSlider("Smiley Min Duped Tokens (0 = Off)", function(n)
					watchDupedTokens((n or 0) > 0)
				end, 0, 25, "autofarm", "smileyminduped", { Left = true })

				if (cfg.autofarm.smileyminduped or 0) > 0 then
					watchDupedTokens(true)
				end

				farmFolder.AddSwitch("Farm Fires", function(n)
					watchFlames(n)
				end, "autofarm", "farmfires")

				farmFolder.AddSwitch("Farm Fireflies", function(n)
					watchNpcBees(n)
				end, "autofarm", "farmfireflies")

				farmFolder.AddSwitch("Farm Fuzz Bombs", nil, "autofarm", "farmfuzzbombs")

				farmFolder.AddSwitch("Farm Leaves", function(n)
					watchFlowers(n)
				end, "autofarm", "farmleaves")

				farmFolder.AddSwitch("Farm Marks", function(n)
					questTasks:task(n)
				end, "autofarm", "farmmarks")

				farmFolder.AddSwitch("Farm Meteor Showers", nil, "autofarm", "farmmeteorshowers")

				farmFolder.AddSwitch("Farm Precise", function(n)
					watchStations(n)
				end, "autofarm", "farmprecise")

				farmFolder.AddSwitch("Farm Precise Mark", function(n)
					watchStations(n)
				end, "autofarm", "farmprecisemark")

				farmFolder.AddSwitch("Track Precise", function(n)
					if n then
						local n, q = pcall(function()
							local P = require(ReplicatedStorage.LocalFX).ClientRun

							if not isfunctionhooked(P) then
								local u

								u = hookfunction(P, newcclosure(function(...)
									local O = { ... }
									local o, Z = O[1], O[2]
									if not o or not Z or not tracked or tokenFilter:LocalFX(o, Z) then
										return u(...)
									end
								end))

								tokenFilter.list[P] = true
								state.precise = true
							end
						end)

						if not n then
							ui.Notify("Track Precise", "Failed to hook function:\n" .. tostring(q))
						end
					end
				end, "autofarm", "trackprecise", {
					Hook = true,
					Tooltip = [[This will detect which targets are from
which bees and get all 3 targets if
2 were hit by mistake while getting mark]],
				})

				farmFolder.AddSlider("Minimum Time Left To Farm Precise (secs)", nil, 0, 60, "autofarm", "precisemin", { Left = true })

				farmFolder.AddSwitch("Farm Puppy Ball", function(n)
					if n and not connections:Get("puppyball") then
						connections:Add("puppyball", workspace.ChildAdded:Connect(function(H)
							if H.Name == "ReindeerBall" or H.Name == "TennisBall" then
								tracked.puppyball[H] = true
							end
						end))

						connections:Add("puppyball2", workspace.ChildRemoved:Connect(function(P)
							if P.Name == "ReindeerBall" or P.Name == "TennisBall" then
								tracked.puppyball[P] = nil
							end
						end))
					elseif not n then
						connections:Cancel("puppyball")
						connections:Cancel("puppyball2")
					end
				end, "autofarm", "farmpuppyball")

				farmFolder.AddSwitch("Farm Showers", nil, "autofarm", "farmshowers")
				farmFolder.AddSwitch("Farm Lobs", function(enabled)
					if enabled and tracked and tracked.lobs then
						local p = workspace:FindFirstChild("Particles")
						if p then
							for _, child in ipairs(p:GetChildren()) do
								if child.Name == "ShadowDisc" and child:IsA("BasePart") then
									tracked.lobs[child] = { start = os.clock(), kind = "disc" }
								end
							end
						end
					elseif not enabled and tracked and tracked.lobs then
						table.clear(tracked.lobs)
					end
				end, "autofarm", "farmlobs", {
					Tooltip = "Catches airborne Lobs/Globs using pure Walk.\nFilter which Lobs to catch via Allowed Lob Tokens;\nitems checked in Priority Tokens get high priority.",
				})
				farmFolder.AddSwitch("Farm Triangulate", nil, "autofarm", "farmtriangulate")

				farmFolder.AddSwitch("Farm Under Clouds", function(n)
					watchClouds(n)
				end, "autofarm", "farmclouds")

				farmFolder.AddSwitch("Farm Under Balloons", function(n)
					watchBalloons(n)
					questTasks:task(n)
				end, "autofarm", "farmballoons2")

				farmFolder.AddSwitch("Ignore Honey Tokens", nil, "autofarm", "ignorehoneytokens")
				farmFolder.AddSwitch("Farm Near Position", nil, "autofarm", "farmposenabled")
				farmFolder.AddDropdown("Field Position", { "Left", "Right", "Center" }, nil, nil, "autofarm", "farmposition")

				local buffIconIds = {
					["Blue Boost"] = "1442863423",
					["Red Boost"] = "1442859163",
					Haste = "65867881",
					Focus = "1629649299",
					["Baby Love"] = "1472256444",
					Melody = "253828517",
					["Inflate Balloon"] = "8083436978",
					["Surprise Party"] = "8083943936",
					["Fuzz Bombs"] = "4889322534",
					["Pollen Haze"] = "4889470194",
					["Target Practice"] = "8173559749",
					Inferno = "4519549299",
					["Flame Fuel"] = "4528208186",
					["Summon Frog"] = "4528414666",
					Triangulate = "4519523935",
					["Pollen Mark"] = "2499540966",
					["Honey Mark"] = "2499514197",
					["Mark Surge"] = "4528379338",
					["Festive Gift"] = "1874564120",
					Tornado = "3582519526",
				}

				local treatIconIds = {
					Snowflake = "6087969886",
					["Gingerbread Bear"] = "6077173317",
					["Sunflower Seed"] = "1952682401",
					Strawberry = "1952679735",
					Pineapple = "1952681305",
					Blueberry = "1952680613",
					Coconut = "1952681863",
					Neonberry = "6087992633",
					Bitterberry = "6087985073",
					Honey = "1952683491",
					["Rune Shards"] = "104576490572761",
					["Slot Swapper"] = "109523888477729",
					["Bloom Shaker"] = "102919124614648",
					["Nectar Shower Vial"] = "131089799487446",
					["Choose-A-Mythic Egg"] = "136537739343771",
				}

				local keepInSprout = {
					Neonberry = true,
					Bitterberry = true,
					["Rune Shards"] = true,
					["Slot Swapper"] = true,
					["Bloom Shaker"] = true,
					["Nectar Shower Vial"] = true,
					["Choose-A-Mythic Egg"] = true,
				}

				local combinedIconIds = {
					["Item Lobs"] = "__ITEM__",
				}

				for k, iconId in pairs(buffIconIds) do
					combinedIconIds[k] = iconId
				end

				for k, iconId in pairs(treatIconIds) do
					combinedIconIds[k] = iconId
				end

				local extraLobIconIds = {
					["Item Lobs"] = "__ITEM__",
					["Other / Unlisted Lobs"] = "__OTHER__",
					["Token Link"] = "1629547638",
					Inspire = "2000457501",
					["Bear Morph"] = "1472425802",
					["Red Extract"] = "2495935291",
					["Blue Extract"] = "2495936060",
					Oil = "2545746569",
					Enzymes = "2584584968",
					Glue = "2504978518",
					Glitter = "2542899798",
					Stinger = "2314214749",
				}

				local lobIconIds = {}
				for k, iconId in pairs(buffIconIds) do
					lobIconIds[k] = iconId
					tokenPriority.lobKnown[iconId] = true
				end
				for k, iconId in pairs(treatIconIds) do
					lobIconIds[k] = iconId
					tokenPriority.lobKnown[iconId] = true
				end
				for k, iconId in pairs(extraLobIconIds) do
					lobIconIds[k] = iconId
					if iconId ~= "__ITEM__" and iconId ~= "__OTHER__" then
						tokenPriority.lobKnown[iconId] = true
					end
				end

				farmFolder.AddDropdown("Priority Tokens", combinedIconIds, true, function(n)
					tokenPriority.lobPriority["__ITEM__"] = n["Item Lobs"] and true or nil
					for G, u in pairs(buffIconIds) do
						tokenPriority.autofarm[u] = n[G] and true or nil
					end

					for P, G in pairs(treatIconIds) do
						if keepInSprout[P] then
							tokenPriority.autofarm[G] = n[P] and true or nil
						elseif n[P] then
							tokenPriority.autofarm[G] = true
							tokenPriority.sprout[G] = true
						else
							tokenPriority.autofarm[G] = nil
							tokenPriority.sprout[G] = nil
						end
					end
				end, "autofarm", "prioritytokens", { Multiple = true })

				farmFolder.AddDropdown("Allowed Duped Tokens", buffIconIds, true, function(n)
					for H, G in pairs(buffIconIds) do
						tokenPriority.duped[G] = n[H] and true or nil
					end
				end, "autofarm", "dupedtokens", { Multiple = true })

				farmFolder.AddDropdown("Allowed Lob Tokens", lobIconIds, true, function(n)
					for label, iconId in pairs(lobIconIds) do
						tokenPriority.lobs[iconId] = n[label] and true or nil
					end
				end, "autofarm", "lobtokens", { Multiple = true })

				convertFolder.AddSwitch("Convert Honey", nil, "convert", "convertHoney")
				convertFolder.AddSlider("Convert Honey At", nil, 1, 100, "convert", "convertHoneyAt")
				convertFolder.AddSwitch("Convert Hive Balloon", nil, "convert", "convertHiveBalloon")
				convertFolder.AddSlider("Convert Balloon At (blessing minutes)", nil, 5, 55, "convert", "convertHiveBalloonAt")
				convertFolder.AddSwitch("Wait Before Converting", nil, "convert", "waitBeforeConverting")
				convertFolder.AddSlider("Time To Wait (seconds)", nil, 1, 60, "convert", "timeToWait")

				convertFolder.AddSwitch("Stand In Precise Crosshair", function(n)
					watchStations(n)
				end, "convert", "standInPrecise")

				convertFolder.AddSlider("Stand In Precise Crosshair At", nil, 1, 100, "convert", "standInPreciseAt")
				controls["Coconut Convert"] = convertFolder.AddSwitch("Use Coconut To Convert", nil, "convert", "coconut")
				convertFolder.AddSlider("Use Coconut At Percentage", nil, 1, 100, "convert", "coconutAt")

				if state.beesmas then
					convertFolder.AddSwitch("Use Snowflake To Convert", nil, "beesmas", "snowflake")
					convertFolder.AddSlider("Use Snowflake At Percentage", nil, 1, 100, "beesmas", "snowflakeAt")
				end

				convertFolder.AddSwitch("Instant Convert", nil, "convert", "instantToggle")
				local instantConvertTypes = { "Honey Wreath", "Micro Converter", "Ticket Converters", "Whirligig" }

				if not state.beesmas then
					if cfg.convert.instantType then
						cfg.convert.instantType["Honey Wreath"] = nil
					end

					table.remove(instantConvertTypes, 1)
				end

				controls["Instant Convert Type"] = convertFolder.AddDropdown("Instant Convert Type", instantConvertTypes, nil, nil, "convert", "instantType", { Multiple = true, Width = 250 })
				controls["Auto Honey Mask"] = convertFolder.AddSwitch("Auto Honey Mask For Balloon", nil, "convert", "autoHoneyMask")
				convertFolder.AddDropdown("Default Mask", { "Demon Mask", "Diamond Mask", "Gummy Mask", "Bubble Mask", "Fire Mask" }, nil, nil, "convert", "defaultMask", { Width = 250 })

				if state.beesmas then
					convertFolder.AddSwitch("Auto Honey Mask For Honey Wreath", nil, "beesmas", "honeymaskforwreath", { BeesmasUnlock = "Honey Wreath" })
				end

				convertFolder.AddSwitch("Collect Festive Blessing", nil, "convert", "festivegift")
				convertFolder.AddSwitch("Convert Only When In Field", nil, "convert", "convertField")
				convertFolder.AddSwitch("Convert Balloon When Bag Full", nil, "convert", "alwaysConvertBalloon")
				convertFolder.AddSwitch("Convert Balloon When Bag Full + 6x Bubble Bloat", nil, "convert", "convert6xBubbleBloat")

				if state.beesmas then
					convertFolder.AddSwitch("Maintain Cool Breeze When Converting", nil, "beesmas", "coolbreeze")
				end

				convertFolder.AddSwitch("Use Enzymes For Converting Balloon", nil, "convert", "useEnzymesBalloon")
				convertFolder.AddSwitch("Reset When Converting", nil, "convert", "resetWhenConverting")
				guidingStarFolder.AddSwitch("Auto Guiding Star", nil, "autofarm", "autoguidingstar")
				guidingStarFolder.AddDropdown("Allowed Fields", availableFields, true, nil, "autofarm", "guidingfieldblacklist", { Field = true, Multiple = true, Blacklist = true })

				controls["Farm Sprouts"] = sproutFolder.AddSwitch("Farm Sprouts", function(n)
					if n and not connections:Get("sprouts") then
						connections:Add("sprouts", workspace.Sprouts.ChildAdded:Connect(function(G)
							if G.Name == "Sprout" then
								tracked.sprouts[G] = true
							end
						end))

						connections:Add("sprouts2", workspace.Sprouts.ChildRemoved:Connect(function(G)
							if G.Name == "Sprout" then
								tracked.sprouts[G] = nil
							end
						end))

						for G, G in ipairs(workspace.Sprouts:GetChildren()) do
							if G.Name == "Sprout" then
								tracked.sprouts[G] = true
							end
						end
					elseif not n then
						connections:Cancel("sprouts")
						connections:Cancel("sprouts2")
					end
				end, "sprouts", "enabled")

				controls["Sprout Allowed Fields"] = sproutFolder.AddDropdown("Allowed Fields", availableFields, true, function()
					state.serverHop.refresh("Hop Sprout Allowed Fields")
				end, "sprouts", "fieldsblacklist", { Field = true, Multiple = true, Blacklist = true })
				controls["Sprout Rarity"] = sproutFolder.AddDropdown("Sprout Rarity", { "Basic", "Rare", "Moon", "Gummy", "Epic+" }, nil, function()
					state.serverHop.refresh("Hop Sprout Rarity")
				end, "sprouts", "rarity3", { Multiple = true, Blacklist = true })
				sproutFolder.AddSwitch("Auto Plant Sprouts", nil, "sprouts", "plant")
				controls["Sprout Collect Tokens"] = sproutFolder.AddSwitch("Collect Tokens", function(n)
					state.serverHop.mirror("Hop Sprout Collect Tokens", n)
				end, "sprouts", "collect")
				sproutFolder.AddSwitch("Plant During Day Only", nil, "sprouts", "plantday")
				sproutFolder.AddSwitch("Plant During Night Only", nil, "sprouts", "plantnight")

				sproutFolder.AddTextBox("Amount To Plant", function(n)
					local G = tonumber(n)

					if G and G > 0 then
						controls["Sprouts Left"].Text = "Amount Left: " .. G
						cfg.sprouts.amount = G
						cfg.sprouts.left = G
						saveConfig()
					else
						controls["Sprouts Left"].Text = "Amount Left: ?"
						cfg.sprouts.amount = false
						cfg.sprouts.left = 0
						saveConfig()
					end
				end, cfg.sprouts.amount, true)

				controls["Sprouts Left"] = sproutFolder.AddLabel("Amount Left: " .. (cfg.sprouts.amount and cfg.sprouts.left or "?"))
				sproutFolder.Toggle(true, true)
			end

			patternFolder.AddSwitch("Use Pattern", nil, "autofarm", "patternenabled")
			local Pattern = patternFolder.AddDropdown("Pattern", { "CornerXSnake", "Tideshift", "Diamond", "Square", "E_lol" }, nil, nil, "autofarm", "pattern")

			if cfg.misc.custompatterns then
				for k, custompattern in pairs(cfg.misc.custompatterns) do
					Pattern.Add(k)
					patterns[k] = custompattern
				end
			end

			patternFolder.AddDropdown("Pattern Start", { "Top Left", "Top Right", "Center", "Bottom Left", "Bottom Right" }, nil, nil, "autofarm", "patternstart")
			patternFolder.AddDropdown("Sprinkler Position", { "Top", "Center", "Bottom" }, nil, nil, "autofarm", "sprinklerpos")
			patternFolder.AddDropdown("Allowed Fields", availableFields, true, nil, "autofarm", "patternblacklist", { Field = true, Multiple = true, Blacklist = true })

			patternFolder.AddTextBox("Import Pattern", function(importedText)
				if importedText ~= "" then
					local ok, result = pcall(HttpService.JSONDecode, HttpService, importedText)

					if not ok then
						warn(result)
						ui.Notify("Custom Pattern", "Failed to import custom pattern")
						return
					end

					local patternName = result[1]
					if type(patternName) ~= "string" or type(result[2]) ~= "number" or type(result[3]) ~= "number" or type(result[4]) ~= "number" or type(result[5]) ~= "number" then
						ui.Notify("Custom Pattern", "Failed to import custom pattern")
						return
					end

					if not cfg.misc.custompatterns then
						cfg.misc.custompatterns = {}
					end

					if not patterns[patternName] then
						local patternData = {}

						for i, patternValue in ipairs(result) do
							if i > 1 then
								patternData[i - 1] = patternValue
							end
						end

						patterns[patternName] = patternData
						cfg.misc.custompatterns[patternName] = patternData
						Pattern.Add(patternName)
						ui.Notify("Custom Pattern", "Loaded custom pattern " .. patternName)
						saveConfig()
					else
						ui.Notify("Custom Pattern", "Pattern with name " .. patternName .. " already exists")
					end
				end
			end, nil, nil, { Clear = true, Size = 200 })

			patternFolder.AddTextBox("Delete Pattern", function(deleteName)
				if deleteName == "" or deleteName == "CornerXSnake" or deleteName == "Diamond" or deleteName == "Square" or deleteName == "E_lol" or deleteName == "Tideshift" or not patterns[deleteName] then
					ui.Notify("Custom Pattern", "Pattern not found")
				else
					cfg.misc.custompatterns[deleteName] = nil
					saveConfig()
					patterns[deleteName] = nil
					Pattern.Remove(deleteName)
					ui.Notify("Custom Pattern", "Deleted custom pattern " .. deleteName)
				end
			end, nil, nil, { Clear = true, Size = 200 })

			patternFolder.AddButton("Export Pattern", function()
				local pattern = cfg.autofarm.pattern
				local patternPoints = patterns[pattern]

				if patternPoints then
					local exportData = { pattern }

					for _, patternValue in ipairs(patternPoints) do
						table.insert(exportData, patternValue)
					end

					setclipboard(HttpService:JSONEncode(exportData))
					ui.Notify("Custom Pattern", "Copied custom pattern " .. pattern)
				end
			end, 100)

			faceFolder.AddSwitch("Face Balloons During Tidal Surge", function(n)
				watchBalloons(n)
				setFacing(n)
			end, "face", "balloons")

			faceFolder.AddSwitch("Face Golden Balloons During Tidal Surge", function(n)
				watchBalloons(n)
				setFacing(n)
			end, "face", "gballoons")

			faceFolder.AddSwitch("Face Bubbles", function(n)
				setFacing(n)
			end, "face", "bubbles")

			faceFolder.AddSwitch("Face Golden Bubbles", function(n)
				setFacing(n)
			end, "face", "gbubbles")

			faceFolder.AddSwitch("Face Blooms", function(n)
				setFacing(n)
				watchBlooms(n)
			end, "face", "blooms")

			faceFolder.AddSwitch("Face Center", function(n)
				setFacing(n)
			end, "face", "center")

			faceFolder.AddSwitch("Face Fires", function(n)
				watchFlames(n)
				setFacing(n)
			end, "face", "fires")

			faceFolder.AddSwitch("Refresh Flames", nil, "face", "refresh", { FaceFires = true })
			faceFolder.AddSwitch("Farm With Shift Lock", nil, "face", "shiftlock")
			faceFolder.AddDropdown("Face Method", { "Shift Lock", "BodyGyro" }, nil, nil, "face", "method")
			faceFolder.AddDropdown("Shift Lock Direction", { "North", "East", "South", "West" }, nil, nil, "face", "sldirection")

			Puffshrooms.AddSwitch("Farm Puffshrooms", function(n)
				if n and not connections:Get("puffshrooms") then
					connections:Add("puffshrooms", workspace.Happenings.Puffshrooms.ChildAdded:Connect(function(G)
						tracked.puffshrooms[G] = true
					end))

					connections:Add("puffshrooms2", workspace.Happenings.Puffshrooms.ChildRemoved:Connect(function(G)
						tracked.puffshrooms[G] = nil
					end))

					for G, G in ipairs(workspace.Happenings.Puffshrooms:GetChildren()) do
						tracked.puffshrooms[G] = true
					end
				elseif not n then
					connections:Cancel("puffshrooms")
					connections:Cancel("puffshrooms2")
				end
			end, "puffshrooms", "enabled")

			Puffshrooms.AddSwitch("High Level Priority", nil, "puffshrooms", "highlvlpriority")
			Puffshrooms.AddSwitch("Maintain 100x Blessing", nil, "puffshrooms", "maintain")
			Puffshrooms.AddSlider("Minimum Level", nil, 1, 30, "puffshrooms", "min", { Left = true })
			Puffshrooms.AddSlider("Maximum Level", nil, 1, 30, "puffshrooms", "max", { Left = true })
			Puffshrooms.AddSlider("Minimum Time (seconds)", nil, 1, 60, "puffshrooms", "mintime", { Left = true })
			Puffshrooms.AddDropdown("Minimum Rarity", { "Common", "Rare", "Epic" }, nil, nil, "puffshrooms", "rarity")
			Puffshrooms.AddDropdown("Allowed Fields", availableFields, true, nil, "puffshrooms", "blacklistedfields", { Field = true, Multiple = true, Blacklist = true })
			Puffshrooms.AddDropdown("Priority Fields", availableFields, true, nil, "puffshrooms", "priorityfields", { Field = true, Multiple = true })
			followFolder.AddLabel("This will not work if hide other players is enabled")
			followFolder.AddDropdown("Follow Player", "Players", nil, nil, "misc", "follow", { Start = "None" })
			followFolder.AddDropdown("Allowed Fields", availableFields, true, nil, "misc", "followfieldblacklist", { Field = true, Multiple = true, Blacklist = true })
			controls["Farm Badges"] = Badges.AddSwitch("Farm Badges", nil, "autofarm", "farmbadges")
			Badges.AddSwitch("Auto Claim Badges", nil, "autofarm", "badgesclaim")
			Badges.AddDropdown("Allowed Badges", availableFields, true, nil, "autofarm", "badgebl", { Field = true, Multiple = true, Blacklist = true })
			Badges.AddDropdown("Priority", { "Highest Level", "Lowest Level", "Lowest Pollen Needed" }, nil, nil, "autofarm", "badgep")

			do
				local combat = controls.combat
				local Combat = combat.AddFolder("Combat")
				local bossTimersFolder = combat.AddFolder("Boss Timers", true)
				local Bosses = combat.AddFolder("Bosses")
				local Monsters = combat.AddFolder("Monsters")
				local viciousFolder = combat.AddFolder("Vicious Bee")
				local windyFolder = combat.AddFolder("Windy Bee", true)
				local crabFolder = combat.AddFolder("Coconut Crab")
				local mondoFolder = combat.AddFolder("Mondo Chick")
				local antFolder = combat.AddFolder("Ant Challenge", true)
				local snailFolder = combat.AddFolder("Stump Snail", true)
				local commandoFolder = combat.AddFolder("Commando Chick", true)
				local combat2 = cfg.combat
				controls["Auto Demon Mask"] = Combat.AddSwitch("Auto Demon Mask", nil, "combat", "demonmask", { Tween = true, Tooltip = "Default mask is located in\nconvert settings" })

				Combat.AddDropdown("Demon Mask Whitelist", {
					"Ant Challenge",
					"Coconut Crab",
					"Commando Chick",
					"King Beetle",
					"Mondo Chick",
					"Robo Party",
					"Snowbear",
					"Stick Bug",
					"Stump Snail",
					"Tunnel Bear",
				}, nil, nil, "combat", "dmwhitelist", { Multiple = true })

				Combat.AddSwitch("Auto Stingers", nil, "combat", "stingers")

				Combat.AddDropdown("Stingers Whitelist", {
					"Ant Challenge",
					"Coconut Crab",
					"Commando Chick",
					"Mondo Chick",
					"Robo Party",
					"Snowbear",
					"Stick Bug",
					"Stump Snail",
				}, nil, nil, "combat", "wlstingers", { Multiple = true })

				Combat.AddSwitch("Auto Star Saw", nil, "combat", "starsaw")

				Combat.AddDropdown("Star Saw Whitelist", {
					"Ant Challenge",
					"Coconut Crab",
					"Commando Chick",
					"Mondo Chick",
					"Robo Party",
					"Snowbear",
					"Stick Bug",
					"Stump Snail",
				}, nil, nil, "combat", "wlstarsaw", { Multiple = true })

				Combat.Toggle(true)
				local commandoLabel = bossTimersFolder.AddLabel("Commando Chick: 0?")
				local crabLabel = bossTimersFolder.AddLabel("Coconut Crab: 0?")
				local tunnelBearLabel = bossTimersFolder.AddLabel("Tunnel Bear: 0?")
				local kingBeetleLabel = bossTimersFolder.AddLabel("King Beetle: 0?")
				local snailLabel = bossTimersFolder.AddLabel("Stump Snail: 0?")
				bossTimersFolder.Toggle(true, true)

				threads:Add("Boss Stats", function()
					task.wait(5)

					while task.wait(1) do
						commandoLabel.Text = "Commando Chick: " .. (mobCooldown(monsterSpawners["Commando Chick"], true) or "✅")
						crabLabel.Text = "Coconut Crab: " .. (mobCooldown(monsterSpawners.CoconutCrab, true) or "✅")
						tunnelBearLabel.Text = "Tunnel Bear: " .. (mobCooldown(monsterSpawners.TunnelBear, true) or "✅")
						kingBeetleLabel.Text = "King Beetle: " .. (mobCooldown(monsterSpawners["King Beetle Cave"], true) or "✅")
						snailLabel.Text = "Stump Snail: " .. (mobCooldown(monsterSpawners.StumpSnail, true) or "✅")
					end
				end)

				Bosses.AddSwitch("Wait For Baby Love", nil, "combat", "babylove")
				Bosses.AddSwitch("Auto Kill Tunnel Bear", nil, "combat", "killtunnelbear")
				Bosses.AddSwitch("Auto Kill King Beetle", nil, "combat", "killkingbeetle")
				Bosses.AddSwitch("Auto King Beetle Amulet", nil, "amulet", "kb")
				Bosses.AddSwitch("Auto Keep Old", nil, "amulet", "kb2")
				Bosses.AddAmuletModal("King Beetle Amulet", "kb", true)
				Monsters.AddSwitch("Auto Avoid Mobs", nil, "combat", "avoidmobs")
				Monsters.AddSwitch("Auto Kill Aphid", nil, "combat", "killAphid")
				Monsters.AddSwitch("Auto Kill Ladybug", nil, "combat", "killLadybug")
				Monsters.AddSwitch("Auto Kill Rhino Beetle", nil, "combat", "killRhinoBeetle")
				Monsters.AddSwitch("Auto Kill Spider", nil, "combat", "killSpider")
				Monsters.AddSwitch("Auto Kill Mantis", nil, "combat", "killMantis")
				Monsters.AddSwitch("Auto Kill Scorpion", nil, "combat", "killScorpion")
				Monsters.AddSwitch("Auto Kill Werewolf", nil, "combat", "killWerewolf")
				controls["Auto Kill Vicious Bee"] = viciousFolder.AddSwitch("Auto Kill Vicious Bee", nil, "combat", "killvicious")
				controls["Gifted Vicious Only"] = viciousFolder.AddSwitch("Gifted Vicious Only", function(n)
					state.serverHop.mirror("Hop Gifted Vicious Only", n)
				end, "combat", "giftedvicious")
				controls["Vicious Min Level"] = viciousFolder.AddSlider("Min Level", function(n)
					state.serverHop.mirror("Hop Vicious Min Level", n)
				end, 1, 12, "combat", "viciousmin", { Left = true })
				controls["Vicious Max Level"] = viciousFolder.AddSlider("Max Level", function(n)
					state.serverHop.mirror("Hop Vicious Max Level", n)
				end, 1, 12, "combat", "viciousmax", { Left = true })

				controls["Auto Kill Windy Bee"] = windyFolder.AddSwitch("Auto Kill Windy Bee", function(n)
					watchNpcBees(n)
					watchClouds(n)

					if not n then
						threads:Cancel("windyfield")
					end
				end, "combat", "killwindy")

				controls["Auto Donate Cloud Vials"] = windyFolder.AddSwitch("Auto Donate Cloud Vials", function(n)
					state.serverHop.mirror("Hop Auto Donate Cloud Vials", n)
				end, "combat", "donatevials", { Tooltip = "Auto toys also needs to be enabled" })
				controls["Windy Min Level"] = windyFolder.AddSlider("Min Level", function(n)
					state.serverHop.mirror("Hop Windy Min Level", n)
				end, 1, 25, "combat", "windymin", { Left = true })
				controls["Windy Max Level"] = windyFolder.AddSlider("Max Level", function(n)
					state.serverHop.mirror("Hop Windy Max Level", n)
				end, 1, 25, "combat", "windymax", { Left = true })
				if not state.hoppingLocked and controls.hopping then
					controls.hopVicious = controls.hopping.AddFolder("Vicious Hopping")

					controls["Vicious Hopping"] = controls.hopVicious.AddSwitch("Hop for Vicious Bee", function(n)
						if n and not cfg.combat.killvicious then
							controls["Auto Kill Vicious Bee"].Set(true)
						end

						state.serverHop.sync()
					end, "hopping", "vicious", { Tooltip = "Hops servers until one has a Vicious Bee,\nthen claims a hive, kills it and hops again." })

					controls["Hop Gifted Vicious Only"] = controls.hopVicious.AddSwitch("Gifted Vicious Only", function(n)
						state.serverHop.mirror("Gifted Vicious Only", n)
					end, "combat", "giftedvicious")

					controls["Hop Vicious Min Level"] = controls.hopVicious.AddSlider("Min Level", function(n)
						state.serverHop.mirror("Vicious Min Level", n)
					end, 1, 12, "combat", "viciousmin", { Left = true })

					controls["Hop Vicious Max Level"] = controls.hopVicious.AddSlider("Max Level", function(n)
						state.serverHop.mirror("Vicious Max Level", n)
					end, 1, 12, "combat", "viciousmax", { Left = true })

					controls["Vicious Report"] = controls.hopVicious.AddSwitch("Hourly Webhook Report", nil, "hopping", "viciousreport", { Tooltip = "Sends an hourly report of your stingers\nto the webhook set up in the Webhook tab." })

					controls.hopVicious.AddButton("Send Report Now", function()
						state.serverHop.rep.sendNow("vicious")
					end, 130)

					controls.hopVicious.AddLabel("Shared with the Vicious Bee settings in Combat")

					controls.hopSprout = controls.hopping.AddFolder("Sprout Hopping", true)

					controls["Sprout Hopping"] = controls.hopSprout.AddSwitch("Hop for Sprouts", function(n)
						if n and not cfg.sprouts.enabled then
							controls["Farm Sprouts"].Set(true)
						end

						state.serverHop.sync()
					end, "hopping", "sprout", { Tooltip = "Hops servers until one has a sprout,\nthen claims a hive, breaks it, collects the loot\nand hops again." })

					controls["Hop Sprout Allowed Fields"] = controls.hopSprout.AddDropdown("Allowed Fields", availableFields, true, function()
						state.serverHop.refresh("Sprout Allowed Fields")
					end, "sprouts", "fieldsblacklist", { Field = true, Multiple = true, Blacklist = true })

					controls["Hop Sprout Rarity"] = controls.hopSprout.AddDropdown("Sprout Rarity", { "Basic", "Rare", "Moon", "Gummy", "Epic+" }, nil, function()
						state.serverHop.refresh("Sprout Rarity")
					end, "sprouts", "rarity3", { Multiple = true, Blacklist = true })

					controls["Hop Sprout Collect Tokens"] = controls.hopSprout.AddSwitch("Collect Tokens", function(n)
						state.serverHop.mirror("Sprout Collect Tokens", n)
					end, "sprouts", "collect")

					controls["Sprout Report"] = controls.hopSprout.AddSwitch("Hourly Webhook Report", nil, "hopping", "sproutreport", { Tooltip = "Sends an hourly report of the items you\ncollected to the webhook set up in the Webhook tab." })

					controls.hopSprout.AddButton("Send Report Now", function()
						state.serverHop.rep.sendNow("sprout")
					end, 130)

					controls.hopSprout.AddLabel("Shared with the Sprout Settings in Farming")

					controls.hopWindy = controls.hopping.AddFolder("Windy Hopping")

					controls["Windy Hopping"] = controls.hopWindy.AddSwitch("Hop for Windy Bee", function(n)
						if n and not cfg.combat.killwindy then
							controls["Auto Kill Windy Bee"].Set(true)
						end

						state.serverHop.sync()
					end, "hopping", "windy", { Tooltip = "Hops servers until one has a Windy Bee,\nthen claims a hive, kills it and hops again." })

					controls["Hop Auto Donate Cloud Vials"] = controls.hopWindy.AddSwitch("Auto Donate Cloud Vials", function(n)
						state.serverHop.mirror("Auto Donate Cloud Vials", n)
					end, "combat", "donatevials", { Tooltip = "Auto toys also needs to be enabled" })

					controls["Hop Windy Min Level"] = controls.hopWindy.AddSlider("Min Level", function(n)
						state.serverHop.mirror("Windy Min Level", n)
					end, 1, 25, "combat", "windymin", { Left = true })

					controls["Hop Windy Max Level"] = controls.hopWindy.AddSlider("Max Level", function(n)
						state.serverHop.mirror("Windy Max Level", n)
					end, 1, 25, "combat", "windymax", { Left = true })

					controls["Windy Report"] = controls.hopWindy.AddSwitch("Hourly Webhook Report", nil, "hopping", "windyreport", { Tooltip = "Sends an hourly report of the items you got\n(and cloud vials donated, if enabled) to the\nwebhook set up in the Webhook tab." })

					controls.hopWindy.AddButton("Send Report Now", function()
						state.serverHop.rep.sendNow("windy")
					end, 130)

					controls.hopWindy.AddLabel("Shared with the Windy Bee settings in Combat")
				elseif state.hoppingLocked and type(cfg.hopping) == "table" then
					cfg.hopping.vicious = false
					cfg.hopping.sprout = false
					cfg.hopping.windy = false
					cfg.hopping.viciousreport = false
					cfg.hopping.sproutreport = false
					cfg.hopping.windyreport = false
					if state.serverHop and state.serverHop.stop then
						state.serverHop.stop()
					end
				end
				controls["Auto Coconut Crab"] = crabFolder.AddSwitch("Auto Kill Coconut Crab", nil, "combat", "killcrab")
				local crabMethodDropdown = nil

				crabMethodDropdown = crabFolder.AddDropdown("Kill Method", { "Walk", "Tween" }, nil, function(n)
					if n == "Tween" and cfg.vars.movement == "Walk" then
						ui.Notify("Coconut Crab", "Tween kill method requires\ntween movement")
						crabMethodDropdown.Set("Walk")
					else
						combat2.crabmethod = n
						saveConfig()
					end
				end)

				crabMethodDropdown.Set(combat2.crabmethod)
				crabFolder.AddSwitch("Auto Oil", nil, "combat", "craboil")
				mondoFolder.AddSwitch("Auto Kill Mondo Chick", nil, "combat", "killmondochick")
				mondoFolder.AddSwitch("Collect Mondo Chick Loot", nil, "combat", "lootmondo")
				mondoFolder.AddSlider("Time To Kill Mondo Chick At (minutes)", nil, 1, 15, "combat", "mondochicktime", { Left = true })
				mondoFolder.AddSwitch("Prepare To Kill Mondo Chick", nil, "combat", "mondoprep")
				mondoFolder.AddSlider("Time Before Spawning (seconds)", nil, 1, 60, "combat", "mondopreptime", { Left = true })
				antFolder.AddLabel("Fire cannot be dodged if hide flowers is enabled")
				antFolder.AddSwitch("Auto Ant Challenge", nil, "ant", "enabled")
				antFolder.AddSwitch("Auto Buy Ant Pass", nil, "ant", "antpass")
				antFolder.AddSwitch("Auto Ant Amulet", nil, "amulet", "ant")
				antFolder.AddSwitch("Auto Keep Old", nil, "amulet", "ant2")
				antFolder.AddAmuletModal("Ant Amulet", "ant")
				commandoFolder.AddSwitch("Auto Kill Commando Chick", nil, "combat", "killcommando", { Tween = true })
				commandoFolder.AddDropdown("Kill Method", { "Walk", "Tween" }, nil, nil, "combat", "commandomethod")
				commandoFolder.AddSwitch("Respawn When Shell", nil, "combat", "commandoshell")
				commandoFolder.AddSwitch("Help Alt", nil, "combat", "commandohelp")
				snailFolder.AddSwitch("Train Stump Snail", nil, "combat", "snail")
				snailFolder.AddSwitch("Auto Shell Amulet", nil, "amulet", "snail")
				snailFolder.AddSwitch("Auto Keep Old", nil, "amulet", "snail2")
				snailFolder.AddAmuletModal("Shell Amulet", "snail")
				local stickBugFolder = combat.AddFolder("Stick Bug Challenge", true)
				controls["Auto Stick Bug"] = stickBugFolder.AddSwitch("Auto Stick Bug", nil, "stickbug", "enabled", { Tween = true })
				stickBugFolder.AddSwitch("Tween In Circle", nil, "stickbug", "circle", { Tooltip = "This is to avoid sticknymphs launching\nup and killing you" })
				stickBugFolder.AddSwitch("Destroy Totems", nil, "stickbug", "totem")
				stickBugFolder.AddSwitch("Collect Loot", nil, "stickbug", "loot")
				stickBugFolder.AddSwitch("Auto Spawn", nil, "stickbug", "spawn")
				stickBugFolder.AddSwitch("Use Tickets", nil, "stickbug", "tickets")
				stickBugFolder.AddSwitch("Maintain Nymph Blessing", nil, "stickbug", "maintain")
				stickBugFolder.AddSwitch("Auto Stick Bug Amulet", nil, "amulet", "sb")
				stickBugFolder.AddSwitch("Auto Keep Old", nil, "amulet", "sb2")
				stickBugFolder.AddAmuletModal("Stick Bug Amulet", "sb")

				if state.beesmas then
					local Beesmas = combat.AddFolder("Beesmas", true)
					controls["Auto Snowbear"] = Beesmas.AddSwitch("Auto Snowbear", nil, "beesmas", "snowbear", { BeesmasUnlock = "Auto Snowbear" })

					controls["Auto Robo Party"] = Beesmas.AddSwitch("Auto Robo Party", function(n)
						watchRbcMobs(n)
					end, "beesmas", "roboparty")

					Beesmas.AddSwitch("Auto Spawn Robo Party", nil, "beesmas", "partyspawn", { BeesmasUnlock = "Auto Spawn Robo Party" })

					Beesmas.AddDropdown("Mobs To Kill", {
						"Party Cogmower",
						"Party Cogturret",
						"Party Mechsquito",
						"Party Mega Mechsquito",
					}, nil, nil, "beesmas", "partymobsbl2", { Multiple = true, Blacklist = true })
				end
			end

			do
				local quests = controls.quests
				local Quests = quests.AddFolder("Quests")
				local questSettingsFolder = quests.AddFolder("Quest Settings", true)
				local mainQuestFolder = quests.AddFolder("Main Quest Toggles")
				local repeatQuestFolder = quests.AddFolder("Repeatable Quest Toggles")
				local feedFolder = quests.AddFolder("Feed Settings", true)
				Quests.AddSwitch("Auto Quest", nil, "autoquest", "enabled")

				local questNpcs = {
					"Bee Bear",
					"Black Bear",
					"Brown Bear",
					"Bucko Bee",
					"Dapper Bear",
					"Honey Bee",
					"Mother Bear",
					"Onett",
					"Panda Bear",
					"Polar Bear",
					"Riley Bee",
					"Science Bear",
					"Spirit Bear",
				}

				if not state.beesmas then
					table.remove(questNpcs, 1)
				end

				Quests.AddDropdown("Auto Claim Quests", questNpcs, nil, nil, "autoquest", "claim2", { Multiple = true })
				Quests.Toggle(true)
				controls.bestbluefield = questSettingsFolder.AddDropdown("Best Blue Field", state.bluefields, true, nil, "autoquest", "bestbluefield", { Field = true, Width = 250 })
				controls.bestredfield = questSettingsFolder.AddDropdown("Best Red Field", state.redfields, true, nil, "autoquest", "bestredfield", { Field = true, Width = 250 })
				controls.bestwhitefield = questSettingsFolder.AddDropdown("Best White Field", state.whitefields, true, nil, "autoquest", "bestwhitefield", { Field = true, Width = 250 })
				questSettingsFolder.AddDropdown("Goo Method", { "Passive", "Gumdrops" }, nil, nil, "autoquest", "goomethod")

				if state.beesmas then
					questSettingsFolder.AddSwitch("Do Xmas Quests", nil, "autoquest", "xmas")
				end

				questSettingsFolder.AddSwitch("Farm Pollen", nil, "autoquest", "pollen")
				questSettingsFolder.AddSwitch("Farm Goo", nil, "autoquest", "goo")
				questSettingsFolder.AddSwitch("Farm Mobs", nil, "autoquest", "mobs")

				controls["Farm Ants"] = questSettingsFolder.AddSwitch("Farm Ants", function(n)
					watchFlowers(n)
				end, "autoquest", "ants")

				questSettingsFolder.AddSwitch("Farm Rage Tokens", nil, "autoquest", "ragetokens")
				questSettingsFolder.AddSwitch("Farm Puffshrooms", nil, "autoquest", "puffshrooms")
				questSettingsFolder.AddSwitch("Farm Blooms", nil, "autoquest", "blooms")

				questSettingsFolder.AddSwitch("Do Duped Tokens", function(n)
					watchDupedTokens(n)
					watchAlerts(n)
				end, "autoquest", "dupedtokens")

				questSettingsFolder.AddSwitch("Do Wind Shrine", nil, "autoquest", "windshrine")
				questSettingsFolder.AddSwitch("Do Memory Match", nil, "autoquest", "memorymatch")
				questSettingsFolder.AddSwitch("Share Jelly Beans", nil, "autoquest", "sharebeans")
				questSettingsFolder.AddSwitch("Craft Items", nil, "autoquest", "craft")
				questSettingsFolder.AddSwitch("Use Toys", nil, "autoquest", "toys")
				questSettingsFolder.AddSwitch("Use Tools", nil, "autoquest", "tools")
				questSettingsFolder.AddDropdown("Default Tool", {
					"None",
					"Dark Scythe",
					"Tide Popper",
					"Gummyballer",
					"Petal Wand",
					"Porcelain Dipper",
					"Spark Staff",
					"Golden Rake",
					"Sticker-Seeker",
					"Bubble Wand",
					"Scythe",
					"Honey Dipper",
					"Pulsar",
					"Electro-Magnet",
					"Magnet",
					"Super-Scooper",
					"Vacuum",
					"Rake",
					"Scissors",
					"Clippers",
					"Scooper",
				}, nil, nil, "autoquest", "defaulttool", { Width = 250 })
				controls["Auto Quest Planters"] = questSettingsFolder.AddSwitch("Plant Planters", nil, "autoquest", "planters")

				questSettingsFolder.AddDropdown("Allowed Planters", {
					"Paper Planter",
					"Plastic Planter",
					"Candy Planter",
					"Red Clay Planter",
					"Blue Clay Planter",
					"Tacky Planter",
					"Pesticide Planter",
					"Petal Planter",
					"Heat-Treated Planter",
					"Hydroponic Planter",
					"The Planter Of Plenty",
				}, nil, nil, "autoquest", "allowedplanters", { Planter = true, Multiple = true, Width = 250 })

				questSettingsFolder.AddSwitch("Farm Ability / Item Tokens", nil, "autoquest", "tokens")
				questSettingsFolder.Toggle(true, true)

				if state.beesmas then
					mainQuestFolder.AddSwitch("Auto Bee Bear", nil, "autoquest", "beebear")
					mainQuestFolder.AddSwitch("Auto Gummy Bear", nil, "autoquest", "gummybear")
					mainQuestFolder.AddSwitch("Auto Stick Bug", nil, "autoquest", "stickbug")
				end

				for _, questEntry in ipairs({
					{ "Auto Black Bear", "blackbear" },
					{ "Auto Mother Bear", "motherbear" },
					{ "Auto Panda Bear", "pandabear" },
					{ "Auto Science Bear", "sciencebear" },
					{ "Auto Dapper Bear", "dapperbear" },
					{ "Auto Onett", "onett" },
					{ "Auto Spirit Bear", "spiritbear" },
				}) do
					mainQuestFolder.AddSwitch(questEntry[1], nil, "autoquest", questEntry[2])
				end

				mainQuestFolder.Toggle(true, true)

				for _, repeatQuestEntry in ipairs({
					{ "Auto Black Bear", "blackbear2" },
					{ "Auto Brown Bear", "brownbear" },
					{ "Auto Bucko Bee", "buckobee" },
					{ "Auto Riley Bee", "rileybee" },
					{ "Auto Honey Bee", "honeybee" },
					{ "Auto Polar Bear", "polarbear" },
				}) do
					repeatQuestFolder.AddSwitch(repeatQuestEntry[1], nil, "autoquest", repeatQuestEntry[2])
				end

				repeatQuestFolder.Toggle(true, true)
				feedFolder.AddSwitch("Feed Bees", nil, "autoquest", "feedbees")
				feedFolder.AddSwitch("Level Up Bees", nil, "autoquest", "levelbees")
				feedFolder.AddSwitch("Purchase Treats To Level Up", nil, "autoquest", "treats")
				feedFolder.AddSwitch("Use Royal Jelly", nil, "autoquest", "rj")

				feedFolder.AddDropdown("Allowed Bees To RJ", {
					"BasicBee",
					"BomberBee",
					"BraveBee",
					"BumbleBee",
					"CoolBee",
					"HastyBee",
					"LookerBee",
					"RadBee",
					"RascalBee",
					"StubbornBee",
				}, nil, nil, "autoquest", "rjbl", { Multiple = true, Blacklist = true })

				feedFolder.Toggle(true, true)
			end

			do
				local planters = controls.planters
				local Planters = planters.AddFolder("Planters")
				local planterTimersFolder = planters.AddFolder("Planter Timers", true)
				local planterFolders = {}
				local cycleFolders = {}
				local Nectar = nil
				controls["Auto Planters"] = Planters.AddSwitch("Auto Planters", nil, "planters", "enabled")

				Planters.AddDropdown("Method", { "Manual", "Nectar", "Cycles" }, nil, function(n)
					if Nectar then
						if n == "Manual" then
							for G, G in ipairs(cycleFolders) do
								G.SetVisible(false)
							end

							for G, G in ipairs(planterFolders) do
								G.SetVisible(true)
							end

							Nectar.SetVisible(false)
						elseif n == "Nectar" then
							for G, G in ipairs(cycleFolders) do
								G.SetVisible(false)
							end

							for G, G in ipairs(planterFolders) do
								G.SetVisible(false)
							end

							Nectar.SetVisible(true)
						elseif n == "Cycles" then
							for n, n in ipairs(cycleFolders) do
								n.SetVisible(true)
							end

							for n, n in ipairs(planterFolders) do
								n.SetVisible(false)
							end

							Nectar.SetVisible(false)
						end
					end
				end, "planters", "method", { Width = 250 })

				Planters.Toggle(true)
				local planter1Label = planterTimersFolder.AddLabel("Planter 1: 0?")
				local planter2Label = planterTimersFolder.AddLabel("Planter 2: 0?")
				local planter3Label = planterTimersFolder.AddLabel("Planter 3: 0?")
				planterTimersFolder.Toggle(true, true)

				threads:Add("PlanterStats", function()
					while task.wait(3) do
						for i = 1, 3 do
							local text = planterTimeLeft(tracked.planters[i], true) or "Planter " .. i .. ": 0?"

							if i == 1 then
								planter1Label.Text = text
							elseif i ~= 2 then
								if i == 3 then
									planter3Label.Text = text
								end
							else
								planter2Label.Text = text
							end
						end
					end
				end)

				local planterNames = {
					"Paper Planter",
					"Ticket Planter",
					"Sticker Planter",
					"Festive Planter",
					"Plastic Planter",
					"Candy Planter",
					"Red Clay Planter",
					"Blue Clay Planter",
					"Tacky Planter",
					"Pesticide Planter",
					"Petal Planter",
					"Heat-Treated Planter",
					"Hydroponic Planter",
					"The Planter Of Plenty",
				}

				for i = 1, 3 do
					local planterFolder = controls.planters.AddFolder("Planter " .. i)
					local planterConfig = cfg.planters.manual["planter" .. i]
					planterFolders[i] = planterFolder

					if cfg.planters.method ~= "Manual" then
						planterFolder.SetVisible(false)
					end

					controls["Auto Harvest" .. i] = planterFolder.AddSwitch("Auto Harvest", nil, planterConfig, "harvest")
					controls["Auto Plant" .. i] = planterFolder.AddSwitch("Auto Plant", nil, planterConfig, "plant")

					if i == 1 then
						planterFolder.AddSwitch("Farm In Field", nil, cfg.planters.manual, "farmfield")
					end

					planterFolder.AddSwitch("Don't Harvest Smoking", nil, planterConfig, "ignoresmoking")
					planterFolder.AddDropdown("Planter", planterNames, nil, nil, planterConfig, "planter", { Planter = true, Width = 250 })
					planterFolder.AddDropdown("Field 1", availableFields, true, nil, planterConfig, "field1", { Field = true, Width = 250 })

					for i2 = 2, 4 do
						planterFolder.AddDropdown("Field " .. i2, availableFields, true, nil, planterConfig, "field" .. i2, { Field = true, Start = "None", Width = 250 })
					end

					planterFolder.AddSwitch("Harvest At Percentage", nil, planterConfig, "harvestatpercentage")
					planterFolder.AddSlider("Harvest At", nil, 1, 100, planterConfig, "harvestat", { Left = true })
					planterFolder.AddSwitch("Harvest After Time", nil, planterConfig, "harvestaftertime")
					planterFolder.AddSlider("Time To Harvest (hours)", nil, 1, 16, planterConfig, "timetoharvest", { Left = true })
				end

				Nectar = planters.AddFolder("Nectar")
				local nectar = cfg.planters.nectar
				local nectarControls = {}
				local applyingPreset = nil
				local presetReady = nil

				if cfg.planters.method ~= "Nectar" then
					Nectar.SetVisible(false)
				end

				Nectar.AddSwitch("Farm In Field", nil, nectar, "farmfield")
				Nectar.AddSwitch("Don't Harvest Smoking", nil, nectar, "ignoresmoking")
				Nectar.AddSwitch("Ignore Field Degradation", nil, nectar, "ignorefielddeg")

				local Preset = Nectar.AddDropdown("Preset", { "Blue", "Red", "White", "Custom" }, nil, function(presetName)
					if presetReady then
						applyingPreset = true

						if presetName == "Blue" then
							for i, nectarType in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
								nectarControls[nectarType].Set(true)
								nectarControls[nectarType .. "p"].Set(i)
								nectarControls[nectarType .. "min"].Set(i < 4 and 18 or i == 4 and 15 or 10)
							end
						elseif presetName ~= "Red" then
							if presetName == "White" then
								for i, nectarType in ipairs({ "Satisfying", "Motivating", "Refreshing", "Comforting", "Invigorating" }) do
									nectarControls[nectarType].Set(true)
									nectarControls[nectarType .. "p"].Set(i)
									nectarControls[nectarType .. "min"].Set(i < 4 and 18 or i == 4 and 15 or 10)
								end
							end
						else
							for i, nectarType in ipairs({ "Invigorating", "Refreshing", "Motivating", "Satisfying", "Comforting" }) do
								nectarControls[nectarType].Set(true)
								nectarControls[nectarType .. "p"].Set(i)
								nectarControls[nectarType .. "min"].Set(i < 4 and 18 or i == 4 and 15 or 10)
							end
						end

						applyingPreset = nil
					end
				end, nectar, "preset", { Width = 250 })

				controls["Allowed Planters"] = Nectar.AddDropdown("Allowed Planters", planterNames, nil, nil, nectar, "allowedplanters", { Planter = true, Multiple = true, Width = 250 })
				Nectar.AddDropdown("Allowed Fields", availableFields, true, nil, nectar, "blacklistedfields", { Field = true, Multiple = true, Blacklist = true, Width = 250 })
				Nectar.AddSwitch("Harvest At Percentage", nil, nectar, "harvestatpercentage")
				Nectar.AddSlider("Harvest At", nil, 1, 100, nectar, "harvestat", { Left = true })
				Nectar.AddSwitch("Harvest After Time", nil, nectar, "harvestaftertime")
				Nectar.AddSlider("Time To Harvest (hours)", nil, 1, 6, nectar, "timetoharvest", { Left = true })

				for _, nectarName in ipairs({ "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }) do
					if type(nectar[string.lower(nectarName)]) ~= "boolean" then
						nectar[string.lower(nectarName)] = false
					end

					nectarControls[nectarName] = Nectar.AddSwitch("Farm " .. nectarName .. " Nectar", function()
						if not (not presetReady or applyingPreset) then
							Preset.Set("Custom")
						end
					end, nectar, string.lower(nectarName))

					nectarControls[nectarName .. "p"] = Nectar.AddSlider("Priority", function()
						if not (not presetReady or applyingPreset) then
							Preset.Set("Custom")
						end
					end, 1, 5, nectar, string.lower(nectarName) .. "p", { Left = true })

					nectarControls[nectarName .. "min"] = Nectar.AddSlider("Minimum (hours)", function()
						if not (not presetReady or applyingPreset) then
							Preset.Set("Custom")
						end
					end, 1, 24, nectar, string.lower(nectarName) .. "min2", { Left = true })
				end

				presetReady = true
				Nectar.AddLabel("Priority 1 is more important")
				Nectar.Toggle(true, true)
				local planterOptions = {}
				table.insert(planterOptions, "None")

				for _, planterName in ipairs(planterNames) do
					table.insert(planterOptions, planterName)
				end

				for i = 1, 5 do
					local cycleFolder = planters.AddFolder("Cycle " .. i)
					local cycleConfig = cfg.planters.cycles["cycle" .. i]
					cycleFolders[i] = cycleFolder

					if cfg.planters.method ~= "Cycles" then
						cycleFolder.SetVisible(false)
					end

					cycleFolder.AddSwitch("Harvest At Percentage", nil, cycleConfig, "harvestatpercentage")
					cycleFolder.AddSlider("Harvest At", nil, 1, 100, cycleConfig, "harvestat", { Left = true })
					cycleFolder.AddSwitch("Harvest After Time", nil, cycleConfig, "harvestaftertime")
					cycleFolder.AddSlider("Time To Harvest (hours)", nil, 1, 6, cycleConfig, "timetoharvest", { Left = true })
					cycleFolder.AddSwitch("Don't Harvest Smoking", nil, cycleConfig, "ignoresmoking")

					for i2 = 1, 3 do
						local slotConfig = cycleConfig["planter" .. i2]
						cycleFolder.AddHorizontalAlignment(5)
						cycleFolder.AddLabel("Planter " .. i2)
						cycleFolder.AddDropdown("Planter", planterOptions, nil, nil, slotConfig, "planter", { Planter = true, Width = 250 })
						cycleFolder.AddDropdown("Field", availableFields, true, nil, slotConfig, "field", { Field = true, Width = 250 })
					end
				end

				local monthlyFolder = planters.AddFolder("Monthly Rewards", true)
				local rewards = cfg.planters.rewards
				monthlyFolder.AddLabel("Warning: Deleting atlasplanters.json will reset all timers.")
				controls["Auto Monthly Rewards"] = monthlyFolder.AddSwitch("Auto Monthly Rewards", nil, rewards, "enabled")
				monthlyFolder.AddSwitch("Farm Super Smoothie", nil, rewards, "smoothie", { Tooltip = "This will plant POP in Bamboo Field" })
				monthlyFolder.AddSwitch("Farm Swirled Wax", nil, rewards, "swirledwax")

				controls["Swirled Wax Planters"] = monthlyFolder.AddDropdown("Swirled Wax Planters", {
					"Plastic Planter",
					"Candy Planter",
					"Red Clay Planter",
					"Blue Clay Planter",
					"Tacky Planter",
					"Pesticide Planter",
					"Heat-Treated Planter",
					"Hydroponic Planter",
					"Petal Planter",
				}, nil, nil, rewards, "swirledwaxp", { Planter = true, Multiple = true })

				monthlyFolder.AddSwitch("Farm Caustic Wax", nil, rewards, "causticwax")

				controls["Caustic Wax Planters"] = monthlyFolder.AddDropdown("Caustic Wax Planters", {
					"Plastic Planter",
					"Candy Planter",
					"Red Clay Planter",
					"Blue Clay Planter",
					"Tacky Planter",
					"Heat-Treated Planter",
					"Hydroponic Planter",
					"Petal Planter",
				}, nil, nil, rewards, "causticwaxp", { Planter = true, Multiple = true })

				monthlyFolder.AddButton("Print Timers", function()
					local printedAny = nil

					if planterInfo.timers.swirled then
						for k, plantedTime in pairs(planterInfo.timers.swirled) do
							local remaining = planterInfo.swirled[k].cooldown - (os.time() - plantedTime)
							local remainingText

							if remaining >= 86400 then
								remainingText = string.format("%02i:%02i:%02i:%02i", math.floor(remaining / 86400), math.floor(remaining % 86400 / 3600), math.floor(remaining % 3600 / 60), math.floor(remaining % 60))
							elseif remaining >= 3600 then
								remainingText = string.format("%02i:%02i:%02i", math.floor(remaining / 3600), math.floor(remaining % 3600 / 60), math.floor(remaining % 60))
							elseif remaining > 60 then
								remainingText = string.format("%02i:%02i", math.floor(remaining / 60), math.floor(remaining % 60))
							else
								remainingText = math.floor(remaining) .. "s"
							end

							logger.log(k, planterInfo.swirled[k].field, "(Swirled):", remainingText)
							printedAny = true
						end
					end

					if planterInfo.timers.caustic then
						for k, plantedTime in pairs(planterInfo.timers.caustic) do
							local remaining = planterInfo.caustic[k].cooldown - (os.time() - plantedTime)
							local remainingText

							if remaining >= 86400 then
								remainingText = string.format("%02i:%02i:%02i:%02i", math.floor(remaining / 86400), math.floor(remaining % 86400 / 3600), math.floor(remaining % 3600 / 60), math.floor(remaining % 60))
							elseif remaining >= 3600 then
								remainingText = string.format("%02i:%02i:%02i", math.floor(remaining / 3600), math.floor(remaining % 3600 / 60), math.floor(remaining % 60))
							elseif remaining > 60 then
								remainingText = string.format("%02i:%02i", math.floor(remaining / 60), math.floor(remaining % 60))
							else
								remainingText = math.floor(remaining) .. "s"
							end

							logger.log(k, planterInfo.caustic[k].field, "(Caustic):", remainingText)
							printedAny = true
						end
					end

					if not printedAny then
						logger.log("No planter timers found.")
					end
				end, 96)

				monthlyFolder.Toggle(true, true)
			end

			local toys = controls.toys

			do
				local Toys = toys.AddFolder("Toys")
				local Beesmas = state.beesmas and toys.AddFolder("Beesmas", true)
				local beesmas = state.beesmas and toys.AddFolder("Gummy Beacon", true)
				local Miscellaneous = toys.AddFolder("Miscellaneous", true)
				local Boosters = toys.AddFolder("Boosters")
				local Dispensers = toys.AddFolder("Dispensers")
				local memoryMatchFolder = toys.AddFolder("Memory Match")
				local windShrineFolder = toys.AddFolder("Wind Shrine")
				local Materials = toys.AddFolder("Materials")
				local Stickers = toys.AddFolder("Stickers")
				local conversionsSlider = nil
				local whitelistDropdown = nil
				Toys.AddSwitch("Auto Toys", nil, "toys", "enabled")

				Toys.AddSwitch("Allow Gather Interrupt", function(n)
					if conversionsSlider then
						conversionsSlider.SetVisible(not n)
						whitelistDropdown.SetVisible(not n)
						Toys.Refresh()
					end
				end, "toys", "interrupt", { Tooltip = "If to stop farming when planters\nor other things are ready" })

				conversionsSlider = Toys.AddSlider("Amount Of Conversions", nil, 1, 10, "toys", "conversions", { Left = true })
				whitelistDropdown = Toys.AddDropdown("Gather Interrupt Whitelist", { "Combat", "Planters", "Toys" }, nil, nil, "toys", "intwhitelist", { Multiple = true, Width = 250 })

				Toys.AddButton("Reset Timers", function()
					cache = { Materials = {} }
					toyUse.time = {}
					inventory.time = {}
					saveConfig(true)
				end, 96)

				if cfg.toys.interrupt then
					conversionsSlider.SetVisible(false)
					whitelistDropdown.SetVisible(false)
				end

				Toys.Toggle(true)

				if Beesmas then
					for _, beesmasToy in ipairs({
						{ "Auto Beesmas Feast", "beesmasfeast" },
						{ "Auto Candles", "candles" },
						{ "Auto Gingerbread House", "gingerbreadhouse" },
						{ "Auto Onett's Lid Art", "onettlidart" },
						{ "Auto Samovar", "samovar" },
						{ "Auto Stockings", "stockings" },
						{ "Auto Snow Machine", "snowmachine" },
					}) do
						controls[beesmasToy[1]] = Beesmas.AddSwitch(beesmasToy[1], nil, "beesmas", beesmasToy[2], { BeesmasUnlock = beesmasToy[1] })
					end

					Beesmas.AddButton("Check Beesmas Unlocks", function()
						local unlockedList, lockedList = {}, {}
						local order = {
							"Auto Stockings",
							"Auto Gingerbread House",
							"Auto Samovar",
							"Auto Beesmas Feast",
							"Auto Candles",
							"Auto Snow Machine",
							"Auto Onett's Lid Art",
							"Auto Snowbear",
							"Auto Winter Memory Match",
							"Auto Gummy Beacon",
							"Auto Spawn Robo Party",
							"Honey Wreath",
						}
						for _, key in ipairs(order) do
							local okUnlock, info = state.isBeesmasToyUnlocked(key)
							local name = info and info.toy or key
							if okUnlock then
								table.insert(unlockedList, name)
							else
								table.insert(lockedList, name .. " (" .. (info and info.bear or "?") .. ")")
							end
						end
						logger.log("Beesmas Unlocked (" .. #unlockedList .. "): " .. (#unlockedList > 0 and table.concat(unlockedList, ", ") or "None"))
						logger.log("Beesmas Locked (" .. #lockedList .. "): " .. (#lockedList > 0 and table.concat(lockedList, ", ") or "None"))
						ui.Notify(
							string.format("Beesmas Unlocks (%d/%d)", #unlockedList, #order),
							"Unlocked: " .. (#unlockedList > 0 and table.concat(unlockedList, ", ") or "None")
								.. "\nLocked: " .. (#lockedList > 0 and string.format("%d (see Console)", #lockedList) or "None")
						)
					end, 170)

					Beesmas.Toggle(true, true)

					beesmas.AddSwitch("Auto Gummy Beacon", function(n)
						watchAlerts(n)
					end, "beesmas", "gummybeacon")

					controls["Auto Gummy Beacon"] = beesmas.AddSwitch("Auto Activate", nil, "beesmas", "gummybeacon2", { BeesmasUnlock = "Auto Gummy Beacon" })
					beesmas.AddDropdown("Allowed Fields", availableFields, true, nil, "beesmas", "gummybeacon3", { Field = true, Multiple = true, Blacklist = true })
				end

				for _, miscToy in ipairs({
					{ "Auto Honeystorm", "honeystorm" },
					{ "Auto Wealth Clock", "wealthclock" },
					{ "Auto Sprout Summoner", "sproutsummoner" },
					{ "Auto Meteor Shower", "meteor" },
				}) do
					controls[miscToy[1]] = Miscellaneous.AddSwitch(miscToy[1], nil, "toys", miscToy[2], miscToy[1] == "Auto Meteor Shower" and { Cannon = true } or nil)
				end

				if not state.beesmas then
					Miscellaneous.Toggle(true, true)
				end

				Boosters.AddSwitch("Auto Boosters", function(n)
					watchAlerts(n)
				end, "boosters", "enabled2")

				Boosters.AddSwitch("Require Field Booster", nil, "boosters", "required", { Tooltip = "Requires a field booster before using\nany other boosters" })
				Boosters.AddDropdown("Allowed Fields", availableFields, true, nil, "boosters", "fieldsblacklist", { Field = true, Multiple = true, Blacklist = true })

				controls.Boosters = Boosters.AddDropdown("Allowed Boosters", {
					"Field Booster",
					"Blue Field Booster",
					"Red Field Booster",
					"Loaded Dice",
					"Field Dice",
					"Glitter",
				}, nil, nil, "boosters", "allowed", { Multiple = true })

				Boosters.AddSlider("Minimum Field Boost To Farm", nil, 1, 4, "boosters", "min", { Left = true })
				Boosters.AddSlider("Wanted Field Boost", nil, 1, 4, "boosters", "wanted", { Left = true })
				Dispensers.AddSwitch("Auto Blueberry Dispenser", nil, "dispensers", "blueberry", { Group = true })
				Dispensers.AddSwitch("Auto Honey Dispenser", nil, "dispensers", "honey", { Group = true })
				Dispensers.AddSwitch("Auto Strawberry Dispenser", nil, "dispensers", "strawberry", { Group = true })
				Dispensers.AddSwitch("Auto Treat Dispenser", nil, "dispensers", "treat", { Group = true })
				Dispensers.AddSwitch("Auto Coconut Dispenser", nil, "dispensers", "coconut")
				controls["Auto Ant Pass Dispenser"] = Dispensers.AddSwitch("Auto Ant Pass Dispenser", nil, "dispensers", "antpass")
				controls["Auto Robo Pass Dispenser"] = Dispensers.AddSwitch("Auto Robo Pass Dispenser", nil, "dispensers", "robopass")
				controls["Auto Royal Jelly Dispenser"] = Dispensers.AddSwitch("Auto Royal Jelly Dispenser", nil, "dispensers", "royaljelly", { Cannon = true })
				controls["Auto Glue Dispenser"] = Dispensers.AddSwitch("Auto Glue Dispenser", nil, "dispensers", "glue")

				local donateIconIds = {
					Treat = "2028574353",
					["Sunflower Seed"] = "1952682401",
					Strawberry = "1952740625",
					Pineapple = "1952796032",
					Blueberry = "2028453802",
					Coconut = "3012679515",
					Gumdrops = "1838129169",
					["Field Dice"] = "2863468407",
					["Jelly Beans"] = "3080740120",
					["Moon Charm"] = "2306224708",
					["Royal Jelly"] = "1471882621",
				}

				memoryMatchFolder.AddDropdown("Blacklisted Items", donateIconIds, true, function(n)
					local H = memoryMatch.blacklist

					for l, G in pairs(donateIconIds) do
						H[G] = n[l] and true or nil
					end
				end, "memorymatch", "blacklist", { Multiple = true, Width = 250 })

				memoryMatchFolder.AddSwitch("Auto Memory Match", nil, "memorymatch", "basic")
				memoryMatchFolder.AddSwitch("Auto Mega Memory Match", nil, "memorymatch", "mega")
				memoryMatchFolder.AddSwitch("Auto Night Memory Match", nil, "memorymatch", "night")
				memoryMatchFolder.AddSwitch("Auto Extreme Memory Match", nil, "memorymatch", "extreme")

				if state.beesmas then
					controls["Auto Winter Memory Match"] = memoryMatchFolder.AddSwitch("Auto Winter Memory Match", nil, "beesmas", "wintermm", { BeesmasUnlock = "Auto Winter Memory Match" })
				end

				controls["Auto Wind Shrine"] = windShrineFolder.AddSwitch("Auto Wind Shrine", nil, "toys", "windshrine")
				windShrineFolder.AddSwitch("Farm Winds", nil, "toys", "farmwinds")
				windShrineFolder.AddDropdown("Allowed Fields", availableFields, true, nil, "toys", "windsblacklist", { Field = true, Multiple = true, Blacklist = true })

				windShrineFolder.AddTextBox("Item Name", function(n)
					cfg.toys.shrineitem = n
					saveConfig()
				end, cfg.toys.shrineitem, true, { Size = 200 })

				local Amount = nil

				Amount = windShrineFolder.AddTextBox("Amount", function(n)
					if n > 500 then
						Amount.Set(500)
						cfg.toys.shrineamount = 500
						saveConfig()
					else
						cfg.toys.shrineamount = n
						saveConfig()
					end
				end, cfg.toys.shrineamount, true, { Size = 200, Number = true })

				windShrineFolder.AddButton("Check Favour", function()
					local number = gameApi:Cache({ "WindShrine", "WindyFavor" })

					if number then
						ui.Notify("Wind Shrine Favour", "Favour: " .. formatNumber(number))
					end
				end, 100)

				Materials.AddSwitch("Auto Use Materials", nil, "toys", "materials", { Tooltip = "Enable to use gumdrops during\ninfinite gumdrop ability" })

				Materials.AddModal("Configure Materials", {
					"Gumdrops",
					"Stinger",
					"Enzymes",
					"Glue",
					"Oil",
					"Snowflake",
					"Blue Extract",
					"Red Extract",
					"Jelly Beans",
					"Tropical Drink",
					"Purple Potion",
					"Super Smoothie",
				}, 135, "Materials")

				controls["Auto Sticker Stacker"] = Stickers.AddSwitch("Auto Sticker Stacker", nil, "toys", "stickerstacker")
				Stickers.AddDropdown("Stack Method", { "Tickets", "Stickers" }, nil, nil, "toys", "stackmethod")
				local stackDropdown = nil

				stackDropdown = Stickers.AddDropdown("Manage Stacker Stickers", nil, nil, function(n)
					stackDropdown.Remove(n)
					cfg.toys.stackselect[n] = nil
					saveConfig()
				end, nil, nil, { Noupdate = true })

				if cfg.toys.stackselect then
					for k in pairs(cfg.toys.stackselect) do
						stackDropdown.Add(k)
					end
				end

				Stickers.AddTextBox("Add Sticker", function(stickerInput)
					if not cfg.toys.stackselect then
						cfg.toys.stackselect = {}
					end

					if stickerInput == "" then
						return
					end
					local stickerName = string.gsub(stickerInput, "\n", "")
					cfg.toys.stackselect[stickerName] = true
					stackDropdown.Add(stickerName)
					saveConfig()
				end, nil, true, { Clear = true, Size = 200 })

				Stickers.AddButton("Add Stickers In Inventory", function()
					if not cfg.toys.stackselect then
						cfg.toys.stackselect = {}
					end

					local foundAny = false
					local stickerFiles = secureCall(gameApi.StickerStack.GetDonatableStickerFiles, gameApi:Cache())

					for _, stickerFile in ipairs(stickerFiles) do
						local stickerType = secureCall(stickerFile.GetTypeName, stickerFile)

						if not (not stickerType or not (not string.find(stickerType, "Star Sign") and not string.find(stickerType, "Cub Skin"))) then
							cfg.toys.stackselect[stickerType] = true
							saveConfig()
							foundAny = true
							stackDropdown.Add(stickerType)
						end
					end

					if not foundAny then
						ui.Notify("Auto Sticker Stacker", "No donatable stickers found")
					else
						ui.Notify("Auto Sticker Stacker", "Donatable stickers added to list")
					end
				end, 165)

				controls["Auto Delete Stickers"] = Stickers.AddSwitch("Auto Delete Stickers", nil, "toys", "discardstickers")
				local discardDropdown = nil

				discardDropdown = Stickers.AddDropdown("Manage Discard Stickers", nil, nil, function(n)
					cfg.toys.discardselect[n] = nil
					discardDropdown.Remove(n)
					saveConfig()
				end, nil, nil, { Noupdate = true })

				if cfg.toys.discardselect then
					for k in pairs(cfg.toys.discardselect) do
						discardDropdown.Add(k)
					end
				end

				Stickers.AddTextBox("Add Sticker", function(discardInput)
					if not cfg.toys.discardselect then
						cfg.toys.discardselect = {}
					end

					if discardInput == "" then
						return
					end
					local discardName = string.gsub(discardInput, "\n", "")
					cfg.toys.discardselect[discardName] = true
					discardDropdown.Add(discardName)
					saveConfig()
				end, nil, true, { Clear = true, Size = 200 })

				Stickers.AddButton("Add Leaves Stickers", function()
					if not cfg.toys.discardselect then
						cfg.toys.discardselect = {}
					end

					for _, leafSticker in ipairs({
						"Blowing Leaf",
						"Cordate Leaf",
						"Cunate Leaf",
						"Elliptic Leaf",
						"Hastate Leaf",
						"Lanceolate Leaf",
						"Lyrate Leaf",
						"Oblique Leaf",
						"Rhomboid Leaf",
						"Reniform Leaf",
						"Spatulate Leaf",
					}) do
						cfg.toys.discardselect[leafSticker] = true
						discardDropdown.Add(leafSticker)
					end

					saveConfig()
					ui.Notify("Auto Delete Stickers", "Leaves added to list")
				end, 140)

				controls["Auto Sticker Printer"] = Stickers.AddSwitch("Auto Sticker Printer", nil, "toys", "stickerprinter")

				Stickers.AddDropdown("Egg Types", {
					"Basic Egg",
					"Silver Egg",
					"Gold Egg",
					"Diamond Egg",
					"Mythic Egg",
					"Star Egg",
					"Gifted Silver Egg",
					"Gifted Gold Egg",
					"Gifted Diamond Egg",
					"Gifted Mythic Egg",
				}, nil, nil, "toys", "printereggs", { Multiple = true })

				Stickers.AddSwitch("Auto Collect Hidden Stickers", function(n)
					if n and not connections:Get("stickers") then
						connections:Add("stickers", workspace.HiddenStickers.ChildAdded:Connect(function(G)
							tracked.stickers[G] = true
						end))

						connections:Add("stickers2", workspace.HiddenStickers.ChildRemoved:Connect(function(G)
							tracked.stickers[G] = nil
						end))

						for G, G in ipairs(workspace.HiddenStickers:GetChildren()) do
							tracked.stickers[G] = true
						end
					elseif not n then
						connections:Cancel("stickers")
						connections:Cancel("stickers2")
					end
				end, "toys", "hiddenstickers")
			end

			local Progression = toys.AddFolder("Progression")
			Progression.AddLabel("Default route is blue.")
			controls["Next Item"] = Progression.AddLabel("Next item: ?")
			controls["Hive Slot"] = Progression.AddLabel("Next hive slot: 0?")
			controls["Auto Progression"] = Progression.AddSwitch("Auto Progression", nil, "toys", "prog")
			Progression.AddSwitch("Craft / Buy Ahead (No Conflict)", function()
				remoteData.time = nil
				if remoteData.queue then
					remoteData.queue.checkAt = nil
				end
			end, "toys", "progahead", {
				Tooltip = "When the current route item is blocked, allows Blender crafting\nor buying a later route item ONLY using spare materials/Honey\nthat do not touch any earlier item's full recipe tree.",
			})
			Progression.AddSwitch("Show Blender Messages", nil, "toys", "progblender")
			Progression.AddSwitch("Use Tickets to Speed Up Blender", nil, "toys", "progblendertickets", { Tooltip = "Spend Tickets to instantly complete\nBlender crafting orders during\nAuto Progression" })
			controls["Star Amulet Status"] = Progression.AddLabel("Star amulet: ?")
			Progression.AddSwitch("Upgrade Star Amulet", nil, "toys", "progamulet", { Tooltip = "Generates and equips a Star Amulet each time\na higher generator tier unlocks" })
			Progression.AddSwitch("Reroll Star Amulet", nil, "toys", "progamuletreroll", { Tooltip = "After each new gifted type, rerolls the current tier\nand keeps an amulet only if it matches your\nAuto Star Amulet mod config for that tier" })
			Progression.AddDropdown("Supreme Passive", { "Pop Star", "Scorching Star", "Gummy Star", "Guiding Star", "Star Shower", "Star Saw" }, nil, nil, "toys", "progpassive", { Multiple = true })

			Progression.AddTextBox("Import Route", function(routeText)
				if routeText == "" or not string.find(routeText, "{") or not string.find(routeText, "}") then
					ui.Notify("Auto Progression", "Invalid route data")
				else
					local ok, route = pcall(HttpService.JSONDecode, HttpService, routeText)

					if not ok then
						warn(route)
						ui.Notify("Auto Progression", "Failed to import route")
						return
					end

					remoteData.time = nil
					ui.Notify("Auto Progression", "Route imported")
					cfg.toys.route = route
					saveConfig()
				end
			end, nil, nil, { Clear = true, Size = 200 })

			Progression.AddButton("Export Route", function()
				setclipboard(HttpService:JSONEncode(cfg.toys.route or remoteData.default))
				ui.Notify("Auto Progression", "Exported route to clipboard")
			end, 95)

			Progression.AddButton("Reset Route", function()
				cfg.toys.route = false
				saveConfig()
			end, 90)

			do
				local folder=toys.AddFolder("Blender Queue")
				local q=remoteData.queue
				local names={}
				for name in pairs(locations.blender) do table.insert(names,name) end
				table.sort(names)
				local selected,amount=nil,1
				local mode=folder.AddLabel("Auto follows Auto Progression")
				local current=folder.AddLabel("Blender")
				local goal=folder.AddLabel("Target")
				local waitLabel=folder.AddLabel("")
				local draw
				folder.AddButton("Auto / Manual",function()
					q.manual=not q.manual
					q.target,q.needs,q.pending,q.nextKind,q.page,q.checkAt=nil,{},{},nil,1,nil
					draw()
				end,130)
				local capBox
				local cap=tonumber(cfg.toys.maxCraftBatch)
				if not cap or cap<0 or cap%1~=0 or cap>2147483647 then cap=0 end
				cfg.toys.maxCraftBatch=cap
				local function setCap(text)
					local n=tonumber(text)
					if not n or n<0 or n%1~=0 or n>2147483647 then
						ui.Notify("Blender","Use a whole number, 0 = unlimited")
						capBox.Set(tostring(cfg.toys.maxCraftBatch))
						return
					end
					if n~=cfg.toys.maxCraftBatch then
						cfg.toys.maxCraftBatch=n
						q.checkAt=nil
						saveConfig()
					end
				end
				folder.AddSwitch("Auto Farm Materials",function()
					q.gather=nil
					q.checkAt=nil
					remoteData.time=nil
				end,"toys","farmCraftMaterials")
				local gatherLabel=folder.AddLabel("")
				gatherLabel.Visible=false
				folder.AddLabel("Max Craft Per Batch (0 = unlimited)")
				capBox=folder.AddTextBox("Max Craft Per Batch",setCap,tostring(cfg.toys.maxCraftBatch),true)
				folder.AddDropdown("Recipe",names,nil,function(name) selected=name end)
				folder.AddTextBox("Amount",function(v) amount=tonumber(v) end,"1",true)
				local function refresh()
					q.target,q.nextKind,q.needs,q.checkAt=nil,nil,{},nil
					draw()
				end
				folder.AddButton("Add to Queue",function()
					if not q.manual then ui.Notify("Blender","Select Manual first") return end
					if not selected or not amount or amount<1 or amount%1~=0 or amount>2147483647 then
						ui.Notify("Blender","Choose a recipe and a positive whole amount") return
					end
					table.insert(q.jobs,{kind=selected,count=amount})
					refresh()
				end,120)
				local heading=folder.AddLabel("Queue")
				heading.Size=UDim2.new(1,0,0,32)
				heading.TextXAlignment=Enum.TextXAlignment.Left
				heading.BackgroundColor3=Color3.fromRGB(42,43,47)
				heading.BackgroundTransparency=0
				local panel=Instance.new("ScrollingFrame")
				panel.Name="QueueDetails"
				panel.BackgroundColor3=Color3.fromRGB(26,27,30)
				panel.BorderSizePixel=0
				panel.ZIndex=heading.ZIndex
				panel.ScrollBarThickness=4
				panel.ScrollingDirection=Enum.ScrollingDirection.Y
				panel.CanvasSize=UDim2.fromOffset(0,0)
				panel.AutomaticCanvasSize=Enum.AutomaticSize.Y
				panel.Size=UDim2.new(1,0,0,200)
				panel.Parent=heading.Parent
				local layout=Instance.new("UIListLayout")
				layout.SortOrder=Enum.SortOrder.LayoutOrder
				layout.Padding=UDim.new(0,3)
				layout.Parent=panel
				local height,collapsed=200,false
				local function queueLine(order)
					local line=folder.AddLabel("-")
					line.Size=UDim2.new(1,-9,0,21)
					line.LayoutOrder=order
					line.TextXAlignment=Enum.TextXAlignment.Left
					line.Parent=panel
					return line
				end
				local rows,actions={},{}
				for i=1,5 do
					local row=queueLine(i)
					rows[i]=row
					actions[i]={}
					row.Size=UDim2.new(1,-9,0,25)
					row.TextXAlignment=Enum.TextXAlignment.Left
					for col,symbol in ipairs({"▲","▼","X"}) do
						local button=Instance.new("TextButton")
						button.Size=UDim2.fromOffset(25,23)
						button.Position=UDim2.new(1,-(4-col)*27,0,1)
						button.Text=symbol
						button.TextSize=13
						button.TextColor3=Color3.fromRGB(245,245,245)
						button.BackgroundColor3=col==3 and Color3.fromRGB(135,40,40) or Color3.fromRGB(45,45,48)
						button.BorderSizePixel=0
						button.ZIndex=row.ZIndex+1
						button.Visible=false
						button.Parent=row
						actions[i][col]=button
						button.MouseButton1Click:Connect(function()
							local idx=(q.page-1)*5+i
							if not q.manual or not q.jobs[idx] then return end
							local dest=idx+(col==1 and -1 or 1)
							if col==3 then
								table.remove(q.jobs,idx)
							elseif q.jobs[dest] then
								q.jobs[idx],q.jobs[dest]=q.jobs[dest],q.jobs[idx]
								q.page=math.ceil(dest/5)
							end
							refresh()
						end)
					end
				end
				local function resize(delta)
					if delta==0 then collapsed=not collapsed
					else
						collapsed=false
						height=math.clamp(height+delta,100,360)
					end
					panel.Size=UDim2.new(1,0,0,height)
					panel.Visible=not collapsed
					folder.Refresh()
				end
				for idx,symbol in ipairs({"-","+","^"}) do
					local btn=Instance.new("TextButton")
					btn.Text=symbol
					btn.Size=UDim2.fromOffset(30,28)
					btn.Position=UDim2.new(1,-(4-idx)*33,0,2)
					btn.TextSize=17
					btn.BackgroundColor3=Color3.fromRGB(26,27,30)
					btn.TextColor3=Color3.fromRGB(245,245,245)
					btn.BorderSizePixel=0
					btn.ZIndex=heading.ZIndex+1
					btn.Parent=heading
					btn.MouseButton1Click:Connect(function()
						resize(idx==1 and -50 or idx==2 and 50 or 0)
						if idx==3 then btn.Text=collapsed and "v" or "^" end
					end)
					if idx==3 then
						panel:GetPropertyChangedSignal("Visible"):Connect(function()
							btn.Text=collapsed and "v" or "^"
						end)
					end
				end
				local need=queueLine(6)
				local mats={}
				for i=1,6 do mats[i]=queueLine(i+6) end
				draw=function()
					local data=gameApi:Cache()
					local busy=data.BlenderState
					local enabled=cfg.toys.enabled and (q.manual or cfg.toys.prog)
					local list=q.manual and q.jobs or (enabled and q.pending or {})
					local needs=enabled and q.needs or {}
					if q.manual and list[1] then
						needs={}
						local recipe=secureCall(gameApi.Blender,list[1].kind)
						for _,input in ipairs(recipe.Ingredients) do
							needs[input.Type]=(needs[input.Type] or 0)+input.Amount*list[1].count
						end
					end
					mode.Text=(q.manual and "Manual" or "Auto").." | "..(not cfg.toys.enabled and "Toys off" or not enabled and "Progression off" or q.locked and "Gate locked" or "On").." | B07"
					local g=enabled and cfg.toys.farmCraftMaterials and q.gather
					gatherLabel.Visible=not not g
					if g then gatherLabel.Text=g.name.." "..(data.Eggs[g.name] or 0).."/"..g.amount.." > "..g.recipe end
					current.Text="Blender: Idle"
					if busy then
						local recipe=secureCall(gameApi.Blender,busy.Recipe)
						if recipe and recipe.Time and recipe.Time>0 then
							local elapsed=data.PlaytimeAtLoad+(data.OfflineProgressTime or 0)+workspace:GetServerTimeNow()-data.LoadTime-busy.StartTime
							local done=math.clamp(math.floor(elapsed/recipe.Time),0,busy.Count)
							current.Text=busy.Recipe.." "..done.."/"..busy.Count.." | "..formatTime(math.max(0,math.ceil(recipe.Time*busy.Count-elapsed)))
						end
					end
					goal.Text="Target: "..(q.manual and (list[1] and list[1].kind or "Empty") or enabled and (q.target or "Waiting") or "-")
					local age=q.lastScan and math.max(0,math.floor(os.clock()-q.lastScan))
					waitLabel.Text=enabled and ((q.waitReason or q.phase or "Waiting for scan")..(age and " | "..age.."s" or "")) or "Queue paused"
					waitLabel.Visible=true
					local keys={}
					for name in pairs(needs) do
						if name~="Honey" then table.insert(keys,name) end
					end
					local caps=remoteData:MaterialCaps()
					table.sort(keys,function(x,y)
						if (caps[x]~=nil)~=(caps[y]~=nil) then return caps[x]~=nil end
						return x<y
					end)
					if needs.Honey then table.insert(keys,"Honey") end
					local pages=math.max(1,math.ceil(#list/5),math.ceil(#keys/6))
					if q.page>pages then q.page=1 end
					heading.Text="  Queue ("..#list..")  "..q.page.."/"..pages
					for i,label in ipairs(rows) do
						local idx=(q.page-1)*5+i
						local v=list[idx]
						local nextUp=v and q.nextKind==v.kind and (not q.manual or idx==1)
						local batch=nextUp and q.batch and q.batch<v.count and (" ["..q.batch.."]") or ""
						label.Text=v and (" "..idx..". "..v.kind.." x"..v.count..batch..(nextUp and " >" or "")) or ""
							label.Visible=v~=nil
							for col,button in ipairs(actions[i]) do
								button.Visible=q.manual and v~=nil and (col==3 or (col==1 and idx>1) or (col==2 and idx<#list))
							end
						end
					need.Text="Material Need | Have / Need (-Short)"
					for i,label in ipairs(mats) do
						local name=keys[(q.page-1)*6+i]
						label.Visible=name~=nil
						if name then
							local have=name=="Honey" and localPlayer.CoreStats.Honey.Value or data.Eggs[name] or 0
							local missing=math.max(0,needs[name]-have)
							local fmt=name=="Honey" and formatNumber or tostring
							if caps[name] then
								label.Text=name.." "..have.."/"..math.min(needs[name],caps[name]).." | Total "..needs[name]
							else
								label.Text=name.." "..fmt(have).."/"..fmt(needs[name])..(missing>0 and " (-"..fmt(missing)..")" or "")
							end
						else label.Text="-" end
					end
				end
				folder.AddButton("Next Page",function()
					q.page+=1
					panel.CanvasPosition=Vector2.new(0,0)
					draw()
				end,100)
				folder.AddLabel("Manual | FIFO, session only")
				folder.AddButton("Clear Pending",function()
					if q.manual then table.clear(q.jobs) refresh() end
				end,120)
				threads:Add("Blender Queue View",function()
					while not state.disconnect do
						pcall(draw)
						task.wait(2)
					end
				end)
			end

			local dapperShopFolder = toys.AddFolder("Dapper Bear Shop", true)
			controls["Auto Beequips"] = dapperShopFolder.AddSwitch("Auto Buy Beequips", nil, "misc", "bqbuy")

			dapperShopFolder.AddModal("Beequips To Buy", {
				"Bandage",
				"Bottle Cap",
				"Sweatband",
				"Paperclip",
				"Thumbtack",
				"Smiley Sticker",
				"Thimble",
				"Camo Bandana",
				"Bang Snap",
				"Pink Eraser",
				"Whistle",
				"Charm Bracelet",
				"Beret",
				"Bead Lizard",
				"Kazoo",
				"Camphor Lip Balm",
				"Candy Ring",
				"Rose Headband",
				"Demon Talisman",
				"Autumn Sunhat",
			}, 120, "BQs To Buy")

			controls["Dapper Slots"] = dapperShopFolder.AddSlider("Allowed Slots", nil, 1, 5, "misc", "dapperslots", { Left = true })
			controls["Auto BQ Delete"] = dapperShopFolder.AddSwitch("Auto Delete Beequips", nil, "misc", "bqdel2")

			dapperShopFolder.AddModal("Configure Delete", {
				"Thimble",
				"Sweatband",
				"Paperclip",
				"Bandage",
				"Thumbtack",
				"Bottle Cap",
				"Camo Bandana",
				"Smiley Sticker",
				"Charm Bracelet",
				"Kazoo",
				"Whistle",
				"Beret",
				"Bang Snap",
				"Bead Lizard",
				"Pink Shades",
				"Lei",
				"Demon Talisman",
				"Camphor Lip Balm",
				"Autumn Sunhat",
				"Rose Headband",
				"Pink Eraser",
				"Candy Ring",
				"Elf Cap",
				"Single Mitten",
				"Warm Scarf",
				"Peppermint Antennas",
				"Beesmas Top",
				"Pinecone",
				"Icicles",
				"Beesmas Tree Hat",
				"Bubble Light",
				"Snow Tiara",
				"Snowglobe",
				"Reindeer Antlers",
				"Toy Horn",
				"Paper Angel",
				"Toy Drum",
				"Lump Of Coal",
				"Poinsettia",
				"Electric Candle",
				"Festive Wreath",
			}, 120, "BQs To Delete")

			dapperShopFolder.AddSwitch("Show Real Potential", function(enabled)
				if not enabled then
					local updateAppearance = require(ReplicatedStorage.Gui.BeequipMenus.BeequipRow).UpdateAppearance

					if isfunctionhooked(updateAppearance) then
						restorefunction(updateAppearance)
						tokenFilter.list[updateAppearance] = nil
					end

					local setBeequipFile = require(ReplicatedStorage.Gui.BeequipMenus.BeequipInspector).SetBeequipFile

					if isfunctionhooked(setBeequipFile) then
						restorefunction(setBeequipFile)
						tokenFilter.list[setBeequipFile] = nil
					end

					local description = require(ReplicatedStorage.ItemPackages.Bundle).Description

					if isfunctionhooked(description) then
						restorefunction(description)
						tokenFilter.list[description] = nil
					end

					if state.box then
						state.box.Text = " Potential: "
						state.box = nil
					end
				else
					local ok, result = pcall(function()
						local updateAppearance = require(ReplicatedStorage.Gui.BeequipMenus.BeequipRow).UpdateAppearance

						if not isfunctionhooked(updateAppearance) then
							local originalUpdateAppearance = nil

							originalUpdateAppearance = hookfunction(updateAppearance, newcclosure(function(row)
								originalUpdateAppearance(row)

								if not (not row.Gui or not row.Gui.Parent or not row.File) then
									row.Gui.TypeName.Text = row.File:GetTypeDef().DisplayName .. " [⭐" .. math.round(row.File.Q * 5 * 100) / 100 .. "]"
								end
							end))

							tokenFilter.list[updateAppearance] = true
						end

						local setBeequipFile = require(ReplicatedStorage.Gui.BeequipMenus.BeequipInspector).SetBeequipFile

						if not isfunctionhooked(setBeequipFile) then
							local originalSetBeequipFile = nil

							originalSetBeequipFile = hookfunction(setBeequipFile, function(inspector, beequipFile)
								originalSetBeequipFile(inspector, beequipFile)
								local boxQuality = inspector.GeneralInfoGuiBox.BoxQuality
								boxQuality.Text = " Potential: " .. math.round(beequipFile.Q * 5 * 100) / 100
								boxQuality.TextLabel.Text = ""
								state.box = boxQuality
							end)

							tokenFilter.list[setBeequipFile] = true
						end

						local description = require(ReplicatedStorage.ItemPackages.Bundle).Description

						if not isfunctionhooked(description) then
							local originalDescription = nil

							originalDescription = hookfunction(description, newcclosure(function(bundle)
								local bundleInfo = secureCall(gameApi.CyclingShopTools.GetBundleInfo, bundle.Type)
								return (string.gsub(originalDescription(bundle), "Potential:[^\n]*", "Potential: " .. math.round(bundleInfo.Packs[1].Quality * 5 * 100) / 100))
							end))

							tokenFilter.list[description] = true
						end
					end)

					if not ok then
						ui.Notify("Show Real Potential", "Failed to hook function:\n" .. tostring(result))
					end
				end
			end, "misc", "realpot", { Hook = true })

			local nectarCondenserFolder = toys.AddFolder("Nectar Condenser", true)
			controls["Auto Condenser"] = nectarCondenserFolder.AddSwitch("Auto Nectar Condenser", nil, "toys", "nectarcondenser")
			nectarCondenserFolder.AddDropdown("Nectars", { "Comforting", "Motivating", "Satisfying", "Refreshing", "Invigorating" }, nil, nil, "toys", "nectars", { Multiple = true })
			local moonAmuletFolder = toys.AddFolder("Auto Moon Amulet", true)

			controls["Auto Moon Amulet"] = moonAmuletFolder.AddSwitch("Auto Moon Amulet", function(enabled)
				if not enabled or threads:Get("Auto Moon Amulet") then
					if not enabled and threads:Get("Auto Moon Amulet") then
						threads:Cancel("Auto Moon Amulet")
						stopMovement()
						controls["Stop Everything"].Set(false)
					end
				else
					for _, otherName in ipairs({ "Star Amulet", "Mutations", "Royal Jelly", "Gifted Basic", "Hive Leveler" }) do
						if not threads:Get("Auto " .. otherName) then
							continue
						end
						ui.Notify("Warning", "Auto " .. otherName .. " is still running")
						controls["Auto Moon Amulet"].Set(false)
						return
					end

					threads:Add("Auto Moon Amulet", autoMoonAmulet)
					controls["Stop Everything"].Set(true)
				end
			end, nil, nil, { Tween = true, Tooltip = "This will stop after finding an amulet\nto replace" })

			moonAmuletFolder.AddAmuletModal("Moon Amulet", "moon", true)
			local starAmuletFolder = toys.AddFolder("Auto Star Amulet", true)

			controls["Auto Star Amulet"] = starAmuletFolder.AddSwitch("Auto Star Amulet", function(enabled)
				if not enabled or threads:Get("Auto Star Amulet") then
					if not enabled and threads:Get("Auto Star Amulet") then
						threads:Cancel("Auto Star Amulet")
						stopMovement()
						controls["Stop Everything"].Set(false)
					end
				else
					for _, otherName in ipairs({ "Moon Amulet", "Mutations", "Royal Jelly", "Gifted Basic", "Hive Leveler" }) do
						if not threads:Get("Auto " .. otherName) then
							continue
						end
						ui.Notify("Warning", "Auto " .. otherName .. " is still running")
						controls["Auto Star Amulet"].Set(false)
						return
					end

					threads:Add("Auto Star Amulet", autoStarAmulet)
					controls["Stop Everything"].Set(true)
				end
			end, nil, nil, { Cannon = true, Tooltip = "This will stop after finding an amulet\nto replace" })

			starAmuletFolder.AddSwitch("Roll Double Passive", nil, "misc", "rolldouble")
			starAmuletFolder.AddAmuletModal("Star Amulet", "star")

			do
				local hive = cfg.hive
				local Hive = toys.AddFolder("Hive", true)
				Hive.AddBeeModal("Select Position", "hive", "bee")

				local beeTypes = {
					"Basic",
					"Bomber",
					"Brave",
					"Bumble",
					"Cool",
					"Hasty",
					"Looker",
					"Rad",
					"Rascal",
					"Stubborn",
					"Bubble",
					"Bucko",
					"Commander",
					"Demo",
					"Exhausted",
					"Fire",
					"Frosty",
					"Honey",
					"Rage",
					"Riley",
					"Shocked",
					"Baby",
					"Carpenter",
					"Demon",
					"Diamond",
					"Lion",
					"Music",
					"Ninja",
					"Shy",
					"Buoyant",
					"Fuzzy",
					"Precise",
					"Spicy",
					"Tadpole",
					"Vector",
				}

				controls["Auto Royal Jelly"] = Hive.AddSwitch("Auto Royal Jelly", function(enabled)
					if not enabled or threads:Get("Auto Royal Jelly") then
						if not enabled and threads:Get("Auto Royal Jelly") then
							threads:Cancel("Auto Royal Jelly")
							stopMovement()
							controls["Stop Everything"].Set(false)
						end
					else
						for _, otherName in ipairs({ "Moon Amulet", "Star Amulet", "Mutations", "Gifted Basic", "Hive Leveler" }) do
							if not threads:Get("Auto " .. otherName) then
								continue
							end
							ui.Notify("Warning", "Auto " .. otherName .. " is still running")
							controls["Auto Royal Jelly"].Set(false)
							return
						end

						threads:Add("Auto Royal Jelly", autoRoyalJelly)
						controls["Stop Everything"].Set(true)
					end
				end, nil, nil, { Bee = true })

				Hive.AddSwitch("Stop On Any Gifted", nil, "hive", "stoprjgifted")
				Hive.AddDropdown("Bee Types", beeTypes, nil, nil, "hive", "rjbeetypes", { Multiple = true })
				Hive.AddDropdown("Stop On Bee Rarity", { "Any Common", "Any Rare", "Any Epic", "Any Legendary", "Any Mythic" }, nil, nil, "hive", "rjrarity", { Multiple = true })

				controls["Auto Gifted Basic"] = Hive.AddSwitch("Auto Gifted Basic Bee", function(enabled)
					if not enabled or threads:Get("Auto Gifted Basic") then
						if not enabled and threads:Get("Auto Gifted Basic") then
							threads:Cancel("Auto Gifted Basic")
							stopMovement()
							controls["Stop Everything"].Set(false)
						end
					else
						for _, otherName in ipairs({ "Moon Amulet", "Star Amulet", "Mutations", "Royal Jelly", "Hive Leveler" }) do
							if not threads:Get("Auto " .. otherName) then
								continue
							end
							ui.Notify("Warning", "Auto " .. otherName .. " is still running")
							controls["Auto Gifted Basic"].Set(false)
							return
						end

						threads:Add("Auto Gifted Basic", autoGiftedBasic)
						controls["Stop Everything"].Set(true)
					end
				end, nil, nil, { Bee = true })

				controls["Auto Mutations"] = Hive.AddSwitch("Auto Mutations", function(enabled)
					if not enabled or threads:Get("Auto Mutations") then
						if not enabled and threads:Get("Auto Mutations") then
							threads:Cancel("Auto Mutations")
							stopMovement()
							controls["Stop Everything"].Set(false)
						end
					else
						for _, otherName in ipairs({ "Moon Amulet", "Star Amulet", "Royal Jelly", "Gifted Basic", "Hive Leveler" }) do
							if not threads:Get("Auto " .. otherName) then
								continue
							end
							ui.Notify("Warning", "Auto " .. otherName .. " is still running")
							controls["Auto Mutations"].Set(false)
							return
						end

						threads:Add("Auto Mutations", autoMutations)
						controls["Stop Everything"].Set(true)
					end
				end, nil, nil, { Bee = true })

				local bitterberrySlider = nil
				local beeTypesDropdown = nil
				Hive.AddSwitch("Feed Neonberry", nil, "hive", "neonberry")

				Hive.AddDropdown("Feed Type", { "Bitterberry", "Royal Jelly" }, nil, function(n)
					if bitterberrySlider and n == "Royal Jelly" then
						beeTypesDropdown.SetVisible(true)
						bitterberrySlider.SetVisible(false)
					elseif bitterberrySlider then
						beeTypesDropdown.SetVisible(false)
						bitterberrySlider.SetVisible(true)
					end
				end, "hive", "feedtype")

				bitterberrySlider = Hive.AddSlider("Bitterberry Feed Amount", nil, 1, 200, "hive", "amount", { Left = true })
				beeTypesDropdown = Hive.AddDropdown("Bee Types", beeTypes, nil, nil, "hive", "beetypes", { Multiple = true })

				if hive.feedtype ~= "Royal Jelly" then
					beeTypesDropdown.SetVisible(false)
				else
					bitterberrySlider.SetVisible(false)
				end

				Hive.AddModal("Configure Mutations", {
					"AbilityRate",
					"AttackAdd",
					"AttackMul",
					"ConvRateAdd",
					"ConvRateMul",
					"CriticalChance",
					"Energy",
					"GatherAdd",
					"GatherMul",
					"InstantConversion",
					"Movespeed",
				}, 135, "Mutations", {
					AbilityRate = { "+% Bee Ability Rate", 0.01, 0.05 },
					AttackAdd = { "+ Attack", 1, 2 },
					AttackMul = { "+% Attack", 0.05, 0.2 },
					ConvRateAdd = { "+ Convert Amount", 20, 80 },
					ConvRateMul = { "+% Convert Amount", 0.1, 0.3 },
					CriticalChance = { "+% Critical Chance", 0.01, 0.03 },
					Energy = { "+% Energy", 0.1, 0.4 },
					GatherAdd = { "+ Gather Amount", 2, 10 },
					GatherMul = { "+% Gather Amount", 0.1, 0.3 },
					InstantConversion = { "+% Instant Conversion", 0.08, 0.2 },
					Movespeed = { "+ Movespeed", 2, 6 },
				})
			end

			;(function()
				local hl = cfg.hiveleveler
				local HiveLeveler = toys.AddFolder("Hive Leveler", true)

				-- Cumulative total bond required to reach Level (index + 1), matching BSS & questData.bond
				-- Per-level delta = BOND_TABLE[L] - (BOND_TABLE[L - 1] or 0):
				-- L2:10, L3:40, L4:200, L5:750, L6:4K, L7:15K, L8:60K, L9:270K, L10:450K,
				-- L11:1.2M, L12:2M, L13:4M, L14:7M, L15:15M, L16:120M, L17:450M,
				-- L18:1.9B, L19:7.5B, L20:15B, L21:475B, L22:4.5T, L23:95T, L24:900T, L25:9Qd
				local BOND_TABLE = (questData and questData.bond) or {
					10, 50, 250, 1000, 5000, 20000, 80000, 350000, 800000,
					2e6, 4e6, 8e6, 15e6, 30e6, 150e6, 600e6,
					2.5e9, 1e10, 2.5e10, 5e11, 5e12, 1e14, 1e15, 1e16,
				}
				local MAX_BEE_LEVEL = #BOND_TABLE + 1
				local BASE_BOND_PER_TREAT = 10
				local HONEY_PER_TREAT = 10000

				local function parseSlotKey(slotKey)
					if type(slotKey) == "string" then
						local x, y = string.match(slotKey, "(%d+)%s*,%s*(%d+)")
						return tonumber(x), tonumber(y)
					end
					return nil, nil
				end

				local function getOwnedTreats()
					local ok, count = pcall(function()
						return gameApi:Cache({ "Eggs", "Treat" })
					end)
					local valid = ok and type(count) == "number" and count >= 0 and count < math.huge
					return valid and math.floor(count) or 0, valid
				end

				local function levelerBudget()
					local honey = tonumber(localPlayer.CoreStats.Honey.Value)
					local reserve = tonumber(hl.reservehoney or 0)
					if not honey or not reserve or honey ~= honey or reserve ~= reserve or honey == math.huge then
						return 0
					end
					return math.max(0, honey - math.max(0, reserve))
				end

				-- Live Bond From Treats (%) detection:
				-- 1) ModifierCaches.Value (engine-computed live total including Gifted Puppy, Moon Amulet, Beequips, Sticker Stack, Buffs)
				-- 2) Stats GUI (live displayed "Bond From Treats: X%" if populated)
				-- 3) Direct ClientStatCache breakdown (100% base + Gifted Puppy +20% + Amulets + Equipped Beequip Hive Bonuses)
				local function readBftFromModifierCache()
					local ok, mods = pcall(function()
						return gameApi:Cache({ "ModifierCaches", "Value" })
					end)
					if not ok or type(mods) ~= "table" then
						return nil
					end

					local raw = nil
					for _, key in ipairs({ "TreatBond", "BondFromTreats", "BondFromTreat", "BeeBondFromTreats" }) do
						local entry = mods[key]
						if entry ~= nil then
							local v = type(entry) == "table" and (entry._ or entry.Value) or entry
							if type(v) == "number" then
								raw = v
								break
							end
						end
					end

					if type(raw) ~= "number" then
						for k, entry in pairs(mods) do
							if type(k) == "string" then
								local lk = string.lower(k)
								if string.find(lk, "bond", 1, true) and string.find(lk, "treat", 1, true) then
									local v = type(entry) == "table" and (entry._ or entry.Value) or entry
									if type(v) == "number" then
										raw = v
										break
									end
								end
							end
						end
					end

					if type(raw) ~= "number" or raw <= 0 then
						return nil
					end

					if raw >= 100 then
						return raw
					elseif raw >= 1 then
						return raw * 100
					else
						return (1 + raw) * 100
					end
				end

				local function readBftFromStatsGui()
					local ok, pct = pcall(function()
						local screenGui = localPlayer.PlayerGui:FindFirstChild("ScreenGui")
						local menus = screenGui and screenGui:FindFirstChild("Menus")
						local children = menus and menus:FindFirstChild("Children")
						local statsMenu = children and children:FindFirstChild("Stats")
						if not statsMenu then
							return nil
						end

						for _, desc in ipairs(statsMenu:GetDescendants()) do
							if desc:IsA("TextLabel") or desc:IsA("TextButton") then
								local txt = desc.Text
								if type(txt) == "string" and string.find(string.lower(txt), "bond from treats", 1, true) then
									local num = tonumber(string.match(txt, "([%d%.]+)%%"))
									if num and num >= 100 then
										return num
									end
									local parent = desc.Parent
									if parent then
										for _, sib in ipairs(parent:GetChildren()) do
											if sib ~= desc and (sib:IsA("TextLabel") or sib:IsA("TextButton")) then
												local snum = tonumber(string.match(sib.Text or "", "([%d%.]+)%%"))
												if snum and snum >= 100 then
													return snum
												end
											end
										end
									end
								end
							end
						end
						return nil
					end)
					return (ok and type(pct) == "number" and pct >= 100) and pct or nil
				end

				local function readBftFromPlayerCache()
					local ok, pct = pcall(function()
						local playerCache = gameApi:Cache()
						if type(playerCache) ~= "table" then
							return nil
						end

						local bonus = 0
						local hasGiftedPuppy = false
						local hc = playerCache.Honeycomb

						if type(hc) == "table" then
							for _, rows in pairs(hc) do
								if type(rows) == "table" then
									for _, bee in pairs(rows) do
										if type(bee) == "table" then
											if not hasGiftedPuppy and bee.Type == "Puppy" and type(bee.Traits) == "table" then
												for _, trait in ipairs(bee.Traits) do
													if trait == "Gifted" then
														hasGiftedPuppy = true
														bonus += 20
														break
													end
												end
											end

											if type(bee.Equips) == "table" then
												for _, equip in ipairs(bee.Equips) do
													local okEq, _, hiveModifiers = pcall(secureCall, equip.GenerateModifiers, equip)
													if okEq and type(hiveModifiers) == "table" then
														for _, hiveMod in ipairs(hiveModifiers) do
															local okTxt, modText = pcall(secureCall, gameApi.StatModifiers, hiveMod)
															if okTxt and type(modText) == "string" and string.find(string.lower(modText), "bond from treats", 1, true) then
																local v = tonumber(string.match(modText, "([%d%.]+)%%"))
																if v then
																	bonus += v
																end
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end

						if type(playerCache.Amulets) == "table" then
							for _, amulet in pairs(playerCache.Amulets) do
								local okAm, desc = pcall(secureCall, gameApi.Amulets, amulet)
								if okAm and type(desc) == "string" then
									for line in string.gmatch(desc, "[^\r\n]+") do
										if string.find(string.lower(line), "bond from treats", 1, true) then
											local v = tonumber(string.match(line, "([%d%.]+)%%"))
											if v then
												bonus += v
											end
										end
									end
								end
							end
						end

						return 100 + bonus
					end)
					return (ok and type(pct) == "number" and pct >= 100) and pct or nil
				end

				local function getEffectiveBondPct()
					if hl.autobft == false then
						return math.max(100, tonumber(hl.bondpct) or 100), "Manual"
					end

					local cachePct = readBftFromPlayerCache()
					local floorPct = cachePct or 100
					local modPct = readBftFromModifierCache()
					local guiPct = readBftFromStatsGui()

					local chosen = floorPct
					local source = cachePct and "Auto" or "Base"

					if modPct and modPct >= floorPct then
						chosen = modPct
						source = "Auto"
					elseif guiPct and guiPct >= floorPct then
						chosen = guiPct
						source = "Auto"
					end

					chosen = math.round(chosen * 100) / 100
					return chosen, source
				end

				local function calcBondRange(curLvl, curBond, targetLevel)
					curLvl = tonumber(curLvl) or 1
					targetLevel = math.clamp(math.floor(tonumber(targetLevel) or curLvl), 1, MAX_BEE_LEVEL)

					if curLvl >= targetLevel then
						return 0
					end

					local targetCumBond = BOND_TABLE[targetLevel - 1]
					if not targetCumBond then
						return 0
					end

					-- Use live bee.Bond directly from Honeycomb (matching Atlas's questData.bond[Lvl] - bee.Bond);
					-- only fall back to previous level's cumulative threshold if bee.Bond is nil.
					local effectiveBond = tonumber(curBond)
					if effectiveBond == nil then
						effectiveBond = (curLvl > 1 and BOND_TABLE[curLvl - 1]) or 0
					end
					return math.max(0, targetCumBond - effectiveBond)
				end

				local function bondToCost(bondNeeded, bondPct)
					local pct = math.max(100, tonumber(bondPct) or 100)
					local bondPerTreat = (BASE_BOND_PER_TREAT * pct) / 100
					local treatsNeeded = bondNeeded > 0 and math.ceil(bondNeeded / bondPerTreat) or 0
					local honeyNeeded = treatsNeeded * HONEY_PER_TREAT
					return treatsNeeded, honeyNeeded, bondPerTreat, pct
				end

				local function calcBeeCost(slotKey, targetLevel, bondPct)
					local col, row = parseSlotKey(slotKey)
					if not col or not row then
						return nil, "No slot selected"
					end

					local honeycomb = gameApi:Cache("Honeycomb")
					local colTbl = honeycomb and honeycomb["x" .. col]
					local bee = colTbl and colTbl["y" .. row]
					if not bee then
						return nil, string.format("Empty slot (%d,%d)", col, row)
					end

					local livePct, bftSource = getEffectiveBondPct()
					local effectivePct = bondPct or livePct
					local curLvl = bee.Lvl or 1
					local curBond = bee.Bond or 0
					local clampedTarget = math.clamp(math.floor(tonumber(targetLevel) or 15), 2, MAX_BEE_LEVEL)
					local bondNeeded = calcBondRange(curLvl, curBond, clampedTarget)
					local treatsNeeded, honeyNeeded, bondPerTreat, usedPct = bondToCost(bondNeeded, effectivePct)
					local ownedTreats, inventoryKnown = getOwnedTreats()
					local treatsToBuy = math.max(0, treatsNeeded - ownedTreats)
					local honeyToBuy = treatsToBuy * HONEY_PER_TREAT

					return {
						col = col,
						row = row,
						slot = col .. "," .. row,
						beeType = bee.Type or "Unknown",
						currentLevel = curLvl,
						currentBond = curBond,
						targetLevel = clampedTarget,
						bondPct = usedPct,
						bftSource = bondPct and "Custom" or bftSource,
						bondPerTreat = bondPerTreat,
						bondNeeded = bondNeeded,
						treatsNeeded = treatsNeeded,
						honeyNeeded = honeyNeeded,
						ownedTreats = ownedTreats,
						treatsToBuy = treatsToBuy,
						honeyToBuy = honeyToBuy,
						inventoryKnown = inventoryKnown,
						canAfford = inventoryKnown and levelerBudget() >= honeyToBuy,
					}
				end

				local function calcHiveCost(targetLevel, bondPct, selectedSlots, sortMode)
					local honeycomb = gameApi:Cache("Honeycomb")
					if not honeycomb then
						return nil, "Honeycomb data unavailable"
					end

					local slotFilter = nil
					if type(selectedSlots) == "table" then
						slotFilter = {}
						local hasAny = false
						for k, v in pairs(selectedSlots) do
							if v == true then
								local c, r = parseSlotKey(k)
								if c and r then
									slotFilter[c .. "," .. r] = true
									hasAny = true
								end
							end
						end
						if not hasAny then
							return nil, "No slots in list"
						end
					end

					local livePct, bftSource = getEffectiveBondPct()
					local effectivePct = bondPct or livePct
					local clampedTarget = math.clamp(math.floor(tonumber(targetLevel) or 15), 2, MAX_BEE_LEVEL)
					local bees = {}
					local totalBees = 0
					local beesNeedUpgrade = 0
					local totalBond = 0
					local totalTreats = 0

					for colKey, rows in pairs(honeycomb) do
						local col = tonumber(string.sub(colKey, 2))
						if col and type(rows) == "table" then
							for rowKey, bee in pairs(rows) do
								local row = tonumber(string.sub(rowKey, 2))
								if row and type(bee) == "table" then
									local slotStr = col .. "," .. row
									if not slotFilter or slotFilter[slotStr] then
										totalBees += 1
										local curLvl = bee.Lvl or 1
										local curBond = bee.Bond or 0
										local bondNeeded = calcBondRange(curLvl, curBond, clampedTarget)
										local treatsNeeded, honeyNeeded = bondToCost(bondNeeded, effectivePct)

										if bondNeeded > 0 then
											beesNeedUpgrade += 1
											totalBond += bondNeeded
											totalTreats += treatsNeeded
											table.insert(bees, {
												col = col,
												row = row,
												slot = slotStr,
												beeType = bee.Type or "Unknown",
												currentLevel = curLvl,
												currentBond = curBond,
												bondNeeded = bondNeeded,
												treatsNeeded = treatsNeeded,
												honeyNeeded = honeyNeeded,
											})
										end
									end
								end
							end
						end
					end

					table.sort(bees, function(a, b)
						if sortMode == "Lowest Level" then
							if a.currentLevel ~= b.currentLevel then
								return a.currentLevel < b.currentLevel
							end
							return a.bondNeeded < b.bondNeeded
						elseif sortMode == "Slot Order" then
							if a.row ~= b.row then
								return a.row < b.row
							end
							return a.col < b.col
						else
							return a.bondNeeded < b.bondNeeded
						end
					end)

					local ownedTreats, inventoryKnown = getOwnedTreats()
					local treatsToBuy = math.max(0, totalTreats - ownedTreats)
					local totalHoney = totalTreats * HONEY_PER_TREAT
					local honeyToBuy = treatsToBuy * HONEY_PER_TREAT

					return {
						targetLevel = clampedTarget,
						bondPct = effectivePct,
						bftSource = bondPct and "Custom" or bftSource,
						totalBees = totalBees,
						beesNeedUpgrade = beesNeedUpgrade,
						totalBond = totalBond,
						totalTreats = totalTreats,
						totalHoney = totalHoney,
						ownedTreats = ownedTreats,
						treatsToBuy = treatsToBuy,
						honeyToBuy = honeyToBuy,
						canAfford = inventoryKnown and levelerBudget() >= honeyToBuy,
						bees = bees,
					}
				end

				local statusLabel = HiveLeveler.AddLabel("Status: Idle")
				local bftLabel = HiveLeveler.AddLabel("BFT: Detecting...")
				local hiveSummaryLabel = HiveLeveler.AddLabel("Hive: Calculating...")
				local beeSummaryLabel = HiveLeveler.AddLabel("1 Bee: Select a slot")
				local slotsSummaryLabel = HiveLeveler.AddLabel("Slots: None selected")

				local function setLevelerStatus(msg)
					statusLabel.Text = "Status: " .. msg
					if logger.setAction then
						logger.setAction("Hive Leveler: " .. msg)
					end
				end

				local function getActiveFilter()
					if hl.mode == "Single Slot" then
						if not hl.slot then
							return nil, "No slot selected"
						end
						return { [hl.slot] = true }, nil
					elseif hl.mode == "Selected Slots" then
						if type(hl.slots) ~= "table" or next(hl.slots) == nil then
							return nil, "No slots added"
						end
						return hl.slots, nil
					end
					return nil, nil
				end

				local function refreshOverview()
					local liveBft, bftSource = getEffectiveBondPct()
					bftLabel.Text = string.format(
						"BFT: %s%% (%s) | Owned: %s Tr",
						tostring(liveBft), bftSource, formatNumber(getOwnedTreats())
					)

					local okHive, hiveRes = pcall(calcHiveCost, hl.targetlevel, liveBft, nil, hl.sortmode)
					if okHive and hiveRes then
						hiveSummaryLabel.Text = string.format(
							"Hive (%d/%d -> L%d): %s Tr | %s H",
							hiveRes.beesNeedUpgrade, hiveRes.totalBees, hiveRes.targetLevel,
							formatNumber(hiveRes.totalTreats), formatNumber(hiveRes.totalHoney)
						)
					else
						hiveSummaryLabel.Text = "Hive: Waiting for data..."
					end

					if hl.slot then
						local okBee, beeRes = pcall(calcBeeCost, hl.slot, hl.targetlevel, liveBft)
						if okBee and beeRes then
							beeSummaryLabel.Text = string.format(
								"1 Bee [%s] L%d->%d: %s Tr | %s H",
								beeRes.slot, beeRes.currentLevel, beeRes.targetLevel,
								formatNumber(beeRes.treatsNeeded), formatNumber(beeRes.honeyNeeded)
							)
						else
							beeSummaryLabel.Text = "1 Bee [" .. tostring(hl.slot) .. "]: Empty/Unavailable"
						end
					else
						beeSummaryLabel.Text = "1 Bee: Select a slot"
					end

					if type(hl.slots) == "table" and next(hl.slots) ~= nil then
						local okSlots, slotsRes = pcall(calcHiveCost, hl.targetlevel, liveBft, hl.slots, hl.sortmode)
						if okSlots and slotsRes then
							slotsSummaryLabel.Text = string.format(
								"Slots (%d/%d -> L%d): %s Tr | %s H",
								slotsRes.beesNeedUpgrade, slotsRes.totalBees, slotsRes.targetLevel,
								formatNumber(slotsRes.totalTreats), formatNumber(slotsRes.totalHoney)
							)
						else
							slotsSummaryLabel.Text = "Slots: Unavailable"
						end
					else
						slotsSummaryLabel.Text = "Slots: None selected"
					end
				end

				local function getTreatShopPosition()
					local fallbackPos = locations.TreatShop or Vector3.new(-228.2, 5, 89.4)

					local function extractPos(obj)
						local pad = obj:FindFirstChild("Platform") or obj:FindFirstChild("Circle") or obj:FindFirstChild("Pad")
						if pad and pad:IsA("BasePart") then
							return pad.Position
						end
						if obj:IsA("Model") then
							if obj.PrimaryPart then
								return obj.PrimaryPart.Position
							end
							local okPivot, pivot = pcall(obj.GetPivot, obj)
							if okPivot and pivot then
								return pivot.Position
							end
						elseif obj:IsA("BasePart") then
							return obj.Position
						end
						return nil
					end

					for _, folderName in ipairs({ "Shops", "Toys" }) do
						local folder = workspace:FindFirstChild(folderName)
						if folder then
							for _, child in ipairs(folder:GetChildren()) do
								local lname = string.lower(child.Name)
								if not string.find(lname, "dispenser", 1, true) then
									local items = child:FindFirstChild("Items")
									local isTreatShop = (lname == "treat shop" or lname == "treatshop" or (items and items:FindFirstChild("Treat")))
									if isTreatShop then
										local pos = extractPos(child)
										if pos and (pos - fallbackPos).Magnitude <= 40 then
											return pos
										end
									end
								end
							end
						end
					end

					return fallbackPos
				end

				local function moveToPosition(targetPos, label, maxDist)
					maxDist = maxDist or 12
					if not targetPos then
						return false
					end
					if distanceTo(targetPos, true) <= maxDist then
						return true
					end

					for _ = 1, 3 do
						pcall(function()
							goTo(targetPos, label)
						end)
						task.wait(0.35)
						if distanceTo(targetPos, true) <= maxDist then
							return true
						end
					end

					return distanceTo(targetPos, true) <= maxDist
				end

				local function buyTreatsAtShop(slot, targetLevel)
					-- Fund only this slot through the selected target, including every intermediate level.
					local function quote()
						if not hl.autobuy then return nil, "Auto Buy Treats is off" end
						local info, err = calcBeeCost(slot, targetLevel)
						if not info then return nil, err or "Slot unavailable" end
						if not info.inventoryKnown then return nil, "Treat inventory unavailable" end
						local available = levelerBudget()
						if available < info.honeyToBuy then
							return nil, string.format("[%s] L%d: short %s Honey after reserve",
								slot, targetLevel, formatNumber(info.honeyToBuy - available))
						end
						return info
					end
					local initial, reason = quote()
					if not initial then return 0, reason end
					if initial.treatsToBuy == 0 then return 0, nil end
					local chunkCap = nil

					local treatShopPos = getTreatShopPosition()
					if not treatShopPos then
						return 0, "Treat Shop not found"
					end

					setLevelerStatus("Moving to Treat Shop...")
					logger.log("Hive Leveler: Moving to Treat Shop at", string.format("(%d, %d, %d)", math.round(treatShopPos.X), math.round(treatShopPos.Y), math.round(treatShopPos.Z)))
					if not moveToPosition(treatShopPos, "Treat Shop", 12) then
						logger.warn("Hive Leveler: Failed to reach Treat Shop")
						return 0, "Could not reach Treat Shop"
					end

					task.wait(0.3)
					local boughtTotal = 0
					local purchaseError

					while boughtTotal < initial.treatsToBuy do
						if distanceTo(treatShopPos, true) > 15 then
							local pending, err = quote()
							if not pending or pending.treatsToBuy == 0 then
								purchaseError = err
								break
							end
							setLevelerStatus("Moving back to Treat Shop...")
							if not moveToPosition(treatShopPos, "Treat Shop", 12) then
								break
							end
							task.wait(0.25)
						end

						-- Inventory, Bond and Honey can change during travel or between batches.
						local current, why = quote()
						if not current then purchaseError = why break end
						if current.treatsToBuy == 0 then break end
						if current.treatsToBuy > initial.treatsToBuy - boughtTotal then
							purchaseError = "Treat requirement increased. Recalculate."
							break
						end
						local before = current.ownedTreats
						local batch = current.treatsToBuy
						if chunkCap then
							batch = math.min(batch, chunkCap)
						end
						setLevelerStatus("Buying " .. formatNumber(batch) .. " Treats...")
						logger.log("Hive Leveler: Purchasing", formatNumber(batch), "Treats at Treat Shop")

						local honeyBefore = localPlayer.CoreStats.Honey.Value
						local ok, buyRes = pcall(function()
							return gameApi:Event("ItemPackageEvent", "Purchase", {
								Type = "Treat",
								Category = "Eggs",
								Amount = batch,
							})
						end)
						if not ok then
							logger.warn("Hive Leveler: Treat purchase error:", tostring(buyRes))
							break
						end

						gameApi:CacheUpdate()
						task.wait(0.25)

						local after, known = getOwnedTreats()
						if not known then purchaseError = "Treat inventory unavailable" break end
						if after <= before then
							logger.warn("Hive Leveler: Treat batch did not increase inventory (batch=" .. tostring(batch) .. ", res=" .. tostring(buyRes) .. ")")
							-- Retry a smaller batch only on explicit rejection with no observed debit.
							if buyRes ~= false or localPlayer.CoreStats.Honey.Value < honeyBefore then
								purchaseError = "Treat purchase unconfirmed. Check inventory."
								break
							end
							if batch > 1000000 then
								chunkCap = 1000000
								continue
							elseif batch > 100000 then
								chunkCap = 100000
								continue
							elseif batch > 10000 then
								chunkCap = 10000
								continue
							elseif batch > 1000 then
								chunkCap = 1000
								continue
							end
							break
						end
						boughtTotal += (after - before)
					end

					local hivePos = localPlayer.SpawnPos.Value.Position
					setLevelerStatus("Returning to Hive...")
					if not moveToPosition(hivePos, "Hive", 12) then
						logger.warn("Hive Leveler: Failed to return to Hive")
						return boughtTotal, "Could not return to Hive"
					end

					return boughtTotal, purchaseError
				end

				local function feedTreatBatch(col, row, amount)
					if amount <= 0 then
						return false, "Invalid amount"
					end

					local hivePos = localPlayer.SpawnPos.Value.Position
					if distanceTo(hivePos, true) > 12 then
						setLevelerStatus("Moving to Hive...")
						if not moveToPosition(hivePos, "Hive", 12) then
							return false, "Could not reach Hive"
						end
						task.wait(0.3)
					end

					local remainingTreats, success, honeycombData, discoveredBees, eggUses =
						gameApi:Event("ConstructHiveCellFromEgg", col, row, "Treat", amount, false)

					if not success then
						return false, "Feed failed"
					end

					gameApi:CacheSet({ "Eggs", "Treat" }, remainingTreats)
					gameApi:CacheSet("Honeycomb", honeycombData)
					gameApi:CacheSet("DiscoveredBees", discoveredBees)
					gameApi:CacheSet({ "Totals", "EggUses" }, eggUses)
					return true, nil
				end

				local function autoHiveLeveler()
					local ok, err = pcall(function()
						local slotFilter, filterErr = getActiveFilter()
						if filterErr then
							setLevelerStatus(filterErr)
							ui.Notify("Hive Leveler", filterErr)
							return
						end

						local targetLevel = math.clamp(math.floor(tonumber(hl.targetlevel) or 15), 2, MAX_BEE_LEVEL)
						local bondPct = getEffectiveBondPct()
						-- Feed the exact full treats needed to level up in 1 shot; only step down if server rejects huge batch
						local feedCap = nil

						local plan, planErr = calcHiveCost(targetLevel, bondPct, slotFilter, hl.sortmode)
						if not plan then
							setLevelerStatus(tostring(planErr))
							ui.Notify("Hive Leveler", tostring(planErr))
							return
						end

						if plan.beesNeedUpgrade == 0 then
							setLevelerStatus("Already Lvl " .. targetLevel)
							refreshOverview()
							ui.Notify("Hive Leveler", "All target bees are already Lvl " .. targetLevel)
							return
						end

						for idx, entry in ipairs(plan.bees) do
							while RunService.Heartbeat:Wait() do
								local info, costErr = calcBeeCost(entry.slot, targetLevel)
								if not info then
									setLevelerStatus(costErr or "Slot unavailable")
									return
								end
								if info.treatsNeeded <= 0 then break end

								setLevelerStatus(string.format("Leveling [%d/%d] %s (%s L%d->%d)", idx, #plan.bees, entry.slot, info.beeType, info.currentLevel, targetLevel))

								if hl.autobuy then
									if not info.inventoryKnown then
										setLevelerStatus("Treat inventory unavailable")
										return
									end
									if info.treatsToBuy > 0 then
										local _, buyErr = buyTreatsAtShop(entry.slot, targetLevel)
										if buyErr then
											setLevelerStatus(buyErr)
											ui.Notify("Hive Leveler", buyErr)
											refreshOverview()
											return
										end
										info = calcBeeCost(entry.slot, targetLevel)
										if not info or not info.inventoryKnown or info.treatsToBuy > 0 then
											setLevelerStatus("Treats not confirmed for slot " .. entry.slot)
											return
										end
										if info.treatsNeeded <= 0 then break end
									end
								end
								local wantFeed = math.min(info.treatsNeeded, info.ownedTreats)
								if feedCap then wantFeed = math.min(wantFeed, feedCap) end

								if wantFeed <= 0 then
									setLevelerStatus("Out of Treats / Honey")
									refreshOverview()
									ui.Notify("Hive Leveler", "Out of Treats / Honey at slot " .. entry.slot)
									return
								end

								logger.log(
									"Hive Leveler: Feeding", formatNumber(wantFeed), "Treats ->",
									entry.slot, string.format("(%s L%d->%d, Bond=%s, Need=%s)", info.beeType, info.currentLevel, targetLevel, formatNumber(info.currentBond), formatNumber(info.bondNeeded))
								)

								local fed, feedErr = feedTreatBatch(entry.col, entry.row, wantFeed)
								if not fed then
									if feedErr == "Could not reach Hive" then
										setLevelerStatus(feedErr)
										ui.Notify("Hive Leveler", feedErr)
										return
									end
									logger.warn("Hive Leveler: Feed rejected (slot=" .. entry.slot .. ", amt=" .. tostring(wantFeed) .. ", err=" .. tostring(feedErr) .. ")")
									if wantFeed > 5000000 then
										feedCap = 5000000
										task.wait(0.3)
										continue
									elseif wantFeed > 1000000 then
										feedCap = 1000000
										task.wait(0.3)
										continue
									elseif wantFeed > 100000 then
										feedCap = 100000
										task.wait(0.3)
										continue
									elseif wantFeed > 50000 then
										feedCap = 50000
										task.wait(0.3)
										continue
									end
									setLevelerStatus("Feed rejected at slot " .. entry.slot)
									return
								end

								task.wait(0.25)
							end
							refreshOverview()
						end

						setLevelerStatus("Finished (Lvl " .. targetLevel .. ")")
						refreshOverview()
						ui.Notify("Hive Leveler", "Finished leveling target bees to Lvl " .. targetLevel)
					end)

					if not ok then
						logger.warn("Hive Leveler error:", err)
						setLevelerStatus("Error: " .. tostring(err))
					end

					task.defer(function()
						if controls["Auto Hive Leveler"] then
							controls["Auto Hive Leveler"].Set(false)
						end
					end)
				end

				controls["Auto Hive Leveler"] = HiveLeveler.AddSwitch("Auto Level Bees", function(enabled)
					if not enabled or threads:Get("Auto Hive Leveler") then
						if not enabled and threads:Get("Auto Hive Leveler") then
							threads:Cancel("Auto Hive Leveler")
							stopMovement()
							controls["Stop Everything"].Set(false)
						end
					else
						for _, otherName in ipairs({ "Moon Amulet", "Star Amulet", "Mutations", "Royal Jelly", "Gifted Basic" }) do
							if not threads:Get("Auto " .. otherName) then
								continue
							end
							ui.Notify("Warning", "Auto " .. otherName .. " is still running")
							controls["Auto Hive Leveler"].Set(false)
							return
						end

						threads:Add("Auto Hive Leveler", autoHiveLeveler)
						controls["Stop Everything"].Set(true)
					end
				end)

				HiveLeveler.AddDropdown("Upgrade Mode", { "Whole Hive", "Selected Slots", "Single Slot" }, nil, function()
					refreshOverview()
				end, "hiveleveler", "mode")

				HiveLeveler.AddSlider("Target Level", function()
					refreshOverview()
				end, 2, MAX_BEE_LEVEL, "hiveleveler", "targetlevel", { Left = true })

				HiveLeveler.AddDropdown("Sort Order", { "Lowest Cost", "Lowest Level", "Slot Order" }, nil, nil, "hiveleveler", "sortmode")

				HiveLeveler.AddSwitch("Auto Track Bond From Treats", function()
					refreshOverview()
				end, "hiveleveler", "autobft", { Tooltip = "Auto-read live Bond From Treats %\n(Gifted Puppy, Moon Amulet, Beequips, Buffs)" })

				HiveLeveler.AddTextBox("Manual BFT % (when Auto off)", function(n)
					hl.bondpct = math.max(100, n)
					saveConfig()
					refreshOverview()
				end, tostring(hl.bondpct or 100), true, { Size = 200, Number = true })

				HiveLeveler.AddSwitch("Auto Buy Treats", nil, "hiveleveler", "autobuy", { Tooltip = "Buy only the missing Treats for the current bee.\nStop if Honey after reserve cannot cover its target level." })

				HiveLeveler.AddTextBox("Min Honey Reserve", function(n)
					hl.reservehoney = math.max(0, n)
					saveConfig()
				end, tostring(hl.reservehoney or 0), true, { Size = 200, Number = true })

				HiveLeveler.AddBeeModal("Select Slot", "hiveleveler", "slot")

				local selectedSlotsDropdown = nil
				selectedSlotsDropdown = HiveLeveler.AddDropdown("Manage Selected Slots", nil, nil, function(slotKey)
					if type(hl.slots) == "table" then
						hl.slots[slotKey] = nil
						if next(hl.slots) == nil then
							hl.slots = false
						end
					end
					selectedSlotsDropdown.Remove(slotKey)
					saveConfig()
					refreshOverview()
				end, nil, nil, { Noupdate = true })

				if type(hl.slots) == "table" then
					for slotKey in pairs(hl.slots) do
						selectedSlotsDropdown.Add(slotKey)
					end
				end

				HiveLeveler.AddButton("Add Selected Slot", function()
					if not hl.slot then
						ui.Notify("Hive Leveler", "Use Select Slot first")
						return
					end
					if type(hl.slots) ~= "table" then
						hl.slots = {}
					end
					if hl.slots[hl.slot] then
						ui.Notify("Hive Leveler", "Slot " .. hl.slot .. " already in list")
						return
					end
					hl.slots[hl.slot] = true
					selectedSlotsDropdown.Add(hl.slot)
					saveConfig()
					refreshOverview()
					ui.Notify("Hive Leveler", "Added slot " .. hl.slot)
				end, 130)

				HiveLeveler.AddButton("Clear Slots", function()
					if type(hl.slots) == "table" then
						for slotKey in pairs(hl.slots) do
							selectedSlotsDropdown.Remove(slotKey)
						end
					end
					hl.slots = false
					saveConfig()
					refreshOverview()
					ui.Notify("Hive Leveler", "Cleared selected slots")
				end, 100)

				HiveLeveler.AddButton("Calc 1 Bee Cost", function()
					refreshOverview()
					local res, err = calcBeeCost(hl.slot, hl.targetlevel)
					if not res then
						beeSummaryLabel.Text = "1 Bee: " .. tostring(err)
						ui.Notify("1 Bee Cost", tostring(err))
						return
					end
					beeSummaryLabel.Text = string.format(
						"1 Bee [%s] L%d->%d: %s Tr | %s H",
						res.slot, res.currentLevel, res.targetLevel,
						formatNumber(res.treatsNeeded), formatNumber(res.honeyNeeded)
					)
					ui.Notify(
						"1 Bee Cost",
						string.format(
							"[%s] %s Lvl %d -> %d (BFT: %s%% %s)\nBond: %s | Treats: %s (Total: %s H)\nOwned: %s | Buy: %s Tr (%s H - %s)",
							res.slot, res.beeType, res.currentLevel, res.targetLevel,
							tostring(res.bondPct), res.bftSource,
							formatNumber(res.bondNeeded), formatNumber(res.treatsNeeded), formatNumber(res.honeyNeeded),
							formatNumber(res.ownedTreats), formatNumber(res.treatsToBuy), formatNumber(res.honeyToBuy),
							res.canAfford and "Enough Honey" or "Not Enough"
						)
					)
				end, 125)

				HiveLeveler.AddButton("Calc Whole Hive", function()
					refreshOverview()
					local res, err = calcHiveCost(hl.targetlevel, nil, nil, hl.sortmode)
					if not res then
						hiveSummaryLabel.Text = "Hive: " .. tostring(err)
						ui.Notify("Whole Hive Cost", tostring(err))
						return
					end
					hiveSummaryLabel.Text = string.format(
						"Hive (%d/%d -> L%d): %s Tr | %s H",
						res.beesNeedUpgrade, res.totalBees, res.targetLevel,
						formatNumber(res.totalTreats), formatNumber(res.totalHoney)
					)
					ui.Notify(
						"Whole Hive Cost",
						string.format(
							"Whole Hive (%d/%d bees -> Lvl %d | BFT: %s%% %s)\nBond: %s | Treats: %s (Total: %s H)\nOwned: %s | Buy: %s Tr (%s H - %s)",
							res.beesNeedUpgrade, res.totalBees, res.targetLevel,
							tostring(res.bondPct), res.bftSource,
							formatNumber(res.totalBond), formatNumber(res.totalTreats), formatNumber(res.totalHoney),
							formatNumber(res.ownedTreats), formatNumber(res.treatsToBuy), formatNumber(res.honeyToBuy),
							res.canAfford and "Enough Honey" or "Not Enough"
						)
					)
				end, 125)

				HiveLeveler.AddButton("Calc Selected Slots", function()
					refreshOverview()
					if type(hl.slots) ~= "table" or next(hl.slots) == nil then
						slotsSummaryLabel.Text = "Slots: None selected"
						ui.Notify("Selected Slots Cost", "No slots added")
						return
					end
					local res, err = calcHiveCost(hl.targetlevel, nil, hl.slots, hl.sortmode)
					if not res then
						slotsSummaryLabel.Text = "Slots: " .. tostring(err)
						ui.Notify("Selected Slots Cost", tostring(err))
						return
					end
					slotsSummaryLabel.Text = string.format(
						"Slots (%d/%d -> L%d): %s Tr | %s H",
						res.beesNeedUpgrade, res.totalBees, res.targetLevel,
						formatNumber(res.totalTreats), formatNumber(res.totalHoney)
					)
					ui.Notify(
						"Selected Slots Cost",
						string.format(
							"Selected Slots (%d/%d bees -> Lvl %d | BFT: %s%% %s)\nBond: %s | Treats: %s (Total: %s H)\nOwned: %s | Buy: %s Tr (%s H - %s)",
							res.beesNeedUpgrade, res.totalBees, res.targetLevel,
							tostring(res.bondPct), res.bftSource,
							formatNumber(res.totalBond), formatNumber(res.totalTreats), formatNumber(res.totalHoney),
							formatNumber(res.ownedTreats), formatNumber(res.treatsToBuy), formatNumber(res.honeyToBuy),
							res.canAfford and "Enough Honey" or "Not Enough"
						)
					)
				end, 140)

				-- Tự động tính toán ngay khi load script (đợi Honeycomb cache sẵn sàng tối đa vài giây)
				task.spawn(function()
					for _ = 1, 10 do
						local okCache, hc = pcall(function()
							return gameApi:Cache("Honeycomb")
						end)
						if okCache and type(hc) == "table" and next(hc) ~= nil then
							refreshOverview()
							return
						end
						task.wait(0.5)
					end
					refreshOverview()
				end)
			end)()

			-- @include src/ui/beesmas26_panel.lua

			do
				local rbcFolder = controls.rbc.AddFolder("Robo Bear Challenge")
				local rbcQuestFolder = controls.rbc.AddFolder("Quest Settings", true)
				local rbcUpgradeFolder = controls.rbc.AddFolder("Upgrade Settings", true)
				local rbcEquipmentFolder = controls.rbc.AddFolder("Equipment Settings", true)
				local rbcAmuletFolder = controls.rbc.AddFolder("Amulet Settings", true)

				controls["Auto RBC"] = rbcFolder.AddSwitch("Auto RBC", function(n)
					watchRbcMobs(n)
				end, "rbc", "enabled")

				rbcFolder.AddDropdown("Preset", { "Blue", "Red", "White" }, nil, nil, "rbc", "preset")

				if not cfg.rbc.buydrives then
					cfg.rbc.buydrives = { Blue = true, Red = true, White = true, Glitched = true }
				end

				rbcFolder.AddDropdown("Drives To Buy", { "Blue", "Red", "White", "Glitched" }, nil, nil, "rbc", "buydrives", { Multiple = true })

				if not cfg.rbc.usedrives then
					cfg.rbc.usedrives = { Blue = true, Red = true, White = true, Glitched = true }
				end

				rbcFolder.AddDropdown("Drives To Use", { "Blue", "Red", "White", "Glitched" }, nil, nil, "rbc", "usedrives", { Multiple = true })
				rbcFolder.AddSwitch("Quit After Round", nil, "rbc", "stoproundend")
				rbcFolder.AddSwitch("Disable RBC After Round", nil, "rbc", "disableroundend", { Tooltip = "This is useful for when you want to do\nthe next round manually" })
				rbcFolder.AddSlider("Maximum Round", nil, 4, 25, "rbc", "maxround", { Left = true })
				rbcFolder.AddSwitch("Auto Buy Robo Pass", nil, "rbc", "buypass")
				rbcFolder.AddSlider("Purchase Cooldown (mins)", nil, 0, 120, "rbc", "passcooldown", { Left = true })
				rbcFolder.AddSwitch("Maintain 10x Precision", nil, "rbc", "precise")
				rbcFolder.AddSlider("Minimum Round", nil, 1, 15, "rbc", "precisemin", { Left = true })
				rbcFolder.AddSwitch("Reroll Bees For Digital", nil, "rbc", "rerollbees")
				rbcFolder.AddSlider("Maximum Rerolls", nil, 0, 5, "rbc", "rerollbeesmax", { Left = true })
				rbcFolder.AddSwitch("Kill Gold Cogmowers", nil, "rbc", "goldcogmowers")

				rbcFolder.AddSwitch("Track Mobs", function(n)
					if n then
						local n, q = pcall(function()
							local y = require(ReplicatedStorage.LocalFX).ClientRun

							if not isfunctionhooked(y) then
								local P

								P = hookfunction(y, newcclosure(function(...)
									local l = { ... }
									local u, o = l[1], l[2]
									if not u or not o or not tracked or tokenFilter:LocalFX(u, o) then
										return P(...)
									end
								end))

								tokenFilter.list[y] = true
								state.precise = true
							end
						end)

						if not n then
							ui.Notify("Track Mobs", "Failed to hook function:\n" .. tostring(q))
						end
					end
				end, "rbc", "trackmobs", {
					Hook = true,
					Tooltip = [[This tracks where the starting and ending
positions of mobs are using remotes for
more accurate dodging]],
				})

				controls["Auto Use Materials"] = rbcFolder.AddSwitch("Auto Use Materials", nil, "rbc", "materialsenabled")

				rbcFolder.AddModal("Configure Materials", {
					"Gumdrops",
					"Stinger",
					"Enzymes",
					"Glue",
					"Oil",
					"Snowflake",
					"Blue Extract",
					"Red Extract",
					"Jelly Beans",
					"Tropical Drink",
					"Purple Potion",
					"Super Smoothie",
				}, 135, "RBC Materials")

				rbcFolder.Toggle(true)
				rbcQuestFolder.AddDropdown("Best Blue Field", state.bluefields, true, nil, "rbc", "bestbluefield", { Field = true, Width = 250 })
				rbcQuestFolder.AddDropdown("Best Red Field", state.redfields, true, nil, "rbc", "bestredfield", { Field = true, Width = 250 })
				rbcQuestFolder.AddDropdown("Best White Field", state.whitefields, true, nil, "rbc", "bestwhitefield", { Field = true, Width = 250 })
				rbcQuestFolder.AddDropdown("Goo Method", { "Passive", "Gumdrops" }, nil, nil, "rbc", "goomethod")
				rbcQuestFolder.AddSwitch("Auto Homepage", nil, "rbc", "homepage")
				rbcQuestFolder.AddSlider("Minimum Level", nil, 1, 10, "rbc", "homepagemin", { Left = true })
				rbcQuestFolder.AddSwitch("Choose Highest Cog Quest", nil, "rbc", "highestcog")
				rbcQuestFolder.AddSwitch("Allow Convert For Cogs", nil, "rbc", "cogconvert")
				rbcQuestFolder.AddSlider("Maximum Round For Cog Quest", nil, 1, 15, "rbc", "highestcogmax", { Left = true })
				rbcQuestFolder.AddSwitch("Reroll If Hive Color Not Met", nil, "rbc", "rerollquests")
				rbcQuestFolder.AddSlider("Minimum Round For Reroll", nil, 4, 25, "rbc", "rerollmin", { Left = true })
				rbcQuestFolder.Toggle(true, true)
				rbcUpgradeFolder.AddSwitch("Buy Cog Upgrades", nil, "rbc", "cogupgrades")
				controls["Auto Buy Upgrades"] = rbcUpgradeFolder.AddSwitch("Auto Buy Upgrades", nil, "rbc", "upgradesenabled")
				rbcUpgradeFolder.AddSwitch("Reroll After Buying", nil, "rbc", "rerollupgrades")
				rbcUpgradeFolder.AddSlider("Maximum Rerolls", nil, 0, 5, "rbc", "rerollupgmax", { Left = true })

				rbcUpgradeFolder.AddModal("Configure Upgrades", {
					"Botnet",
					"Credit",
					"Defragment",
					"Homepage",
					"Iterate",
					"Overfit: Blue",
					"Overfit: Red",
					"Overfit: White",
					"Sharpen",
					"APM",
					"Blue Screen",
					"Commit",
					"Crypto",
					"Dynamo",
					"Equalize",
					"Expansion",
					"GPU",
					"Multithread",
					"Nullify",
					"Outsource",
					"RAM",
					"Router",
					"Saturate",
					"SSD: Blue",
					"SSD: Red",
					"SSD: White",
					"Subscribe",
					"Virus",
					"VPN",
					"Bandwidth",
					"Base-15",
					"beeBay",
					"Client-Side",
					"Demarcate",
					"F5",
					"Fission",
					"FOV",
					"Furnace",
					"HDD",
					"Inject",
					"Invert",
					"Malware",
					"Network",
					"NFT",
					"Normalize",
					"Pop-Up",
					"Proxy",
					"Refactor",
					"Respec: Blue",
					"Respec: Red",
					"Respec: White",
					"RGB",
					"Synchronize",
					"Torrent",
					"Trojan",
					"Virtual Pet",
					"White Noise",
					"Bluetooth",
					"Bruteforce",
					"Codec",
					"Corrupt",
					"Fluid Simulation",
					"Optimize",
					"Overclock",
					"Pseudo-RNG",
					"Reboot",
					"Stack Overflow",
					"The Cloud",
					"Wifi",
				}, 135, "RBC Upgrades")

				rbcUpgradeFolder.Toggle(true, true)
				controls["Auto RBC Mask"] = rbcEquipmentFolder.AddSwitch("Auto Equip Mask", nil, "rbc", "mask")
				rbcEquipmentFolder.AddSlider("Minimum Round", nil, 4, 25, "rbc", "maskround", { Left = true })

				local maskNames = {
					"Diamond Mask",
					"Bubble Mask",
					"Demon Mask",
					"Fire Mask",
					"Gummy Mask",
					"Honey Mask",
				}

				local toolNames = { "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" }
				rbcEquipmentFolder.AddDropdown("Best Blue Mask", maskNames, nil, nil, "rbc", "bluemask", { Width = 250 })
				rbcEquipmentFolder.AddDropdown("Best Red Mask", maskNames, nil, nil, "rbc", "redmask", { Width = 250 })
				rbcEquipmentFolder.AddDropdown("Best White Mask", maskNames, nil, nil, "rbc", "whitemask", { Width = 250 })
				controls["Auto RBC Tool"] = rbcEquipmentFolder.AddSwitch("Auto Equip Tool", nil, "rbc", "tool")
				rbcEquipmentFolder.AddSlider("Minimum Round", nil, 4, 25, "rbc", "toolround", { Left = true })
				rbcEquipmentFolder.AddDropdown("Best Blue Tool", toolNames, nil, nil, "rbc", "bluetool", { Width = 250 })
				rbcEquipmentFolder.AddDropdown("Best Red Tool", toolNames, nil, nil, "rbc", "redtool", { Width = 250 })
				rbcEquipmentFolder.AddDropdown("Best White Tool", toolNames, nil, nil, "rbc", "whitetool", { Width = 250 })
				rbcEquipmentFolder.Toggle(true, true)
				rbcAmuletFolder.AddSwitch("Auto Cog Amulet", nil, "amulet", "rbc")
				rbcAmuletFolder.AddSwitch("Auto Keep Old", nil, "amulet", "rbc2")
				rbcAmuletFolder.AddAmuletModal("Cog Amulet", "rbc")
				rbcAmuletFolder.Toggle(true, true)
			end

			do
				local webhook = controls.webhook
				local Webhook = webhook.AddFolder("Webhook")
				local webhookFolder = webhook.AddFolder("Webhook Settings", true)
				local graphFolder = webhook.AddFolder("Graph Settings")
				local dashboardFolder = webhook.AddFolder("Dashboard Settings")
				local webhook2 = cfg.webhook

				Webhook.AddSwitch("Enable Webhook", function(enabled)
					if not (not enabled or not webhook2.items or inventory.start) then
						pcall(discord.Items)
					end

					if not enabled or threads:Get("webhook") then
						if not enabled then
							threads:Cancel("webhook")
						end
					else
						threads:Add("webhook", function()
							while true do
								discord:SendHoney()
								task.wait(webhook2.interval * 60)
							end
						end)
					end
				end, "webhook", "enabled")

				local webhookUrlBox = nil

				webhookUrlBox = Webhook.AddTextBox("Webhook URL", function(url)
					if url == "" or not (not string.find(url, "discord.com/api/webhooks/") and not string.find(url, "discordapp.com/api/webhooks/")) then
						webhook2.url = url
						saveConfig()
					else
						webhookUrlBox.Set("")
						ui.Notify("Webhook", "Invalid webhook URL")
					end
				end, webhook2.url, true)

				webhookUrlBox.Set(webhook2.url)

				Webhook.AddSlider("Webhook Interval (minutes)", function(intervalMinutes)
					if threads:Get("webhook") then
						threads:Cancel("webhook")

						if webhook2.enabled then
							threads:Add("webhook", function()
								while task.wait(intervalMinutes * 60) do
									discord:SendHoney()
								end
							end)
						end
					end
				end, 1, 60, "webhook", "interval", { Left = true })

				Webhook.AddButton("Send Test", function()
					discord:SendHoney(true)
				end, 86)

				Webhook.Toggle(true)
				webhookFolder.AddSwitch("Send Balloon Pollen", nil, "webhook", "balloon")
				webhookFolder.AddSwitch("Send Nectars", nil, "webhook", "nectars")
				webhookFolder.AddSwitch("Send Planters", nil, "webhook", "planters")

				webhookFolder.AddSwitch("Send Items", function(n)
					if n and webhook2.enabled and not inventory.start then
						pcall(discord.Items)
					end
				end, "webhook", "items")

				webhookFolder.AddSwitch("Send Console", nil, "webhook", "console")

				webhookFolder.AddSwitch("Send Stickers", function(n)
					watchAlerts(n)
				end, "webhook", "stickers")

				webhookFolder.AddSwitch("Send Beequips", function(enabled)
					if not enabled or threads:Get("beequips") then
						if not enabled then
							threads:Cancel("beequips")
						end
					else
						threads:Add("beequips", function()
							local previousCache = gameApi:Cache()

							while task.wait(30) do
								if not (not webhook2.enabled or webhook2.url == "" or state.disconnect) then
									local currentCache = gameApi:Cache()
									local newBeequipLines = {}

									for _, beequipLocation in ipairs({ "Case", "Storage", "Inbox" }) do
										for _, beequip in ipairs(currentCache.Beequips[beequipLocation]) do
											if beequip.IDs then
												local alreadyKnown = nil

												for _, oldLocation in ipairs({ "Case", "Storage", "Inbox" }) do
													for _, oldBeequip in ipairs(previousCache.Beequips[oldLocation]) do
														if oldBeequip.IDs then
															local idsMatch = true

															for i, idPart in ipairs(beequip.IDs) do
																if idPart ~= oldBeequip.IDs[i] then
																	idsMatch = false
																	break
																end
															end

															if idsMatch then
																alreadyKnown = true
																break
															end
														end
													end

													if not alreadyKnown then
														continue
													end
													break
												end

												if not alreadyKnown then
													local resolvedBeequip = beequipLocation == "Case" and secureCall(beequip.FetchBeequip, beequip, currentCache) or beequip
													table.insert(newBeequipLines, secureCall(resolvedBeequip.GetTypeDef, resolvedBeequip).DisplayName .. " - " .. math.round(beequip.Q * 5 * 10) / 10 .. " potential")
												end
											end
										end
									end

									previousCache = currentCache

									if #newBeequipLines > 0 then
										discord.Send("Collected Beequip(s)", table.concat(newBeequipLines, "\n") .. "\nTimestamp: <t:" .. os.time() .. ":R>")
									end
								end
							end
						end)
					end
				end, "webhook", "beequips")

				webhookFolder.AddSwitch("Send Quest Done", function(n)
					if n then
						local n, z = pcall(function()
							local y = require(gameApi.Events).ClientCall

							if not isfunctionhooked(y) then
								local O

								O = hookfunction(y, function(...)
									local H = { ... }
									local G = H[1]

									if (G == "CompleteQuest" or G == "CompleteQuestFromPool") and state and not state.disconnect and cfg.webhook.enabled and cfg.webhook.questdone2 and cfg.webhook.url ~= "" then
										threadCount += 1

										threads:Add(threadCount, function()
											tokenFilter.ClientCall(G, H[2])
										end)
									end

									return O(...)
								end)

								tokenFilter.list[y] = true
							end
						end)

						if not n then
							ui.Notify("Send Quest Done", "Failed to hook function:\n" .. tostring(z))
						end
					end
				end, "webhook", "questdone2", { Hook = true })

				webhookFolder.AddSwitch("Send Digital Bee Drives", nil, "webhook", "drives")
				webhookFolder.AddSwitch("Send Dapper Bear Shop", nil, "webhook", "dappershop")
				webhookFolder.AddSwitch("Send Disconnect", nil, "webhook", "disconnect")

				webhookFolder.AddTextBox("Disconnect Ping ID", function(n)
					webhook2.disconnectid = n
					saveConfig()
				end, "webhook", "disconnectid")

				webhookFolder.Toggle(true, true)

discord.statusLabels["Discord graph"]=graphFolder.AddLabel("Discord graph | Idle")
				graphFolder.AddSwitch("Enabled", function(n)
					discord.status("Discord graph",n and "Idle" or "Off")
					discord:GraphStart(n or webhook2.dashboard)
					watchAlerts(n)
				end, "webhook", "graph")

				graphFolder.AddSwitch("Natro Macro Branding", nil, "webhook", "natro")
				local graphUrlBox = nil

				graphUrlBox = graphFolder.AddTextBox("Webhook URL", function(graphurl)
					if graphurl == "" or not (not string.find(graphurl, "discord.com/api/webhooks/") and not string.find(graphurl, "discordapp.com/api/webhooks/")) then
						webhook2.graphurl = graphurl
						saveConfig()
					else
						graphUrlBox.Set("")
						ui.Notify("Webhook", "Invalid webhook URL")
					end
				end, webhook2.graphurl, true)

				graphUrlBox.Set(webhook2.graphurl)

				graphFolder.AddButton("Send Test", function()
					local ok,sent,reason=pcall(discord.SendGraph,discord,true,false)
					ui.Notify("Discord graph",ok and sent and "Graph sent." or (ok and reason or "Could not prepare graph."))
				end, 86)

				graphFolder.Toggle(true, true)

discord.statusLabels["GumTune account"]=dashboardFolder.AddLabel("GumTune account | Idle")
				discord.statusLabels["GumTune graph"]=dashboardFolder.AddLabel("GumTune graph | Idle")
				dashboardFolder.AddSwitch("Enabled", function(enabled)
					if not enabled then discord.syncTicket=nil discord.pendingKey=nil end
					discord.status("GumTune account",enabled and "Idle" or "Off")
					discord.status("GumTune graph",enabled and "Idle" or "Off")
					discord:GraphStart(enabled or webhook2.graph)
					watchAlerts(enabled)

					if not (not enabled or inventory.start) then
						pcall(discord.Items)
					end

					if not enabled or threads:Get("dashboard") then
						if not enabled then
							threads:Cancel("dashboard")
						end
					else
						threads:Add("dashboard", function()
							while true do
								discord:SendDashboard()
								task.wait(240)
							end
						end)
					end
				end, "webhook", "dashboard")

				dashboardFolder.AddTextBox("API Key", function(n)
discord.updateKey(n)

					saveConfig()
				end, webhook2.key, true)

				local function manualDashboard(graphOnly)
					local title=graphOnly and "Dashboard graph" or "Dashboard sync"
					if not webhook2.dashboard or not string.find(webhook2.key or "","%S") then
						ui.Notify(title,"Enable Dashboard and enter your API key first.")
						return
					end
					if state.disconnect then ui.Notify(title,"Disconnected.") return end
					if graphOnly and (not discord.hourstart or not discord.graph or not next(discord.graph.honey_12h or {})) then
						ui.Notify(title,"Waiting for the first honey sample.")
						return
					end
					if discord.manualBusy then ui.Notify(title,"Send in progress.") return end
					if not graphOnly and os.clock()-(discord.lastManualSync or -10)<10 then
						ui.Notify(title,"Wait 10s between sends.")
						return
					end
					discord.manualBusy=true
					if not graphOnly then discord.lastManualSync=os.clock() end
					task.spawn(function()
						local ok,sent,reason=pcall(function()
							if graphOnly then return discord:SendGraph(true,true) end
							return discord:SendDashboard()
						end)
						discord.manualBusy=false
						if ok and sent then
							ui.Notify(title,graphOnly and "Graph sent." or "Dashboard synced.")
						else
							ui.Notify(title,"Send failed. "..(ok and reason or "Check your connection and settings."))
						end
					end)
				end
				dashboardFolder.AddButton("Send Graph Now",function() manualDashboard(true) end,150)
				dashboardFolder.AddButton("Sync Dashboard Now",function() manualDashboard(false) end,170)
				dashboardFolder.AddLabel("Made by rosegoldisntgay")

				dashboardFolder.AddButton("Copy Link", function()
					setclipboard("https://gumtune.net")
					ui.Notify("Dashboard", "Copied dashboard link to clipboard")
				end, 86)

				dashboardFolder.Toggle(true, true)
			end

			do
				local config = controls.config
				local Movement = config.AddFolder("Movement")
				local Settings = config.AddFolder("Settings", true)
				controls.themesFolder = config.AddFolder("Themes")
				controls["Theme"] = controls.themesFolder.AddDropdown("Theme", { "Default", "Christmas", "Blue Ocean", "Green Forest", "Honey", "Purple Bliss", "Halloween" }, nil, function(name)
					state.theme.apply(name)
				end, "themes", "selected", { Width = 250 })

				do
					local Appearance = config.AddFolder("Appearance")
					Appearance.AddLabel("UI color (RGB) - saves to this config")

					local function colorChanged()
						cfg.look.custom = true
						saveConfig()
						uiLook.apply(cfg.look)
					end

					Appearance.AddSlider("Red", colorChanged, 0, 255, "look", "r")
					Appearance.AddSlider("Green", colorChanged, 0, 255, "look", "g")
					Appearance.AddSlider("Blue", colorChanged, 0, 255, "look", "b")

					Appearance.AddTextBox("Background Image ID", function(text)
						text = string.gsub(text, "%s", "")

						if tonumber(text) then
							text = "rbxassetid://" .. text
						end

						cfg.look.background = text
						saveConfig()
						uiLook.apply(cfg.look)
						ui.Notify("Appearance", text == "" and "Background removed" or "Background set to " .. text)
					end, cfg.look.background ~= "" and cfg.look.background or nil, true)

					Appearance.AddTextBox("Title Bar Text", function(text)
						cfg.look.title = text
						saveConfig()
						uiLook.apply(cfg.look)
					end, cfg.look.title ~= "" and cfg.look.title or nil, true)

					Appearance.AddButton("Reset Appearance", function()
						cfg.look.custom = false
						cfg.look.r, cfg.look.g, cfg.look.b = 0, 0, 0
						cfg.look.background = ""
						cfg.look.title = ""
						saveConfig()
						uiLook.apply(cfg.look)
						ui.Notify("Appearance", "Reset to default (sliders update after reloading)")
					end, 120)
				end

				local cannonSwitch = nil
				local jumpSwitch = nil
				local gliderSwitch = nil
				local gliderHopSwitch = nil
				local tweenSpeedSlider = nil

				if state.tweenLocked then
					cfg.vars.movement = "Walk"
					if type(cfg.detected) == "table" then
						cfg.detected.background = false
						cfg.detected.fastshowertween = false
						cfg.detected.fastcoconuttween = false
						cfg.detected.fastraretween = false
					end
				end

				if state.walkSpeedLocked then
					cfg.vars.walkspeedenabled = false
					cfg.vars.walkdynamic = false
					threads:Cancel("walkspeed")
				end

				if state.tweenLocked or state.walkSpeedLocked or state.hoppingLocked then
					local lockParts = {}
					if state.tweenLocked then
						table.insert(lockParts, "Tween")
					end
					if state.walkSpeedLocked then
						table.insert(lockParts, "Walk Speed")
					end
					if state.hoppingLocked then
						table.insert(lockParts, "Hopping")
					end
					Movement.AddLabel("Safe mode: " .. table.concat(lockParts, ", ") .. " hidden/locked")
				end

				local Movement2 = nil
				if not state.tweenLocked then
					Movement2 = Movement.AddDropdown("Movement", { "Tween", "Walk" }, nil, function(newMovement, oldMovement)
						if cannonSwitch then
							if oldMovement ~= newMovement and threads:Get("Autofarm") then
								threads:Cancel("Autofarm")
								stopMovement()

								if not state.stop and not (not cfg.autofarm.enabled or threads:Get("Autofarm")) then
									threads:Add("Autofarm", autofarmLoop)
								end
							end

							local beeGate = workspace.Gates:FindFirstChild("15 Bee Gate")

							if beeGate then
								beeGate.Frame.CanCollide = false
							end

							local isWalk = newMovement == "Walk"
							cannonSwitch.SetVisible(isWalk)
							jumpSwitch.SetVisible(isWalk)
							if gliderSwitch then
								gliderSwitch.SetVisible(isWalk)
							end
							if gliderHopSwitch then
								gliderHopSwitch.SetVisible(isWalk)
							end
							if tweenSpeedSlider then
								tweenSpeedSlider.SetVisible(not isWalk)
							end
							Movement.Refresh()

							pcall(function()
								UserSettings().GameSettings.TouchCameraMovementMode = 1
							end)

							if newMovement ~= "Tween" then
								if not (oldMovement ~= "Tween" or newMovement ~= "Walk") then
									pcall(function()
										for n, n in ipairs(workspace.Decorations["Diamond Mask Hall"]:GetChildren()) do
											if n:FindFirstChild("TouchInterest") then
												n.CanTouch = true
											end
										end

										workspace.RetroEvent.RetroChallengePortal.Trigger.CanTouch = true
										workspace.Decorations["30BeeZone"].Pit.CanTouch = true
									end)
								end
							else
								pcall(function()
									for n, n in ipairs(workspace.Decorations["Diamond Mask Hall"]:GetChildren()) do
										if n:FindFirstChild("TouchInterest") then
											n.CanTouch = false
										end
									end

									workspace.RetroEvent.RetroChallengePortal.Trigger.CanTouch = false
									workspace.Decorations["30BeeZone"].Pit.CanTouch = false
								end)
							end
						end
					end, "vars", "movement", { Width = 250 })
				else
					local beeGate = workspace.Gates:FindFirstChild("15 Bee Gate")
					if beeGate then
						beeGate.Frame.CanCollide = false
					end
					pcall(function()
						UserSettings().GameSettings.TouchCameraMovementMode = 1
						for _, dec in ipairs(workspace.Decorations["Diamond Mask Hall"]:GetChildren()) do
							if dec:FindFirstChild("TouchInterest") then
								dec.CanTouch = true
							end
						end
						workspace.RetroEvent.RetroChallengePortal.Trigger.CanTouch = true
						workspace.Decorations["30BeeZone"].Pit.CanTouch = true
					end)
				end

				if cfg.vars.movement == "Tween" then
					cfg.vars.cannon = false
					cfg.vars.jumpshortcuts = false
					cfg.vars.glidershortcuts = false
					cfg.vars.gliderhop = false
				end

				cannonSwitch = Movement.AddSwitch("Use Red Cannon", function(n)
					setCannonPaths(n)
				end, "vars", "cannon")

				jumpSwitch = Movement.AddSwitch("Use Jump Shortcuts", function(n)
					setJumpPaths(n)
				end, "vars", "jumpshortcuts")

				gliderSwitch = Movement.AddSwitch("Use Glider Shortcuts", function(n)
					if state.gliderNav and state.gliderNav.setPaths then
						state.gliderNav.setPaths(n)
					end
				end, "vars", "glidershortcuts", {
					Tooltip = "Adds 36 verified open-air downhill Glider edges (live 3D raycast checked)\n(e.g. Rose <-> Strawberry, Polar Bear, 35-Zone/Coconut -> Red Cannon, MTop -> Stump)\nplus valley/slope glides, fall-to-glide catch, mid-air upgrades & controlled landings.",
				})

				gliderHopSwitch = Movement.AddSwitch("Glider Hop (Flat Walk)", nil, "vars", "gliderhop", {
					Tooltip = "Chained jump-glides across open flat & gently sloped walks when Glider is >10% faster\nthan current WalkSpeed (adapts to JumpPower, checks ceiling/shoulders/floor).",
				})

				controls["Use Red Cannon"] = cannonSwitch
				local walkSpeedSlider = nil
				local multiplierSlider = nil
				local dynamicSpeedSwitch = nil

				if cfg.vars.walkspeed > 90 then
					cfg.vars.walkspeed = 90
				end

				if cfg.vars.tweenspeed > 40 and _G.unlocktween ~= true then
					cfg.vars.tweenspeed = 40
				end

				if not state.walkSpeedLocked then
					Movement.AddSwitch("Enable Walk Speed", function(enabled)
						if not enabled or state.walkSpeedLocked then
							threads:Cancel("walkspeed")
						else
							threads:Add("walkspeed", function()
								while task.wait(0.1) do
									if state.walkSpeedLocked then
										break
									end
									if not cfg.vars.walkdynamic then
										local walkspeed = cfg.vars.walkspeed

										if getHumanoid().WalkSpeed < walkspeed then
											local walkspeed2 = cfg.vars.walkspeed
											getHumanoid().WalkSpeed = walkspeed2
											continue
										end
									end

									if cfg.vars.walkdynamic then
										local modifiers = gameApi:Cache({ "ModifierCaches", "Value" })

										if not (not modifiers or not modifiers.PlayerMovespeed or not modifiers.PlayerMovespeed._) then
											local walkSpeed = modifiers.PlayerMovespeed._ * cfg.vars.walkspeed2

											if cfg.vars.walkspeed < walkSpeed then
												walkSpeed = cfg.vars.walkspeed
											end

											if getHumanoid().WalkSpeed < walkSpeed then
												getHumanoid().WalkSpeed = walkSpeed
											end
										end
									end
								end
							end)
						end
					end, "vars", "walkspeedenabled")

					dynamicSpeedSwitch = Movement.AddSwitch("Dynamic Walk Speed", function(n)
						if walkSpeedSlider then
							walkSpeedSlider.SetTitle(n and "Maximum Walk Speed" or "Walk Speed")
							multiplierSlider.SetVisible(n)
							Movement.Refresh()
						end
					end, "vars", "walkdynamic")

					walkSpeedSlider = Movement.AddSlider("Walk Speed", nil, 30, 90, "vars", "walkspeed", { Left = true })
					multiplierSlider = Movement.AddSlider("Walk Speed Multiplier", nil, 1, 2, "vars", "walkspeed2", { Left = true, Decimal = true })
				end

				if not state.tweenLocked then
					tweenSpeedSlider = Movement.AddSlider("Tween Speed", function()
						if threads:Get("Autofarm") then
							threads:Cancel("Autofarm")
							stopMovement()

							if not state.stop and cfg.autofarm.enabled and not threads:Get("Autofarm") then
								threads:Add("Autofarm", autofarmLoop)
							end
						end
					end, 1, _G.unlocktween and 40 or 40, "vars", "tweenspeed", { Left = true })
				end

				if not state.tweenLocked and not state.walkSpeedLocked then
					Movement.AddLabel("Speeds above 70 and 8 are not recommended")
					Movement.AddLabel("If your character is sliding or stuck on ledges change it")
				end
				Movement.Toggle(true, true)
				if dynamicSpeedSwitch then
					dynamicSpeedSwitch.Set(cfg.vars.walkdynamic)
				end
				if Movement2 then
					Movement2.Set(cfg.vars.movement)
				end

				Movement.AddButton("Copy Discord", function()
					setclipboard("discord.gg/syncrypt")
					ui.Notify("Discord", "Copied the invite! (discord.gg/syncrypt)")
				end, 96)

				Movement.Toggle(true)
				local config2 = state.config
				local now = nil

				local configDropdown = Settings.AddDropdown("Selected Config", nil, nil, function(n)
					config2 = n
				end)

				configDropdown.SetValue(config2)

				for _, configPath in ipairs(listfiles("atlas")) do
					local normalizedPath = string.gsub(configPath, "\\", "/")

					if not (normalizedPath == "atlas/default.json" or normalizedPath == "atlas/default.json" or not string.find(normalizedPath, ".json")) then
						local add = configDropdown.Add
						local configName = string.gsub(string.gsub(normalizedPath, "atlas/", ""), ".json", "")
						add(configName)
					end
				end

				Settings.AddTextBox("Autoload For Username", function(username)
					if username ~= "" then
						writefile("atlas-" .. username .. ".json", config2 .. ".json")
						ui.Notify("Config", "Set autoload for " .. username .. " to " .. config2)
					else
						ui.Notify("Config", "Invalid username")
					end
				end, nil, nil, { Clear = true, Size = 200 })

				Settings.AddTextBox("Rename Config", function(config3)
					if config3 == "" or string.lower(config3) == "default" then
						ui.Notify("Config", "Invalid config name")
					elseif string.len(config3) > 50 then
						ui.Notify("Config", "Config name too long")
					elseif not isfile("atlas/" .. config2 .. ".json") then
						ui.Notify("Config", "Config not found")
					else
						configDropdown.Remove(config2)
						configDropdown.Add(config3)
						writefile("atlas/" .. config3 .. ".json", readfile("atlas/" .. config2 .. ".json"))
						delfile("atlas/" .. config2 .. ".json")

						if state.config == config2 then
							state.config = config3
							writefile("atlas-" .. localPlayer.Name .. ".json", config3 .. ".json")
						end

						config2 = config3
						configDropdown.SetValue(config3)
						ui.Notify("Config", "Renamed config to " .. config3)
					end
				end, nil, nil, { Clear = true, Size = 200 })

				Settings.AddButton("Export Config To Clipboard", function()
					if not isfile("atlas/" .. config2 .. ".json") then
						ui.Notify("Config", "Config not found")
					else
						local ok, result = pcall(HttpService.JSONDecode, HttpService, readfile("atlas/" .. config2 .. ".json"))

						if not ok then
							warn(result)
							ui.Notify("Config Error", "Failed to load config")
						else
							result.webhook = {}
							result.detected = {}
							result.toys.stackselect = false
							result.toys.discardselect = false
							setclipboard(HttpService:JSONEncode(result))
							ui.Notify("Config", "Exported config " .. config2 .. " to clipboard")
						end
					end
				end, 175)

				Settings.AddButton("Delete Config", function()
					if not isfile("atlas/" .. config2 .. ".json") then
						ui.Notify("Config", "Config not found")
					elseif state.config ~= config2 then
						if not now or os.clock() - now > 5 then
							now = os.clock()
							ui.Notify("Config Warning", "Are you sure you want to delete\nconfig " .. config2 .. "?")
						else
							configDropdown.Remove(config2)
							configDropdown.SetValue(state.config)
							delfile("atlas/" .. config2 .. ".json")
							ui.Notify("Config", "Deleted config " .. config2)
						end
					else
						ui.Notify("Config", "Cannot delete currently loaded config")
					end
				end, 96)

				Settings.AddButton("Load Config", function()
					if not isfile("atlas/" .. config2 .. ".json") then
						ui.Notify("Config", "Config not found")
					else
						writefile("atlas-" .. localPlayer.Name .. ".json", config2 .. ".json")
						task.wait(0.1)

						-- Re-execute the script from the GitHub repository (SCRIPT_URL, same as server hopping)
						local chunk, loadError
						local okGet, source = pcall(game.HttpGet, game, SCRIPT_URL)

						if okGet and type(source) == "string" and #source > 0 then
							chunk, loadError = loadstring(source)
						else
							loadError = source
						end

						if not chunk then
							ui.Notify("Config", "Selected " .. config2 .. ". Couldn't reload (" .. tostring(loadError) .. "), re-execute manually.")
							return
						end

						-- spawn on its own thread so it survives the old UI being destroyed
						task.spawn(chunk)
					end
				end, 86)

				Settings.AddHorizontalAlignment(10)

				Settings.AddDropdown("Create Config", { "Default", "Blue", "Red" }, nil, function(presetType)
					local fileName = "Preset 1.json"

					while isfile("atlas/" .. fileName) do
						fileName = string.gsub(fileName, "%d", function(n)
							return tonumber(n) + 1
						end)
					end

					if presetType == "Default" then
						writefile("atlas/" .. fileName, readfile("atlas/default.json"))
					elseif presetType ~= "Blue" then
						if presetType == "Red" then
							writefile("atlas/" .. fileName, game:HttpGet(getUrl("configred.json")))
						end
					else
						writefile("atlas/" .. fileName, game:HttpGet(getUrl("configblue.json")))
					end

					ui.Notify("Config", "Created config " .. string.gsub(fileName, ".json", ""))
					local add = configDropdown.Add
					local baseName = string.gsub(fileName, ".json", "")
					add(baseName)
				end)

				Settings.AddTextBox("Import Config", function(configJson)
					if configJson == "" or not string.find(configJson, "{") or not string.find(configJson, "}") then
						ui.Notify("Config", "Invalid config data")
					else
						local ok, result = pcall(HttpService.JSONDecode, HttpService, configJson)

						if not ok then
							warn(result)
							ui.Notify("Config Error", "Failed to import config")
							return
						end

						local fileName = "Preset 1.json"

						while isfile("atlas/" .. fileName) do
							fileName = string.gsub(fileName, "%d", function(n)
								return tonumber(n) + 1
							end)
						end

						result.webhook = nil
						result.detected = nil

						if result.toys then
							result.toys.stackselect = nil
						end

						if result.toys then
							result.toys.discardselect = nil
						end

						local add = configDropdown.Add
						local baseName = string.gsub(fileName, ".json", "")
						add(baseName)
						writefile("atlas/" .. fileName, HttpService:JSONEncode(result))
						ui.Notify("Config", "Imported config as " .. string.gsub(fileName, ".json", ""))
					end
				end, nil, nil, { Clear = true, Size = 200 })

				Settings.Toggle(true, true)
			end

			do
				local debug_ = controls.debug
				local Debug = debug_.AddFolder("Debug")
				local antiLagFolder = debug_.AddFolder("Anti Lag", true)
				local detectedFolder = not state.tweenLocked and debug_.AddFolder("Detected Features") or nil

				Debug.AddSwitch("Anonymous Mode", function(enabled)
					if not state.hive then
						return
					end
					local text = state.hive.Display.Gui.Frame.OwnerName.Text

					if not enabled or text == "Atlas" then
						if not enabled and text == "Atlas" then
							for _, child in ipairs(workspace.Honeycombs:GetChildren()) do
								local value = child.Owner.Value
								child.Display.Gui.Frame.OwnerName.Text = value and value.Name or ""
							end

							for _, child in ipairs(workspace.HivePlatforms:GetChildren()) do
								local Circle = child:FindFirstChild("Circle")
								local value = child.PlayerRef.Value

								if Circle then
									Circle.SurfaceGui.TextLabel.Text = value and value.Name or ""
								end
							end
						end
					else
						for _, child in ipairs(workspace.Honeycombs:GetChildren()) do
							child.Display.Gui.Frame.OwnerName.Text = "Atlas"
						end

						for _, child in ipairs(workspace.HivePlatforms:GetChildren()) do
							local Circle = child:FindFirstChild("Circle")

							if Circle then
								Circle.SurfaceGui.TextLabel.Text = "Atlas"
							end
						end
					end
				end, "misc", "anonymous", { Tooltip = "This hides names at hives (client side)" })

				Debug.AddSwitch("Farm Multiple Fields", function(enabled)
					if not enabled or controls["Field 2"].IsVisible() then
						if not enabled and controls["Field 2"].IsVisible() then
							controls.Field.SetTitle("Field")
							controls.Field.SetValue(cfg.autofarm.field1)
							controls["Field 2"].SetVisible(false)
							controls["Field 3"].SetVisible(false)
							controls["Field Interval"].SetVisible(false)
							controls.Farming.Refresh()
						end
					else
						controls.Field.SetTitle("Field 1")
						controls.Field.SetValue(cfg.autofarm.field1)
						controls["Field 2"].SetVisible(true)
						controls["Field 3"].SetVisible(true)
						controls["Field Interval"].SetVisible(true)
						controls.Farming.Refresh()
					end
				end, "misc", "farmmultiplefields")

				Debug.AddSwitch("Mobile Toggle Button", function(n)
					ScreenGui.Button.Visible = n
				end, "misc", "mobiletoggle")

				Debug.AddSwitch("Disable Roblox Leave Menu", function(n)
					if not n then
						connections:Cancel("noleavemenu")
						return
					end

					if connections:Get("noleavemenu") then
						return
					end

					local ok, page = pcall(function()
						return getService("CoreGui").RobloxGui.SettingsClippingShield.SettingsShield.MenuContainer.Page.PageViewClipper.PageView.PageViewInnerFrame
					end)

					if not ok or not page then
						ui.Notify("Disable Roblox Leave Menu", "Could not find the Roblox menu")
						return
					end

					connections:Add("noleavemenu", RunService.Heartbeat:Connect(function()
						local leavePage = page:FindFirstChild("LeaveGamePage")

						if leavePage then
							leavePage.Visible = false
						end
					end))
				end, "misc", "noleavemenu", { Tooltip = "Hides the Leave Game page in the\nRoblox menu so you can't leave by accident" })

				Debug.AddSwitch("Show Atlas Console", function(n)
					logger.toggle(n)
				end, "misc", "console")

				Debug.AddSwitch("Show Activity HUD", function(n)
					if logger.toggleHud then
						logger.toggleHud(n)
					end
				end, "misc", "bughud", { Tooltip = "Live actions, movement, FPS and stalls.\nRecord / Stop saves a timestamped log in atlas." })

				if cfg.misc.bughud and logger.toggleHud then
					logger.toggleHud(true)
				end

				local now = nil
				local rejoinSwitch = nil

				rejoinSwitch = Debug.AddSwitch("Auto Rejoin", function(enabled)
					if not (not enabled or not rejoinSwitch or not (not now or not not (os.clock() - now > 5))) then
						now = os.clock()
						rejoinSwitch.Set(false)

						ui.Notify("Auto Rejoin", [[If you join a vip from a link you will rejoin a
public server.
Are you sure you want to enable it?]])
					end
				end, "misc", "autorejoin2", { Tooltip = "You need to have atlas in your\nautoexec folder" })

				Debug.Toggle(true)

				antiLagFolder.AddSwitch("Hide Tokens", function(n)
					if n then
						if not tokenSys.install() and tokenPriority then
							ui.Notify("Hide Tokens", "Failed to hook function:\n" .. tostring(tokenSys.hookError or "unknown error"))
							return
						end

						local collectibles = workspace:FindFirstChild("Collectibles")

						if collectibles then
							-- Preserve permanent hidden map tokens in workspace.Collectibles; only clear temporary field tokens
							local b26 = state and state.beesmas26
							for _, child in ipairs(collectibles:GetChildren()) do
								if not (b26 and b26.isProtectedHiddenCollectible and b26.isProtectedHiddenCollectible(child)) then
									child:Destroy()
								end
							end
						end
					end
				end, "antilag", "tokens", { Hook = true })

				antiLagFolder.AddSwitch("Only Hide Honey Tokens", nil, "antilag", "honeytokens", { Tooltip = "Requires Hide Tokens" })

				antiLagFolder.AddSwitch("Hide Particles", function(n)
					if n then
						local n, p = pcall(function()
							local o = require(ReplicatedStorage.LocalAmulets).CreatePlayerAmulets

							if not isfunctionhooked(o) then
								hookfunction(o, function()
								end)

								tokenFilter.list[o] = true
							end

							local o = require(ReplicatedStorage.LocalFX).ClientRun

							if not isfunctionhooked(o) then
								local l

								l = hookfunction(o, function(...)
									local G = { ... }
									local u, y = G[1], G[2]
									if not u or not y or not tracked or tokenFilter:LocalFX(u, y) then
										return l(...)
									end
								end)

								tokenFilter.list[o] = true
								state.precise = true
							end
						end)

						if not n then
							ui.Notify("Hide Particles", "Failed to hook function:\n" .. tostring(p))
						end
					end
				end, "antilag", "particles", { Hook = true })

				antiLagFolder.AddSwitch("Hide Precise Targets", function(n)
					if n then
						local n, p = pcall(function()
							local O = require(ReplicatedStorage.LocalFX).ClientRun

							if not isfunctionhooked(O) then
								local P

								P = hookfunction(O, function(...)
									local H = { ... }
									local G, L = H[1], H[2]
									if not G or not L or not tracked or tokenFilter:LocalFX(G, L) then
										return P(...)
									end
								end)

								tokenFilter.list[O] = true
								state.precise = true
							end
						end)

						if not n then
							ui.Notify("Hide Precise Targets", "Failed to hook function:\n" .. tostring(p))
						end
					end
				end, "antilag", "precise", { Hook = true })

				antiLagFolder.AddSwitch("Hide Duped Tokens", function(n)
					if n then
						local n, p = pcall(function()
							local y = require(ReplicatedStorage.DupedTokensAnimator)

							if not isfunctionhooked(y.Spawn) then
								local P

								P = hookfunction(y.Spawn, function(H)
									if not H or not tracked then
										return P(H)
									else
										tokenFilter:DupedTokenSpawn(H)
									end
								end)

								tokenFilter.list[y.Spawn] = true
								local P

								P = hookfunction(y.Destroy, function(H, Z)
									if not H or not tracked then
										return P(H, Z)
									else
										tokenFilter.DupedTokenDestroy(H)
									end
								end)

								tokenFilter.list[y.Destroy] = true
								local P

								P = hookfunction(y.Charge, function(H)
									if not H or not tracked then
										return P(H)
									else
										tokenFilter.DupedTokenCharge(H)
									end
								end)

								tokenFilter.list[y.Charge] = true
								local P

								P = hookfunction(y.Uncharge, function(O)
									if not O or not tracked then
										return P(O)
									else
										tokenFilter.DupedTokenUncharge(O)
									end
								end)

								tokenFilter.list[y.Uncharge] = true
								local P = workspace.Camera:FindFirstChild("DupedTokens")

								if P then
									P:Destroy()
									tracked.dupedbear = {}
									tracked.dupedsmiley = {}
									tracked.dupedtokens = {}
								end
							end
						end)

						if not n then
							ui.Notify("Hide Duped Tokens", "Failed to hook function:\n" .. tostring(p))
						end
					end
				end, "antilag", "dupedtokens", { Hook = true })

				antiLagFolder.AddSwitch("Hide Marks", function(n)
					if n then
						local n, p = pcall(function()
							local L = require(ReplicatedStorage.ClientScripts.Listeners.StationsListener).Actions

							if not isfunctionhooked(L.Spawn) then
								local origSpawn

								origSpawn = hookfunction(L.Spawn, function(u)
									if tracked then
										tokenFilter.StationSpawn(u)
									else
										return origSpawn(u)
									end
								end)

								local origDestroy

								origDestroy = hookfunction(L.AnimDestroy, function(u)
									if tracked then
										if type(u) == "table" and u.Id ~= nil then
											tracked.precisemark[u.Id] = nil
											tracked.marks[u.Id] = nil
										end
									else
										return origDestroy(u)
									end
								end)

								tokenFilter.list[L.AnimDestroy] = true
								tokenFilter.list[L.Spawn] = true
								local l = workspace:FindFirstChild("Stations")

								if l then
									l:Destroy()
									tracked.precisemark = {}
									tracked.marks = {}
								end
							end
						end)

						if not n then
							ui.Notify("Hide Marks", "Failed to hook function:\n" .. tostring(p))
						end
					end
				end, "antilag", "stations", { Hook = true })

				antiLagFolder.AddSwitch("Hide Bees", function(n)
					if n and not connections:Get("bees") then
						for n, n in ipairs(workspace.Bees:GetChildren()) do
							n:Destroy()
						end

						connections:Add("bees", workspace.Bees.ChildAdded:Connect(function(n)
							RunService.Heartbeat:Wait()
							n:Destroy()
						end))
					end
				end, "antilag", "bees")

				antiLagFolder.AddSwitch("Hide Flowers", function(n)
					if n then
						local n = workspace:FindFirstChild("Flowers")

						if n then
							n:Destroy()
						end
					end
				end, "antilag", "flowers")

				antiLagFolder.AddSwitch("Destroy Balloons", function(n)
					if n then
						local n = workspace.Balloons:FindFirstChild("FieldBalloons")

						if n then
							n:Destroy()
						end

						tracked.balloons = {}
					end
				end, "antilag", "balloons")

				local destroyTexturesSwitch = antiLagFolder.AddSwitch("Destroy Textures", function(n)
					if not n then
						cfg.antilag.textures = n
						saveConfig()
					else
						local L = workspace.Toys["Sticker Printer"].StickerPrinterModel
						local y = workspace.Toys["Sticker Stack"].StackModel
						local o = workspace:FindFirstChild("Collectibles")
						local Z = workspace.Particles

						for p, p in ipairs(workspace:GetDescendants()) do
							local P = p.ClassName

							if P == "BasePart" or P == "Part" or P == "WedgePart" or P == "TrussPart" or P == "UnionOperation" or P == "SpawnLocation" then
								if p.CollisionGroup == "BoostBallBarrier" then
									p:Destroy()
								else
									p.Material = Enum.Material.Plastic
									p.Reflectance = 0
								end
							elseif (P == "Decal" or P == "Texture") and p.Texture ~= "rbxassetid://3581259086" and not p:IsDescendantOf(L) and not p:IsDescendantOf(y) and (not state.hive or not p:IsDescendantOf(state.hive)) and (not o or not p:IsDescendantOf(o)) and not p:IsDescendantOf(Z) then
								p:Destroy()
							elseif P == "ParticleEmitter" and p.Name ~= "PuffshroomSpores" and not p:IsDescendantOf(Z) then
								p:Destroy()
							end
						end

						cfg.antilag.textures = n
						saveConfig()
					end
				end)

				antiLagFolder.AddSwitch("Destroy Decorations", function(n)
					if n then
						local n = workspace:FindFirstChild("Amulets")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Shell Amulets")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Stickbug Amulets")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("BallArrowFolder")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("BoostBalls")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Campsite")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("ClassicMinigame")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Cubs")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Faces")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("FieldDecos")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Frame")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Frogs")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Goo")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Paths")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Invisible Walls")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Leaderboards")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Territories")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("TheGamesEvent")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("TheGames_WideBanners")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Bee Bear Hive")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Noob Bear")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("OnettNPC")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Pro Bear")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Top Bear")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("BuckoAtHQ")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("RileyAtHQ")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Honey")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Lion")

						if n then
							n:Destroy()
						end

						local n = workspace:FindFirstChild("Map")

						if n then
							local L = n:FindFirstChild("Fences")

							if L then
								n.Fences:Destroy()
							end
						end

						local n = workspace:FindFirstChild("HiveDeco")

						if n then
							local L = n:FindFirstChild("HiveModels")

							if L then
								L:Destroy()
							end

							local L = n:FindFirstChild("StickerCanvases")

							if L then
								L:Destroy()
							end
						end

						local n = workspace:FindFirstChild("HivePlatforms")

						if n then
							for L, L in ipairs(n:GetChildren()) do
								for n, n in ipairs(L:GetChildren()) do
									if n.Name == "Platform" then
										n.CanCollide = false
									elseif n.Name ~= "Hive" and n.Name ~= "PlayerRef" then
										n:Destroy()
									end
								end
							end
						end

						local n = workspace:FindFirstChild("Decorations")

						if n then
							local L = n:FindFirstChild("Misc")

							if L then
								for y, y in ipairs(L:GetChildren()) do
									if string.find(y.Name, "Blue Flower") or y.Name == "Bamboo" or y.Name == "Bush" or y.Name == "Mushroom" then
										y:Destroy()
									end
								end
							end

							local L = n:FindFirstChild("35ZoneCave")

							if L then
								L:Destroy()
							end

							local L = n:FindFirstChild("BubbleWandChimney")

							if L then
								L:Destroy()
							end

							local L = n:FindFirstChild("TreatBooth")

							if L then
								L:Destroy()
							end

							local L = n:FindFirstChild("Coconut Field")

							if L then
								L:Destroy()
							end

							local L = n:FindFirstChild("Pepper Patch")

							if L then
								L:Destroy()
							end

							local L = n:FindFirstChild("Pine Tree")

							if L then
								L:Destroy()
							end

							local L = n:FindFirstChild("SpiderCave")

							if L then
								L:Destroy()
							end

							local L = n:FindFirstChild("Petal Shop")

							if L then
								L:Destroy()
							end

							local L = n:FindFirstChild("JumpGames")

							if L then
								L:Destroy()
							end

							local L = n:FindFirstChild("PEggMaze")

							if L then
								L:Destroy()
							end

							for L, L in ipairs(n:GetChildren()) do
								if string.find(L.Name, "Dandelion") or string.find(L.Name, "Clover") or string.find(L.Name, "Rose") or string.find(L.Name, "Sign") or string.find(L.Name, "Glider") or L.Name == "ShopWord" then
									L:Destroy()
								end
							end
						end

						for n, n in ipairs(workspace:GetChildren()) do
							if n.ClassName == "Part" and n.CollisionGroup == "BoostBallBarrier" then
								n:Destroy()
							end
						end

						for n, n in ipairs(removelinks) do
							pathNodes[n] = nil
							pathLinks[n] = nil

							for O, O in pairs(pathLinks) do
								O[n] = nil
							end
						end
					end
				end, "antilag", "decorations")

				destroyTexturesSwitch.Set(cfg.antilag.textures)

				antiLagFolder.AddSwitch("Disable 3D Rendering", function(n)
					RunService:Set3dRenderingEnabled(not n)

					if n then
						local n = Instance.new("Frame")
						n.Size = UDim2.new(1, 0, 1, 0)
						n.BackgroundColor3 = Color3.new(0, 0, 0)
						n.BorderSizePixel = 0
						n.ZIndex = 0
						n.Parent = ScreenGui
					else
						local n = ScreenGui:FindFirstChild("Frame")

						if n then
							n:Destroy()
						end
					end
				end, "antilag", "norender")

				antiLagFolder.AddSwitch("Hide Other Players", function(n)
					local function hidePlayer(player)
						if player == localPlayer then
							return
						end

						if player.Character then
							player.Character:Destroy()
						end

						connections:Cancel("antilagchar" .. player.UserId)
						connections:Add("antilagchar" .. player.UserId, player.CharacterAdded:Connect(function(character)
							character:Destroy()
						end))
					end

					if n and not connections:Get("antilagplayers") then
						for _, player in game.Players:GetPlayers() do
							hidePlayer(player)
						end

						connections:Add("antilagplayers", game.Players.PlayerAdded:Connect(hidePlayer))
						connections:Add("antilagplayers2", game.Players.PlayerRemoving:Connect(function(player)
							connections:Cancel("antilagchar" .. player.UserId)
						end))
					elseif not n then
						connections:Cancel("antilagplayers")
						connections:Cancel("antilagplayers2")

						for _, player in game.Players:GetPlayers() do
							connections:Cancel("antilagchar" .. player.UserId)
						end
					end
				end, "antilag", "players")

				antiLagFolder.AddSwitch("Hide BSS UI", function(n)
					localPlayer.PlayerGui.ScreenGui.Enabled = not n
				end, "antilag", "bssui")

				antiLagFolder.AddSwitch("Anti Lag", function(enabled)
					if not (not enabled or connections:Get("antilag")) then
						settings().Rendering.QualityLevel = "Level01"
						workspace.Terrain.WaterWaveSize = 0
						workspace.Terrain.WaterWaveSpeed = 0
						workspace.Terrain.WaterReflectance = 0
						workspace.Terrain.WaterTransparency = 0
						Lighting.GlobalShadows = false
						Lighting.FogEnd = math.huge
						Lighting.FogStart = math.huge
						Lighting.Brightness = 0

						connections:Add("antilag", Lighting.Changed:Connect(function()
							Lighting.GlobalShadows = false
							Lighting.FogEnd = math.huge
							Lighting.FogStart = math.huge
							Lighting.Brightness = 0
						end))

						gameApi:Event("PlayerSettingsEvent", "PollenPopUps", false)
					end
				end, "antilag", "main")

				antiLagFolder.Toggle(true, true)
				if detectedFolder then
				detectedFolder.AddLabel("Use this at your own risk")
				local now2 = nil

				local function flyTo(target, trackedCategory)
					local now3, reachedNear = os.clock()
					local rootPart = getRootPart()
					local humanoid = getHumanoid()

					for _, child in ipairs(rootPart:GetChildren()) do
						if child.ClassName == "AlignPosition" or child.ClassName == "AlignOrientation" then
							child:Destroy()
						end
					end

					humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
					local AlignPosition = Instance.new("AlignPosition")
					AlignPosition.Mode = Enum.PositionAlignmentMode.OneAttachment
					AlignPosition.Attachment0 = rootPart.RootAttachment
					AlignPosition.Responsiveness = 200
					AlignPosition.MaxForce = math.huge
					AlignPosition.MaxVelocity = 300
					AlignPosition.Position = target.Position
					AlignPosition.Parent = rootPart
					local AlignOrientation = Instance.new("AlignOrientation")
					AlignOrientation.Attachment0 = rootPart.RootAttachment
					AlignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
					AlignOrientation.RigidityEnabled = true
					AlignOrientation.CFrame = rootPart.CFrame
					AlignOrientation.Parent = rootPart
					humanoid:ChangeState(Enum.HumanoidStateType.Physics)

					while true do
						if not state.fasttween then
							if not RunService.Heartbeat:Wait() then
								return
							end

							if not reachedNear and distanceTo(target.Position, true) < 4 then
								humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
								reachedNear = true
							end

							if not ((target.Name == true or target.Parent) and (target.Name ~= true or tracked[trackedCategory][target])) then
								break
							end

							if not ((wait and 5 or 3) < os.clock() - now3) then
								continue
							end
							break
						else
							return
						end
					end

					AlignPosition:Destroy()
					AlignOrientation:Destroy()
					tracked[trackedCategory][target] = nil
				end

				local bgFastSwitch = nil
				bgFastSwitch = detectedFolder.AddSwitch("Run without autofarm", function(enabled)
					if state.tweenLocked and enabled then
						threads:Cancel("fasttween")
						if bgFastSwitch then
							bgFastSwitch.Set(false)
						end
						ui.Notify("Tween Locked", "Fast Tween is temporarily locked for safety.")
						return
					end
					if not enabled or not (not state.stop and not threads:Get("fasttween")) then
						if not enabled then
							threads:Cancel("fasttween")
						end
					else
						threads:Add("fasttween", function()
							while RunService.Heartbeat:Wait() do
								if not state.stop and not state.fasttween and not cfg.autofarm.enabled then
									if getHumanoid().Health == 0 then
										localPlayer.CharacterAdded:Wait()
										task.wait(1)
									end

									local field = getFieldAt(getRootPart().Position)
									local nearest = nil
									local flying = nil

									if cfg.autofarm.farmcombococonuts then
										local comboamount = cfg.autofarm.comboamount
										local comboamount2 = tracked.comboamount
										local ok = comboamount == 0 or not comboamount2

										if not ok then
											local time = comboamount2.time
											ok = os.clock() - time > 30 or comboamount2.amount < comboamount
										end

										if ok then
											for k in pairs(tracked.combococonuts) do
												if getFieldAt(k.Position) == field then
													local distance = distanceTo(k.Position, true)

													if not nearest or distance < nearest.d then
														nearest = { d = distance, v = k }
													end
												end
											end

											if nearest then
												local nearestTarget = nearest.v

												if comboamount ~= 0 then
													tracked.comboamount = {
														time = os.clock(),
														amount = nearestTarget.Name == true and nearestTarget.Points or tonumber(string.match(nearestTarget.GuiAttach.Gui.TextLabel.Text, "%d+")) or 1,
													}
												end

												flying = true
												flyTo(nearestTarget, "combococonuts")
											end
										end
									end

									if not flying and not (not cfg.detected.fastshowertween or not cfg.autofarm.farmshowers) then
										for k in pairs(tracked.showers) do
											local start = k.Name == true and k.Start or k.Transparency

											if (not nearest or start < nearest.t) and getFieldAt(k.Position) == field then
												nearest = { t = start, v = k }
											end
										end

										if nearest then
											flying = true
											flyTo(nearest.v, "showers")
										end
									end

									if not flying and not (not cfg.detected.fastcoconuttween or not cfg.autofarm.farmcoconuts and (not cfg.convert.coconut or not (cfg.convert.coconutAt <= localPlayer.CoreStats.Pollen.Value / localPlayer.CoreStats.Capacity.Value * 100))) then
										for k in pairs(tracked.coconuts) do
											local start = k.Name == true and k.Start or k.Transparency

											if (not nearest or start < nearest.t) and getFieldAt(k.Position) == field then
												nearest = { t = start, v = k }
											end
										end

										if nearest then
											flyTo(nearest.v, "coconuts")
										end
									end
								end
							end
						end)
					end
				end, "detected", "background")

				local fastShowerSwitch = nil

				fastShowerSwitch = detectedFolder.AddSwitch("Fast Shower Tween", function(n)
					if state.tweenLocked and n and fastShowerSwitch then
						fastShowerSwitch.Set(false)
						ui.Notify("Tween Locked", "Fast Shower Tween is temporarily locked for safety.")
						return
					end
					if n and fastShowerSwitch and (not now2 or os.clock() - now2 > 4) then
						now2 = os.clock()
						fastShowerSwitch.Set(false)
						ui.Notify("Fast Shower Tween", "This feature is detected and can get you reset.\nAre you sure you want to enable it?")
					end
				end, "detected", "fastshowertween")

				local fastCoconutSwitch = nil

				fastCoconutSwitch = detectedFolder.AddSwitch("Fast Coconut Tween", function(n)
					if state.tweenLocked and n and fastCoconutSwitch then
						fastCoconutSwitch.Set(false)
						ui.Notify("Tween Locked", "Fast Coconut Tween is temporarily locked for safety.")
						return
					end
					if n and fastCoconutSwitch and (not now2 or os.clock() - now2 > 4) then
						now2 = os.clock()
						fastCoconutSwitch.Set(false)
						ui.Notify("Fast Coconut Tween", "This feature is detected and can get you reset.\nAre you sure you want to enable it?")
					end
				end, "detected", "fastcoconuttween")

				local fastRareSwitch = nil

				fastRareSwitch = detectedFolder.AddSwitch("Fast Tween To Rares", function(n)
					if state.tweenLocked and n and fastRareSwitch then
						fastRareSwitch.Set(false)
						ui.Notify("Tween Locked", "Fast Tween To Rares is temporarily locked for safety.")
						return
					end
					if n and fastRareSwitch and (not now2 or os.clock() - now2 > 4) then
						now2 = os.clock()
						fastRareSwitch.Set(false)
						ui.Notify("Fast Tween To Rares", "This feature is detected and can get you reset.\nAre you sure you want to enable it?")
					end
				end, "detected", "fastraretween")

				local eggIconIds = {
					Sticker = "Sticker",
					["Gold Egg"] = "1471849394",
					["Diamond Egg"] = "1471850677",
					["Mythic Egg"] = "4520739302",
					["Gifted Gold Egg"] = "1987255318",
					["Gifted Diamond Egg"] = "1987257040",
					["Gifted Mythic Egg"] = "6134473023",
					["Star Egg"] = "2007771339",
					["Gingerbread Bear"] = "6077173317",
					["Tropical Drink"] = "3835877932",
					["Marshmallow Bee"] = "3027672238",
					["Super Smoothie"] = "5144657109",
					["Purple Potion"] = "4935580111",
					["Loaded Dice"] = "8055428094",
					["Caustic Wax"] = "8277781666",
					["Swirled Wax"] = "8277783113",
					Turpentine = "8310376128",
					Neonberry = "4483267595",
					["Cloud Vial"] = "3030569073",
					["Blue Extract"] = "2495936060",
					["Red Extract"] = "2495935291",
					["Star Treat"] = "2028603146",
					["Star Jelly"] = "2319943273",
					["Magic Bean"] = "2529092020",
					Enzymes = "2584584968",
					Glitter = "2542899798",
					Glue = "2504978518",
					Oil = "2545746569",
					["Rune Shards"] = "104576490572761",
					["Slot Swapper"] = "109523888477729",
					["Bloom Shaker"] = "102919124614648",
					["Nectar Shower Vial"] = "131089799487446",
					["Choose-A-Mythic Egg"] = "136537739343771",
				}

				detectedFolder.AddDropdown("Rares List", eggIconIds, true, function(selectedRares)
					local rares = state.rares

					for k, iconId in pairs(eggIconIds) do
						rares[iconId] = selectedRares[k] and true or nil
					end
				end, "detected", "rares", { Multiple = true })

				detectedFolder.Toggle(true, true)
				else
					threads:Cancel("fasttween")
				end
			end

			boot.ready = true
			return
		end
	end
end

task.wait(2)

local function decoyMain()
	local decoyKey = string.rep(" ", 8)

	local function bitCombine(operandLeft, operandRight)
		local placeValue = 1
		local combined = 0

		while operandLeft > 0 and operandRight > 0 do
			local leftBit = operandLeft % 2
			local rightBit = operandRight % 2

			if leftBit ~= rightBit then
				combined += placeValue
			end

			operandLeft = (operandLeft - leftBit) / 2
			operandRight = (operandRight - rightBit) / 2
			placeValue *= 2
		end

		if operandLeft < operandRight then
			operandLeft = operandRight
		end

		while operandLeft > 0 do
			local remainingBit = operandLeft % 2

			if remainingBit > 0 then
				combined += placeValue
			end

			operandLeft = (operandLeft - remainingBit) / 2
			placeValue *= 2
		end

		return combined
	end

	local function extractBits(sourceValue, lowBit, highBit)
		if highBit then
			local extracted = sourceValue / 2 ^ (lowBit - 1) % 2 ^ (highBit - 1 - (lowBit - 1) + 1)
			return extracted - extracted % 1
		end
		local bitMask = 2 ^ (lowBit - 1)
		return sourceValue % (bitMask + bitMask) >= bitMask and 1 or 0
	end

	local function readUint32()
		local byteA, byteB, byteC, byteD = string.byte(decoyKey, 1, 4)
		return bitCombine(byteD, 64) * 16777216 + bitCombine(byteC, 32) * 65536 + bitCombine(byteB, 16) * 256 + bitCombine(byteA, 8)
	end

	local function readDouble()
		local lowWord = readUint32()
		local highWord = readUint32()
		local implicitBit = 1
		local mantissa = extractBits(highWord, 1, 20) * 4294967296 + lowWord
		local exponent = extractBits(highWord, 21, 31)
		local sign = -1 ^ extractBits(highWord, 32)

		if exponent ~= 0 then
			if exponent == 2047 then
				return mantissa == 0 and sign * 1 / 0 or sign * 0 / 0
			end
		else
			if mantissa == 0 then
				return sign * 0
			end
			exponent = 1
			implicitBit = 0
		end

		return sign * 2 ^ (exponent - 1023) * (implicitBit + mantissa / 4503599627370496)
	end

	local function decoyLoop()
		local startIndex = 1
		local entryCount = readUint32()
		local decodedTable, v132, v133, v134, v135, v136, v137

		if not (1 <= 0) then
			if startIndex <= entryCount then
				while true do
					decodedTable = {}

					for i = 0, 255 do
						v132 = bitCombine
						decodedTable[bitCombine(readUint32(), readUint32())] = v132(readUint32(), readUint32())
						v133 = bitCombine
						decodedTable[bitCombine(readUint32(), readUint32())] = v133(readUint32(), readUint32())
					end

					for i = 1, readUint32() do
						for i2 = 0, 255 do
							v134 = readDouble() and readUint32()
							v135 = decodedTable[readDouble()] or bitCombine(readDouble(), readDouble())
							decodedTable[v134] = v135
							v136 = readUint32()
							v137 = readDouble() and readDouble()
							decodedTable[v136] = v137
							decodedTable[extractBits(readDouble(), readUint32())] = { readDouble(), readUint32() }
						end
					end
				end
			end
		elseif startIndex >= entryCount then
			while true do
				decodedTable = {}

				for i = 0, 255 do
					v132 = bitCombine
					decodedTable[bitCombine(readUint32(), readUint32())] = v132(readUint32(), readUint32())
					v133 = bitCombine
					decodedTable[bitCombine(readUint32(), readUint32())] = v133(readUint32(), readUint32())
				end

				for i = 1, readUint32() do
					for i2 = 0, 255 do
						v134 = readDouble() and readUint32()
						v135 = decodedTable[readDouble()] or bitCombine(readDouble(), readDouble())
						decodedTable[v134] = v135
						v136 = readUint32()
						v137 = readDouble() and readDouble()
						decodedTable[v136] = v137
						decodedTable[extractBits(readDouble(), readUint32())] = { readDouble(), readUint32() }
					end
				end
			end
		end

		return bitCombine(readDouble(), readUint32())
	end

	while decoyLoop() do
		decoyLoop()
	end
end

decoyMain()
cfg = nil
cache = nil
state = nil
threadCount = nil
secureCall = nil
remoteData = nil
questData = nil
logger = nil
monsterSpawners = nil
gameApi = nil
toyUse = nil
inventory = nil
ui = nil
mobileToggleButton = nil
currentField = nil
position = nil
currentFieldName = nil
vector = nil
tracked = nil
pathNodes = nil
pathLinks = nil
cannonLinks = nil
jumpLinks = nil
handlers = nil
buffs = nil
handleAmuletPopup = nil
nextMoveTime = nil
collectObject = nil
end

local ok, problem = pcall(runAtlas, ...)
if not boot.ready then
	if boot.dispose then pcall(boot.dispose) end
	if boot.gui then
		pcall(function() boot.gui:Destroy() end)
		if _G.atlas == boot.gui then _G.atlas = nil end
	end
	if ok and boot.gui then warn("[Atlas] Initialization stopped before the UI was ready.") end
end
releaseLoad()
if not ok then error(problem, 0) end
