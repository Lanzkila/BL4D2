::CRAZY_JOCKEYS_V_ACTIVE <- true;

::CrazyJokVIS <-
{
	// Base Health Constants
	JOCKEY_AQUA_HEALTH_BASE = 245,
	JOCKEY_BLUE_HEALTH_BASE = 105,
	JOCKEY_DARK_GREEN_HEALTH_BASE = 225,
	JOCKEY_YELLOW_GREEN_HEALTH_BASE = 225,
	JOCKEY_BLACK_HEALTH_BASE = 150,
	JOCKEY_ORANGE_HEALTH_BASE = 95,
	JOCKEY_MAGENTA_HEALTH_BASE = 200,
	JOCKEY_ROCKET_HEALTH_BASE = 230,
	JOCKEY_GRAY_HEALTH_BASE = 240,
	JOCKEY_VIOLET_HEALTH_BASE = 235,
	JOCKEY_YELLOW_HEALTH_BASE = 220,
	JOCKEY_CYAN_HEALTH_BASE = 230,
	JOCKEY_TANK_HEALTH_BASE = 2400,
	JOCKEY_DEFAULT_HEALTH_BASE = 375,

	// Base Speed Multiplier Constants
	JOCKEY_AQUA_SPEED_BASE = 1.5,
	JOCKEY_BLUE_SPEED_BASE = 3.3,
	JOCKEY_DARK_GREEN_SPEED_BASE = 1.3,
	JOCKEY_YELLOW_GREEN_SPEED_BASE = 0.7,
	JOCKEY_BLACK_SPEED_BASE = 0.55,
	JOCKEY_ORANGE_SPEED_BASE = 1.2,
	JOCKEY_MAGENTA_SPEED_BASE = 0.65,
	JOCKEY_ROCKET_SPEED_BASE = 1.3,
	JOCKEY_GRAY_SPEED_BASE = 1.3,
	JOCKEY_VIOLET_SPEED_BASE = 1.0,
	JOCKEY_YELLOW_SPEED_BASE = 0.7,
	JOCKEY_CYAN_SPEED_BASE = 1.2,
	JOCKEY_TANK_SPEED_BASE = 1.1,
	JOCKEY_DEFAULT_SPEED_BASE = 1.0,

	// Base Jump Force Constants (REBALANCED)
	JOCKEY_AQUA_JUMP_FORCE_BASE = 350.0,
	JOCKEY_BLUE_JUMP_FORCE_BASE = 350.0,
	JOCKEY_DARK_GREEN_JUMP_FORCE_BASE = 350.0,
	JOCKEY_YELLOW_GREEN_JUMP_FORCE_BASE = 350.0,
	JOCKEY_BLACK_JUMP_FORCE_BASE = 100.0,
	JOCKEY_ORANGE_JUMP_FORCE_BASE = 250.0,
	JOCKEY_MAGENTA_JUMP_FORCE_BASE = 350.0,
	JOCKEY_ROCKET_JUMP_FORCE_BASE = 375.0,
	JOCKEY_GRAY_JUMP_FORCE_BASE = 375.0,
	JOCKEY_VIOLET_JUMP_FORCE_BASE = 400.0,
	JOCKEY_YELLOW_JUMP_FORCE_BASE = 350.0,
	JOCKEY_CYAN_JUMP_FORCE_BASE = 350.0,
	JOCKEY_TANK_JUMP_FORCE_BASE = 5.0,
	JOCKEY_DEFAULT_JUMP_FORCE_BASE = 400.0,

	// Base Gravity Multiplier Constants (NEW & REBALANCED)
	JOCKEY_AQUA_GRAVITY_BASE = 0.7,
	JOCKEY_BLUE_GRAVITY_BASE = 0.8,
	JOCKEY_DARK_GREEN_GRAVITY_BASE = 1.4,
	JOCKEY_YELLOW_GREEN_GRAVITY_BASE = 1.6,
	JOCKEY_BLACK_GRAVITY_BASE = 2.0,
	JOCKEY_ORANGE_GRAVITY_BASE = 1.8,
	JOCKEY_MAGENTA_GRAVITY_BASE = 1.4,
	JOCKEY_ROCKET_GRAVITY_BASE = 1.2,
	JOCKEY_GRAY_GRAVITY_BASE = 0.9,
	JOCKEY_VIOLET_GRAVITY_BASE = 1.0,
	JOCKEY_YELLOW_GRAVITY_BASE = 1.6,
	JOCKEY_CYAN_GRAVITY_BASE = 1.4,
	JOCKEY_TANK_GRAVITY_BASE = 2.5,
	JOCKEY_DEFAULT_GRAVITY_BASE = 1.0,

	// Difficulty Configuration
	DIFFICULTY_MULTIPLIERS_VIS = {
		easy = {
			health = 0.75,
			speed = 0.8,
			damage = 0.7,
			glow_distance = 200.0,
			explosion_radius = 0.7,
			explosion_force = 0.7,
			incap_at_ledge = true
		},
		normal = {
			health = 1.0,
			speed = 1.0,
			damage = 1.0,
			glow_distance = 300.0,
			explosion_radius = 1.0,
			explosion_force = 1.0,
			incap_at_ledge = true
		},
		hard = {
			health = 1.3,
			speed = 1.2,
			damage = 1.3,
			glow_distance = 400.0,
			explosion_radius = 1.2,
			explosion_force = 1.2,
			incap_at_ledge = false
		},
		impossible = {
			health = 1.6,
			speed = 1.4,
			damage = 1.6,
			glow_distance = 500.0,
			explosion_radius = 1.4,
			explosion_force = 1.4,
			incap_at_ledge = false
		}
	},

	DIFFICULTY_MULTIPLIERS_VIS_JOCKEYSTORM = {
		easy = {
			health = 0.4,
			speed = 0.5,
			damage = 1.0,
			glow_distance = 200.0,
			explosion_radius = 0.4,
			explosion_force = 0.7,
			incap_at_ledge = true
		},
		normal = {
			health = 0.55,
			speed = 0.65,
			damage = 1.2,
			glow_distance = 300.0,
			explosion_radius = 0.6,
			explosion_force = 1.2,
			incap_at_ledge = false
		},
		hard = {
			health = 0.65,
			speed = 0.75,
			damage = 1.5,
			glow_distance = 400.0,
			explosion_radius = 0.8,
			explosion_force = 1.4,
			incap_at_ledge = false
		},
		impossible = {
			health = 0.8,
			speed = 0.85,
			damage = 1.8,
			glow_distance = 500.0,
			explosion_radius = 0.85,
			explosion_force = 1.6,
			incap_at_ledge = false
		}
	},

	// Versus Mode Configuration
	VERSUS_MULTIPLIERS_VIS = {
		health = 1.2,
		speed = 0.8,
		damage = 1.1,
		glow_distance = 460.0,
		explosion_radius = 1.7,
		explosion_force = 1.2,
		incap_at_ledge = false
	},

	VERSUS_MULTIPLIERS_VIS_MUTVS = {
		health = 1.4,
		speed = 1.2,
		damage = 1.8,
		glow_distance = 500.0,
		explosion_radius = 1.6,
		explosion_force = 1.4,
		incap_at_ledge = false
	},

	VERSUS_MULTIPLIERS_VIS_JOCKEYSTORMVS = {
		health = 1.0,
		speed = 0.8,
		damage = 1.3,
		glow_distance = 320.0,
		explosion_radius = 1.4,
		explosion_force = 1.3,
		incap_at_ledge = false
	},

	// Variant Probabilities for Versus Mode (Normalized to 1.0)
	JOCKEY_VARIANT_PROBABILITIES_VIS_VERSUS = {
        DARK_GREEN = 0.14,
        VIOLET = 0.0,
        GRAY = 0.075,
        ROCKET = 0.10,
        AQUA = 0.115,
        YELLOW = 0.0,
        ORANGE = 0.09,
        YELLOW_GREEN = 0.125,
        CYAN = 0.10,
        BLUE = 0.115,
        TANK = 0.065,
        MAGENTA = 0.05,
        BLACK = 0.025,
        DEFAULT = 0.0
    },

    JOCKEY_VARIANT_PROBABILITIES_VIS_MUTVS = {
        DARK_GREEN = 0.11,
        VIOLET = 0.0,
        GRAY = 0.075,
        ROCKET = 0.10,
        AQUA = 0.11,
        YELLOW = 0.0,
        ORANGE = 0.085,
        YELLOW_GREEN = 0.125,
        CYAN = 0.10,
        BLUE = 0.11,
        TANK = 0.075,
        MAGENTA = 0.06,
        BLACK = 0.05,
        DEFAULT = 0.0
    },

    JOCKEY_VARIANT_PROBABILITIES_VIS_JOCKEYSTORMVS = {
        DARK_GREEN = 0.175,
        VIOLET = 0.0,
        GRAY = 0.05,
        ROCKET = 0.08,
        AQUA = 0.12,
        YELLOW = 0.0,
        ORANGE = 0.105,
        YELLOW_GREEN = 0.165,
        CYAN = 0.105,
        BLUE = 0.115,
        TANK = 0.02,
        MAGENTA = 0.04,
        BLACK = 0.025,
        DEFAULT = 0.0
    },

    JOCKEY_VARIANT_PROBABILITIES_VIS_JOCKEYSTORM = {
        DARK_GREEN = 0.18,
        VIOLET = 0.0,
        GRAY = 0.055,
        ROCKET = 0.105,
        AQUA = 0.11,
        YELLOW = 0.0,
        ORANGE = 0.10,
        YELLOW_GREEN = 0.165,
        CYAN = 0.115,
        BLUE = 0.09,
        TANK = 0.015,
        MAGENTA = 0.04,
        BLACK = 0.025,
        DEFAULT = 0.0
    },

    JOCKEY_VARIANT_PROBABILITIES_VIS = {
        DARK_GREEN = 0.105,
        VIOLET = 0.0,
        GRAY = 0.09,
        ROCKET = 0.10,
        AQUA = 0.115,
        YELLOW = 0.0,
        ORANGE = 0.10,
        YELLOW_GREEN = 0.105,
        CYAN = 0.10,
        BLUE = 0.10,
        TANK = 0.075,
        MAGENTA = 0.06,
        BLACK = 0.05,
        DEFAULT = 0.0
    },

	// General Configuration
	GLOW_DISTANCE_UNITS = 300.0,
	STUN_DURATION = 5.0,
	BLINK_INTERVAL = 0.1,
	GLOW_ALTERNATE_INTERVAL = 2.0,
	CYAN_JOCKEY_DISARM_INTERVAL = 2.0,
	
	// Tank Variant Configuration
	TANK_JOCKEY_PUNCH_HORIZONTAL_FORCE = 700,
	TANK_JOCKEY_PUNCH_VERTICAL_FORCE = 420,
	TANK_JOCKEY_VERSUS_LIFESPAN = 40.0,

	// Ghost Variant Preview Configuration
	GHOST_VARIANT_PREVIEW_INTERVAL = 1.0,
	GHOST_RESPAWN_HEALTH_RETENTION = true,

	// RGB Color Configuration (Easy-to-edit RGB format)
	RGB_PRINCIPAL_GLOW = "rgb(255, 0, 0)",
	RGB_SECONDARY_GLOW = "rgb(255, 255, 0)",
	RGB_VARIANT_GLOW_AQUA = "rgb(0, 255, 255)",
	RGB_VARIANT_GLOW_BLUE = "rgb(0, 0, 255)",
	RGB_VARIANT_BLINK_AQUA = "rgb(255, 255, 0)",
	RGB_VARIANT_BLINK_BLUE = "rgb(255, 255, 0)",
	RGB_VARIANT_GLOW_DARK_GREEN = "rgb(43, 112, 25)",
	RGB_VARIANT_GLOW_YELLOW_GREEN = "rgb(0, 255, 136)",
	RGB_VARIANT_BLINK_DARK_GREEN = "rgb(255, 255, 0)",
	RGB_VARIANT_BLINK_YELLOW_GREEN = "rgb(255, 0, 0)",
	RGB_VARIANT_GLOW_BLACK = "rgb(84, 5, 8)",
	RGB_VARIANT_BLINK_BLACK = "rgb(255, 53, 24)",
	RGB_VARIANT_GLOW_ORANGE = "rgb(235, 68, 67)",
	RGB_VARIANT_BLINK_ORANGE = "rgb(0, 255, 136)",
	RGB_VARIANT_GLOW_MAGENTA = "rgb(255, 0, 255)",
	RGB_VARIANT_BLINK_MAGENTA = "rgb(0, 183, 255)",
	RGB_VARIANT_GLOW_GRAY = "rgb(192, 192, 192)",
	RGB_VARIANT_BLINK_GRAY = "rgb(219, 5, 105)",
	RGB_VARIANT_GLOW_ROCKET = "rgb(255, 0, 0)",
	RGB_VARIANT_BLINK_ROCKET = "rgb(255, 100, 0)",
	RGB_VARIANT_GLOW_VIOLET = "rgb(92, 13, 92)",
	RGB_VARIANT_BLINK_VIOLET = "rgb(36, 255, 244)",
	RGB_VARIANT_GLOW_YELLOW = "rgb(186, 180, 19)",
	RGB_VARIANT_BLINK_YELLOW = "rgb(128, 25, 128)",
	RGB_VARIANT_GLOW_CYAN = "rgb(0, 110, 255)",
	RGB_VARIANT_BLINK_CYAN = "rgb(255, 100, 0)",
	RGB_VARIANT_GLOW_TANK = "rgb(139, 69, 19)",
	RGB_VARIANT_BLINK_TANK = "rgb(255, 0, 0)",

	// Converted glow colors (internal use - automatically calculated)
	PRINCIPAL_GLOW_COLOR = 255,
	SECONDARY_GLOW_COLOR = 65535,
	JOCKEY_VARIANT_GLOW_AQUA = 16776960,
	JOCKEY_VARIANT_GLOW_BLUE = 16711680,
	JOCKEY_VARIANT_BLINK_AQUA = 65535,
	JOCKEY_VARIANT_BLINK_BLUE = 65535,
	JOCKEY_VARIANT_GLOW_DARK_GREEN = 32768,
	JOCKEY_VARIANT_GLOW_YELLOW_GREEN = 32896,
	JOCKEY_VARIANT_BLINK_DARK_GREEN = 65535,
	JOCKEY_VARIANT_BLINK_YELLOW_GREEN = 255,
	JOCKEY_VARIANT_GLOW_BLACK = 525624,
	JOCKEY_VARIANT_BLINK_BLACK = 1585919,
	JOCKEY_VARIANT_GLOW_ORANGE = 42239,
	JOCKEY_VARIANT_BLINK_ORANGE = 255,
	JOCKEY_VARIANT_GLOW_MAGENTA = 16711935,
	JOCKEY_VARIANT_BLINK_MAGENTA = 65280,
	JOCKEY_VARIANT_GLOW_GRAY = 8421504,
	JOCKEY_VARIANT_BLINK_GRAY = 8421504,
	JOCKEY_VARIANT_GLOW_ROCKET = 255,
	JOCKEY_VARIANT_BLINK_ROCKET = 42239,
	JOCKEY_VARIANT_GLOW_VIOLET = 16711935,
	JOCKEY_VARIANT_BLINK_VIOLET = 8388736,
	JOCKEY_VARIANT_GLOW_YELLOW = 32896,
	JOCKEY_VARIANT_BLINK_YELLOW = 32768,
	JOCKEY_VARIANT_GLOW_CYAN = 0, // Set at runtime
	JOCKEY_VARIANT_BLINK_CYAN = 0, // Set at runtime
	JOCKEY_VARIANT_GLOW_TANK = 0, // Set at runtime
	JOCKEY_VARIANT_BLINK_TANK = 0, // Set at runtime

	// Global Variables for Jockey Variants
	JOCKEY_VARIANT_AQUA = 0,
	JOCKEY_VARIANT_BLUE = 1,
	JOCKEY_VARIANT_DARK_GREEN = 2,
	JOCKEY_VARIANT_YELLOW_GREEN = 3,
	JOCKEY_VARIANT_BLACK = 4,
	JOCKEY_VARIANT_ORANGE = 5,
	JOCKEY_VARIANT_MAGENTA = 6,
	JOCKEY_VARIANT_ROCKET = 7,
	JOCKEY_VARIANT_GRAY = 8,
	JOCKEY_VARIANT_VIOLET = 9,
	JOCKEY_VARIANT_YELLOW = 10,
	JOCKEY_VARIANT_DEFAULT = 11,
	JOCKEY_VARIANT_CYAN = 12,
	JOCKEY_VARIANT_TANK = 13,

	// Global Jockey Damage Configuration
	JOCKEY_GLOBAL_CRAWL_DAMAGE = 6,
	JOCKEY_GLOBAL_CRAWL_DAMAGE_BASE = 6,
	JOCKEY_GLOBAL_MOUNT_DAMAGE = 1.0,
	JOCKEY_GLOBAL_MOUNT_DAMAGE_BASE = 1.0,
	JOCKEY_GLOBAL_MOUNT_DAMAGE_INTERVAL = 0.5,
	JOCKEY_GLOBAL_CLAW_RANGE = 95.0,
	JOCKEY_GLOBAL_LEAP_RANGE = 150,
	JOCKEY_GLOBAL_LEAP_TIME = 0.1,
	JOCKEY_GLOBAL_AIR_SPEED = 600,

	// Global Jockey Behavior Configuration
	JOCKEY_SHOULD_INCAP_AT_LEDGE = false,

	// Director Control: Global Jockey Spawn Variables
	JOCKEY_MAX_COUNT = 10,
	JOCKEY_SPEED = 250,
	JOCKEY_SPAWN_INTERVAL_MIN = 5,
	JOCKEY_SPAWN_INTERVAL_MAX = 15,
	JOCKEY_GHOST_DELAY_MIN = 15,
	JOCKEY_GHOST_DELAY_MAX = 20,

	// Jockey Gameplay: Pounce & Leap Mechanics (COOLDOWN CHANGED)
	JOCKEY_LEAP_COOLDOWN = 1.2,
	JOCKEY_LEAP_COOLDOWN_POST_INCAP = 10.0,
	JOCKEY_LEAP_MAX_DISTANCE = 250.0,
	JOCKEY_LEAP_POWER = 600.0,
	JOCKEY_POUNCE_MAX_ANGLE = 45,
	JOCKEY_LEAP_ATTACH_DISTANCE = 70.0,

	// Jockey Gameplay: Ride Mechanics
	JOCKEY_RIDE_CONTROL = 1.0,
	JOCKEY_RIDE_CONTROL_VARIANCE = 0.0,
	JOCKEY_RIDE_DAMAGE_DELAY = 0.5,
	JOCKEY_MIN_RIDE_SPEED_FACTOR = 1.0,

	// Variant-Specific Stats Configuration (These are now mostly calculated dynamically)
	JOCKEY_AQUA_HEALTH = 225,
	JOCKEY_AQUA_MOVEMENT_SPEED_MULTIPLIER = 1.2,
	JOCKEY_AQUA_JUMP_FORCE = 600.0,
	JOCKEY_AQUA_GRAVITY_MULTIPLIER = 1.0,
	JOCKEY_AQUA_MOUNT_VICTIM_SPEED_FACTOR = 1.5,
	JOCKEY_BLUE_HEALTH = 155,
	JOCKEY_BLUE_MOVEMENT_SPEED_MULTIPLIER = 1.6,
	JOCKEY_BLUE_JUMP_FORCE = 500.0,
	JOCKEY_BLUE_GRAVITY_MULTIPLIER = 1.0,
	JOCKEY_BLUE_MOUNT_VICTIM_SPEED_FACTOR = 2,
	JOCKEY_DARK_GREEN_HEALTH = 175,
	JOCKEY_DARK_GREEN_MOVEMENT_SPEED_MULTIPLIER = 0.8,
	JOCKEY_DARK_GREEN_JUMP_FORCE = 600.0,
	JOCKEY_DARK_GREEN_GRAVITY_MULTIPLIER = 1.6,
	JOCKEY_DARK_GREEN_MOUNT_VICTIM_SPEED_FACTOR = 0.5,
	JOCKEY_YELLOW_GREEN_HEALTH = 175,
	JOCKEY_YELLOW_GREEN_MOVEMENT_SPEED_MULTIPLIER = 0.7,
	JOCKEY_YELLOW_GREEN_JUMP_FORCE = 650.0,
	JOCKEY_YELLOW_GREEN_GRAVITY_MULTIPLIER = 1.8,
	JOCKEY_YELLOW_GREEN_MOUNT_VICTIM_SPEED_FACTOR = 0.3,
	JOCKEY_BLACK_HEALTH = 200,
	JOCKEY_BLACK_MOVEMENT_SPEED_MULTIPLIER = 0.2,
	JOCKEY_BLACK_JUMP_FORCE = 100.0,
	JOCKEY_BLACK_GRAVITY_MULTIPLIER = 2.5,
	JOCKEY_BLACK_MOUNT_VICTIM_SPEED_FACTOR = 0.0,
	JOCKEY_ORANGE_HEALTH = 80,
	JOCKEY_ORANGE_MOVEMENT_SPEED_MULTIPLIER = 0.6,
	JOCKEY_ORANGE_JUMP_FORCE = 500.0,
	JOCKEY_ORANGE_GRAVITY_MULTIPLIER = 1.7,
	JOCKEY_ORANGE_MOUNT_VICTIM_SPEED_FACTOR = 0.4,
	JOCKEY_MAGENTA_HEALTH = 150,
	JOCKEY_MAGENTA_MOVEMENT_SPEED_MULTIPLIER = 0.8,
	JOCKEY_MAGENTA_JUMP_FORCE = 500.0,
	JOCKEY_MAGENTA_GRAVITY_MULTIPLIER = 1.6,
	JOCKEY_MAGENTA_MOUNT_VICTIM_SPEED_FACTOR = 0.2,
	JOCKEY_ROCKET_HEALTH = 180,
	JOCKEY_ROCKET_MOVEMENT_SPEED_MULTIPLIER = 0.9,
	JOCKEY_ROCKET_JUMP_FORCE = 600.0,
	JOCKEY_ROCKET_GRAVITY_MULTIPLIER = 1.5,
	JOCKEY_ROCKET_MOUNT_VICTIM_SPEED_FACTOR = 0.0,
	JOCKEY_GRAY_HEALTH = 190,
	JOCKEY_GRAY_MOVEMENT_SPEED_MULTIPLIER = 1.1,
	JOCKEY_GRAY_JUMP_FORCE = 450.0,
	JOCKEY_GRAY_GRAVITY_MULTIPLIER = 1.0,
	JOCKEY_GRAY_MOUNT_VICTIM_SPEED_FACTOR = 0.7,
	JOCKEY_VIOLET_HEALTH = 185,
	JOCKEY_VIOLET_MOVEMENT_SPEED_MULTIPLIER = 1.0,
	JOCKEY_VIOLET_JUMP_FORCE = 550.0,
	JOCKEY_VIOLET_GRAVITY_MULTIPLIER = 1.0,
	JOCKEY_VIOLET_MOUNT_VICTIM_SPEED_FACTOR = 0.6,
	JOCKEY_YELLOW_HEALTH = 170,
	JOCKEY_YELLOW_MOVEMENT_SPEED_MULTIPLIER = 0.7,
	JOCKEY_YELLOW_JUMP_FORCE = 480.0,
	JOCKEY_YELLOW_GRAVITY_MULTIPLIER = 1.7,
	JOCKEY_YELLOW_MOUNT_VICTIM_SPEED_FACTOR = 0.8,
	JOCKEY_CYAN_HEALTH = 180,
	JOCKEY_CYAN_MOVEMENT_SPEED_MULTIPLIER = 0.8,
	JOCKEY_CYAN_JUMP_FORCE = 500.0,
	JOCKEY_CYAN_GRAVITY_MULTIPLIER = 1.6,
	JOCKEY_CYAN_MOUNT_VICTIM_SPEED_FACTOR = 0.6,
	JOCKEY_TANK_HEALTH = 1800,
	JOCKEY_TANK_MOVEMENT_SPEED_MULTIPLIER = 0.4,
	JOCKEY_TANK_JUMP_FORCE = 0.0,
	JOCKEY_TANK_GRAVITY_MULTIPLIER = 1.0,
	JOCKEY_TANK_MOUNT_VICTIM_SPEED_FACTOR = 0.2,
	JOCKEY_DEFAULT_HEALTH = 325,
	JOCKEY_DEFAULT_MOVEMENT_SPEED_MULTIPLIER = 1.0,
	JOCKEY_DEFAULT_JUMP_FORCE = 400.0,
	JOCKEY_DEFAULT_GRAVITY_MULTIPLIER = 1.0,
	JOCKEY_DEFAULT_MOUNT_VICTIM_SPEED_FACTOR = 0.6,

	// Explosion Configuration for Orange Jockey
	ORANGE_JOCKEY_EXPLOSION_RADIUS = 300,
	ORANGE_JOCKEY_EXPLOSION_RADIUS_BASE = 300,
	ORANGE_JOCKEY_EXPLOSION_DAMAGE = 25,
	ORANGE_JOCKEY_EXPLOSION_DAMAGE_BASE = 25,
	ORANGE_JOCKEY_EXPLOSION_FORCE = 0,
	ORANGE_JOCKEY_EXPLOSION_FORCE_BASE = 0,

	// Rocket Jockey Configuration
	ROCKET_ASCENT_FORCE = 100.0,
	ROCKET_ASCENT_FORCE_BASE = 100.0,
	ROCKET_ASCENT_FORCE_INCREMENT = 15.0,
	ROCKET_ASCENT_FORCE_INCREMENT_BASE = 15.0,
	ROCKET_ASCENT_MAX_FORCE = 800.0,
	ROCKET_ASCENT_MAX_FORCE_BASE = 800.0,
	ROCKET_EXPLOSION_RADIUS = 200,
	ROCKET_EXPLOSION_RADIUS_BASE = 200,
	ROCKET_EXPLOSION_DAMAGE = 50,
	ROCKET_EXPLOSION_DAMAGE_BASE = 50,
	ROCKET_EXPLOSION_FORCE = 400,
	ROCKET_EXPLOSION_FORCE_BASE = 400,

	// Bunny Jockey Config
	BUNNY_JOCKEY_FORCE = 620.0,
	BUNNY_JOCKEY_FORCE_BASE = 610.0,
	bunnyVictims = {},

	// Effect Tracking Dictionaries
	vomitVictims = {},
	rocketJockeys = {},
	incapVictims = {},
	glowTimers = {},
	disarmTimers = {},
	versusTankJockeys = {},
	blackVictims = {},

	// Internal Variables
	jockeyArray = [],
	jockeyVariants = {},
	activeMountedJockeys = {},
	originalVictimSpeeds = {},
	survivorSpawnPosition = null,
	tankJockeyCount = 0,
	originalSwingDuration = null,
	isVersusMode = false,
	isStormActive = false,
	gameMode = "campaing"
	gameMode2 = "campaign"

	// Ghost Variant System
	ghostJockeyVariants = {},
	ghostVariantNotified = {},
	lastGhostCheckTime = 0.0,

	// Sound Precaching Flag
	soundsPrecached = false,

// Checks for ghost jockeys and assigns them a variant preview
// ----------------------------------------------------------------------------------------------------------------------------
function UpdateGhostVariantSystem()
{
    local currentTime = Time();
    if (currentTime - ::CrazyJokVIS.lastGhostCheckTime < ::CrazyJokVIS.GHOST_VARIANT_PREVIEW_INTERVAL)
        return;
    ::CrazyJokVIS.lastGhostCheckTime = currentTime;
    local player = null;
    while (player = Entities.FindByClassname(player, "player"))
    {
        if (player && player.IsValid() && player.IsGhost() && player.GetZombieType() == 5)
        {
            local entityIndex = player.GetEntityIndex();
            local playerName = player.GetPlayerName();
            local key = playerName + "_" + entityIndex;
            
            // --- FIX: Check if key is missing OR if key is present but has no variant ---
            if (!(key in ::CrazyJokVIS.ghostJockeyVariants) || !("variant" in ::CrazyJokVIS.ghostJockeyVariants[key]))
            {
                local variant = ::CrazyJokVIS.SelectJockeyVariant(); // Select a new variant
                local baseHealth = ::CrazyJokVIS.GetVariantBaseHealth(variant);
                
                if (key in ::CrazyJokVIS.ghostJockeyVariants && ::CrazyJokVIS.GHOST_RESPAWN_HEALTH_RETENTION)
                {
                    // Entry from death exists (with health), add the new variant.
                    ::CrazyJokVIS.ghostJockeyVariants[key].variant <- variant;
                    // Use the stored baseHealth for consistency with the stored health
                }
                else
                {
                    // No entry, or no health retention. Create a new entry.
                    local calculatedHealth = ::CrazyJokVIS.CalculateVariantHealthWithMultipliers(variant, baseHealth);
                    ::CrazyJokVIS.ghostJockeyVariants[key] <- { 
                        variant = variant, 
                        health = calculatedHealth,
                        baseHealth = baseHealth
                    };
                }
                ::CrazyJokVIS.ghostVariantNotified[key] <- false;
            }
            // --- END FIX ---
            
            if (!::CrazyJokVIS.ghostVariantNotified[key])
            {
                local variantData = ::CrazyJokVIS.ghostJockeyVariants[key];
                // We must have a variant to notify
                if ("variant" in variantData)
                {
                    ::CrazyJokVIS.NotifyGhostVariant(player, variantData.variant, variantData.baseHealth);
                    ::CrazyJokVIS.ghostVariantNotified[key] = true;
                }
            }
        }
    }
}

// Calculates final health based on base health and game mode/difficulty multipliers
// ----------------------------------------------------------------------------------------------------------------------------
function CalculateVariantHealthWithMultipliers(variant, baseHealth)
{
    local multiplier = 1.0;
    if (!::CrazyJokVIS.isVersusMode)
    {
        local currentDifficulty = Convars.GetStr("z_difficulty").tolower();
        if (currentDifficulty in ::CrazyJokVIS.DIFFICULTY_MULTIPLIERS_VIS)
        {
            multiplier = ::CrazyJokVIS.DIFFICULTY_MULTIPLIERS_VIS[currentDifficulty].health;
        }
        if (currentDifficulty in ::CrazyJokVIS.DIFFICULTY_MULTIPLIERS_VIS_JOCKEYSTORM && ::CrazyJokVIS.gameMode == "jockeystorm_v")
        {
            multiplier = ::CrazyJokVIS.DIFFICULTY_MULTIPLIERS_VIS_JOCKEYSTORM[currentDifficulty].health;
        }
    }
    else
    {
        multiplier = ::CrazyJokVIS.VERSUS_MULTIPLIERS_VIS.health;

		if (::CrazyJokVIS.gameMode == "cjmutvs_v" || ::CrazyJokVIS.gameMode == "cjvan_VS_v")
			multiplier = ::CrazyJokVIS.VERSUS_MULTIPLIERS_VIS_MUTVS.health;

		if (::CrazyJokVIS.gameMode == "jockeystormvs_v")
			multiplier = ::CrazyJokVIS.VERSUS_MULTIPLIERS_VIS_JOCKEYSTORMVS.health;
    }
    
    local calculatedHealth = (baseHealth * multiplier).tointeger();
    if (calculatedHealth < 1) calculatedHealth = 1;
    
    return calculatedHealth;
}

// Sends a chat message to a ghost player detailing their upcoming variant
// ----------------------------------------------------------------------------------------------------------------------------
function NotifyGhostVariant(player, variant, baseHealth)
{
    if (!player || !player.IsValid()) return;
    local variantNames = {
        [::CrazyJokVIS.JOCKEY_VARIANT_AQUA] = "Bunny Jockey (Light Blue)",
        [::CrazyJokVIS.JOCKEY_VARIANT_BLUE] = "Sonic Jockey (Blue)", 
        [::CrazyJokVIS.JOCKEY_VARIANT_DARK_GREEN] = "Boomer Jockey (Dark Green)",
        [::CrazyJokVIS.JOCKEY_VARIANT_YELLOW_GREEN] = "Acid Jockey (Yellow Green)",
        [::CrazyJokVIS.JOCKEY_VARIANT_BLACK] = "Sneaky Jockey (Black)",
        [::CrazyJokVIS.JOCKEY_VARIANT_ORANGE] = "Propane Jockey (Light Red)",
        [::CrazyJokVIS.JOCKEY_VARIANT_MAGENTA] = "Ender-Jockey (Magenta)",
        [::CrazyJokVIS.JOCKEY_VARIANT_ROCKET] = "Rocket Jockey (Red)",
        [::CrazyJokVIS.JOCKEY_VARIANT_GRAY] = "Killer Jockey (Gray)",
        [::CrazyJokVIS.JOCKEY_VARIANT_VIOLET] = "Flicker Jockey (Purple)", 
        [::CrazyJokVIS.JOCKEY_VARIANT_YELLOW] = "Inverted Jockey (Yellow)",
        [::CrazyJokVIS.JOCKEY_VARIANT_CYAN] = "Stealer Jockey (Cyan)",
        [::CrazyJokVIS.JOCKEY_VARIANT_TANK] = "Tank Jockey (Orange)",
        [::CrazyJokVIS.JOCKEY_VARIANT_DEFAULT] = "Default Jockey"
    };
    local variantName = variant in variantNames ? variantNames[variant] : "Unknown Variant";
    local variantColor = "\x04";
    local description = "";
    switch (variant)
    {
        case ::CrazyJokVIS.JOCKEY_VARIANT_AQUA:
            variantColor = "\x03";
            description = "Fast movement, causes the victim to jump constantly";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_BLUE:
            variantColor = "\x03";
            description = "Super speed but low health when mounted";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_TANK:
            variantColor = "\x05";
            description = "High health, powerful punches, DISABLES SHOVES TO EVERY SURVIVOR";
            if (::CrazyJokVIS.isVersusMode) description += " | \x03" + ::CrazyJokVIS.TANK_JOCKEY_VERSUS_LIFESPAN + "s LIFESPAN";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_ORANGE:
            variantColor = "\x03";
            description = "Explodes on death";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_DARK_GREEN:
            variantColor = "\x03";
            description = "Boomer vomit effect on mount";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW_GREEN:
            variantColor = "\x03";
            description = "Creates acid puddles";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_BLACK:
            variantColor = "\x05";
            description = "Teleports to an inaccessible point, INSTAKILL.";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_MAGENTA:
            variantColor = "\x05";
            description = "Teleports survivor to the start";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_ROCKET:
            variantColor = "\x05";
            description = "Rocket launch sequence, high explosion";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_GRAY:
            variantColor = "\x03";
            description = "Instant death on incap.";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_VIOLET:
            variantColor = "\x03";
            description = "Alternating glow when distant";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW:
            variantColor = "\x03";
            description = "Inverted proximity glow";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_CYAN:
            variantColor = "\x03";
            description = "Progressively disarms victims";
            break;
        default:
            description = "Standard stealth jockey with glow";
            break;
    }
    
    local finalHealth = ::CrazyJokVIS.CalculateVariantHealthWithMultipliers(variant, baseHealth);
    ClientPrint(player, 3, "\x04[CRAZY JOCKEYS] \x01You will spawn as: " + variantColor + variantName + "\x01 | Health: \x04" + finalHealth + "\x01 | " + description);
    //::CrazyJokVIS.PlaySoundForPlayer(player, "UI.BeepClear");
}

// Sends a chat message to a player when they spawn, informing them of their variant (NO SOUND)
// ----------------------------------------------------------------------------------------------------------------------------
function NotifySpawnVariant(player, variant)
{
    if (!player || !player.IsValid()) return;
    local variantNames = {
        [::CrazyJokVIS.JOCKEY_VARIANT_AQUA] = "Bunny Jockey (Light Blue)",
        [::CrazyJokVIS.JOCKEY_VARIANT_BLUE] = "Sonic Jockey (Blue)", 
        [::CrazyJokVIS.JOCKEY_VARIANT_DARK_GREEN] = "Boomer Jockey (Dark Green)",
        [::CrazyJokVIS.JOCKEY_VARIANT_YELLOW_GREEN] = "Acid Jockey (Yellow Green)",
        [::CrazyJokVIS.JOCKEY_VARIANT_BLACK] = "Sneaky Jockey (Black)",
        [::CrazyJokVIS.JOCKEY_VARIANT_ORANGE] = "Propane Jockey (Light Red)",
        [::CrazyJokVIS.JOCKEY_VARIANT_MAGENTA] = "Ender-Jockey (Magenta)",
        [::CrazyJokVIS.JOCKEY_VARIANT_ROCKET] = "Rocket Jockey (Red)",
        [::CrazyJokVIS.JOCKEY_VARIANT_GRAY] = "Killer Jockey (Gray)",
        [::CrazyJokVIS.JOCKEY_VARIANT_VIOLET] = "Flicker Jockey (Purple)", 
        [::CrazyJokVIS.JOCKEY_VARIANT_YELLOW] = "Inverted Jockey (Yellow)",
        [::CrazyJokVIS.JOCKEY_VARIANT_CYAN] = "Stealer Jockey (Cyan)",
        [::CrazyJokVIS.JOCKEY_VARIANT_TANK] = "Tank Jockey (Orange)",
        [::CrazyJokVIS.JOCKEY_VARIANT_DEFAULT] = "Default Jockey"
    };
    local variantName = variant in variantNames ? variantNames[variant] : "Unknown Variant";
    local variantColor = "\x04"; // Default color
    local message = "";
    
    switch (variant)
    {
        case ::CrazyJokVIS.JOCKEY_VARIANT_AQUA:
            variantColor = "\x03"; 
            message = "Make them jump!";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_BLUE:
            variantColor = "\x03";
            message = "Gotta Go fast!";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_TANK:
            variantColor = "\x05";
            message = "Smash them!";
            if (::CrazyJokVIS.isVersusMode) message += "\x03 You have " + ::CrazyJokVIS.TANK_JOCKEY_VERSUS_LIFESPAN + "s left. Good luck!";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_ORANGE:
            variantColor = "\x03";
            message = "You will explode on death!";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_DARK_GREEN:
            variantColor = "\x03";
            message = "Vomit on your victim!";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW_GREEN:
            variantColor = "\x03";
            message = "Leave acid puddles!";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_BLACK:
            variantColor = "\x05";
            message = "Teleport your victim to backrooms!";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_MAGENTA:
            variantColor = "\x05";
            message = "Send your victim back to the start!";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_ROCKET:
            variantColor = "\x05";
            message = "Prepare for liftoff!";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_GRAY:
            variantColor = "\x03";
            message = "Incapacitation means death!";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_VIOLET:
            variantColor = "\x03";
            message = "Your glow alternates from afar.";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW:
            variantColor = "\x03";
            message = "Your glow is inverted.";
            break;
        case ::CrazyJokVIS.JOCKEY_VARIANT_CYAN:
            variantColor = "\x03";
            message = "Disarm your victim over time.";
            break;
        default:
            message = "Standard stealth jockey.";
            break;
    }
    
    ClientPrint(player, 3, "\x04[CRAZY JOCKEYS] \x01You spawned as a " + variantColor + variantName + "\x01. " + message);
}

// Retrieves the base health value for a specific variant
// ----------------------------------------------------------------------------------------------------------------------------
function GetVariantBaseHealth(variant)
{
	switch (variant)
	{
		case ::CrazyJokVIS.JOCKEY_VARIANT_AQUA: return ::CrazyJokVIS.JOCKEY_AQUA_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_BLUE: return ::CrazyJokVIS.JOCKEY_BLUE_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_DARK_GREEN: return ::CrazyJokVIS.JOCKEY_DARK_GREEN_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW_GREEN: return ::CrazyJokVIS.JOCKEY_YELLOW_GREEN_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_BLACK: return ::CrazyJokVIS.JOCKEY_BLACK_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_ORANGE: return ::CrazyJokVIS.JOCKEY_ORANGE_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_MAGENTA: return ::CrazyJokVIS.JOCKEY_MAGENTA_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_ROCKET: return ::CrazyJokVIS.JOCKEY_ROCKET_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_GRAY: return ::CrazyJokVIS.JOCKEY_GRAY_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_VIOLET: return ::CrazyJokVIS.JOCKEY_VIOLET_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW: return ::CrazyJokVIS.JOCKEY_YELLOW_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_CYAN: return ::CrazyJokVIS.JOCKEY_CYAN_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_TANK: return ::CrazyJokVIS.JOCKEY_TANK_HEALTH_BASE;
		case ::CrazyJokVIS.JOCKEY_VARIANT_DEFAULT: 
		default: return ::CrazyJokVIS.JOCKEY_DEFAULT_HEALTH_BASE;
	}
}


// Plays a sound for a specific player, trying variants if available
// ----------------------------------------------------------------------------------------------------------------------------
function PlaySoundForPlayer(player, soundName)
{
    if (!player || !player.IsValid()) return;
    local soundVariants = {
        "UI.BeepClear": ["ui/beepclear.wav", "ui/beepclear01.wav", "ui/beepclear02.wav"],
        "UI.BeepWarn": ["ui/beep22.wav", "ui/critical_event_1.wav"],
        "UI.GunDrop": ["ui/gift_pickup.wav"],
        "UI.Arithmetic.Final": ["ui/arithmetic_final.wav", "ui/fireworks_explosion_03.wav"]
    };
    local soundsToTry = [soundName];
    if (soundName in soundVariants)
    {
        soundsToTry = soundVariants[soundName];
    }

    foreach (sound in soundsToTry)
    {
        try
        {
            //g_rr.rr_PlaySoundFile(player, 0, sound, 0, 0, 1, 0);
			EmitSoundOn(sound,player);
            break;
        }
        catch (error)
        {
        }
    }
}

// Applies the pre-assigned variant and health to a jockey when they spawn
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyGhostVariantOnSpawn(player)
{
    if (!player || !player.IsValid()) return false;
    
    local entityIndex = player.GetEntityIndex();
    local playerName = player.GetPlayerName();
    local key = playerName + "_" + entityIndex;
    local foundData = false;
    
    // --- FIX: Use direct key lookup instead of iterating ---
    if (key in ::CrazyJokVIS.ghostJockeyVariants)
    {
        local variantData = ::CrazyJokVIS.ghostJockeyVariants[key];
        
        // Critical check: did we successfully assign a variant in the ghost stage?
        if ("variant" in variantData)
        {
            local variant = variantData.variant;
            local baseHealth = variantData.baseHealth; 
            
            ::CrazyJokVIS.jockeyVariants[player] <- variant;
            
            local finalHealth = 0;
            if (::CrazyJokVIS.GHOST_RESPAWN_HEALTH_RETENTION && "health" in variantData) // Removed health > 0 check, logic is handled by Calculate
            {
                // Use the stored baseHealth to recalculate health based on current multipliers
                finalHealth = ::CrazyJokVIS.CalculateVariantHealthWithMultipliers(variant, baseHealth);
            }
            else
            {
                // Use default calculation
                finalHealth = ::CrazyJokVIS.CalculateVariantHealthWithMultipliers(variant, baseHealth);
            }

            if (finalHealth < 1) finalHealth = 1;
            NetProps.SetPropInt(player, "m_iHealth", finalHealth);
            NetProps.SetPropInt(player, "m_iMaxHealth", finalHealth); 
            
            ::CrazyJokVIS.ghostJockeyVariants.rawdelete(key);
            if (key in ::CrazyJokVIS.ghostVariantNotified)
            {
                ::CrazyJokVIS.ghostVariantNotified.rawdelete(key);
            }
            foundData = true; 
        }
        else
        {
            // Entry existed but had no variant. This shouldn't happen, but delete it.
            ::CrazyJokVIS.ghostJockeyVariants.rawdelete(key);
            if (key in ::CrazyJokVIS.ghostVariantNotified)
            {
                ::CrazyJokVIS.ghostVariantNotified.rawdelete(key);
            }
            foundData = false;
        }
    }
    // --- END FIX ---

    return foundData; // Return whether ghost data was successfully applied
}


// Stores a jockey's variant and health when they die for respawn
// ----------------------------------------------------------------------------------------------------------------------------
function StoreJockeyHealthForRespawn(player)
{
	if (!player || !player.IsValid()) return;
	
	local entityIndex = player.GetEntityIndex();
	local playerName = player.GetPlayerName();
	local key = playerName + "_" + entityIndex;

	// --- FIX: Only store health/baseHealth if retention is on. NEVER store variant. ---
	if (::CrazyJokVIS.GHOST_RESPAWN_HEALTH_RETENTION)
	{
		local variant = player in ::CrazyJokVIS.jockeyVariants ? ::CrazyJokVIS.jockeyVariants[player] : ::CrazyJokVIS.JOCKEY_VARIANT_DEFAULT;
		local health = player.GetHealth(); // Health might be 0 or less
		local baseHealth = ::CrazyJokVIS.GetVariantBaseHealth(variant); // Store base health
		
		// Store health/baseHealth, but NOT variant.
		::CrazyJokVIS.ghostJockeyVariants[key] <- { health = health, baseHealth = baseHealth };
	}
	else
	{
		// No retention, clear the entry so a new one is made from scratch.
		if (key in ::CrazyJokVIS.ghostJockeyVariants)
		{
			::CrazyJokVIS.ghostJockeyVariants.rawdelete(key);
		}
	}
	// --- END FIX ---
	
	// Always reset notification status
	::CrazyJokVIS.ghostVariantNotified[key] <- false;
}


// Updates all variant stats based on the current game difficulty
// ----------------------------------------------------------------------------------------------------------------------------
function UpdateDifficultyStats(difficulty)
{
	local multipliers = ::CrazyJokVIS.DIFFICULTY_MULTIPLIERS_VIS[difficulty];
	if (::CrazyJokVIS.gameMode == "jockeystorm_v")
    {
        multipliers = ::CrazyJokVIS.DIFFICULTY_MULTIPLIERS_VIS_JOCKEYSTORM[difficulty];
	} 
	if (!multipliers)
	{
		multipliers = ::CrazyJokVIS.DIFFICULTY_MULTIPLIERS_VIS["normal"];
		if (::CrazyJokVIS.gameMode == "jockeystorm_v")
        {
            multipliers = ::CrazyJokVIS.DIFFICULTY_MULTIPLIERS_VIS_JOCKEYSTORM["normal"];
        }
	}

	::CrazyJokVIS.GLOW_DISTANCE_UNITS = multipliers.glow_distance;
	::CrazyJokVIS.JOCKEY_SHOULD_INCAP_AT_LEDGE = multipliers.incap_at_ledge;
	
	::CrazyJokVIS.ORANGE_JOCKEY_EXPLOSION_RADIUS = (::CrazyJokVIS.ORANGE_JOCKEY_EXPLOSION_RADIUS_BASE * multipliers.explosion_radius).tointeger();
	::CrazyJokVIS.ORANGE_JOCKEY_EXPLOSION_DAMAGE = (::CrazyJokVIS.ORANGE_JOCKEY_EXPLOSION_DAMAGE_BASE * multipliers.damage).tointeger();
	::CrazyJokVIS.ROCKET_EXPLOSION_RADIUS = (::CrazyJokVIS.ROCKET_EXPLOSION_RADIUS_BASE * multipliers.explosion_radius).tointeger();
	::CrazyJokVIS.ROCKET_EXPLOSION_DAMAGE = (::CrazyJokVIS.ROCKET_EXPLOSION_DAMAGE_BASE * multipliers.damage).tointeger();
	::CrazyJokVIS.ROCKET_EXPLOSION_FORCE = (::CrazyJokVIS.ROCKET_EXPLOSION_FORCE_BASE * multipliers.explosion_force).tointeger();
	
	::CrazyJokVIS.JOCKEY_GLOBAL_CRAWL_DAMAGE = (::CrazyJokVIS.JOCKEY_GLOBAL_CRAWL_DAMAGE_BASE * multipliers.damage).tointeger();
	::CrazyJokVIS.JOCKEY_GLOBAL_MOUNT_DAMAGE = (::CrazyJokVIS.JOCKEY_GLOBAL_MOUNT_DAMAGE_BASE * multipliers.damage);
	
	// Health calculation uses BASE constants
	::CrazyJokVIS.JOCKEY_AQUA_HEALTH = (::CrazyJokVIS.JOCKEY_AQUA_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_BLUE_HEALTH = (::CrazyJokVIS.JOCKEY_BLUE_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_DARK_GREEN_HEALTH = (::CrazyJokVIS.JOCKEY_DARK_GREEN_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_YELLOW_GREEN_HEALTH = (::CrazyJokVIS.JOCKEY_YELLOW_GREEN_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_BLACK_HEALTH = (::CrazyJokVIS.JOCKEY_BLACK_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_ORANGE_HEALTH = (::CrazyJokVIS.JOCKEY_ORANGE_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_MAGENTA_HEALTH = (::CrazyJokVIS.JOCKEY_MAGENTA_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_ROCKET_HEALTH = (::CrazyJokVIS.JOCKEY_ROCKET_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_GRAY_HEALTH = (::CrazyJokVIS.JOCKEY_GRAY_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_VIOLET_HEALTH = (::CrazyJokVIS.JOCKEY_VIOLET_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_YELLOW_HEALTH = (::CrazyJokVIS.JOCKEY_YELLOW_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_CYAN_HEALTH = (::CrazyJokVIS.JOCKEY_CYAN_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_TANK_HEALTH = (::CrazyJokVIS.JOCKEY_TANK_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_DEFAULT_HEALTH = (::CrazyJokVIS.JOCKEY_DEFAULT_HEALTH_BASE * multipliers.health).tointeger();
	
	// Speed calculation uses BASE constants
	::CrazyJokVIS.JOCKEY_AQUA_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_AQUA_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_BLUE_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_BLUE_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_DARK_GREEN_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_DARK_GREEN_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_YELLOW_GREEN_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_YELLOW_GREEN_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_BLACK_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_BLACK_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_ORANGE_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_ORANGE_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_MAGENTA_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_MAGENTA_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_ROCKET_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_ROCKET_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_GRAY_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_GRAY_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_VIOLET_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_VIOLET_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_YELLOW_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_YELLOW_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_CYAN_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_CYAN_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_TANK_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_TANK_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_DEFAULT_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_DEFAULT_SPEED_BASE * multipliers.speed;
	
	// Jump force calculation uses BASE constants
	::CrazyJokVIS.JOCKEY_AQUA_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_AQUA_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_BLUE_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_BLUE_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_DARK_GREEN_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_DARK_GREEN_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_YELLOW_GREEN_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_YELLOW_GREEN_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_BLACK_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_BLACK_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_ORANGE_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_ORANGE_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_MAGENTA_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_MAGENTA_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_ROCKET_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_ROCKET_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_GRAY_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_GRAY_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_VIOLET_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_VIOLET_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_YELLOW_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_YELLOW_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_CYAN_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_CYAN_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_DEFAULT_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_DEFAULT_JUMP_FORCE_BASE * multipliers.speed;

	// Rocket forces also use speed multiplier
	::CrazyJokVIS.ROCKET_ASCENT_FORCE = ::CrazyJokVIS.ROCKET_ASCENT_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.ROCKET_ASCENT_FORCE_INCREMENT = ::CrazyJokVIS.ROCKET_ASCENT_FORCE_INCREMENT_BASE * multipliers.speed;
	::CrazyJokVIS.ROCKET_ASCENT_MAX_FORCE = ::CrazyJokVIS.ROCKET_ASCENT_MAX_FORCE_BASE * multipliers.speed;
	
	::CrazyJokVIS.BUNNY_JOCKEY_FORCE = ::CrazyJokVIS.BUNNY_JOCKEY_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.ApplyGlobalDamageSettings();
}

// Updates all variant stats using the Versus-specific multipliers
// ----------------------------------------------------------------------------------------------------------------------------
function UpdateVersusStats()
{
	local multipliers = ::CrazyJokVIS.VERSUS_MULTIPLIERS_VIS;
	if (::CrazyJokVIS.gameMode == "cjmutvs_v" || ::CrazyJokVIS.gameMode == "cjvan_VS_v")
		multipliers = ::CrazyJokVIS.VERSUS_MULTIPLIERS_VIS_MUTVS;
	if (::CrazyJokVIS.gameMode == "jockeystormvs_v")
		multipliers = ::CrazyJokVIS.VERSUS_MULTIPLIERS_VIS_JOCKEYSTORMVS;

	::CrazyJokVIS.GLOW_DISTANCE_UNITS = multipliers.glow_distance;
	
	::CrazyJokVIS.ORANGE_JOCKEY_EXPLOSION_RADIUS = (::CrazyJokVIS.ORANGE_JOCKEY_EXPLOSION_RADIUS_BASE * multipliers.explosion_radius).tointeger();
	::CrazyJokVIS.ORANGE_JOCKEY_EXPLOSION_DAMAGE = (::CrazyJokVIS.ORANGE_JOCKEY_EXPLOSION_DAMAGE_BASE * multipliers.damage).tointeger();
	::CrazyJokVIS.ROCKET_EXPLOSION_RADIUS = (::CrazyJokVIS.ROCKET_EXPLOSION_RADIUS_BASE * multipliers.explosion_radius).tointeger();
	::CrazyJokVIS.ROCKET_EXPLOSION_DAMAGE = (::CrazyJokVIS.ROCKET_EXPLOSION_DAMAGE_BASE * multipliers.damage).tointeger();
	::CrazyJokVIS.ROCKET_EXPLOSION_FORCE = (::CrazyJokVIS.ROCKET_EXPLOSION_FORCE_BASE * multipliers.explosion_force).tointeger();
	
	::CrazyJokVIS.JOCKEY_GLOBAL_CRAWL_DAMAGE = (::CrazyJokVIS.JOCKEY_GLOBAL_CRAWL_DAMAGE_BASE * multipliers.damage).tointeger();
	::CrazyJokVIS.JOCKEY_GLOBAL_MOUNT_DAMAGE = (::CrazyJokVIS.JOCKEY_GLOBAL_MOUNT_DAMAGE_BASE * multipliers.damage);
	
	// Health calculation uses BASE constants
	::CrazyJokVIS.JOCKEY_AQUA_HEALTH = (::CrazyJokVIS.JOCKEY_AQUA_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_BLUE_HEALTH = (::CrazyJokVIS.JOCKEY_BLUE_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_DARK_GREEN_HEALTH = (::CrazyJokVIS.JOCKEY_DARK_GREEN_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_YELLOW_GREEN_HEALTH = (::CrazyJokVIS.JOCKEY_YELLOW_GREEN_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_BLACK_HEALTH = (::CrazyJokVIS.JOCKEY_BLACK_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_ORANGE_HEALTH = (::CrazyJokVIS.JOCKEY_ORANGE_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_MAGENTA_HEALTH = (::CrazyJokVIS.JOCKEY_MAGENTA_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_ROCKET_HEALTH = (::CrazyJokVIS.JOCKEY_ROCKET_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_GRAY_HEALTH = (::CrazyJokVIS.JOCKEY_GRAY_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_VIOLET_HEALTH = (::CrazyJokVIS.JOCKEY_VIOLET_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_YELLOW_HEALTH = (::CrazyJokVIS.JOCKEY_YELLOW_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_CYAN_HEALTH = (::CrazyJokVIS.JOCKEY_CYAN_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_TANK_HEALTH = (::CrazyJokVIS.JOCKEY_TANK_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJokVIS.JOCKEY_DEFAULT_HEALTH = (::CrazyJokVIS.JOCKEY_DEFAULT_HEALTH_BASE * multipliers.health).tointeger();
	
	// Speed calculation uses BASE constants
	::CrazyJokVIS.JOCKEY_AQUA_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_AQUA_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_BLUE_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_BLUE_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_DARK_GREEN_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_DARK_GREEN_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_YELLOW_GREEN_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_YELLOW_GREEN_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_BLACK_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_BLACK_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_ORANGE_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_ORANGE_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_MAGENTA_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_MAGENTA_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_ROCKET_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_ROCKET_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_GRAY_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_GRAY_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_VIOLET_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_VIOLET_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_YELLOW_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_YELLOW_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_CYAN_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_CYAN_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_TANK_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_TANK_SPEED_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_DEFAULT_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJokVIS.JOCKEY_DEFAULT_SPEED_BASE * multipliers.speed;
	
	// Jump force calculation uses BASE constants
	::CrazyJokVIS.JOCKEY_AQUA_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_AQUA_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_BLUE_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_BLUE_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_DARK_GREEN_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_DARK_GREEN_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_YELLOW_GREEN_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_YELLOW_GREEN_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_BLACK_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_BLACK_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_ORANGE_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_ORANGE_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_MAGENTA_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_MAGENTA_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_ROCKET_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_ROCKET_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_GRAY_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_GRAY_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_VIOLET_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_VIOLET_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_YELLOW_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_YELLOW_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_CYAN_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_CYAN_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.JOCKEY_DEFAULT_JUMP_FORCE = ::CrazyJokVIS.JOCKEY_DEFAULT_JUMP_FORCE_BASE * multipliers.speed;

	// Rocket forces also use speed multiplier
	::CrazyJokVIS.ROCKET_ASCENT_FORCE = ::CrazyJokVIS.ROCKET_ASCENT_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.ROCKET_ASCENT_FORCE_INCREMENT = ::CrazyJokVIS.ROCKET_ASCENT_FORCE_INCREMENT_BASE * multipliers.speed;
	::CrazyJokVIS.ROCKET_ASCENT_MAX_FORCE = ::CrazyJokVIS.ROCKET_ASCENT_MAX_FORCE_BASE * multipliers.speed;
	
	::CrazyJokVIS.BUNNY_JOCKEY_FORCE = ::CrazyJokVIS.BUNNY_JOCKEY_FORCE_BASE * multipliers.speed;
	::CrazyJokVIS.ApplyGlobalDamageSettings();
}

// Converts an "rgb(r, g, b)" string to an integer color value
// ----------------------------------------------------------------------------------------------------------------------------
function RGBToColor(rgbString)
{
	try {
		local start = rgbString.find("(");
		local end = rgbString.find(")");
		if (start == null || end == null)
		{
			return 255;
		}

		local rgbValues = rgbString.slice(start + 1, end);
		local components = split(rgbValues, ", ");
		if (components.len() != 3)
		{
			return 255;
		}

		local r = components[0].tointeger();
		local g = components[1].tointeger();
		local b = components[2].tointeger();

		if (r < 0 || r > 255 || g < 0 || g > 255 || b < 0 || b > 255)
		{
			return 255;
		}

		return (b << 16) | (g << 8) | r;
	}
	catch (error)
	{
		return 255;
	}
}

// Helper function to get the classname of an item in a specific survivor slot
// ----------------------------------------------------------------------------------------------------------------------------
function GetItemInSlot(player, slotNum)
{
	local invTable = {};
	GetInvTable(player, invTable);
	local slotKey = "slot" + slotNum;
	if (slotKey in invTable)
	{
		local weapon = invTable[slotKey];
		if (weapon && weapon.IsValid())
		{
			return weapon.GetClassname();
		}
	}
	return null;
}

// Starts the periodic disarm sequence for the Cyan Jockey
// ----------------------------------------------------------------------------------------------------------------------------
function StartDisarmSequence(jockey, victim)
{
	if (!jockey || !jockey.IsValid() || !victim || !victim.IsValid()) return;
	local jockeyIndex = jockey.GetEntityIndex();
	local timer = SpawnEntityFromTable("logic_timer", {
		targetname = "disarm_timer_" + jockeyIndex,
		RefireTime = ::CrazyJokVIS.CYAN_JOCKEY_DISARM_INTERVAL,
		OnTimer = "!self,RunScriptCode,::CrazyJokVIS.ContinueDisarmSequence(" + jockeyIndex + ")"
	});
	if (timer)
	{
		::CrazyJokVIS.disarmTimers[jockey] <- { timer = timer, victim = victim, stage = 0 };
		::CrazyJokVIS.ContinueDisarmSequence(jockeyIndex);
		DoEntFire("!self", "Enable", "", ::CrazyJokVIS.CYAN_JOCKEY_DISARM_INTERVAL, null, timer);
	}
}

// Continues the disarm sequence, dropping one item per interval
// ----------------------------------------------------------------------------------------------------------------------------
function ContinueDisarmSequence(jockeyIndex)
{
	local jockey = EntIndexToHScript(jockeyIndex);

	if (!jockey || !jockey.IsValid() || !(jockey in ::CrazyJokVIS.disarmTimers))
	{
		::CrazyJokVIS.StopDisarmSequence(jockey);
		return;
	}

	local disarmData = ::CrazyJokVIS.disarmTimers[jockey];
	local victim = disarmData.victim;

	if (!victim || !victim.IsValid() || !(jockey in ::CrazyJokVIS.activeMountedJockeys) || ::CrazyJokVIS.activeMountedJockeys[jockey].victim != victim)
	{
		::CrazyJokVIS.StopDisarmSequence(jockey);
		return;
	}
	
	local slotOrder = [0, 4, 2, 3, 1];
	local itemDropped = false;
	while(disarmData.stage < slotOrder.len() && !itemDropped)
	{
		local slotToDisarm = slotOrder[disarmData.stage];
		local itemClass = ::CrazyJokVIS.GetItemInSlot(victim, slotToDisarm);
		
		if (itemClass)
		{
			victim.DropItem(itemClass);
			::CrazyJokVIS.PlaySoundForAll("UI.GunDrop");
			itemDropped = true;
		}
		
		disarmData.stage++;
	}

	if (disarmData.stage >= slotOrder.len())
	{
		::CrazyJokVIS.StopDisarmSequence(jockey);
	}
}

// Stops the disarm sequence and cleans up the timer
// ----------------------------------------------------------------------------------------------------------------------------
function StopDisarmSequence(jockey)
{
	if (jockey && jockey in ::CrazyJokVIS.disarmTimers)
	{
		local timer = ::CrazyJokVIS.disarmTimers[jockey].timer;
		if (timer && timer.IsValid())
		{
			timer.Kill();
		}
		::CrazyJokVIS.disarmTimers.rawdelete(jockey);
	}
}

// Precaches all custom sounds used by the addon
// ----------------------------------------------------------------------------------------------------------------------------
function PrecacheSounds()
{
	if (::CrazyJokVIS.soundsPrecached) return;

	PrecacheSound("ui/beepclear.wav");
	PrecacheSound("ui/beepclear01.wav");
	PrecacheSound("ui/beepclear02.wav");
	PrecacheSound("ui/beepclear03.wav");
	PrecacheSound("ui/beep22.wav");
	PrecacheSound("ui/arithmetic_final.wav");
	PrecacheSound("ui/critical_event_1.wav");
	PrecacheSound("ui/gift_pickup.wav");
	PrecacheSound("ui/gift_drop.wav");
	PrecacheSound("ui/fireworks_explosion_01.wav");
	PrecacheSound("ui/fireworks_explosion_02.wav");
	PrecacheSound("ui/fireworks_explosion_03.wav");
	PrecacheSound("weapons/grenade_launcher/grenadelauncher_fire_01.wav");
	PrecacheSound("music/flu/jukebox/all_i_want_for_xmas.wav");
	PrecacheSound("ui/critical_event_1.wav");

	::CrazyJokVIS.soundsPrecached = true;
}

// Stores the victim's original speed before being mounted
// ----------------------------------------------------------------------------------------------------------------------------
function StoreOriginalVictimSpeed(victim)
{
	if (!victim || !victim.IsValid()) return;
	if (!(victim in ::CrazyJokVIS.originalVictimSpeeds))
	{
		local currentSpeed = NetProps.GetPropFloat(victim, "m_flLaggedMovementValue");
		::CrazyJokVIS.originalVictimSpeeds[victim] <- currentSpeed;
	}
}

// Applies the variant-specific speed modification to a mounted victim
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyVariantMountSpeed(jockey, victim, variant)
{
	if (!jockey || !jockey.IsValid() || !victim || !victim.IsValid())
		return;

	::CrazyJokVIS.StoreOriginalVictimSpeed(victim);
	local originalSpeed = ::CrazyJokVIS.originalVictimSpeeds[victim];
	local mountSpeedFactor = ::CrazyJokVIS.JOCKEY_DEFAULT_MOUNT_VICTIM_SPEED_FACTOR;

	switch (variant)
	{
		case ::CrazyJokVIS.JOCKEY_VARIANT_AQUA:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_AQUA_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_BLUE:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_BLUE_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_DARK_GREEN:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_DARK_GREEN_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW_GREEN:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_YELLOW_GREEN_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_BLACK:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_BLACK_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_ORANGE:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_ORANGE_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_MAGENTA:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_MAGENTA_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_ROCKET:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_ROCKET_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_GRAY:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_GRAY_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_VIOLET:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_VIOLET_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_YELLOW_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_CYAN:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_CYAN_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_TANK:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_TANK_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_DEFAULT:
		default:
			mountSpeedFactor = ::CrazyJokVIS.JOCKEY_DEFAULT_MOUNT_VICTIM_SPEED_FACTOR;
			break;
	}

	local newSpeed = originalSpeed * mountSpeedFactor;
	NetProps.SetPropFloat(victim, "m_flLaggedMovementValue", newSpeed);

	::CrazyJokVIS.activeMountedJockeys[jockey] <- {
		victim = victim,
		variant = variant,
		mountSpeedFactor = mountSpeedFactor
	};
	if (variant == ::CrazyJokVIS.JOCKEY_VARIANT_GRAY)
	{
		::CrazyJokVIS.incapVictims[victim] <- jockey;
	}
}

// Restores a victim's original speed after being dismounted
// ----------------------------------------------------------------------------------------------------------------------------
function RestoreOriginalVictimSpeed(victim)
{
	if (!victim || !victim.IsValid()) return;

	if (victim in ::CrazyJokVIS.originalVictimSpeeds)
	{
		local originalSpeed = ::CrazyJokVIS.originalVictimSpeeds[victim];
		NetProps.SetPropFloat(victim, "m_flLaggedMovementValue", originalSpeed);
		::CrazyJokVIS.originalVictimSpeeds.rawdelete(victim);
	}
}

// Cleans up tracking data for a jockey that is no longer mounted
// ----------------------------------------------------------------------------------------------------------------------------
function CleanupMountedJockey(jockey)
{
	if (jockey in ::CrazyJokVIS.activeMountedJockeys)
	{
		local victim = ::CrazyJokVIS.activeMountedJockeys[jockey].victim;
		
		if (victim in ::CrazyJokVIS.incapVictims)
		{
			::CrazyJokVIS.incapVictims.rawdelete(victim);
		}

		::CrazyJokVIS.RestoreOriginalVictimSpeed(victim);
		::CrazyJokVIS.activeMountedJockeys.rawdelete(jockey);
	}
}

// Handles the Gray Jockey's instant-death-on-incap mechanic
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_player_incapacitated(params)
{
	if (!("userid" in params)) return;

	local victim = GetPlayerFromUserID(params.userid);
	if (!victim || !victim.IsValid()) return;

	if (victim in ::CrazyJokVIS.incapVictims)
	{
		local grayJockey = ::CrazyJokVIS.incapVictims[victim];
		if (grayJockey && grayJockey.IsValid())
		{
			victim.TakeDamage(victim.GetHealth() + 1, 0, grayJockey);
			::CrazyJokVIS.ClientPrintAll(3, "\x04" + "Gray Jockey Sudden Death! " + "\x05" + victim.GetPlayerName() + "\x04" +" died instantly!");
			::CrazyJokVIS.incapVictims.rawdelete(victim);
		}
	}
}

// Creates the explosion entity for the Orange Jockey
// ----------------------------------------------------------------------------------------------------------------------------
function CreateOrangeJockeyExplosion(jockey)
{
	if (!jockey || !jockey.IsValid())
	{
		return;
	}

	local explosionPos = jockey.GetOrigin();
	explosionPos.z += 16.0;

	local explosion = g_ModeScript.CreateSingleSimpleEntityFromTable({
		classname = "env_explosion"
		targetname = "orange_jockey_explosion"
		iRadiusOverride = ::CrazyJokVIS.ORANGE_JOCKEY_EXPLOSION_RADIUS
		iMagnitude = ::CrazyJokVIS.ORANGE_JOCKEY_EXPLOSION_DAMAGE
		fireballsprite = "sprites/zerogxplode.spr"
		ignoredClass = 0
		rendermode = 5
		spawnflags = 64
		origin = explosionPos
	});
	if (explosion != null && explosion.IsValid())
	{
		DoEntFire("!self", "Explode", "", 0, jockey, explosion);
		EmitSoundOn("BaseGrenade.Explode", explosion);
		::CrazyJokVIS.ApplyExplosionStun(explosionPos, ::CrazyJokVIS.ORANGE_JOCKEY_EXPLOSION_RADIUS, ::CrazyJokVIS.ORANGE_JOCKEY_EXPLOSION_FORCE);
	}
	else
	{
	}
}

// Creates the explosion entity for the Rocket Jockey
// ----------------------------------------------------------------------------------------------------------------------------
function CreateRocketJockeyExplosion(jockey)
{
	if (!jockey || !jockey.IsValid())
	{
		return;
	}

	local explosionPos = jockey.GetOrigin();
	explosionPos.z += 16.0;

	local explosion = g_ModeScript.CreateSingleSimpleEntityFromTable({
		classname = "env_explosion"
		targetname = "rocket_jockey_explosion"
		iRadiusOverride = ::CrazyJokVIS.ROCKET_EXPLOSION_RADIUS
		iMagnitude = ::CrazyJokVIS.ROCKET_EXPLOSION_DAMAGE
		fireballsprite = "sprites/zerogxplode.spr"
		ignoredClass = 0
		rendermode = 5
		spawnflags = 64
		origin = explosionPos
	});
	if (explosion != null && explosion.IsValid())
	{
		DoEntFire("!self", "Explode", "", 0, jockey, explosion);
		EmitSoundOn("BaseGrenade.Explode", explosion);
		::CrazyJokVIS.ApplyExplosionStun(explosionPos, ::CrazyJokVIS.ROCKET_EXPLOSION_RADIUS, ::CrazyJokVIS.ROCKET_EXPLOSION_FORCE);
	}
	else
	{
	}
}

// Applies a stun and physics push to survivors near an explosion
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyExplosionStun(explosionPos, explosionRadius, explosionForce)
{
	local survivor = null;
	while (survivor = Entities.FindByClassname(survivor, "player"))
	{
		if (survivor && survivor.IsValid() && survivor.IsSurvivor() && !survivor.IsDead())
		{
			local distance = (survivor.GetOrigin() - explosionPos).Length();
			if (distance <= explosionRadius)
			{
				survivor.Stagger(explosionPos);

				if (explosionForce > 0)
				{
					local pushDir = survivor.GetOrigin() - explosionPos;
					pushDir.Norm();
					local currentVel = survivor.GetVelocity();
					local newVel = currentVel + (pushDir * explosionForce);
					survivor.SetVelocity(newVel);
				}
			}
		}
	}
}

// Finds the highest reachable point on the map via raycasting
// ----------------------------------------------------------------------------------------------------------------------------
function FindHighestMapPoint()
{
	local highestPoint = Vector(0, 0, 0);
	local highestZ = -99999.0;
	for (local x = -10000; x <= 10000; x += 2000)
	{
		for (local y = -10000; y <= 10000; y += 2000)
		{
			local testPos = Vector(x, y, 10000);
			local trace =
			{
				start = testPos,
				end = testPos - Vector(0, 0, 20000),
				ignore = null,
				mask = 33636363
			};
			if (TraceLine(trace))
			{
				if (trace.pos.z > highestZ)
				{
					highestZ = trace.pos.z;
					highestPoint = trace.pos + Vector(0, 0, 50);
				}
			}
		}
	}

	return highestPoint;
}

// Teleports a survivor to the highest map point (for Black Jockey)
// ----------------------------------------------------------------------------------------------------------------------------
function TeleportSurvivorToHighestPoint(victim)
{
	if (!victim || !victim.IsValid() || victim.IsDead())
	{
		return false;
	}

	local highestPoint = ::CrazyJokVIS.FindHighestMapPoint();

	if (highestPoint.z <= -99998.0)
	{
		highestPoint = Vector(0, 0, 5000);
	}

	victim.SetOrigin(highestPoint);
	victim.SetVelocity(Vector(0, 0, 0));

	return true;
}

// Converts all RGB string colors to integer colors on script load
// ----------------------------------------------------------------------------------------------------------------------------
function InitializeColorSystem()
{
	::CrazyJokVIS.PRINCIPAL_GLOW_COLOR = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_PRINCIPAL_GLOW);
	::CrazyJokVIS.SECONDARY_GLOW_COLOR = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_SECONDARY_GLOW);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_AQUA = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_AQUA);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_BLUE = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_BLUE);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_AQUA = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_AQUA);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_BLUE = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_BLUE);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_DARK_GREEN = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_DARK_GREEN);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_YELLOW_GREEN = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_YELLOW_GREEN);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_DARK_GREEN = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_DARK_GREEN);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_YELLOW_GREEN = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_YELLOW_GREEN);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_BLACK = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_BLACK);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_BLACK = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_BLACK);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_ORANGE = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_ORANGE);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_ORANGE = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_ORANGE);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_MAGENTA = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_MAGENTA);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_MAGENTA = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_MAGENTA);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_GRAY = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_GRAY);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_GRAY = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_GRAY);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_ROCKET = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_ROCKET);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_ROCKET = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_ROCKET);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_VIOLET = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_VIOLET);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_VIOLET = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_VIOLET);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_YELLOW = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_YELLOW);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_YELLOW = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_YELLOW);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_CYAN = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_CYAN);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_CYAN = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_CYAN);
	::CrazyJokVIS.JOCKEY_VARIANT_GLOW_TANK = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_GLOW_TANK);
	::CrazyJokVIS.JOCKEY_VARIANT_BLINK_TANK = ::CrazyJokVIS.RGBToColor(::CrazyJokVIS.RGB_VARIANT_BLINK_TANK);
}

// Selects a random jockey variant based on the probability table
// ----------------------------------------------------------------------------------------------------------------------------
function SelectJockeyVariant()
{
	::CrazyJokVIS.gameMode = Director.GetGameMode();
	::CrazyJokVIS.gameMode2 = Director.GetGameModeBase();

	local probabilitiesTable = ::CrazyJokVIS.JOCKEY_VARIANT_PROBABILITIES_VIS;
	if (::CrazyJokVIS.isVersusMode)
	{
		probabilitiesTable = ::CrazyJokVIS.JOCKEY_VARIANT_PROBABILITIES_VIS_VERSUS;
	}

	if (::CrazyJokVIS.gameMode == "cjmutvs_v" || ::CrazyJokVIS.gameMode == "cjvan_VS_v")
		probabilitiesTable = ::CrazyJokVIS.JOCKEY_VARIANT_PROBABILITIES_VIS_MUTVS;

	if (::CrazyJokVIS.gameMode == "jockeystorm_v")
		probabilitiesTable = ::CrazyJokVIS.JOCKEY_VARIANT_PROBABILITIES_VIS_JOCKEYSTORM;

	if (::CrazyJokVIS.gameMode == "jockeystormvs_v")
		probabilitiesTable = ::CrazyJokVIS.JOCKEY_VARIANT_PROBABILITIES_VIS_JOCKEYSTORMVS;

	local probabilities = {};
	foreach(k, v in probabilitiesTable)
	{
	    probabilities[k] <- v;
	}

	if (IsMissionFinalMap())
	{
		if ("MAGENTA" in probabilities && probabilities["MAGENTA"] > 0.0)
		{
			probabilities["MAGENTA"] = 0.0;

			local totalProb = 0.0;
			foreach(prob in probabilities)
			{
				totalProb += prob;
			}

			if (totalProb > 0.0)
			{
				foreach(variantName, prob in probabilities)
				{
					probabilities[variantName] = prob / totalProb;
				}
			}
			else
			{
				probabilities.clear();
				probabilities["DEFAULT"] <- 1.0;
			}
		}
	}

	local rand = RandomFloat(0.0, 1.0);
	local cumulative = 0.0;
	foreach (variant, probability in probabilities)
	{
		if (probability <= 0.0) continue;
		
		cumulative += probability;
		if (rand <= cumulative)
		{
			switch (variant)
			{
				case "AQUA":
					return ::CrazyJokVIS.JOCKEY_VARIANT_AQUA;
				case "BLUE":
					return ::CrazyJokVIS.JOCKEY_VARIANT_BLUE;
				case "DARK_GREEN":
					return ::CrazyJokVIS.JOCKEY_VARIANT_DARK_GREEN;
				case "YELLOW_GREEN":
					return ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW_GREEN;
				case "BLACK":
					return ::CrazyJokVIS.JOCKEY_VARIANT_BLACK;
				case "ORANGE":
					return ::CrazyJokVIS.JOCKEY_VARIANT_ORANGE;
				case "MAGENTA":
					return ::CrazyJokVIS.JOCKEY_VARIANT_MAGENTA;
				case "ROCKET":
					return ::CrazyJokVIS.JOCKEY_VARIANT_ROCKET;
				case "GRAY":
					return ::CrazyJokVIS.JOCKEY_VARIANT_GRAY;
				case "VIOLET":
					return ::CrazyJokVIS.JOCKEY_VARIANT_VIOLET;
				case "YELLOW":
					return ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW;
				case "CYAN":
					return ::CrazyJokVIS.JOCKEY_VARIANT_CYAN;
				case "TANK":
					return ::CrazyJokVIS.JOCKEY_VARIANT_TANK;
				default:
					return ::CrazyJokVIS.JOCKEY_VARIANT_DEFAULT;
			}
		}
	}
	
	// Fallback in case of rounding errors or empty probability table
	return ::CrazyJokVIS.JOCKEY_VARIANT_DEFAULT;
}

// Applies health, speed, and gravity stats to a jockey based on their variant
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyVariantStats(player, variant)
{
	local health = ::CrazyJokVIS.JOCKEY_DEFAULT_HEALTH;
	local speedMult = ::CrazyJokVIS.JOCKEY_DEFAULT_MOVEMENT_SPEED_MULTIPLIER;
	local gravityMult = ::CrazyJokVIS.JOCKEY_DEFAULT_GRAVITY_BASE;

	switch (variant)
	{
		case ::CrazyJokVIS.JOCKEY_VARIANT_AQUA:
			health = ::CrazyJokVIS.JOCKEY_AQUA_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_AQUA_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_AQUA_GRAVITY_BASE;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_BLUE:
			health = ::CrazyJokVIS.JOCKEY_BLUE_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_BLUE_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_BLUE_GRAVITY_BASE;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_DARK_GREEN:
			health = ::CrazyJokVIS.JOCKEY_DARK_GREEN_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_DARK_GREEN_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_DARK_GREEN_GRAVITY_BASE;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW_GREEN:
			health = ::CrazyJokVIS.JOCKEY_YELLOW_GREEN_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_YELLOW_GREEN_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_YELLOW_GREEN_GRAVITY_BASE;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_BLACK:
			health = ::CrazyJokVIS.JOCKEY_BLACK_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_BLACK_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_BLACK_GRAVITY_BASE;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_ORANGE:
			health = ::CrazyJokVIS.JOCKEY_ORANGE_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_ORANGE_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_ORANGE_GRAVITY_BASE;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_MAGENTA:
			health = ::CrazyJokVIS.JOCKEY_MAGENTA_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_MAGENTA_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_MAGENTA_GRAVITY_BASE;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_ROCKET:
			health = ::CrazyJokVIS.JOCKEY_ROCKET_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_ROCKET_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_ROCKET_GRAVITY_BASE;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_GRAY:
			health = ::CrazyJokVIS.JOCKEY_GRAY_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_GRAY_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_GRAY_GRAVITY_BASE;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_VIOLET:
			health = ::CrazyJokVIS.JOCKEY_VIOLET_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_VIOLET_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_VIOLET_GRAVITY_BASE;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW:
			health = ::CrazyJokVIS.JOCKEY_YELLOW_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_YELLOW_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_YELLOW_GRAVITY_BASE;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_CYAN:
			health = ::CrazyJokVIS.JOCKEY_CYAN_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_CYAN_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_CYAN_GRAVITY_BASE;
			break;
		case ::CrazyJokVIS.JOCKEY_VARIANT_TANK:
			health = ::CrazyJokVIS.JOCKEY_TANK_HEALTH;
			speedMult = ::CrazyJokVIS.JOCKEY_TANK_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJokVIS.JOCKEY_TANK_GRAVITY_BASE;
			break;
	}

	if (health < 1) health = 1;

	NetProps.SetPropInt(player, "m_iHealth", health);
	NetProps.SetPropInt(player, "m_iMaxHealth", health);
	NetProps.SetPropFloat(player, "m_flLaggedMovementValue", speedMult);
	NetProps.SetPropFloat(player, "m_flGravity", gravityMult);
}


// Handles the Tank Jockey's punch, applying physics force
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_player_hurt(event)
{
    if (!("attackerentid" in event)) return;
    local attacker = EntIndexToHScript(event.attackerentid);
    if (!attacker || !attacker.IsValid() || !attacker.IsPlayer()) return;
    if (attacker.GetZombieType() != 5 || !(attacker in ::CrazyJokVIS.jockeyVariants)) return;
    
    // Tank Jockey melee attack check
    if (::CrazyJokVIS.jockeyVariants[attacker] == ::CrazyJokVIS.JOCKEY_VARIANT_TANK && event.type == 128 && !(attacker in ::CrazyJokVIS.activeMountedJockeys))
    {
        local victim = GetPlayerFromUserID(event.userid);
        if (victim && victim.IsValid() && victim.IsSurvivor() && !victim.IsIncapacitated())
        {
            // Check if victim is currently being mounted by any jockey
            local isVictimMounted = false;
            foreach (mountedJockey, mountData in ::CrazyJokVIS.activeMountedJockeys)
            {
                if (mountData.victim == victim)
                {
                    isVictimMounted = true;
                    break;
                }
            }
            
            // Only apply push force if victim is not mounted
            if (!isVictimMounted)
            {
                local pushDir = victim.GetOrigin() - attacker.GetOrigin();
                pushDir.Norm();
                local newVel = (pushDir * ::CrazyJokVIS.TANK_JOCKEY_PUNCH_HORIZONTAL_FORCE) + Vector(0, 0, ::CrazyJokVIS.TANK_JOCKEY_PUNCH_VERTICAL_FORCE);
                victim.SetVelocity(newVel);
            }
        }
    }
}

// Applies a Boomer vomit effect to a victim
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyBoomerVomit(victim, duration = 15.0)
{
	if (!victim || !victim.IsValid() || victim.IsDead())
	{
		return;
	}

	victim.HitWithVomit();
	NetProps.SetPropFloat(victim, "m_itTimer.m_timestamp", Time() + duration.tofloat());
	::CrazyJokVIS.vomitVictims[victim] <- true;
}

// Cleans up the Boomer vomit effect from a victim
// ----------------------------------------------------------------------------------------------------------------------------
function CleanupVomitEffect(victim)
{
	if (victim in ::CrazyJokVIS.vomitVictims)
	{
		NetProps.SetPropFloat(victim, "m_itTimer.m_timestamp", Time());
		::CrazyJokVIS.vomitVictims.rawdelete(victim);
	}
}

// Applies global ConVar settings for jockey damage and mechanics
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyGlobalDamageSettings()
{
	// KIRIN NO-CVAR: Convars.SetValue("jockey_pz_claw_dmg", ::CrazyJokVIS.JOCKEY_GLOBAL_CRAWL_DAMAGE);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_ride_damage", ::CrazyJokVIS.JOCKEY_GLOBAL_MOUNT_DAMAGE);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_ride_damage_interval", ::CrazyJokVIS.JOCKEY_GLOBAL_MOUNT_DAMAGE_INTERVAL);
	// KIRIN NO-CVAR: Convars.SetValue("claw_range", ::CrazyJokVIS.JOCKEY_GLOBAL_CLAW_RANGE);
	// KIRIN NO-CVAR: Convars.SetValue("claw_range_down", ::CrazyJokVIS.JOCKEY_GLOBAL_CLAW_RANGE + 20);
	// KIRIN NO-CVAR: Convars.SetValue( "z_jockey_leap_range", ::CrazyJokVIS.JOCKEY_GLOBAL_LEAP_RANGE);
	// KIRIN NO-CVAR: Convars.SetValue( "z_jockey_leap_time", ::CrazyJokVIS.JOCKEY_GLOBAL_LEAP_TIME);
	// KIRIN NO-CVAR: Convars.SetValue( "jockey_pounce_air_speed", ::CrazyJokVIS.JOCKEY_GLOBAL_AIR_SPEED);
}

// Applies the "instant death on incap" effect for the Gray Jockey
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyIncapDeathEffect(victim)
{
	if (!victim || !victim.IsValid() || victim.IsDead())
	{
		return;
	}

	local originalIncapCount = NetProps.GetPropInt(victim, "m_currentReviveCount");
	local maxIncapCount = Convars.GetFloat("survivor_max_incapacitated_count").tointeger();
	::CrazyJokVIS.incapVictims[victim] <- {
		originalIncapCount = originalIncapCount,
		maxIncapCount = maxIncapCount
	};

	NetProps.SetPropInt(victim, "m_currentReviveCount", maxIncapCount);
}

// Restores the victim's original incap count after Gray Jockey ride ends
// ----------------------------------------------------------------------------------------------------------------------------
function RestoreIncapCount(victim)
{
	if (!victim || !victim.IsValid()) return;

	if (victim in ::CrazyJokVIS.incapVictims)
	{
		local originalIncapCount = ::CrazyJokVIS.incapVictims[victim].originalIncapCount;
		NetProps.SetPropInt(victim, "m_currentReviveCount", originalIncapCount);
		::CrazyJokVIS.incapVictims.rawdelete(victim);
	}
}

// Cleans up the incap effect tracking from a victim
// ----------------------------------------------------------------------------------------------------------------------------
function CleanupIncapEffect(victim)
{
	if (victim in ::CrazyJokVIS.incapVictims)
	{
		::CrazyJokVIS.incapVictims.rawdelete(victim);
	}
}

// Helper function to send a chat message to all players
// ----------------------------------------------------------------------------------------------------------------------------
function ClientPrintAll(destination, message)
{
	local player = null;
	while(player = Entities.FindByClassname(player, "player"))
	{
		// Only print to human controlled survivors and special infected
		if(!IsPlayerABot(player))
		{
			// Print a personalized chat message for the player
			ClientPrint(player, destination, message)
		}
	}
}

// Plays a sound for all players simultaneously
// ----------------------------------------------------------------------------------------------------------------------------
function PlaySoundForAll(soundName)
{
	local soundVariants = {
		"UI.BeepClear": ["ui/beepclear.wav", "ui/beepclear01.wav", "ui/beepclear02.wav"],
		"UI.BeepWarn": ["ui/beep22.wav", "ui/critical_event_1.wav"],
		"UI.GunDrop": ["ui/gift_pickup.wav"],
		"UI.Arithmetic.Final": ["ui/arithmetic_final.wav", "ui/fireworks_explosion_03.wav"]
	};
	local player = null;
	while (player = Entities.FindByClassname(player, "player"))
	{
		if (player && player.IsValid())
		{
			local soundsToTry = [soundName];
			if (soundName in soundVariants)
			{
				soundsToTry = soundVariants[soundName];
			}

			foreach (sound in soundsToTry)
			{
				try
				{
					EmitSoundOn(sound, player);
					break;
				}
				catch (error)
				{
				}
			}
		}
	}
}

// Begins the launch sequence for the Rocket Jockey
// ----------------------------------------------------------------------------------------------------------------------------
function StartRocketJockeyLaunch(jockey, victim)
{
	if (!jockey || !jockey.IsValid() || !victim || !victim.IsValid())
		return;

	local highestPoint = ::CrazyJokVIS.FindHighestMapPoint();
	local maxHeight = highestPoint.z - 500.0;

	::CrazyJokVIS.rocketJockeys[jockey] <- {
		victim = victim,
		stage = 0,
		countdownStartTime = Time(),
		currentForce = ::CrazyJokVIS.ROCKET_ASCENT_FORCE,
		initialHeight = victim.GetOrigin().z,
		maxHeight = maxHeight,
		countdownEffects = [],
		fireTrail = null,
		ascentActive = false
	};
	local particlePos = victim.GetOrigin();

	local explosionEffect = g_ModeScript.CreateSingleSimpleEntityFromTable({
		classname = "info_particle_system",
		targetname = "rj_firework_expl",
		effect_name = "firework_crate_explosion_01",
		start_active = 1,
		origin = particlePos
	});
	if (explosionEffect) ::CrazyJokVIS.rocketJockeys[jockey].countdownEffects.append(explosionEffect);

	local groundEffect = g_ModeScript.CreateSingleSimpleEntityFromTable({
		classname = "info_particle_system",
		targetname = "rj_firework_ground",
		effect_name = "firework_crate_ground_effect",
		start_active = 1,
		origin = particlePos
	});
	if (groundEffect) ::CrazyJokVIS.rocketJockeys[jockey].countdownEffects.append(groundEffect);
	local sparksEffect = g_ModeScript.CreateSingleSimpleEntityFromTable({
		classname = "info_particle_system",
		targetname = "rj_firework_sparks",
		effect_name = "firework_crate_ground_sparks_01",
		start_active = 1,
		origin = particlePos
	});
	if (sparksEffect) ::CrazyJokVIS.rocketJockeys[jockey].countdownEffects.append(sparksEffect);
	::CrazyJokVIS.ClientPrintAll(3, "\x04" + "Launching Rocket Jockey...");
	::CrazyJokVIS.PlaySoundForAll("UI.BeepClear");
}

// Manages the countdown chat messages for the Rocket Jockey launch
// ----------------------------------------------------------------------------------------------------------------------------
function UpdateRocketJockeyCountdown(jockey)
{
	if (!(jockey in ::CrazyJokVIS.rocketJockeys))
		return;

	local rocketData = ::CrazyJokVIS.rocketJockeys[jockey];
	local victim = rocketData.victim;
	if (!victim || !victim.IsValid())
	{
		::CrazyJokVIS.CancelRocketJockeyLaunch(jockey);
		return;
	}

	local elapsedTime = Time() - rocketData.countdownStartTime;
	local stage = rocketData.stage;
	if (stage == 0 && elapsedTime >= 1.0)
	{
		::CrazyJokVIS.ClientPrintAll(3, "\x03"+"3...");
		::CrazyJokVIS.PlaySoundForAll("UI.BeepClear");
		rocketData.stage = 1;
	}
	else if (stage == 1 && elapsedTime >= 2.0)
	{
		::CrazyJokVIS.ClientPrintAll(3, "\x03"+"2...");
		::CrazyJokVIS.PlaySoundForAll("UI.BeepClear");
		rocketData.stage = 2;
	}
	else if (stage == 2 && elapsedTime >= 3.0)
	{
		::CrazyJokVIS.ClientPrintAll(3, "\x03"+"1...");
		::CrazyJokVIS.PlaySoundForAll("UI.BeepClear");
		rocketData.stage = 3;
	}
	else if (stage == 3 && elapsedTime >= 4.0)
	{
		::CrazyJokVIS.ClientPrintAll(3, "\x04"+"BYE BYE!");
		::CrazyJokVIS.PlaySoundForAll("UI.Arithmetic.Final");
		rocketData.stage = 4;
		rocketData.ascentActive = true;
		local firePos = victim.GetOrigin();
		firePos.z += 5;
		rocketData.fireTrail = g_ModeScript.CreateSingleSimpleEntityFromTable({
			classname = "info_particle_system",
			targetname = "rocket_fire_trail",
			effect_name = "fire_medium_01",
			start_active = 1,
			origin = firePos
		});
	}
}

// Manages the physics and ascent of the Rocket Jockey
// ----------------------------------------------------------------------------------------------------------------------------
function HandleRocketJockeyAscent(jockey)
{
	if (!(jockey in ::CrazyJokVIS.rocketJockeys))
		return;

	local rocketData = ::CrazyJokVIS.rocketJockeys[jockey];
	local victim = rocketData.victim;

	if (!victim || !victim.IsValid())
	{
		::CrazyJokVIS.CancelRocketJockeyLaunch(jockey);
		return;
	}

	if (rocketData.fireTrail && rocketData.fireTrail.IsValid())
	{
		local firePos = victim.GetOrigin();
		firePos.z += 5;
		rocketData.fireTrail.SetOrigin(firePos);
	}

	local ascentSpeed = rocketData.currentForce * 0.1;

	local currentPos = victim.GetOrigin();
	local newPos = currentPos + Vector(0, 0, ascentSpeed);
	victim.SetOrigin(newPos);
	local currentVel = victim.GetVelocity();
	currentVel.z = rocketData.currentForce * 0.5;
	victim.SetVelocity(currentVel);

	rocketData.currentForce += ::CrazyJokVIS.ROCKET_ASCENT_FORCE_INCREMENT;
	if (rocketData.currentForce > ::CrazyJokVIS.ROCKET_ASCENT_MAX_FORCE)
	{
		rocketData.currentForce = ::CrazyJokVIS.ROCKET_ASCENT_MAX_FORCE;
	}

	local currentHeight = victim.GetOrigin().z;
	local lookAheadDistance = 150.0;

	if (currentHeight >= rocketData.initialHeight + 100.0)
	{
		local checkPoints = [
			Vector(0, 0, lookAheadDistance),
			Vector(25, 0, lookAheadDistance),
			Vector(-25, 0, lookAheadDistance),
			Vector(0, 25, lookAheadDistance),
			Vector(0, -25, lookAheadDistance)
		];
		local ceilingDetected = false;
		local hitDistance = lookAheadDistance;

		foreach (offset in checkPoints)
		{
			local traceStart = victim.GetOrigin() + Vector(0, 0, 30);
			local traceEnd = traceStart + offset;

			local trace = {
				start = traceStart,
				end = traceEnd,
				ignore = victim,
				mask = 1 | 8 | 16
			};

			if (TraceLine(trace))
			{
				local dist = (trace.pos - traceStart).Length();
				if (dist < hitDistance)
				{
					hitDistance = dist;
					ceilingDetected = true;
				}
			}
		}

		if (ceilingDetected && hitDistance < 100.0)
		{
			::CrazyJokVIS.ClientPrintAll(3, "\x04"+ "Emergency separation!");
			::CrazyJokVIS.PlaySoundForAll("UI.Arithmetic.Final");

			::CrazyJokVIS.CreateRocketJockeyExplosion(jockey);
			jockey.TakeDamage(jockey.GetHealth() + 1, 0, null);

			local survivorVel = victim.GetVelocity();
			survivorVel.z = 200.0;
			victim.SetVelocity(survivorVel);

			::CrazyJokVIS.CancelRocketJockeyLaunch(jockey);
			return;
		}
	}

	if (currentHeight >= rocketData.maxHeight)
	{
		::CrazyJokVIS.ClientPrintAll(3, "\x04"+"The rocket has run out of fuel!");
		::CrazyJokVIS.CreateRocketJockeyExplosion(jockey);
		jockey.TakeDamage(jockey.GetHealth() + 1, 0, null);
		::CrazyJokVIS.CancelRocketJockeyLaunch(jockey);
		return;
	}
}

// Cancels the Rocket Jockey launch and cleans up all effects
// ----------------------------------------------------------------------------------------------------------------------------
function CancelRocketJockeyLaunch(jockey)
{
	if (jockey in ::CrazyJokVIS.rocketJockeys)
	{
		local rocketData = ::CrazyJokVIS.rocketJockeys[jockey];

		foreach(effect in rocketData.countdownEffects)
		{
			if (effect && effect.IsValid())
			{
				effect.Kill();
			}
		}

		if (rocketData.fireTrail && rocketData.fireTrail.IsValid())
			rocketData.fireTrail.Kill();

		if (rocketData.stage < 4)
		{
			::CrazyJokVIS.ClientPrintAll(3, "\x03"+"Rocket ascent canceled!");
		}

		::CrazyJokVIS.rocketJockeys.rawdelete(jockey);
	}
}

// Applies the correct glow color (normal or blink) for a variant
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyVariantGlow(player, variant, isBlinkState = false)
{
	local glowColor = ::CrazyJokVIS.PRINCIPAL_GLOW_COLOR;
	if (isBlinkState)
	{
		switch (variant)
		{
			case ::CrazyJokVIS.JOCKEY_VARIANT_AQUA:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_AQUA;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_BLUE:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_BLUE;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_DARK_GREEN:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_DARK_GREEN;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW_GREEN:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_YELLOW_GREEN;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_BLACK:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_BLACK;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_ORANGE:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_ORANGE;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_MAGENTA:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_MAGENTA;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_GRAY:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_GRAY;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_ROCKET:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_ROCKET;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_VIOLET:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_VIOLET;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_YELLOW;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_CYAN:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_CYAN;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_TANK:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_BLINK_TANK;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_DEFAULT:
			default:
				glowColor = ::CrazyJokVIS.SECONDARY_GLOW_COLOR;
				break;
		}
	}
	else
	{
		switch (variant)
		{
			case ::CrazyJokVIS.JOCKEY_VARIANT_AQUA:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_AQUA;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_BLUE:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_BLUE;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_DARK_GREEN:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_DARK_GREEN;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW_GREEN:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_YELLOW_GREEN;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_BLACK:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_BLACK;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_ORANGE:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_ORANGE;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_MAGENTA:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_MAGENTA;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_GRAY:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_GRAY;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_ROCKET:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_ROCKET;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_VIOLET:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_VIOLET;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_YELLOW;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_CYAN:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_CYAN;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_TANK:
				glowColor = ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_TANK;
				break;
			case ::CrazyJokVIS.JOCKEY_VARIANT_DEFAULT:
			default:
				glowColor = ::CrazyJokVIS.PRINCIPAL_GLOW_COLOR;
				break;
		}
	}

	if (player && player.IsValid() && player.GetContext("JockeyCleanedUp") != "1" && !player.IsDead())
	{
		NetProps.SetPropInt(player, "m_Glow.m_iGlowType", 3);
		NetProps.SetPropInt(player, "m_Glow.m_glowColorOverride", glowColor);
		NetProps.SetPropInt(player, "m_Glow.m_bFlashing", 0);
	}
}

// Manages the alternating glow effect for the Violet Jockey
// ----------------------------------------------------------------------------------------------------------------------------
function ManageVioletVariantGlow(player)
{
	if (!(player in ::CrazyJokVIS.glowTimers))
	{
		::CrazyJokVIS.glowTimers[player] <- {
			lastToggleTime = Time(),
			isGlowVisible = true
		};
	}

	local glowData = ::CrazyJokVIS.glowTimers[player];
	local currentTime = Time();

	if (currentTime - glowData.lastToggleTime >= ::CrazyJokVIS.GLOW_ALTERNATE_INTERVAL)
	{
		glowData.isGlowVisible = !glowData.isGlowVisible;
		glowData.lastToggleTime = currentTime;
	}

	if (glowData.isGlowVisible)
	{
		::CrazyJokVIS.ApplyVariantGlow(player, ::CrazyJokVIS.JOCKEY_VARIANT_VIOLET, false);
	}
	else
	{
		::CrazyJokVIS.RemoveGlow(player);
	}
}

// Manages the inverted proximity glow for the Yellow Jockey
// ----------------------------------------------------------------------------------------------------------------------------
function ManageYellowVariantGlow(player, survivor)
{
	if (survivor)
	{
		local distance = (player.GetOrigin() - survivor.GetOrigin()).Length();
		if (distance <= 200)
		{
			::CrazyJokVIS.ApplyVariantGlow(player, ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW, false);
		}
		else
		{
			::CrazyJokVIS.RemoveGlow(player);
		}
	}
	else
	{
		::CrazyJokVIS.ApplyVariantGlow(player, ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW, false);

	}
}

// Manages the inverted proximity glow during the storm
// ----------------------------------------------------------------------------------------------------------------------------
function ManageStormGlow(player, survivor)
{
	// Storm glow: All variants use inverted proximity (like Yellow)
	// and share the same glow color (Yellow's glow).
	if (survivor)
	{
		local distance = (player.GetOrigin() - survivor.GetOrigin()).Length();
		//if (distance <= ::CrazyJokVIS.GLOW_DISTANCE_UNITS)
		if (distance <= 320)
		{
			// Visible up close. Use ApplyGlow with the *color* value.
			::CrazyJokVIS.ApplyGlow(player, ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_YELLOW);
		}
		else
		{
			// Invisible far away
			::CrazyJokVIS.RemoveGlow(player);
		}
	}
	else
	{
		// No survivor nearby, show the glow.
		::CrazyJokVIS.ApplyGlow(player, ::CrazyJokVIS.JOCKEY_VARIANT_GLOW_YELLOW);
	}
}


// Applies all global director ConVar settings
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyDirectorSettings()
{
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_limit", ::CrazyJokVIS.JOCKEY_MAX_COUNT);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_speed", ::CrazyJokVIS.JOCKEY_SPEED);
	// KIRIN NO-CVAR: Convars.SetValue("z_special_spawn_interval", ::CrazyJokVIS.JOCKEY_SPAWN_INTERVAL_MAX);
	// KIRIN NO-CVAR: Convars.SetValue("z_ghost_delay_min", ::CrazyJokVIS.JOCKEY_GHOST_DELAY_MIN);
	// KIRIN NO-CVAR: Convars.SetValue("z_ghost_delay_max", ::CrazyJokVIS.JOCKEY_GHOST_DELAY_MAX);
	// KIRIN NO-CVAR: Convars.SetValue("director_special_battlefield_respawn_interval", ::CrazyJokVIS.JOCKEY_SPAWN_INTERVAL_MIN);
	// KIRIN NO-CVAR: Convars.SetValue("director_special_respawn_interval", ::CrazyJokVIS.JOCKEY_SPAWN_INTERVAL_MIN);

	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_control_max", ::CrazyJokVIS.JOCKEY_RIDE_CONTROL);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_control_min", ::CrazyJokVIS.JOCKEY_RIDE_CONTROL);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_control_variance", ::CrazyJokVIS.JOCKEY_RIDE_CONTROL_VARIANCE);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_ride_damage_delay", ::CrazyJokVIS.JOCKEY_RIDE_DAMAGE_DELAY);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_min_mounted_speed", ::CrazyJokVIS.JOCKEY_MIN_RIDE_SPEED_FACTOR);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_leap_again_timer", ::CrazyJokVIS.JOCKEY_LEAP_COOLDOWN);
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_interval", ::CrazyJokVIS.JOCKEY_LEAP_COOLDOWN);
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_interval_post_incap", ::CrazyJokVIS.JOCKEY_LEAP_COOLDOWN_POST_INCAP);
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_max_distance", ::CrazyJokVIS.JOCKEY_LEAP_MAX_DISTANCE);
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_power", ::CrazyJokVIS.JOCKEY_LEAP_POWER);
	// KIRIN NO-CVAR: Convars.SetValue("jockey_pounce_max_loft_angle", ::CrazyJokVIS.JOCKEY_POUNCE_MAX_ANGLE);
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_attach_distance", ::CrazyJokVIS.JOCKEY_LEAP_ATTACH_DISTANCE);
	
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_claw_range", ::CrazyJokVIS.JOCKEY_GLOBAL_CLAW_RANGE);
	
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_area_current_factor", "0.5");
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_area_hazard_bonus", "9000.0");
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_area_range_factor", "3.0");
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_area_visibility_factor", "100.0");
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_attach_delay", "0");
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_blend_rate", "1.5");
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_lookahead", "900.0");
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_min_ledge_distance", "2000.0f");
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_pounced_surv_bark", "0");
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_ride_hazard_scan_distance", "2000.0");
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_ride_scan_distance", "2000.0");
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_ride_scan_interval", "0.5");
	// KIRIN NO-CVAR: Convars.SetValue("jockey_pounce_loft_rate", ".050");
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_far_attach_delay", "0");
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_force_attach_distance", "60");
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_interval_post_ride", "0");
}

// Called at the start of each round to initialize and reset the system
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_round_start(params)
{
	::CrazyJokVIS.gameMode = Director.GetGameMode();
	::CrazyJokVIS.gameMode2 = Director.GetGameModeBase();
	printl("gameMode is " + gameMode + ", gameMode2 is " + gameMode2)
	::CrazyJokVIS.isVersusMode = (gameMode == "versus" || gameMode == "survivalversus" || gameMode == "scavenge" || gameMode == "teamversus" || gameMode == "teamscavenge" || gameMode2 == "versus");

	if (::CrazyJokVIS.isVersusMode)
	{
		::CrazyJokVIS.UpdateVersusStats();
	}

	if (::CrazyJokVIS.originalSwingDuration != null)
	{
		// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_duration", ::CrazyJokVIS.originalSwingDuration);
		::CrazyJokVIS.originalSwingDuration = null;
	}
	
	::CrazyJokVIS.jockeyArray.clear();
	::CrazyJokVIS.bunnyVictims.clear();
	::CrazyJokVIS.jockeyVariants.clear();
	::CrazyJokVIS.vomitVictims.clear();
	::CrazyJokVIS.activeMountedJockeys.clear();
	::CrazyJokVIS.originalVictimSpeeds.clear();
	::CrazyJokVIS.rocketJockeys.clear();
	::CrazyJokVIS.incapVictims.clear();
	::CrazyJokVIS.glowTimers.clear();
	::CrazyJokVIS.disarmTimers.clear();
	::CrazyJokVIS.versusTankJockeys.clear();
	::CrazyJokVIS.tankJockeyCount = 0;

	::CrazyJokVIS.ghostJockeyVariants.clear();
	::CrazyJokVIS.ghostVariantNotified.clear();
	::CrazyJokVIS.lastGhostCheckTime = 0.0;
	local oldTimer = Entities.FindByName(null, "JockeyStealthTimer");
	if (oldTimer && oldTimer.IsValid())
	{
		oldTimer.Kill();
	}

	::CrazyJokVIS.PrecacheSounds();
	::CrazyJokVIS.InitializeColorSystem();
	::CrazyJokVIS.ApplyDirectorSettings();
	::CrazyJokVIS.ApplyGlobalDamageSettings();
	if (!::CrazyJokVIS.isVersusMode)
	{
		local currentDifficulty = Convars.GetStr("z_difficulty").tolower();
		::CrazyJokVIS.UpdateDifficultyStats(currentDifficulty);
	}

	SpawnEntityFromTable("logic_timer",
	{
		targetname = "JockeyStealthTimer",
		RefireTime = 0.05,
		OnTimer = "!self,RunScriptCode,::CrazyJokVIS.JockeyThinker()"
	});
}

// Called when any player spawns
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_player_spawn(params)
{
	if (!("userid" in params)) return;
	::CrazyJokVIS.gameMode = Director.GetGameMode();
	::CrazyJokVIS.gameMode2 = Director.GetGameModeBase();
	::CrazyJokVIS.isVersusMode = (gameMode == "versus" || gameMode == "survivalversus" || gameMode == "scavenge" || gameMode == "teamversus" || gameMode == "teamscavenge" || gameMode2 == "versus");
	local player = GetPlayerFromUserID(params.userid);
	if (player && player.IsValid())
	{
		NetProps.SetPropFloat(player, "m_flGravity", 1.0); 
		
		if (player.GetZombieType() == 5) // Is Jockey
		{
			if (player.IsGhost())
			{
				local entityIndex = player.GetEntityIndex();
				local playerName = player.GetPlayerName();
				local key = playerName + "_" + entityIndex;
				
				// --- FIX: Same logic as UpdateGhostVariantSystem ---
				if (!(key in ::CrazyJokVIS.ghostJockeyVariants) || !("variant" in ::CrazyJokVIS.ghostJockeyVariants[key]))
				{
					local variant = ::CrazyJokVIS.SelectJockeyVariant(); // Select a new variant
					local baseHealth = ::CrazyJokVIS.GetVariantBaseHealth(variant);
					
					if (key in ::CrazyJokVIS.ghostJockeyVariants && ::CrazyJokVIS.GHOST_RESPAWN_HEALTH_RETENTION)
					{
						::CrazyJokVIS.ghostJockeyVariants[key].variant <- variant;
						// baseHealth is already stored, keep it
					}
					else
					{
						local calculatedHealth = ::CrazyJokVIS.CalculateVariantHealthWithMultipliers(variant, baseHealth);
						::CrazyJokVIS.ghostJockeyVariants[key] <- { 
							variant = variant, 
							health = calculatedHealth,
							baseHealth = baseHealth 
						};
					}
					::CrazyJokVIS.ghostVariantNotified[key] <- false;
				}
				// --- END FIX ---
				
				if (!::CrazyJokVIS.ghostVariantNotified[key])
				{
					local variantData = ::CrazyJokVIS.ghostJockeyVariants[key];
					if ("variant" in variantData) // Check if variant exists
					{
						::CrazyJokVIS.NotifyGhostVariant(player, variantData.variant, variantData.baseHealth);
						::CrazyJokVIS.ghostVariantNotified[key] = true;
					}
				}
			}
			else // Not a ghost, actually spawning
			{
				if (::CrazyJokVIS.jockeyArray.find(player) == null)
				{
					::CrazyJokVIS.jockeyArray.append(player);
					
					local appliedGhostData = ::CrazyJokVIS.ApplyGhostVariantOnSpawn(player); 
					
					if (!appliedGhostData || !(player in ::CrazyJokVIS.jockeyVariants))
					{
						local variant = ::CrazyJokVIS.SelectJockeyVariant();
						::CrazyJokVIS.jockeyVariants[player] <- variant;
					}

					local variant = ::CrazyJokVIS.jockeyVariants[player];

					if (player.GetHealth() <= 1)
					{
						local baseHealth = ::CrazyJokVIS.GetVariantBaseHealth(variant);
						local finalHealth = ::CrazyJokVIS.CalculateVariantHealthWithMultipliers(variant, baseHealth);
						NetProps.SetPropInt(player, "m_iHealth", finalHealth);
						NetProps.SetPropInt(player, "m_iMaxHealth", finalHealth);
					}
					
					::CrazyJokVIS.ApplyVariantStats(player, variant);
					::CrazyJokVIS.NotifySpawnVariant(player, variant);
					
					if (variant == ::CrazyJokVIS.JOCKEY_VARIANT_TANK)
					{
						if (::CrazyJokVIS.isVersusMode)
						{
							::CrazyJokVIS.versusTankJockeys[player] <- {
								spawnTime = Time(),
								notified_30s = false,
								lastNotifiedSecond = 0
							};
						}
						
						if (::CrazyJokVIS.tankJockeyCount == 0)
						{
							::CrazyJokVIS.originalSwingDuration = Convars.GetFloat("z_gun_swing_duration");
							// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_duration", 0.0);
							::CrazyJokVIS.ClientPrintAll(3, "\x04" + "A menacing presence disables your shoves!");
							::CrazyJokVIS.PlaySoundForAll("UI.BeepWarn");
						}
						::CrazyJokVIS.tankJockeyCount++;
					}
				}

				player.SetContext("StunnedUntilInt", "0", 0);
				player.SetContext("SlowedUntilInt", "0", 0);
				player.SetContext("JockeyCleanedUp", "0", 0);
				player.SetContext("WasLunging", "0", 0);
				
				// if (::CrazyJokVIS.jockeyVariants[player] != ::CrazyJokVIS.JOCKEY_VARIANT_TANK)
				// {
				// 	::CrazyJokVIS.ApplyStealth(player);
				// }
			}
		}
		else if (player.IsSurvivor() && ::CrazyJokVIS.survivorSpawnPosition == null)
		{
			::CrazyJokVIS.survivorSpawnPosition = player.GetOrigin();
		}
	}
}



// Called when a jockey successfully mounts a survivor
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_jockey_ride(params)
{
	local victim = GetPlayerFromUserID(params.victim);
	local jockey = GetPlayerFromUserID(params.userid);
	if (victim && victim.IsValid() && jockey && jockey.IsValid())
	{
		if (!::CrazyJokVIS.JOCKEY_SHOULD_INCAP_AT_LEDGE)
		{
			DoEntFire("!self", "DisableLedgeHang", "", 0, victim, victim);
		}

		if (jockey in ::CrazyJokVIS.jockeyVariants)
		{
			local variant = ::CrazyJokVIS.jockeyVariants[jockey];

			::CrazyJokVIS.ApplyVariantMountSpeed(jockey, victim, variant);
			switch (variant)
			{
				case ::CrazyJokVIS.JOCKEY_VARIANT_AQUA:
					::CrazyJokVIS.bunnyVictims[victim] <- true;
					NetProps.SetPropInt(jockey, "m_iMaxHealth", 100);
					break;
				case ::CrazyJokVIS.JOCKEY_VARIANT_DARK_GREEN:
					::CrazyJokVIS.ApplyBoomerVomit(victim, 15.0);
					break;
				case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW_GREEN:
					DropSpit(victim.GetOrigin());
					break;
				case ::CrazyJokVIS.JOCKEY_VARIANT_BLACK:
					g_rr.rr_PlaySoundFile(victim, 0, "ui/gift_drop.wav", 0, 0, 1, 0);
					if (::CrazyJokVIS.TeleportSurvivorToHighestPoint(victim))
					{
						// Schedule delayed and repeated damage to victim to handle grace period
						::CrazyJokVIS.blackVictims[victim] <- {startTime = Time() + 0.2, endTime = Time() + 5.5};
						jockey.TakeDamage(jockey.GetHealth() + 1, 0, null);
						g_rr.rr_PlaySoundFile(victim, 0, "music/flu/jukebox/all_i_want_for_xmas.wav", 0, 0, 1, 0);
						::CrazyJokVIS.ClientPrintAll(3, "\x05"+ "Dark is the night... " + "\x04" +victim.GetPlayerName() + "\x05" + " will not return!");
					}
					break;
				case ::CrazyJokVIS.JOCKEY_VARIANT_ORANGE:
					break;
				case ::CrazyJokVIS.JOCKEY_VARIANT_BLUE:
					NetProps.SetPropInt(jockey, "m_iMaxHealth", 100);
					break;
				case ::CrazyJokVIS.JOCKEY_VARIANT_MAGENTA:
					if (::CrazyJokVIS.survivorSpawnPosition != null)
					{
						victim.SetOrigin(::CrazyJokVIS.survivorSpawnPosition);
						victim.SetVelocity(Vector(0, 0, 0));
						jockey.TakeDamage(jockey.GetHealth() + 1, 0, null);
						g_rr.rr_PlaySoundFile(victim, 0, "ui/gift_drop.wav", 0, 0, 1, 0);
						::CrazyJokVIS.ClientPrintAll(3, "\x03" + victim.GetPlayerName() + " was teleported to the start!");
					}
					else
					{
					}
					break;
				case ::CrazyJokVIS.JOCKEY_VARIANT_ROCKET:
					::CrazyJokVIS.StartRocketJockeyLaunch(jockey, victim);
					break;
				case ::CrazyJokVIS.JOCKEY_VARIANT_GRAY:
					::CrazyJokVIS.ApplyIncapDeathEffect(victim);
					::CrazyJokVIS.ClientPrintAll(3, "\x05" + "Warning: " + "\x03" + victim.GetPlayerName() + " will die instantly if incapacitated!");
					break;
				case ::CrazyJokVIS.JOCKEY_VARIANT_VIOLET:
					break;
				case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW:
					break;
				case ::CrazyJokVIS.JOCKEY_VARIANT_CYAN:
					::CrazyJokVIS.StartDisarmSequence(jockey, victim);
					break;
			}
		}
	}
}

// Called when a jockey ride ends (dismount, shove, or death)
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_jockey_ride_end(params)
{
	local victim = GetPlayerFromUserID(params.victim);
	local jockey = GetPlayerFromUserID(params.userid);
	if (victim && victim.IsValid())
	{
		if (!::CrazyJokVIS.JOCKEY_SHOULD_INCAP_AT_LEDGE)
		{
			DoEntFire("!self", "EnableLedgeHang", "", 0, victim, victim);
		}

		if (victim in ::CrazyJokVIS.bunnyVictims)
		{
			::CrazyJokVIS.bunnyVictims.rawdelete(victim);
		}

		if (victim in ::CrazyJokVIS.vomitVictims)
		{
			::CrazyJokVIS.CleanupVomitEffect(victim);
		}

		if (jockey && jockey.IsValid() && jockey in ::CrazyJokVIS.jockeyVariants)
		{
			local variant = ::CrazyJokVIS.jockeyVariants[jockey];
			if (variant == ::CrazyJokVIS.JOCKEY_VARIANT_GRAY)
			{
				::CrazyJokVIS.RestoreIncapCount(victim);
			}
		}
	}

	if (jockey && jockey.IsValid())
	{
		::CrazyJokVIS.CleanupMountedJockey(jockey);
		if (jockey in ::CrazyJokVIS.rocketJockeys)
		{
			::CrazyJokVIS.CancelRocketJockeyLaunch(jockey);
		}

		::CrazyJokVIS.StopDisarmSequence(jockey);
		if (jockey in ::CrazyJokVIS.glowTimers)
		{
			::CrazyJokVIS.glowTimers.rawdelete(jockey);
		}
	}
}

// Called when a player changes team (e.g., ghost to survivor)
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_player_team(params)
{
	if (!("userid" in params)) return;
	local player = GetPlayerFromUserID(params.userid);
	if (player && player.IsValid())
	{
		NetProps.SetPropFloat(player, "m_flGravity", 1.0); 
			
		local entityIndex = player.GetEntityIndex();
		local playerName = player.GetPlayerName();
		local key = playerName + "_" + entityIndex; // Use the key logic
		
		// Clean up ghost variant data
		if (key in ::CrazyJokVIS.ghostJockeyVariants)
		{
			::CrazyJokVIS.ghostJockeyVariants.rawdelete(key);
		}
		if (key in ::CrazyJokVIS.ghostVariantNotified)
		{
			::CrazyJokVIS.ghostVariantNotified.rawdelete(key);
		}
		
		if (player.GetZombieType() == 5)
		{
			::CrazyJokVIS.CleanupJockey(player);
			::CrazyJokVIS.CleanupMountedJockey(player);
			::CrazyJokVIS.StopDisarmSequence(player);
			if (player in ::CrazyJokVIS.rocketJockeys)
				::CrazyJokVIS.CancelRocketJockeyLaunch(player);
			if (player in ::CrazyJokVIS.jockeyVariants)
				::CrazyJokVIS.jockeyVariants.rawdelete(player);
			if (player in ::CrazyJokVIS.glowTimers)
				::CrazyJokVIS.glowTimers.rawdelete(player);
		}
	}
}

// Called when any player dies
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_player_death(params)
{
	if (!("userid" in params)) return;
	local player = GetPlayerFromUserID(params.userid);
	if (player && player.IsValid())
	{
		NetProps.SetPropFloat(player, "m_flGravity", 1.0); 
			
		if (player.GetZombieType() == 5)
		{
			::CrazyJokVIS.StoreJockeyHealthForRespawn(player); // This is now fixed
			
			if (player in ::CrazyJokVIS.jockeyVariants)
			{
				local variant = ::CrazyJokVIS.jockeyVariants[player];
				if (variant == ::CrazyJokVIS.JOCKEY_VARIANT_ORANGE)
				{
					::CrazyJokVIS.CreateOrangeJockeyExplosion(player);
				}
				else if (variant == ::CrazyJokVIS.JOCKEY_VARIANT_GRAY)
				{
					if (player in ::CrazyJokVIS.activeMountedJockeys)
					{
						local victim = ::CrazyJokVIS.activeMountedJockeys[player].victim;
						if (victim && victim.IsValid())
						{
							::CrazyJokVIS.RestoreIncapCount(victim);
						}
					}
				}
			}

			::CrazyJokVIS.CleanupJockey(player);
			::CrazyJokVIS.CleanupMountedJockey(player);
			::CrazyJokVIS.StopDisarmSequence(player);
			if (player in ::CrazyJokVIS.rocketJockeys)
				::CrazyJokVIS.CancelRocketJockeyLaunch(player);
			if (player in ::CrazyJokVIS.jockeyVariants)
				::CrazyJokVIS.jockeyVariants.rawdelete(player);
			if (player in ::CrazyJokVIS.glowTimers)
				::CrazyJokVIS.glowTimers.rawdelete(player);
		}

		if (player in ::CrazyJokVIS.bunnyVictims)
			::CrazyJokVIS.bunnyVictims.rawdelete(player);

		if (player in ::CrazyJokVIS.vomitVictims)
			::CrazyJokVIS.CleanupVomitEffect(player);
		if (player in ::CrazyJokVIS.incapVictims)
		{
			::CrazyJokVIS.incapVictims.rawdelete(player);
		}
	}
}


// Called when the game difficulty ConVar is changed
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_difficulty_changed(params)
{
	if ("strDifficulty" in params)
	{
		local newDifficulty = params["strDifficulty"].tolower();
		::CrazyJokVIS.UpdateDifficultyStats(newDifficulty);
	}
}

// Centralized function to clean up all effects from a jockey
// ----------------------------------------------------------------------------------------------------------------------------
function CleanupJockey(player)
{
	if (player && player.IsValid())
	{
		NetProps.SetPropFloat(player, "m_flGravity", 1.0); 
			
		if (player in ::CrazyJokVIS.jockeyVariants && ::CrazyJokVIS.jockeyVariants[player] == ::CrazyJokVIS.JOCKEY_VARIANT_TANK)
		{
			::CrazyJokVIS.tankJockeyCount--;
			if (::CrazyJokVIS.tankJockeyCount <= 0)
			{
				if(::CrazyJokVIS.originalSwingDuration != null)
				{
					// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_duration", ::CrazyJokVIS.originalSwingDuration);
					::CrazyJokVIS.originalSwingDuration = null;
					::CrazyJokVIS.ClientPrintAll(3, "\x05The menacing presence has faded. Your shoves are effective again!");
					::CrazyJokVIS.PlaySoundForAll("UI.BeepClear");
				}
				::CrazyJokVIS.tankJockeyCount = 0;
			}
		}
		
		if (player in ::CrazyJokVIS.versusTankJockeys)
		{
			::CrazyJokVIS.versusTankJockeys.rawdelete(player);
		}

		NetProps.SetPropInt(player, "m_Glow.m_iGlowType", 0);
		NetProps.SetPropInt(player, "m_nRenderMode", 0);
		DoEntFire("!self", "Alpha", "255", 0, player, player);
		player.SetContext("JockeyCleanedUp", "1", 99999);

		local index = ::CrazyJokVIS.jockeyArray.find(player);
		if (index != null)
		{
			::CrazyJokVIS.jockeyArray.remove(index);
		}
	}
}


// Event handlers for various stun types
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_player_shoved(params) { ::CrazyJokVIS.HandleStun(params); }
function OnGameEvent_entity_shoved(params) { ::CrazyJokVIS.HandleStun(params); }

// Centralized function to handle jockey stun logic
// ----------------------------------------------------------------------------------------------------------------------------
function HandleStun(params)
{
    local jockey = ::CrazyJokVIS.GetJockeyFromParams(params);
    if (!jockey || !jockey.IsValid() || jockey.GetZombieType() != 5 || jockey.GetContext("JockeyCleanedUp") == "1") return;
    local stun_end_time_int = (Time() + ::CrazyJokVIS.STUN_DURATION) * 100;
    jockey.SetContext("StunnedUntilInt", format("%d", stun_end_time_int), 0);

    // ::CrazyJokVIS.RemoveStealth(jockey);
    if (jockey in ::CrazyJokVIS.jockeyVariants)
    {
        local variant = ::CrazyJokVIS.jockeyVariants[jockey];
        ::CrazyJokVIS.ApplyVariantGlow(jockey, variant);
    }
    else
    {
        ::CrazyJokVIS.ApplyGlow(jockey, ::CrazyJokVIS.PRINCIPAL_GLOW_COLOR);
    }
}

// Main update loop (Thinker) for managing all active jockeys and effects
// ----------------------------------------------------------------------------------------------------------------------------
function JockeyThinker()
{
	::CrazyJokVIS.gameMode = Director.GetGameMode();
	::CrazyJokVIS.gameMode2 = Director.GetGameModeBase();
	::CrazyJokVIS.isVersusMode = (gameMode == "versus" || gameMode == "survivalversus" || gameMode == "scavenge" || gameMode == "teamversus" || gameMode == "teamscavenge" || gameMode2 == "versus");	
	::CrazyJokVIS.UpdateGhostVariantSystem();
	local currentTime = Time();
	
	if ((::CrazyJokVIS.isVersusMode) && ::CrazyJokVIS.versusTankJockeys.len() > 0)
	{
		local tanksToKill = [];
		foreach (jockey, data in ::CrazyJokVIS.versusTankJockeys)
		{
			if (!jockey || !jockey.IsValid() || jockey.IsDead() || jockey.GetZombieType() != 5)
			{
				tanksToKill.append(jockey);
				continue;
			}
			
			local elapsedTime = currentTime - data.spawnTime;
			local remainingTime = ::CrazyJokVIS.TANK_JOCKEY_VERSUS_LIFESPAN - elapsedTime;
			
			if (remainingTime <= 0.0)
			{
				ClientPrint(jockey, 3, "\x04[CRAZY JOCKEYS] \x05Your time is up!");
				::CrazyJokVIS.PlaySoundForPlayer(jockey, "UI.BeepWarn");
				jockey.TakeDamage(jockey.GetHealth() + 1, 0, null);
				tanksToKill.append(jockey);
				continue;
			}
			
			local remainingSecondsInt = remainingTime.tointeger();
			
			if (remainingTime <= 11)
			{
				if (data.lastNotifiedSecond != remainingSecondsInt)
				{
					ClientPrint(jockey, 3, "\x04[CRAZY JOCKEYS] \x05Time remaining: " + remainingSecondsInt + "...");
					::CrazyJokVIS.PlaySoundForPlayer(jockey, "UI.BeepClear");
					data.lastNotifiedSecond = remainingSecondsInt;
					data.notified_30s = true;
				}
			}
			else if (remainingTime <= 30.5 && !data.notified_30s)
			{
				ClientPrint(jockey, 3, "\x04[CRAZY JOCKEYS]"+"\x01"+" 30 seconds remaining!");
				::CrazyJokVIS.PlaySoundForPlayer(jockey, "UI.BeepWarn");
				data.notified_30s = true;
			}
		}
		
		foreach (jockey in tanksToKill)
		{
			if (jockey in ::CrazyJokVIS.versusTankJockeys)
				::CrazyJokVIS.versusTankJockeys.rawdelete(jockey);
		}
	}

	foreach (victim, active in ::CrazyJokVIS.bunnyVictims)
	{
		if (victim && victim.IsValid() && !victim.IsDead())
		{
			local flags = NetProps.GetPropInt(victim, "m_fFlags");
			if ((flags & 1) != 0)
			{
				local vel = victim.GetVelocity();
				vel.z = ::CrazyJokVIS.BUNNY_JOCKEY_FORCE;
				victim.SetVelocity(vel);
			}
		}
	}

	local rocketJockeysToCheck = ::CrazyJokVIS.rocketJockeys;
	foreach (jockey, rocketData in rocketJockeysToCheck)
	{
		if (!jockey || !jockey.IsValid() || jockey.IsDead())
		{
			::CrazyJokVIS.CancelRocketJockeyLaunch(jockey);
			continue;
		}

		if (!rocketData.ascentActive)
		{
			::CrazyJokVIS.UpdateRocketJockeyCountdown(jockey);
		}
		else
		{
			::CrazyJokVIS.HandleRocketJockeyAscent(jockey);
		}
	}

	local jockeysToCheck = ::CrazyJokVIS.jockeyArray.slice(0);
	foreach (player in jockeysToCheck)
	{
		if (!player.IsValid() || player.GetZombieType() != 5 || player.IsDead() || player.GetContext("JockeyCleanedUp") == "1")
		{
			if (player.IsValid()) ::CrazyJokVIS.CleanupJockey(player);
			continue;
		}

		if (player.IsGhost())
		{
			::CrazyJokVIS.CleanupJockey(player);
			continue;
		}

		local ability = NetProps.GetPropEntity(player, "m_customAbility");
		if (ability && ability.IsValid())
		{
			local isLunging = NetProps.GetPropInt(ability, "m_isLunging") == 1;
			local wasLunging = player.GetContext("WasLunging") == "1";

			if (isLunging && !wasLunging)
			{
				local jumpForce = ::CrazyJokVIS.JOCKEY_DEFAULT_JUMP_FORCE;
				if (player in ::CrazyJokVIS.jockeyVariants)
				{
					local variant = ::CrazyJokVIS.jockeyVariants[player];
					switch (variant)
					{
						case ::CrazyJokVIS.JOCKEY_VARIANT_AQUA: jumpForce = ::CrazyJokVIS.JOCKEY_AQUA_JUMP_FORCE; break;
						case ::CrazyJokVIS.JOCKEY_VARIANT_BLUE: jumpForce = ::CrazyJokVIS.JOCKEY_BLUE_JUMP_FORCE; break;
						case ::CrazyJokVIS.JOCKEY_VARIANT_DARK_GREEN: jumpForce = ::CrazyJokVIS.JOCKEY_DARK_GREEN_JUMP_FORCE; break;
						case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW_GREEN: jumpForce = ::CrazyJokVIS.JOCKEY_YELLOW_GREEN_JUMP_FORCE; break;
						case ::CrazyJokVIS.JOCKEY_VARIANT_BLACK: jumpForce = ::CrazyJokVIS.JOCKEY_BLACK_JUMP_FORCE; break;
						case ::CrazyJokVIS.JOCKEY_VARIANT_ORANGE: jumpForce = ::CrazyJokVIS.JOCKEY_ORANGE_JUMP_FORCE; break;
						case ::CrazyJokVIS.JOCKEY_VARIANT_MAGENTA: jumpForce = ::CrazyJokVIS.JOCKEY_MAGENTA_JUMP_FORCE; break;
						case ::CrazyJokVIS.JOCKEY_VARIANT_GRAY: jumpForce = ::CrazyJokVIS.JOCKEY_GRAY_JUMP_FORCE; break;
						case ::CrazyJokVIS.JOCKEY_VARIANT_ROCKET: jumpForce = ::CrazyJokVIS.JOCKEY_ROCKET_JUMP_FORCE; break;
						case ::CrazyJokVIS.JOCKEY_VARIANT_VIOLET: jumpForce = ::CrazyJokVIS.JOCKEY_VIOLET_JUMP_FORCE; break;
						case ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW: jumpForce = ::CrazyJokVIS.JOCKEY_YELLOW_JUMP_FORCE; break;
						case ::CrazyJokVIS.JOCKEY_VARIANT_CYAN: jumpForce = ::CrazyJokVIS.JOCKEY_CYAN_JUMP_FORCE; break;
						case ::CrazyJokVIS.JOCKEY_VARIANT_TANK: jumpForce = ::CrazyJokVIS.JOCKEY_TANK_JUMP_FORCE; break;
					}
				}

				local vel = NetProps.GetPropVector(player, "m_vecAbsVelocity");
				vel.z = jumpForce;
				player.SetAbsVelocity(vel);
			}
			player.SetContext("WasLunging", isLunging ? "1" : "0", 0);
		}
		
		// if (!(player in ::CrazyJokVIS.jockeyVariants) || (::CrazyJokVIS.jockeyVariants[player] != ::CrazyJokVIS.JOCKEY_VARIANT_TANK))
		// {
		// 	::CrazyJokVIS.ApplyStealth(player);
		// }
		
		local stunnedUntilStr = player.GetContext("StunnedUntilInt");
		local isStunnedByContext = (stunnedUntilStr != null && stunnedUntilStr != "" && stunnedUntilStr != "0" && (currentTime * 100) < stunnedUntilStr.tointeger());
		local isStaggeredByEngine = player.IsStaggering();
		
		if (isStaggeredByEngine && !isStunnedByContext)
		{
			local stun_end_time_int = (currentTime + ::CrazyJokVIS.STUN_DURATION) * 100;
			player.SetContext("StunnedUntilInt", format("%d", stun_end_time_int), 0);
			isStunnedByContext = true;
		}

		if (isStunnedByContext)
		{
			// ::CrazyJokVIS.RemoveStealth(player);
			local blinkState = (currentTime / ::CrazyJokVIS.BLINK_INTERVAL).tointeger() % 2;

			if (player in ::CrazyJokVIS.jockeyVariants)
			{
				local variant = ::CrazyJokVIS.jockeyVariants[player];
				::CrazyJokVIS.ApplyVariantGlow(player, variant, blinkState == 1);
			}
			else
			{
				::CrazyJokVIS.ApplyGlow(player, blinkState == 0 ? ::CrazyJokVIS.PRINCIPAL_GLOW_COLOR : ::CrazyJokVIS.SECONDARY_GLOW_COLOR);
			}
		}
		else
		{
			::CrazyJokVIS.ManageProximityGlow(player);
			if (stunnedUntilStr != null && stunnedUntilStr != "" && stunnedUntilStr != "0")
				player.SetContext("StunnedUntilInt", "0", 0);
		}
	}

	// Handle delayed and repeated damage for black jockey victims
	local toRemove = [];
	foreach (victim, data in ::CrazyJokVIS.blackVictims)
	{
		if (!victim || !victim.IsValid())
		{
			toRemove.append(victim);
			continue;
		}

		if (currentTime > data.endTime)
		{
			toRemove.append(victim);
			continue;
		}

		if (currentTime > data.startTime && !victim.IsDead() && !victim.IsIncapacitated())
		{
			victim.TakeDamage(victim.GetHealth() + 20, 0, null);
		}
	}
	foreach (rem in toRemove)
	{
		::CrazyJokVIS.blackVictims.rawdelete(rem);
	}
}



// Manages the proximity-based glow for a jockey
// ----------------------------------------------------------------------------------------------------------------------------
function ManageProximityGlow(player)
{
	if (player.GetContext("JockeyCleanedUp") == "1" || player.IsDead())
	{
		::CrazyJokVIS.RemoveGlow(player);
		return;
	}


	if (player in ::CrazyJokVIS.jockeyVariants && ::CrazyJokVIS.jockeyVariants[player] == ::CrazyJokVIS.JOCKEY_VARIANT_TANK)
	{
		::CrazyJokVIS.ApplyVariantGlow(player, ::CrazyJokVIS.JOCKEY_VARIANT_TANK, false);
		return;
	}

	local jockeyPos = player.GetOrigin();
	local survivor = Director.GetClosestSurvivor(jockeyPos, true, true);
	local variant = ::CrazyJokVIS.jockeyVariants[player];

	if (::CrazyJokVIS.isStormActive && variant != ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW)
	{
		::CrazyJokVIS.ManageStormGlow(player, survivor);
		return;
	}

	if (player in ::CrazyJokVIS.jockeyVariants)
	{
		local variant = ::CrazyJokVIS.jockeyVariants[player];
		if (variant == ::CrazyJokVIS.JOCKEY_VARIANT_VIOLET)
		{
			if (survivor && (jockeyPos - survivor.GetOrigin()).Length() <= ::CrazyJokVIS.GLOW_DISTANCE_UNITS)
			{
				::CrazyJokVIS.RemoveGlow(player);
			}
			else
			{
				::CrazyJokVIS.ManageVioletVariantGlow(player);
			}
			return;
		}
		else if (variant == ::CrazyJokVIS.JOCKEY_VARIANT_YELLOW)
		{
			::CrazyJokVIS.ManageYellowVariantGlow(player, survivor);
			return;
		}
	}

	if (survivor && (jockeyPos - survivor.GetOrigin()).Length() <= ::CrazyJokVIS.GLOW_DISTANCE_UNITS)
	{
		::CrazyJokVIS.RemoveGlow(player);
	}
	else
	{
		if (player in ::CrazyJokVIS.jockeyVariants)
		{
			local variant = ::CrazyJokVIS.jockeyVariants[player];
			::CrazyJokVIS.ApplyVariantGlow(player, variant, false);
		}
		else
		{
			::CrazyJokVIS.ApplyGlow(player, ::CrazyJokVIS.PRINCIPAL_GLOW_COLOR);
		}
	}
}

// Utility function to get a jockey player handle from various event params
// ----------------------------------------------------------------------------------------------------------------------------
function GetJockeyFromParams(params)
{
	if ("userid" in params && params.userid != 0) return GetPlayerFromUserID(params.userid);
	if ("victim" in params && params.victim != 0) return GetPlayerFromUserID(params.victim);
	if ("jockeyuserid" in params && params.jockeyuserid != 0) return GetPlayerFromUserID(params.jockeyuserid);
	if ("entindex" in params && params.entindex != 0)
	{
		local ent = EntIndexToHScript(params.entindex);
		if (ent && ent.IsValid() && ent.IsPlayer()) return ent;
	}
	return null;
}

// Applies the stealth effect (invisibility) to a player
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyStealth(player)
{
	if (player && player.IsValid() && player.GetContext("JockeyCleanedUp") != "1" && !player.IsDead())
	{
		NetProps.SetPropInt(player, "m_nRenderMode", 1);
		DoEntFire("!self", "Alpha", "0", 0, player, player);
	}
}

// Removes the stealth effect (makes visible) from a player
// ----------------------------------------------------------------------------------------------------------------------------
function RemoveStealth(player)
{
	if (player && player.IsValid() && player.GetContext("JockeyCleanedUp") != "1" && !player.IsDead())
	{
		NetProps.SetPropInt(player, "m_nRenderMode", 0);
		DoEntFire("!self", "Alpha", "255", 0, player, player);
	}
}

// Applies a generic glow color to a player
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyGlow(player, color)
{
	if (player && player.IsValid() && player.GetContext("JockeyCleanedUp") != "1" && !player.IsDead())
	{
		NetProps.SetPropInt(player, "m_Glow.m_iGlowType", 3);
		NetProps.SetPropInt(player, "m_Glow.m_glowColorOverride", color);
		NetProps.SetPropInt(player, "m_Glow.m_bFlashing", 0);
	}
}

// Removes the glow from a player
// ----------------------------------------------------------------------------------------------------------------------------
function RemoveGlow(player)
{
	if (player && player.IsValid())
	{
		NetProps.SetPropInt(player, "m_Glow.m_iGlowType", 0);
	}
}
}



// Register Event Callbacks
__CollectGameEventCallbacks(::CrazyJokVIS);
