if ( "CRAZY_JOCKEYS_V_ACTIVE" in getroottable() ) 
{
    return;
}


::CrazyJockeys <-
{
	// Base Health Constants
	JOCKEY_AQUA_HEALTH_BASE = 225,
	JOCKEY_BLUE_HEALTH_BASE = 155,
	JOCKEY_DARK_GREEN_HEALTH_BASE = 175,
	JOCKEY_YELLOW_GREEN_HEALTH_BASE = 175,
	JOCKEY_BLACK_HEALTH_BASE = 200,
	JOCKEY_ORANGE_HEALTH_BASE = 80,
	JOCKEY_MAGENTA_HEALTH_BASE = 150,
	JOCKEY_ROCKET_HEALTH_BASE = 180,
	JOCKEY_GRAY_HEALTH_BASE = 190,
	JOCKEY_VIOLET_HEALTH_BASE = 185,
	JOCKEY_YELLOW_HEALTH_BASE = 170,
	JOCKEY_CYAN_HEALTH_BASE = 180,
	JOCKEY_TANK_HEALTH_BASE = 1800,
	JOCKEY_DEFAULT_HEALTH_BASE = 325,

	// Base Speed Multiplier Constants
	JOCKEY_AQUA_SPEED_BASE = 1.2,
	JOCKEY_BLUE_SPEED_BASE = 1.9,
	JOCKEY_DARK_GREEN_SPEED_BASE = 0.8,
	JOCKEY_YELLOW_GREEN_SPEED_BASE = 0.7,
	JOCKEY_BLACK_SPEED_BASE = 0.45,
	JOCKEY_ORANGE_SPEED_BASE = 0.6,
	JOCKEY_MAGENTA_SPEED_BASE = 0.8,
	JOCKEY_ROCKET_SPEED_BASE = 0.9,
	JOCKEY_GRAY_SPEED_BASE = 1.1,
	JOCKEY_VIOLET_SPEED_BASE = 1.0,
	JOCKEY_YELLOW_SPEED_BASE = 0.7,
	JOCKEY_CYAN_SPEED_BASE = 0.8,
	JOCKEY_TANK_SPEED_BASE = 0.6,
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
	JOCKEY_AQUA_GRAVITY_BASE = 0.9,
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
	DIFFICULTY_MULTIPLIERS = {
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

	DIFFICULTY_MULTIPLIERS_JOCKEYSTORM = {
		easy = {
			health = 0.4,
			speed = 0.5,
			damage = 1.0,
			glow_distance = 300.0,
			explosion_radius = 0.4,
			explosion_force = 0.7,
			incap_at_ledge = true
		},
		normal = {
			health = 0.55,
			speed = 0.65,
			damage = 1.2,
			glow_distance = 400.0,
			explosion_radius = 0.6,
			explosion_force = 1.2,
			incap_at_ledge = false
		},
		hard = {
			health = 0.65,
			speed = 0.75,
			damage = 1.5,
			glow_distance = 500.0,
			explosion_radius = 0.8,
			explosion_force = 1.4,
			incap_at_ledge = false
		},
		impossible = {
			health = 0.8,
			speed = 0.85,
			damage = 1.8,
			glow_distance = 600.0,
			explosion_radius = 0.85,
			explosion_force = 1.6,
			incap_at_ledge = false
		}
	},

	// Versus Mode Configuration
	VERSUS_MULTIPLIERS = {
		health = 1.2,
		speed = 0.7,
		damage = 1.6,
		glow_distance = 360.0,
		explosion_radius = 1.1,
		explosion_force = 0.7,
		incap_at_ledge = true
	},

	VERSUS_MULTIPLIERS_MUTVS = {
		health = 1.4,
		speed = 0.9,
		damage = 1.2,
		glow_distance = 400.0,
		explosion_radius = 0.8,
		explosion_force = 0.6,
		incap_at_ledge = false
	},

	VERSUS_MULTIPLIERS_JOCKEYSTORMVS = {
		health = 1.0,
		speed = 0.9,
		damage = 1.0,
		glow_distance = 320.0,
		explosion_radius = 0.9,
		explosion_force = 0.5,
		incap_at_ledge = false
	},

	// Variant Probabilities for Versus Mode (Normalized to 1.0)
	JOCKEY_VARIANT_PROBABILITIES_VERSUS = {
		DARK_GREEN = 0.11,
		VIOLET = 0.11,
		GRAY = 0.06,
		ROCKET = 0.08,
		AQUA = 0.09,
		YELLOW = 0.10,
		ORANGE = 0.07,
		YELLOW_GREEN = 0.10,
		CYAN = 0.08,
		BLUE = 0.09,
		TANK = 0.05,
		MAGENTA = 0.04,
		BLACK = 0.02,
		DEFAULT = 0.0
	},

	JOCKEY_VARIANT_PROBABILITIES_MUTVS = {
		DARK_GREEN = 0.09,
		VIOLET = 0.09,
		GRAY = 0.06,
		ROCKET = 0.08,
		AQUA = 0.09,
		YELLOW = 0.10,
		ORANGE = 0.07,
		YELLOW_GREEN = 0.10,
		CYAN = 0.08,
		BLUE = 0.09,
		TANK = 0.06,
		MAGENTA = 0.05,
		BLACK = 0.04,
		DEFAULT = 0.0
	},

	JOCKEY_VARIANT_PROBABILITIES_JOCKEYSTORMVS = {
		DARK_GREEN = 0.14,
		VIOLET = 0.095,
		GRAY = 0.04,
		ROCKET = 0.065,
		AQUA = 0.095,
		YELLOW = 0.11,
		ORANGE = 0.085,
		YELLOW_GREEN = 0.13,
		CYAN = 0.085,
		BLUE = 0.09,
		TANK = 0.015,
		MAGENTA = 0.03,
		BLACK = 0.02,
		DEFAULT = 0.0
	},

	JOCKEY_VARIANT_PROBABILITIES_JOCKEYSTORM = {
		DARK_GREEN = 0.14,
		VIOLET = 0.11,
		GRAY = 0.045,
		ROCKET = 0.08,
		AQUA = 0.085,
		YELLOW = 0.11,
		ORANGE = 0.08,
		YELLOW_GREEN = 0.13,
		CYAN = 0.09,
		BLUE = 0.07,
		TANK = 0.01,
		MAGENTA = 0.03,
		BLACK = 0.02,
		DEFAULT = 0.0
	},

	// General Configuration
	GLOW_DISTANCE_UNITS = 300.0,
	STUN_DURATION = 5.0,
	BLINK_INTERVAL = 0.1,
	GLOW_ALTERNATE_INTERVAL = 2.0,
	CYAN_JOCKEY_DISARM_INTERVAL = 2.0,
	
	// Tank Variant Configuration
	TANK_JOCKEY_PUNCH_HORIZONTAL_FORCE = 400,
	TANK_JOCKEY_PUNCH_VERTICAL_FORCE = 320,
	TANK_JOCKEY_VERSUS_LIFESPAN = 60.0,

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

	// Variant Probability Table
	JOCKEY_VARIANT_PROBABILITIES = {
		DARK_GREEN = 0.085,
		VIOLET = 0.10,
		GRAY = 0.07,
		ROCKET = 0.08,
		AQUA = 0.09,
		YELLOW = 0.10,
		ORANGE = 0.08,
		YELLOW_GREEN = 0.085,
		CYAN = 0.08,
		BLUE = 0.08,
		TANK = 0.06,
		MAGENTA = 0.05,
		BLACK = 0.04,
		DEFAULT = 0.0
	},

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
	JOCKEY_LEAP_COOLDOWN = 2.0,
	JOCKEY_LEAP_COOLDOWN_POST_INCAP = 10.0,
	JOCKEY_LEAP_MAX_DISTANCE = 250.0,
	JOCKEY_LEAP_POWER = 600.0,
	JOCKEY_POUNCE_MAX_ANGLE = 45,
	JOCKEY_LEAP_ATTACH_DISTANCE = 70.0,

	// Jockey Gameplay: Ride Mechanics
	JOCKEY_RIDE_CONTROL = 1.0,
	JOCKEY_RIDE_CONTROL_VARIANCE = 0.0,
	JOCKEY_RIDE_DAMAGE_DELAY = 0.7,
	JOCKEY_MIN_RIDE_SPEED_FACTOR = 0.8,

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
	BUNNY_JOCKEY_FORCE = 610.0,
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
    if (currentTime - ::CrazyJockeys.lastGhostCheckTime < ::CrazyJockeys.GHOST_VARIANT_PREVIEW_INTERVAL)
        return;
    ::CrazyJockeys.lastGhostCheckTime = currentTime;
    local player = null;
    while (player = Entities.FindByClassname(player, "player"))
    {
        if (player && player.IsValid() && player.IsGhost() && player.GetZombieType() == 5)
        {
            local entityIndex = player.GetEntityIndex();
            local playerName = player.GetPlayerName();
            local key = playerName + "_" + entityIndex;
            
            // --- FIX: Check if key is missing OR if key is present but has no variant ---
            if (!(key in ::CrazyJockeys.ghostJockeyVariants) || !("variant" in ::CrazyJockeys.ghostJockeyVariants[key]))
            {
                local variant = ::CrazyJockeys.SelectJockeyVariant(); // Select a new variant
                local baseHealth = ::CrazyJockeys.GetVariantBaseHealth(variant);
                
                if (key in ::CrazyJockeys.ghostJockeyVariants && ::CrazyJockeys.GHOST_RESPAWN_HEALTH_RETENTION)
                {
                    // Entry from death exists (with health), add the new variant.
                    ::CrazyJockeys.ghostJockeyVariants[key].variant <- variant;
                    // Use the stored baseHealth for consistency with the stored health
                }
                else
                {
                    // No entry, or no health retention. Create a new entry.
                    local calculatedHealth = ::CrazyJockeys.CalculateVariantHealthWithMultipliers(variant, baseHealth);
                    ::CrazyJockeys.ghostJockeyVariants[key] <- { 
                        variant = variant, 
                        health = calculatedHealth,
                        baseHealth = baseHealth
                    };
                }
                ::CrazyJockeys.ghostVariantNotified[key] <- false;
            }
            // --- END FIX ---
            
            if (!::CrazyJockeys.ghostVariantNotified[key])
            {
                local variantData = ::CrazyJockeys.ghostJockeyVariants[key];
                // We must have a variant to notify
                if ("variant" in variantData)
                {
                    ::CrazyJockeys.NotifyGhostVariant(player, variantData.variant, variantData.baseHealth);
                    ::CrazyJockeys.ghostVariantNotified[key] = true;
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
    if (!::CrazyJockeys.isVersusMode)
    {
        local currentDifficulty = Convars.GetStr("z_difficulty").tolower();
        if (currentDifficulty in ::CrazyJockeys.DIFFICULTY_MULTIPLIERS)
        {
            multiplier = ::CrazyJockeys.DIFFICULTY_MULTIPLIERS[currentDifficulty].health;
        }
        if (currentDifficulty in ::CrazyJockeys.DIFFICULTY_MULTIPLIERS_JOCKEYSTORM && ::CrazyJockeys.gameMode == "jockeystorm")
        {
            multiplier = ::CrazyJockeys.DIFFICULTY_MULTIPLIERS_JOCKEYSTORM[currentDifficulty].health;
        }
    }
    else
    {
        multiplier = ::CrazyJockeys.VERSUS_MULTIPLIERS.health;

		if (::CrazyJockeys.gameMode == "cjmutVS")
			multiplier = ::CrazyJockeys.VERSUS_MULTIPLIERS_MUTVS.health;

		if (::CrazyJockeys.gameMode == "jockeystormvs")
			multiplier = ::CrazyJockeys.VERSUS_MULTIPLIERS_JOCKEYSTORMVS.health;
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
        [::CrazyJockeys.JOCKEY_VARIANT_AQUA] = "Bunny Jockey (Light Blue)",
        [::CrazyJockeys.JOCKEY_VARIANT_BLUE] = "Sonic Jockey (Blue)", 
        [::CrazyJockeys.JOCKEY_VARIANT_DARK_GREEN] = "Boomer Jockey (Dark Green)",
        [::CrazyJockeys.JOCKEY_VARIANT_YELLOW_GREEN] = "Acid Jockey (Yellow Green)",
        [::CrazyJockeys.JOCKEY_VARIANT_BLACK] = "Sneaky Jockey (Black)",
        [::CrazyJockeys.JOCKEY_VARIANT_ORANGE] = "Propane Jockey (Light Red)",
        [::CrazyJockeys.JOCKEY_VARIANT_MAGENTA] = "Ender-Jockey (Magenta)",
        [::CrazyJockeys.JOCKEY_VARIANT_ROCKET] = "Rocket Jockey (Red)",
        [::CrazyJockeys.JOCKEY_VARIANT_GRAY] = "Killer Jockey (Gray)",
        [::CrazyJockeys.JOCKEY_VARIANT_VIOLET] = "Flicker Jockey (Purple)", 
        [::CrazyJockeys.JOCKEY_VARIANT_YELLOW] = "Inverted Jockey (Yellow)",
        [::CrazyJockeys.JOCKEY_VARIANT_CYAN] = "Stealer Jockey (Cyan)",
        [::CrazyJockeys.JOCKEY_VARIANT_TANK] = "Tank Jockey (Orange)",
        [::CrazyJockeys.JOCKEY_VARIANT_DEFAULT] = "Default Jockey"
    };
    local variantName = variant in variantNames ? variantNames[variant] : "Unknown Variant";
    local variantColor = "\x04";
    local description = "";
    switch (variant)
    {
        case ::CrazyJockeys.JOCKEY_VARIANT_AQUA:
            variantColor = "\x03";
            description = "Fast movement, causes the victim to jump constantly";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_BLUE:
            variantColor = "\x03";
            description = "Super speed but low health when mounted";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_TANK:
            variantColor = "\x05";
            description = "High health, powerful punches, ALWAYS VISIBLE and DISABLES SHOVES TO EVERY SURVIVOR";
            if (::CrazyJockeys.isVersusMode) description += " | \x03" + ::CrazyJockeys.TANK_JOCKEY_VERSUS_LIFESPAN + "s LIFESPAN";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_ORANGE:
            variantColor = "\x03";
            description = "Explodes on death";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_DARK_GREEN:
            variantColor = "\x03";
            description = "Boomer vomit effect on mount";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW_GREEN:
            variantColor = "\x03";
            description = "Creates acid puddles";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_BLACK:
            variantColor = "\x05";
            description = "Teleports to an inaccessible point, INSTAKILL.";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_MAGENTA:
            variantColor = "\x05";
            description = "Teleports survivor to the start";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_ROCKET:
            variantColor = "\x05";
            description = "Rocket launch sequence, high explosion";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_GRAY:
            variantColor = "\x03";
            description = "Instant death on incap.";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_VIOLET:
            variantColor = "\x03";
            description = "Alternating glow when distant";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW:
            variantColor = "\x03";
            description = "Inverted proximity glow";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_CYAN:
            variantColor = "\x03";
            description = "Progressively disarms victims";
            break;
        default:
            description = "Standard stealth jockey with glow";
            break;
    }
    
    local finalHealth = ::CrazyJockeys.CalculateVariantHealthWithMultipliers(variant, baseHealth);
    ClientPrint(player, 3, "\x04[CRAZY JOCKEYS] \x01You will spawn as: " + variantColor + variantName + "\x01 | Health: \x04" + finalHealth + "\x01 | " + description);
    //::CrazyJockeys.PlaySoundForPlayer(player, "UI.BeepClear");
}

// Sends a chat message to a player when they spawn, informing them of their variant (NO SOUND)
// ----------------------------------------------------------------------------------------------------------------------------
function NotifySpawnVariant(player, variant)
{
    if (!player || !player.IsValid()) return;
    local variantNames = {
        [::CrazyJockeys.JOCKEY_VARIANT_AQUA] = "Bunny Jockey (Light Blue)",
        [::CrazyJockeys.JOCKEY_VARIANT_BLUE] = "Sonic Jockey (Blue)", 
        [::CrazyJockeys.JOCKEY_VARIANT_DARK_GREEN] = "Boomer Jockey (Dark Green)",
        [::CrazyJockeys.JOCKEY_VARIANT_YELLOW_GREEN] = "Acid Jockey (Yellow Green)",
        [::CrazyJockeys.JOCKEY_VARIANT_BLACK] = "Sneaky Jockey (Black)",
        [::CrazyJockeys.JOCKEY_VARIANT_ORANGE] = "Propane Jockey (Light Red)",
        [::CrazyJockeys.JOCKEY_VARIANT_MAGENTA] = "Ender-Jockey (Magenta)",
        [::CrazyJockeys.JOCKEY_VARIANT_ROCKET] = "Rocket Jockey (Red)",
        [::CrazyJockeys.JOCKEY_VARIANT_GRAY] = "Killer Jockey (Gray)",
        [::CrazyJockeys.JOCKEY_VARIANT_VIOLET] = "Flicker Jockey (Purple)", 
        [::CrazyJockeys.JOCKEY_VARIANT_YELLOW] = "Inverted Jockey (Yellow)",
        [::CrazyJockeys.JOCKEY_VARIANT_CYAN] = "Stealer Jockey (Cyan)",
        [::CrazyJockeys.JOCKEY_VARIANT_TANK] = "Tank Jockey (Orange)",
        [::CrazyJockeys.JOCKEY_VARIANT_DEFAULT] = "Default Jockey"
    };
    local variantName = variant in variantNames ? variantNames[variant] : "Unknown Variant";
    local variantColor = "\x04"; // Default color
    local message = "";
    
    switch (variant)
    {
        case ::CrazyJockeys.JOCKEY_VARIANT_AQUA:
            variantColor = "\x03"; 
            message = "Make them jump!";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_BLUE:
            variantColor = "\x03";
            message = "Gotta Go fast!";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_TANK:
            variantColor = "\x05";
            message = "Smash them!";
            if (::CrazyJockeys.isVersusMode) message += "\x03 You have " + ::CrazyJockeys.TANK_JOCKEY_VERSUS_LIFESPAN + "s left. Good luck!";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_ORANGE:
            variantColor = "\x03";
            message = "You will explode on death!";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_DARK_GREEN:
            variantColor = "\x03";
            message = "Vomit on your victim!";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW_GREEN:
            variantColor = "\x03";
            message = "Leave acid puddles!";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_BLACK:
            variantColor = "\x05";
            message = "Teleport your victim to backrooms!";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_MAGENTA:
            variantColor = "\x05";
            message = "Send your victim back to the start!";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_ROCKET:
            variantColor = "\x05";
            message = "Prepare for liftoff!";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_GRAY:
            variantColor = "\x03";
            message = "Incapacitation means death!";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_VIOLET:
            variantColor = "\x03";
            message = "Your glow alternates from afar.";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW:
            variantColor = "\x03";
            message = "Your glow is inverted.";
            break;
        case ::CrazyJockeys.JOCKEY_VARIANT_CYAN:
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
		case ::CrazyJockeys.JOCKEY_VARIANT_AQUA: return ::CrazyJockeys.JOCKEY_AQUA_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_BLUE: return ::CrazyJockeys.JOCKEY_BLUE_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_DARK_GREEN: return ::CrazyJockeys.JOCKEY_DARK_GREEN_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW_GREEN: return ::CrazyJockeys.JOCKEY_YELLOW_GREEN_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_BLACK: return ::CrazyJockeys.JOCKEY_BLACK_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_ORANGE: return ::CrazyJockeys.JOCKEY_ORANGE_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_MAGENTA: return ::CrazyJockeys.JOCKEY_MAGENTA_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_ROCKET: return ::CrazyJockeys.JOCKEY_ROCKET_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_GRAY: return ::CrazyJockeys.JOCKEY_GRAY_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_VIOLET: return ::CrazyJockeys.JOCKEY_VIOLET_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW: return ::CrazyJockeys.JOCKEY_YELLOW_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_CYAN: return ::CrazyJockeys.JOCKEY_CYAN_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_TANK: return ::CrazyJockeys.JOCKEY_TANK_HEALTH_BASE;
		case ::CrazyJockeys.JOCKEY_VARIANT_DEFAULT: 
		default: return ::CrazyJockeys.JOCKEY_DEFAULT_HEALTH_BASE;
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
    if (key in ::CrazyJockeys.ghostJockeyVariants)
    {
        local variantData = ::CrazyJockeys.ghostJockeyVariants[key];
        
        // Critical check: did we successfully assign a variant in the ghost stage?
        if ("variant" in variantData)
        {
            local variant = variantData.variant;
            local baseHealth = variantData.baseHealth; 
            
            ::CrazyJockeys.jockeyVariants[player] <- variant;
            
            local finalHealth = 0;
            if (::CrazyJockeys.GHOST_RESPAWN_HEALTH_RETENTION && "health" in variantData) // Removed health > 0 check, logic is handled by Calculate
            {
                // Use the stored baseHealth to recalculate health based on current multipliers
                finalHealth = ::CrazyJockeys.CalculateVariantHealthWithMultipliers(variant, baseHealth);
            }
            else
            {
                // Use default calculation
                finalHealth = ::CrazyJockeys.CalculateVariantHealthWithMultipliers(variant, baseHealth);
            }

            if (finalHealth < 1) finalHealth = 1;
            NetProps.SetPropInt(player, "m_iHealth", finalHealth);
            NetProps.SetPropInt(player, "m_iMaxHealth", finalHealth); 
            
            ::CrazyJockeys.ghostJockeyVariants.rawdelete(key);
            if (key in ::CrazyJockeys.ghostVariantNotified)
            {
                ::CrazyJockeys.ghostVariantNotified.rawdelete(key);
            }
            foundData = true; 
        }
        else
        {
            // Entry existed but had no variant. This shouldn't happen, but delete it.
            ::CrazyJockeys.ghostJockeyVariants.rawdelete(key);
            if (key in ::CrazyJockeys.ghostVariantNotified)
            {
                ::CrazyJockeys.ghostVariantNotified.rawdelete(key);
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
	if (::CrazyJockeys.GHOST_RESPAWN_HEALTH_RETENTION)
	{
		local variant = player in ::CrazyJockeys.jockeyVariants ? ::CrazyJockeys.jockeyVariants[player] : ::CrazyJockeys.JOCKEY_VARIANT_DEFAULT;
		local health = player.GetHealth(); // Health might be 0 or less
		local baseHealth = ::CrazyJockeys.GetVariantBaseHealth(variant); // Store base health
		
		// Store health/baseHealth, but NOT variant.
		::CrazyJockeys.ghostJockeyVariants[key] <- { health = health, baseHealth = baseHealth };
	}
	else
	{
		// No retention, clear the entry so a new one is made from scratch.
		if (key in ::CrazyJockeys.ghostJockeyVariants)
		{
			::CrazyJockeys.ghostJockeyVariants.rawdelete(key);
		}
	}
	// --- END FIX ---
	
	// Always reset notification status
	::CrazyJockeys.ghostVariantNotified[key] <- false;
}


// Updates all variant stats based on the current game difficulty
// ----------------------------------------------------------------------------------------------------------------------------
function UpdateDifficultyStats(difficulty)
{
	local multipliers = ::CrazyJockeys.DIFFICULTY_MULTIPLIERS[difficulty];
	if (::CrazyJockeys.gameMode == "jockeystorm")
    {
        multipliers = ::CrazyJockeys.DIFFICULTY_MULTIPLIERS_JOCKEYSTORM[difficulty];
	} 
	if (!multipliers)
	{
		multipliers = ::CrazyJockeys.DIFFICULTY_MULTIPLIERS["normal"];
		if (::CrazyJockeys.gameMode == "jockeystorm")
        {
            multipliers = ::CrazyJockeys.DIFFICULTY_MULTIPLIERS_JOCKEYSTORM["normal"];
        }
	}

	::CrazyJockeys.GLOW_DISTANCE_UNITS = multipliers.glow_distance;
	::CrazyJockeys.JOCKEY_SHOULD_INCAP_AT_LEDGE = multipliers.incap_at_ledge;
	
	::CrazyJockeys.ORANGE_JOCKEY_EXPLOSION_RADIUS = (::CrazyJockeys.ORANGE_JOCKEY_EXPLOSION_RADIUS_BASE * multipliers.explosion_radius).tointeger();
	::CrazyJockeys.ORANGE_JOCKEY_EXPLOSION_DAMAGE = (::CrazyJockeys.ORANGE_JOCKEY_EXPLOSION_DAMAGE_BASE * multipliers.damage).tointeger();
	::CrazyJockeys.ROCKET_EXPLOSION_RADIUS = (::CrazyJockeys.ROCKET_EXPLOSION_RADIUS_BASE * multipliers.explosion_radius).tointeger();
	::CrazyJockeys.ROCKET_EXPLOSION_DAMAGE = (::CrazyJockeys.ROCKET_EXPLOSION_DAMAGE_BASE * multipliers.damage).tointeger();
	::CrazyJockeys.ROCKET_EXPLOSION_FORCE = (::CrazyJockeys.ROCKET_EXPLOSION_FORCE_BASE * multipliers.explosion_force).tointeger();
	
	::CrazyJockeys.JOCKEY_GLOBAL_CRAWL_DAMAGE = (::CrazyJockeys.JOCKEY_GLOBAL_CRAWL_DAMAGE_BASE * multipliers.damage).tointeger();
	::CrazyJockeys.JOCKEY_GLOBAL_MOUNT_DAMAGE = (::CrazyJockeys.JOCKEY_GLOBAL_MOUNT_DAMAGE_BASE * multipliers.damage);
	
	// Health calculation uses BASE constants
	::CrazyJockeys.JOCKEY_AQUA_HEALTH = (::CrazyJockeys.JOCKEY_AQUA_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_BLUE_HEALTH = (::CrazyJockeys.JOCKEY_BLUE_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_DARK_GREEN_HEALTH = (::CrazyJockeys.JOCKEY_DARK_GREEN_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_YELLOW_GREEN_HEALTH = (::CrazyJockeys.JOCKEY_YELLOW_GREEN_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_BLACK_HEALTH = (::CrazyJockeys.JOCKEY_BLACK_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_ORANGE_HEALTH = (::CrazyJockeys.JOCKEY_ORANGE_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_MAGENTA_HEALTH = (::CrazyJockeys.JOCKEY_MAGENTA_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_ROCKET_HEALTH = (::CrazyJockeys.JOCKEY_ROCKET_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_GRAY_HEALTH = (::CrazyJockeys.JOCKEY_GRAY_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_VIOLET_HEALTH = (::CrazyJockeys.JOCKEY_VIOLET_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_YELLOW_HEALTH = (::CrazyJockeys.JOCKEY_YELLOW_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_CYAN_HEALTH = (::CrazyJockeys.JOCKEY_CYAN_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_TANK_HEALTH = (::CrazyJockeys.JOCKEY_TANK_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_DEFAULT_HEALTH = (::CrazyJockeys.JOCKEY_DEFAULT_HEALTH_BASE * multipliers.health).tointeger();
	
	// Speed calculation uses BASE constants
	::CrazyJockeys.JOCKEY_AQUA_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_AQUA_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_BLUE_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_BLUE_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_DARK_GREEN_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_DARK_GREEN_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_YELLOW_GREEN_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_YELLOW_GREEN_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_BLACK_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_BLACK_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_ORANGE_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_ORANGE_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_MAGENTA_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_MAGENTA_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_ROCKET_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_ROCKET_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_GRAY_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_GRAY_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_VIOLET_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_VIOLET_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_YELLOW_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_YELLOW_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_CYAN_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_CYAN_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_TANK_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_TANK_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_DEFAULT_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_DEFAULT_SPEED_BASE * multipliers.speed;
	
	// Jump force calculation uses BASE constants
	::CrazyJockeys.JOCKEY_AQUA_JUMP_FORCE = ::CrazyJockeys.JOCKEY_AQUA_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_BLUE_JUMP_FORCE = ::CrazyJockeys.JOCKEY_BLUE_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_DARK_GREEN_JUMP_FORCE = ::CrazyJockeys.JOCKEY_DARK_GREEN_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_YELLOW_GREEN_JUMP_FORCE = ::CrazyJockeys.JOCKEY_YELLOW_GREEN_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_BLACK_JUMP_FORCE = ::CrazyJockeys.JOCKEY_BLACK_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_ORANGE_JUMP_FORCE = ::CrazyJockeys.JOCKEY_ORANGE_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_MAGENTA_JUMP_FORCE = ::CrazyJockeys.JOCKEY_MAGENTA_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_ROCKET_JUMP_FORCE = ::CrazyJockeys.JOCKEY_ROCKET_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_GRAY_JUMP_FORCE = ::CrazyJockeys.JOCKEY_GRAY_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_VIOLET_JUMP_FORCE = ::CrazyJockeys.JOCKEY_VIOLET_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_YELLOW_JUMP_FORCE = ::CrazyJockeys.JOCKEY_YELLOW_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_CYAN_JUMP_FORCE = ::CrazyJockeys.JOCKEY_CYAN_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_DEFAULT_JUMP_FORCE = ::CrazyJockeys.JOCKEY_DEFAULT_JUMP_FORCE_BASE * multipliers.speed;

	// Rocket forces also use speed multiplier
	::CrazyJockeys.ROCKET_ASCENT_FORCE = ::CrazyJockeys.ROCKET_ASCENT_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.ROCKET_ASCENT_FORCE_INCREMENT = ::CrazyJockeys.ROCKET_ASCENT_FORCE_INCREMENT_BASE * multipliers.speed;
	::CrazyJockeys.ROCKET_ASCENT_MAX_FORCE = ::CrazyJockeys.ROCKET_ASCENT_MAX_FORCE_BASE * multipliers.speed;
	
	::CrazyJockeys.BUNNY_JOCKEY_FORCE = ::CrazyJockeys.BUNNY_JOCKEY_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.ApplyGlobalDamageSettings();
}

// Updates all variant stats using the Versus-specific multipliers
// ----------------------------------------------------------------------------------------------------------------------------
function UpdateVersusStats()
{
	local multipliers = ::CrazyJockeys.VERSUS_MULTIPLIERS;
	if (::CrazyJockeys.gameMode == "cjmutVS")
		multipliers = ::CrazyJockeys.VERSUS_MULTIPLIERS_MUTVS;
	if (::CrazyJockeys.gameMode == "jockeystormvs")
		multipliers = ::CrazyJockeys.VERSUS_MULTIPLIERS_JOCKEYSTORMVS;

	::CrazyJockeys.GLOW_DISTANCE_UNITS = multipliers.glow_distance;
	
	::CrazyJockeys.ORANGE_JOCKEY_EXPLOSION_RADIUS = (::CrazyJockeys.ORANGE_JOCKEY_EXPLOSION_RADIUS_BASE * multipliers.explosion_radius).tointeger();
	::CrazyJockeys.ORANGE_JOCKEY_EXPLOSION_DAMAGE = (::CrazyJockeys.ORANGE_JOCKEY_EXPLOSION_DAMAGE_BASE * multipliers.damage).tointeger();
	::CrazyJockeys.ROCKET_EXPLOSION_RADIUS = (::CrazyJockeys.ROCKET_EXPLOSION_RADIUS_BASE * multipliers.explosion_radius).tointeger();
	::CrazyJockeys.ROCKET_EXPLOSION_DAMAGE = (::CrazyJockeys.ROCKET_EXPLOSION_DAMAGE_BASE * multipliers.damage).tointeger();
	::CrazyJockeys.ROCKET_EXPLOSION_FORCE = (::CrazyJockeys.ROCKET_EXPLOSION_FORCE_BASE * multipliers.explosion_force).tointeger();
	
	::CrazyJockeys.JOCKEY_GLOBAL_CRAWL_DAMAGE = (::CrazyJockeys.JOCKEY_GLOBAL_CRAWL_DAMAGE_BASE * multipliers.damage).tointeger();
	::CrazyJockeys.JOCKEY_GLOBAL_MOUNT_DAMAGE = (::CrazyJockeys.JOCKEY_GLOBAL_MOUNT_DAMAGE_BASE * multipliers.damage);
	
	// Health calculation uses BASE constants
	::CrazyJockeys.JOCKEY_AQUA_HEALTH = (::CrazyJockeys.JOCKEY_AQUA_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_BLUE_HEALTH = (::CrazyJockeys.JOCKEY_BLUE_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_DARK_GREEN_HEALTH = (::CrazyJockeys.JOCKEY_DARK_GREEN_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_YELLOW_GREEN_HEALTH = (::CrazyJockeys.JOCKEY_YELLOW_GREEN_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_BLACK_HEALTH = (::CrazyJockeys.JOCKEY_BLACK_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_ORANGE_HEALTH = (::CrazyJockeys.JOCKEY_ORANGE_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_MAGENTA_HEALTH = (::CrazyJockeys.JOCKEY_MAGENTA_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_ROCKET_HEALTH = (::CrazyJockeys.JOCKEY_ROCKET_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_GRAY_HEALTH = (::CrazyJockeys.JOCKEY_GRAY_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_VIOLET_HEALTH = (::CrazyJockeys.JOCKEY_VIOLET_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_YELLOW_HEALTH = (::CrazyJockeys.JOCKEY_YELLOW_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_CYAN_HEALTH = (::CrazyJockeys.JOCKEY_CYAN_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_TANK_HEALTH = (::CrazyJockeys.JOCKEY_TANK_HEALTH_BASE * multipliers.health).tointeger();
	::CrazyJockeys.JOCKEY_DEFAULT_HEALTH = (::CrazyJockeys.JOCKEY_DEFAULT_HEALTH_BASE * multipliers.health).tointeger();
	
	// Speed calculation uses BASE constants
	::CrazyJockeys.JOCKEY_AQUA_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_AQUA_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_BLUE_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_BLUE_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_DARK_GREEN_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_DARK_GREEN_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_YELLOW_GREEN_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_YELLOW_GREEN_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_BLACK_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_BLACK_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_ORANGE_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_ORANGE_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_MAGENTA_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_MAGENTA_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_ROCKET_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_ROCKET_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_GRAY_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_GRAY_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_VIOLET_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_VIOLET_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_YELLOW_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_YELLOW_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_CYAN_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_CYAN_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_TANK_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_TANK_SPEED_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_DEFAULT_MOVEMENT_SPEED_MULTIPLIER = ::CrazyJockeys.JOCKEY_DEFAULT_SPEED_BASE * multipliers.speed;
	
	// Jump force calculation uses BASE constants
	::CrazyJockeys.JOCKEY_AQUA_JUMP_FORCE = ::CrazyJockeys.JOCKEY_AQUA_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_BLUE_JUMP_FORCE = ::CrazyJockeys.JOCKEY_BLUE_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_DARK_GREEN_JUMP_FORCE = ::CrazyJockeys.JOCKEY_DARK_GREEN_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_YELLOW_GREEN_JUMP_FORCE = ::CrazyJockeys.JOCKEY_YELLOW_GREEN_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_BLACK_JUMP_FORCE = ::CrazyJockeys.JOCKEY_BLACK_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_ORANGE_JUMP_FORCE = ::CrazyJockeys.JOCKEY_ORANGE_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_MAGENTA_JUMP_FORCE = ::CrazyJockeys.JOCKEY_MAGENTA_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_ROCKET_JUMP_FORCE = ::CrazyJockeys.JOCKEY_ROCKET_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_GRAY_JUMP_FORCE = ::CrazyJockeys.JOCKEY_GRAY_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_VIOLET_JUMP_FORCE = ::CrazyJockeys.JOCKEY_VIOLET_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_YELLOW_JUMP_FORCE = ::CrazyJockeys.JOCKEY_YELLOW_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_CYAN_JUMP_FORCE = ::CrazyJockeys.JOCKEY_CYAN_JUMP_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.JOCKEY_DEFAULT_JUMP_FORCE = ::CrazyJockeys.JOCKEY_DEFAULT_JUMP_FORCE_BASE * multipliers.speed;

	// Rocket forces also use speed multiplier
	::CrazyJockeys.ROCKET_ASCENT_FORCE = ::CrazyJockeys.ROCKET_ASCENT_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.ROCKET_ASCENT_FORCE_INCREMENT = ::CrazyJockeys.ROCKET_ASCENT_FORCE_INCREMENT_BASE * multipliers.speed;
	::CrazyJockeys.ROCKET_ASCENT_MAX_FORCE = ::CrazyJockeys.ROCKET_ASCENT_MAX_FORCE_BASE * multipliers.speed;
	
	::CrazyJockeys.BUNNY_JOCKEY_FORCE = ::CrazyJockeys.BUNNY_JOCKEY_FORCE_BASE * multipliers.speed;
	::CrazyJockeys.ApplyGlobalDamageSettings();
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
		RefireTime = ::CrazyJockeys.CYAN_JOCKEY_DISARM_INTERVAL,
		OnTimer = "!self,RunScriptCode,::CrazyJockeys.ContinueDisarmSequence(" + jockeyIndex + ")"
	});
	if (timer)
	{
		::CrazyJockeys.disarmTimers[jockey] <- { timer = timer, victim = victim, stage = 0 };
		::CrazyJockeys.ContinueDisarmSequence(jockeyIndex);
		DoEntFire("!self", "Enable", "", ::CrazyJockeys.CYAN_JOCKEY_DISARM_INTERVAL, null, timer);
	}
}

// Continues the disarm sequence, dropping one item per interval
// ----------------------------------------------------------------------------------------------------------------------------
function ContinueDisarmSequence(jockeyIndex)
{
	local jockey = EntIndexToHScript(jockeyIndex);

	if (!jockey || !jockey.IsValid() || !(jockey in ::CrazyJockeys.disarmTimers))
	{
		::CrazyJockeys.StopDisarmSequence(jockey);
		return;
	}

	local disarmData = ::CrazyJockeys.disarmTimers[jockey];
	local victim = disarmData.victim;

	if (!victim || !victim.IsValid() || !(jockey in ::CrazyJockeys.activeMountedJockeys) || ::CrazyJockeys.activeMountedJockeys[jockey].victim != victim)
	{
		::CrazyJockeys.StopDisarmSequence(jockey);
		return;
	}
	
	local slotOrder = [0, 4, 2, 3, 1];
	local itemDropped = false;
	while(disarmData.stage < slotOrder.len() && !itemDropped)
	{
		local slotToDisarm = slotOrder[disarmData.stage];
		local itemClass = ::CrazyJockeys.GetItemInSlot(victim, slotToDisarm);
		
		if (itemClass)
		{
			victim.DropItem(itemClass);
			::CrazyJockeys.PlaySoundForAll("UI.GunDrop");
			itemDropped = true;
		}
		
		disarmData.stage++;
	}

	if (disarmData.stage >= slotOrder.len())
	{
		::CrazyJockeys.StopDisarmSequence(jockey);
	}
}

// Stops the disarm sequence and cleans up the timer
// ----------------------------------------------------------------------------------------------------------------------------
function StopDisarmSequence(jockey)
{
	if (jockey && jockey in ::CrazyJockeys.disarmTimers)
	{
		local timer = ::CrazyJockeys.disarmTimers[jockey].timer;
		if (timer && timer.IsValid())
		{
			timer.Kill();
		}
		::CrazyJockeys.disarmTimers.rawdelete(jockey);
	}
}

// Precaches all custom sounds used by the addon
// ----------------------------------------------------------------------------------------------------------------------------
function PrecacheSounds()
{
	if (::CrazyJockeys.soundsPrecached) return;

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

	::CrazyJockeys.soundsPrecached = true;
}

// Stores the victim's original speed before being mounted
// ----------------------------------------------------------------------------------------------------------------------------
function StoreOriginalVictimSpeed(victim)
{
	if (!victim || !victim.IsValid()) return;
	if (!(victim in ::CrazyJockeys.originalVictimSpeeds))
	{
		local currentSpeed = NetProps.GetPropFloat(victim, "m_flLaggedMovementValue");
		::CrazyJockeys.originalVictimSpeeds[victim] <- currentSpeed;
	}
}

// Applies the variant-specific speed modification to a mounted victim
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyVariantMountSpeed(jockey, victim, variant)
{
	if (!jockey || !jockey.IsValid() || !victim || !victim.IsValid())
		return;

	::CrazyJockeys.StoreOriginalVictimSpeed(victim);
	local originalSpeed = ::CrazyJockeys.originalVictimSpeeds[victim];
	local mountSpeedFactor = ::CrazyJockeys.JOCKEY_DEFAULT_MOUNT_VICTIM_SPEED_FACTOR;

	switch (variant)
	{
		case ::CrazyJockeys.JOCKEY_VARIANT_AQUA:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_AQUA_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_BLUE:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_BLUE_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_DARK_GREEN:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_DARK_GREEN_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW_GREEN:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_YELLOW_GREEN_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_BLACK:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_BLACK_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_ORANGE:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_ORANGE_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_MAGENTA:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_MAGENTA_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_ROCKET:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_ROCKET_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_GRAY:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_GRAY_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_VIOLET:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_VIOLET_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_YELLOW_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_CYAN:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_CYAN_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_TANK:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_TANK_MOUNT_VICTIM_SPEED_FACTOR;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_DEFAULT:
		default:
			mountSpeedFactor = ::CrazyJockeys.JOCKEY_DEFAULT_MOUNT_VICTIM_SPEED_FACTOR;
			break;
	}

	local newSpeed = originalSpeed * mountSpeedFactor;
	NetProps.SetPropFloat(victim, "m_flLaggedMovementValue", newSpeed);

	::CrazyJockeys.activeMountedJockeys[jockey] <- {
		victim = victim,
		variant = variant,
		mountSpeedFactor = mountSpeedFactor
	};
	if (variant == ::CrazyJockeys.JOCKEY_VARIANT_GRAY)
	{
		::CrazyJockeys.incapVictims[victim] <- jockey;
	}
}

// Restores a victim's original speed after being dismounted
// ----------------------------------------------------------------------------------------------------------------------------
function RestoreOriginalVictimSpeed(victim)
{
	if (!victim || !victim.IsValid()) return;

	if (victim in ::CrazyJockeys.originalVictimSpeeds)
	{
		local originalSpeed = ::CrazyJockeys.originalVictimSpeeds[victim];
		NetProps.SetPropFloat(victim, "m_flLaggedMovementValue", originalSpeed);
		::CrazyJockeys.originalVictimSpeeds.rawdelete(victim);
	}
}

// Cleans up tracking data for a jockey that is no longer mounted
// ----------------------------------------------------------------------------------------------------------------------------
function CleanupMountedJockey(jockey)
{
	if (jockey in ::CrazyJockeys.activeMountedJockeys)
	{
		local victim = ::CrazyJockeys.activeMountedJockeys[jockey].victim;
		
		if (victim in ::CrazyJockeys.incapVictims)
		{
			::CrazyJockeys.incapVictims.rawdelete(victim);
		}

		::CrazyJockeys.RestoreOriginalVictimSpeed(victim);
		::CrazyJockeys.activeMountedJockeys.rawdelete(jockey);
	}
}

// Handles the Gray Jockey's instant-death-on-incap mechanic
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_player_incapacitated(params)
{
	if (!("userid" in params)) return;

	local victim = GetPlayerFromUserID(params.userid);
	if (!victim || !victim.IsValid()) return;

	if (victim in ::CrazyJockeys.incapVictims)
	{
		local grayJockey = ::CrazyJockeys.incapVictims[victim];
		if (grayJockey && grayJockey.IsValid())
		{
			victim.TakeDamage(victim.GetHealth() + 1, 0, grayJockey);
			::CrazyJockeys.ClientPrintAll(3, "\x04" + "Gray Jockey Sudden Death! " + "\x05" + victim.GetPlayerName() + "\x04" +" died instantly!");
			::CrazyJockeys.incapVictims.rawdelete(victim);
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
		iRadiusOverride = ::CrazyJockeys.ORANGE_JOCKEY_EXPLOSION_RADIUS
		iMagnitude = ::CrazyJockeys.ORANGE_JOCKEY_EXPLOSION_DAMAGE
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
		::CrazyJockeys.ApplyExplosionStun(explosionPos, ::CrazyJockeys.ORANGE_JOCKEY_EXPLOSION_RADIUS, ::CrazyJockeys.ORANGE_JOCKEY_EXPLOSION_FORCE);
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
		iRadiusOverride = ::CrazyJockeys.ROCKET_EXPLOSION_RADIUS
		iMagnitude = ::CrazyJockeys.ROCKET_EXPLOSION_DAMAGE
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
		::CrazyJockeys.ApplyExplosionStun(explosionPos, ::CrazyJockeys.ROCKET_EXPLOSION_RADIUS, ::CrazyJockeys.ROCKET_EXPLOSION_FORCE);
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

	local highestPoint = ::CrazyJockeys.FindHighestMapPoint();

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
	::CrazyJockeys.PRINCIPAL_GLOW_COLOR = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_PRINCIPAL_GLOW);
	::CrazyJockeys.SECONDARY_GLOW_COLOR = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_SECONDARY_GLOW);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_AQUA = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_AQUA);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_BLUE = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_BLUE);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_AQUA = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_AQUA);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_BLUE = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_BLUE);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_DARK_GREEN = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_DARK_GREEN);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_YELLOW_GREEN = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_YELLOW_GREEN);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_DARK_GREEN = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_DARK_GREEN);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_YELLOW_GREEN = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_YELLOW_GREEN);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_BLACK = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_BLACK);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_BLACK = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_BLACK);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_ORANGE = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_ORANGE);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_ORANGE = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_ORANGE);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_MAGENTA = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_MAGENTA);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_MAGENTA = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_MAGENTA);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_GRAY = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_GRAY);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_GRAY = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_GRAY);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_ROCKET = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_ROCKET);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_ROCKET = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_ROCKET);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_VIOLET = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_VIOLET);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_VIOLET = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_VIOLET);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_YELLOW = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_YELLOW);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_YELLOW = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_YELLOW);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_CYAN = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_CYAN);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_CYAN = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_CYAN);
	::CrazyJockeys.JOCKEY_VARIANT_GLOW_TANK = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_GLOW_TANK);
	::CrazyJockeys.JOCKEY_VARIANT_BLINK_TANK = ::CrazyJockeys.RGBToColor(::CrazyJockeys.RGB_VARIANT_BLINK_TANK);
}

// Selects a random jockey variant based on the probability table
// ----------------------------------------------------------------------------------------------------------------------------
function SelectJockeyVariant()
{
	::CrazyJockeys.gameMode = Director.GetGameMode();
	::CrazyJockeys.gameMode2 = Director.GetGameModeBase();

	local probabilitiesTable = ::CrazyJockeys.JOCKEY_VARIANT_PROBABILITIES;
	if (::CrazyJockeys.isVersusMode)
	{
		probabilitiesTable = ::CrazyJockeys.JOCKEY_VARIANT_PROBABILITIES_VERSUS;
	}

	if (::CrazyJockeys.gameMode == "cjmutVS")
		probabilitiesTable = ::CrazyJockeys.JOCKEY_VARIANT_PROBABILITIES_MUTVS;

	if (::CrazyJockeys.gameMode == "jockeystorm")
		probabilitiesTable = ::CrazyJockeys.JOCKEY_VARIANT_PROBABILITIES_JOCKEYSTORM;

	if (::CrazyJockeys.gameMode == "jockeystormvs")
		probabilitiesTable = ::CrazyJockeys.JOCKEY_VARIANT_PROBABILITIES_JOCKEYSTORMVS;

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
					return ::CrazyJockeys.JOCKEY_VARIANT_AQUA;
				case "BLUE":
					return ::CrazyJockeys.JOCKEY_VARIANT_BLUE;
				case "DARK_GREEN":
					return ::CrazyJockeys.JOCKEY_VARIANT_DARK_GREEN;
				case "YELLOW_GREEN":
					return ::CrazyJockeys.JOCKEY_VARIANT_YELLOW_GREEN;
				case "BLACK":
					return ::CrazyJockeys.JOCKEY_VARIANT_BLACK;
				case "ORANGE":
					return ::CrazyJockeys.JOCKEY_VARIANT_ORANGE;
				case "MAGENTA":
					return ::CrazyJockeys.JOCKEY_VARIANT_MAGENTA;
				case "ROCKET":
					return ::CrazyJockeys.JOCKEY_VARIANT_ROCKET;
				case "GRAY":
					return ::CrazyJockeys.JOCKEY_VARIANT_GRAY;
				case "VIOLET":
					return ::CrazyJockeys.JOCKEY_VARIANT_VIOLET;
				case "YELLOW":
					return ::CrazyJockeys.JOCKEY_VARIANT_YELLOW;
				case "CYAN":
					return ::CrazyJockeys.JOCKEY_VARIANT_CYAN;
				case "TANK":
					return ::CrazyJockeys.JOCKEY_VARIANT_TANK;
				default:
					return ::CrazyJockeys.JOCKEY_VARIANT_DEFAULT;
			}
		}
	}
	
	// Fallback in case of rounding errors or empty probability table
	return ::CrazyJockeys.JOCKEY_VARIANT_DEFAULT;
}

// Applies health, speed, and gravity stats to a jockey based on their variant
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyVariantStats(player, variant)
{
	local health = ::CrazyJockeys.JOCKEY_DEFAULT_HEALTH;
	local speedMult = ::CrazyJockeys.JOCKEY_DEFAULT_MOVEMENT_SPEED_MULTIPLIER;
	local gravityMult = ::CrazyJockeys.JOCKEY_DEFAULT_GRAVITY_BASE;

	switch (variant)
	{
		case ::CrazyJockeys.JOCKEY_VARIANT_AQUA:
			health = ::CrazyJockeys.JOCKEY_AQUA_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_AQUA_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_AQUA_GRAVITY_BASE;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_BLUE:
			health = ::CrazyJockeys.JOCKEY_BLUE_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_BLUE_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_BLUE_GRAVITY_BASE;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_DARK_GREEN:
			health = ::CrazyJockeys.JOCKEY_DARK_GREEN_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_DARK_GREEN_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_DARK_GREEN_GRAVITY_BASE;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW_GREEN:
			health = ::CrazyJockeys.JOCKEY_YELLOW_GREEN_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_YELLOW_GREEN_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_YELLOW_GREEN_GRAVITY_BASE;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_BLACK:
			health = ::CrazyJockeys.JOCKEY_BLACK_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_BLACK_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_BLACK_GRAVITY_BASE;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_ORANGE:
			health = ::CrazyJockeys.JOCKEY_ORANGE_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_ORANGE_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_ORANGE_GRAVITY_BASE;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_MAGENTA:
			health = ::CrazyJockeys.JOCKEY_MAGENTA_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_MAGENTA_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_MAGENTA_GRAVITY_BASE;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_ROCKET:
			health = ::CrazyJockeys.JOCKEY_ROCKET_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_ROCKET_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_ROCKET_GRAVITY_BASE;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_GRAY:
			health = ::CrazyJockeys.JOCKEY_GRAY_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_GRAY_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_GRAY_GRAVITY_BASE;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_VIOLET:
			health = ::CrazyJockeys.JOCKEY_VIOLET_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_VIOLET_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_VIOLET_GRAVITY_BASE;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW:
			health = ::CrazyJockeys.JOCKEY_YELLOW_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_YELLOW_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_YELLOW_GRAVITY_BASE;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_CYAN:
			health = ::CrazyJockeys.JOCKEY_CYAN_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_CYAN_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_CYAN_GRAVITY_BASE;
			break;
		case ::CrazyJockeys.JOCKEY_VARIANT_TANK:
			health = ::CrazyJockeys.JOCKEY_TANK_HEALTH;
			speedMult = ::CrazyJockeys.JOCKEY_TANK_MOVEMENT_SPEED_MULTIPLIER;
			gravityMult = ::CrazyJockeys.JOCKEY_TANK_GRAVITY_BASE;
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
    if (attacker.GetZombieType() != 5 || !(attacker in ::CrazyJockeys.jockeyVariants)) return;
    
    // Tank Jockey melee attack check
    if (::CrazyJockeys.jockeyVariants[attacker] == ::CrazyJockeys.JOCKEY_VARIANT_TANK && event.type == 128 && !(attacker in ::CrazyJockeys.activeMountedJockeys))
    {
        local victim = GetPlayerFromUserID(event.userid);
        if (victim && victim.IsValid() && victim.IsSurvivor() && !victim.IsIncapacitated())
        {
            // Check if victim is currently being mounted by any jockey
            local isVictimMounted = false;
            foreach (mountedJockey, mountData in ::CrazyJockeys.activeMountedJockeys)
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
                local newVel = (pushDir * ::CrazyJockeys.TANK_JOCKEY_PUNCH_HORIZONTAL_FORCE) + Vector(0, 0, ::CrazyJockeys.TANK_JOCKEY_PUNCH_VERTICAL_FORCE);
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
	::CrazyJockeys.vomitVictims[victim] <- true;
}

// Cleans up the Boomer vomit effect from a victim
// ----------------------------------------------------------------------------------------------------------------------------
function CleanupVomitEffect(victim)
{
	if (victim in ::CrazyJockeys.vomitVictims)
	{
		NetProps.SetPropFloat(victim, "m_itTimer.m_timestamp", Time());
		::CrazyJockeys.vomitVictims.rawdelete(victim);
	}
}

// Applies global ConVar settings for jockey damage and mechanics
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyGlobalDamageSettings()
{
	// KIRIN NO-CVAR: Convars.SetValue("jockey_pz_claw_dmg", ::CrazyJockeys.JOCKEY_GLOBAL_CRAWL_DAMAGE);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_ride_damage", ::CrazyJockeys.JOCKEY_GLOBAL_MOUNT_DAMAGE);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_ride_damage_interval", ::CrazyJockeys.JOCKEY_GLOBAL_MOUNT_DAMAGE_INTERVAL);
	// KIRIN NO-CVAR: Convars.SetValue("claw_range", ::CrazyJockeys.JOCKEY_GLOBAL_CLAW_RANGE);
	// KIRIN NO-CVAR: Convars.SetValue("claw_range_down", ::CrazyJockeys.JOCKEY_GLOBAL_CLAW_RANGE + 20);
	// KIRIN NO-CVAR: Convars.SetValue( "z_jockey_leap_range", ::CrazyJockeys.JOCKEY_GLOBAL_LEAP_RANGE);
	// KIRIN NO-CVAR: Convars.SetValue( "z_jockey_leap_time", ::CrazyJockeys.JOCKEY_GLOBAL_LEAP_TIME);
	// KIRIN NO-CVAR: Convars.SetValue( "jockey_pounce_air_speed", ::CrazyJockeys.JOCKEY_GLOBAL_AIR_SPEED);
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
	::CrazyJockeys.incapVictims[victim] <- {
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

	if (victim in ::CrazyJockeys.incapVictims)
	{
		local originalIncapCount = ::CrazyJockeys.incapVictims[victim].originalIncapCount;
		NetProps.SetPropInt(victim, "m_currentReviveCount", originalIncapCount);
		::CrazyJockeys.incapVictims.rawdelete(victim);
	}
}

// Cleans up the incap effect tracking from a victim
// ----------------------------------------------------------------------------------------------------------------------------
function CleanupIncapEffect(victim)
{
	if (victim in ::CrazyJockeys.incapVictims)
	{
		::CrazyJockeys.incapVictims.rawdelete(victim);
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

	local highestPoint = ::CrazyJockeys.FindHighestMapPoint();
	local maxHeight = highestPoint.z - 500.0;

	::CrazyJockeys.rocketJockeys[jockey] <- {
		victim = victim,
		stage = 0,
		countdownStartTime = Time(),
		currentForce = ::CrazyJockeys.ROCKET_ASCENT_FORCE,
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
	if (explosionEffect) ::CrazyJockeys.rocketJockeys[jockey].countdownEffects.append(explosionEffect);

	local groundEffect = g_ModeScript.CreateSingleSimpleEntityFromTable({
		classname = "info_particle_system",
		targetname = "rj_firework_ground",
		effect_name = "firework_crate_ground_effect",
		start_active = 1,
		origin = particlePos
	});
	if (groundEffect) ::CrazyJockeys.rocketJockeys[jockey].countdownEffects.append(groundEffect);
	local sparksEffect = g_ModeScript.CreateSingleSimpleEntityFromTable({
		classname = "info_particle_system",
		targetname = "rj_firework_sparks",
		effect_name = "firework_crate_ground_sparks_01",
		start_active = 1,
		origin = particlePos
	});
	if (sparksEffect) ::CrazyJockeys.rocketJockeys[jockey].countdownEffects.append(sparksEffect);
	::CrazyJockeys.ClientPrintAll(3, "\x04" + "Launching Rocket Jockey...");
	::CrazyJockeys.PlaySoundForAll("UI.BeepClear");
}

// Manages the countdown chat messages for the Rocket Jockey launch
// ----------------------------------------------------------------------------------------------------------------------------
function UpdateRocketJockeyCountdown(jockey)
{
	if (!(jockey in ::CrazyJockeys.rocketJockeys))
		return;

	local rocketData = ::CrazyJockeys.rocketJockeys[jockey];
	local victim = rocketData.victim;
	if (!victim || !victim.IsValid())
	{
		::CrazyJockeys.CancelRocketJockeyLaunch(jockey);
		return;
	}

	local elapsedTime = Time() - rocketData.countdownStartTime;
	local stage = rocketData.stage;
	if (stage == 0 && elapsedTime >= 1.0)
	{
		::CrazyJockeys.ClientPrintAll(3, "\x03"+"3...");
		::CrazyJockeys.PlaySoundForAll("UI.BeepClear");
		rocketData.stage = 1;
	}
	else if (stage == 1 && elapsedTime >= 2.0)
	{
		::CrazyJockeys.ClientPrintAll(3, "\x03"+"2...");
		::CrazyJockeys.PlaySoundForAll("UI.BeepClear");
		rocketData.stage = 2;
	}
	else if (stage == 2 && elapsedTime >= 3.0)
	{
		::CrazyJockeys.ClientPrintAll(3, "\x03"+"1...");
		::CrazyJockeys.PlaySoundForAll("UI.BeepClear");
		rocketData.stage = 3;
	}
	else if (stage == 3 && elapsedTime >= 4.0)
	{
		::CrazyJockeys.ClientPrintAll(3, "\x04"+"BYE BYE!");
		::CrazyJockeys.PlaySoundForAll("UI.Arithmetic.Final");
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
	if (!(jockey in ::CrazyJockeys.rocketJockeys))
		return;

	local rocketData = ::CrazyJockeys.rocketJockeys[jockey];
	local victim = rocketData.victim;

	if (!victim || !victim.IsValid())
	{
		::CrazyJockeys.CancelRocketJockeyLaunch(jockey);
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

	rocketData.currentForce += ::CrazyJockeys.ROCKET_ASCENT_FORCE_INCREMENT;
	if (rocketData.currentForce > ::CrazyJockeys.ROCKET_ASCENT_MAX_FORCE)
	{
		rocketData.currentForce = ::CrazyJockeys.ROCKET_ASCENT_MAX_FORCE;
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
			::CrazyJockeys.ClientPrintAll(3, "\x04"+ "Emergency separation!");
			::CrazyJockeys.PlaySoundForAll("UI.Arithmetic.Final");

			::CrazyJockeys.CreateRocketJockeyExplosion(jockey);
			jockey.TakeDamage(jockey.GetHealth() + 1, 0, null);

			local survivorVel = victim.GetVelocity();
			survivorVel.z = 200.0;
			victim.SetVelocity(survivorVel);

			::CrazyJockeys.CancelRocketJockeyLaunch(jockey);
			return;
		}
	}

	if (currentHeight >= rocketData.maxHeight)
	{
		::CrazyJockeys.ClientPrintAll(3, "\x04"+"The rocket has run out of fuel!");
		::CrazyJockeys.CreateRocketJockeyExplosion(jockey);
		jockey.TakeDamage(jockey.GetHealth() + 1, 0, null);
		::CrazyJockeys.CancelRocketJockeyLaunch(jockey);
		return;
	}
}

// Cancels the Rocket Jockey launch and cleans up all effects
// ----------------------------------------------------------------------------------------------------------------------------
function CancelRocketJockeyLaunch(jockey)
{
	if (jockey in ::CrazyJockeys.rocketJockeys)
	{
		local rocketData = ::CrazyJockeys.rocketJockeys[jockey];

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
			::CrazyJockeys.ClientPrintAll(3, "\x03"+"Rocket ascent canceled!");
		}

		::CrazyJockeys.rocketJockeys.rawdelete(jockey);
	}
}

// Applies the correct glow color (normal or blink) for a variant
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyVariantGlow(player, variant, isBlinkState = false)
{
	local glowColor = ::CrazyJockeys.PRINCIPAL_GLOW_COLOR;
	if (isBlinkState)
	{
		switch (variant)
		{
			case ::CrazyJockeys.JOCKEY_VARIANT_AQUA:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_AQUA;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_BLUE:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_BLUE;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_DARK_GREEN:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_DARK_GREEN;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW_GREEN:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_YELLOW_GREEN;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_BLACK:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_BLACK;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_ORANGE:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_ORANGE;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_MAGENTA:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_MAGENTA;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_GRAY:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_GRAY;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_ROCKET:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_ROCKET;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_VIOLET:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_VIOLET;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_YELLOW;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_CYAN:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_CYAN;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_TANK:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_BLINK_TANK;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_DEFAULT:
			default:
				glowColor = ::CrazyJockeys.SECONDARY_GLOW_COLOR;
				break;
		}
	}
	else
	{
		switch (variant)
		{
			case ::CrazyJockeys.JOCKEY_VARIANT_AQUA:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_AQUA;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_BLUE:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_BLUE;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_DARK_GREEN:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_DARK_GREEN;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW_GREEN:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_YELLOW_GREEN;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_BLACK:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_BLACK;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_ORANGE:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_ORANGE;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_MAGENTA:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_MAGENTA;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_GRAY:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_GRAY;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_ROCKET:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_ROCKET;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_VIOLET:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_VIOLET;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_YELLOW;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_CYAN:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_CYAN;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_TANK:
				glowColor = ::CrazyJockeys.JOCKEY_VARIANT_GLOW_TANK;
				break;
			case ::CrazyJockeys.JOCKEY_VARIANT_DEFAULT:
			default:
				glowColor = ::CrazyJockeys.PRINCIPAL_GLOW_COLOR;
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
	if (!(player in ::CrazyJockeys.glowTimers))
	{
		::CrazyJockeys.glowTimers[player] <- {
			lastToggleTime = Time(),
			isGlowVisible = true
		};
	}

	local glowData = ::CrazyJockeys.glowTimers[player];
	local currentTime = Time();

	if (currentTime - glowData.lastToggleTime >= ::CrazyJockeys.GLOW_ALTERNATE_INTERVAL)
	{
		glowData.isGlowVisible = !glowData.isGlowVisible;
		glowData.lastToggleTime = currentTime;
	}

	if (glowData.isGlowVisible)
	{
		::CrazyJockeys.ApplyVariantGlow(player, ::CrazyJockeys.JOCKEY_VARIANT_VIOLET, false);
	}
	else
	{
		::CrazyJockeys.RemoveGlow(player);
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
			::CrazyJockeys.ApplyVariantGlow(player, ::CrazyJockeys.JOCKEY_VARIANT_YELLOW, false);
		}
		else
		{
			::CrazyJockeys.RemoveGlow(player);
		}
	}
	else
	{
		::CrazyJockeys.ApplyVariantGlow(player, ::CrazyJockeys.JOCKEY_VARIANT_YELLOW, false);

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
		//if (distance <= ::CrazyJockeys.GLOW_DISTANCE_UNITS)
		if (distance <= 320)
		{
			// Visible up close. Use ApplyGlow with the *color* value.
			::CrazyJockeys.ApplyGlow(player, ::CrazyJockeys.JOCKEY_VARIANT_GLOW_YELLOW);
		}
		else
		{
			// Invisible far away
			::CrazyJockeys.RemoveGlow(player);
		}
	}
	else
	{
		// No survivor nearby, show the glow.
		::CrazyJockeys.ApplyGlow(player, ::CrazyJockeys.JOCKEY_VARIANT_GLOW_YELLOW);
	}
}


// Applies all global director ConVar settings
// ----------------------------------------------------------------------------------------------------------------------------
function ApplyDirectorSettings()
{
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_limit", ::CrazyJockeys.JOCKEY_MAX_COUNT);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_speed", ::CrazyJockeys.JOCKEY_SPEED);
	// KIRIN NO-CVAR: Convars.SetValue("z_special_spawn_interval", ::CrazyJockeys.JOCKEY_SPAWN_INTERVAL_MAX);
	// KIRIN NO-CVAR: Convars.SetValue("z_ghost_delay_min", ::CrazyJockeys.JOCKEY_GHOST_DELAY_MIN);
	// KIRIN NO-CVAR: Convars.SetValue("z_ghost_delay_max", ::CrazyJockeys.JOCKEY_GHOST_DELAY_MAX);
	// KIRIN NO-CVAR: Convars.SetValue("director_special_battlefield_respawn_interval", ::CrazyJockeys.JOCKEY_SPAWN_INTERVAL_MIN);
	// KIRIN NO-CVAR: Convars.SetValue("director_special_respawn_interval", ::CrazyJockeys.JOCKEY_SPAWN_INTERVAL_MIN);

	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_control_max", ::CrazyJockeys.JOCKEY_RIDE_CONTROL);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_control_min", ::CrazyJockeys.JOCKEY_RIDE_CONTROL);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_control_variance", ::CrazyJockeys.JOCKEY_RIDE_CONTROL_VARIANCE);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_ride_damage_delay", ::CrazyJockeys.JOCKEY_RIDE_DAMAGE_DELAY);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_min_mounted_speed", ::CrazyJockeys.JOCKEY_MIN_RIDE_SPEED_FACTOR);
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_leap_again_timer", ::CrazyJockeys.JOCKEY_LEAP_COOLDOWN);
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_interval", ::CrazyJockeys.JOCKEY_LEAP_COOLDOWN);
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_interval_post_incap", ::CrazyJockeys.JOCKEY_LEAP_COOLDOWN_POST_INCAP);
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_max_distance", ::CrazyJockeys.JOCKEY_LEAP_MAX_DISTANCE);
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_power", ::CrazyJockeys.JOCKEY_LEAP_POWER);
	// KIRIN NO-CVAR: Convars.SetValue("jockey_pounce_max_loft_angle", ::CrazyJockeys.JOCKEY_POUNCE_MAX_ANGLE);
	// KIRIN NO-CVAR: Convars.SetValue("z_leap_attach_distance", ::CrazyJockeys.JOCKEY_LEAP_ATTACH_DISTANCE);
	
	// KIRIN NO-CVAR: Convars.SetValue("z_jockey_claw_range", ::CrazyJockeys.JOCKEY_GLOBAL_CLAW_RANGE);
	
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
	::CrazyJockeys.gameMode = Director.GetGameMode();
	::CrazyJockeys.gameMode2 = Director.GetGameModeBase();
	printl("gameMode is " + gameMode + ", gameMode2 is " + gameMode2)
	::CrazyJockeys.isVersusMode = (gameMode == "versus" || gameMode == "survivalversus" || gameMode == "scavenge" || gameMode == "teamversus" || gameMode == "teamscavenge" || gameMode2 == "versus");

	if (::CrazyJockeys.isVersusMode)
	{
		::CrazyJockeys.UpdateVersusStats();
	}

	if (::CrazyJockeys.originalSwingDuration != null)
	{
		// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_duration", ::CrazyJockeys.originalSwingDuration);
		::CrazyJockeys.originalSwingDuration = null;
	}
	
	::CrazyJockeys.jockeyArray.clear();
	::CrazyJockeys.bunnyVictims.clear();
	::CrazyJockeys.jockeyVariants.clear();
	::CrazyJockeys.vomitVictims.clear();
	::CrazyJockeys.activeMountedJockeys.clear();
	::CrazyJockeys.originalVictimSpeeds.clear();
	::CrazyJockeys.rocketJockeys.clear();
	::CrazyJockeys.incapVictims.clear();
	::CrazyJockeys.glowTimers.clear();
	::CrazyJockeys.disarmTimers.clear();
	::CrazyJockeys.versusTankJockeys.clear();
	::CrazyJockeys.tankJockeyCount = 0;

	::CrazyJockeys.ghostJockeyVariants.clear();
	::CrazyJockeys.ghostVariantNotified.clear();
	::CrazyJockeys.lastGhostCheckTime = 0.0;
	local oldTimer = Entities.FindByName(null, "JockeyStealthTimer");
	if (oldTimer && oldTimer.IsValid())
	{
		oldTimer.Kill();
	}

	::CrazyJockeys.PrecacheSounds();
	::CrazyJockeys.InitializeColorSystem();
	::CrazyJockeys.ApplyDirectorSettings();
	::CrazyJockeys.ApplyGlobalDamageSettings();
	if (!::CrazyJockeys.isVersusMode)
	{
		local currentDifficulty = Convars.GetStr("z_difficulty").tolower();
		::CrazyJockeys.UpdateDifficultyStats(currentDifficulty);
	}

	SpawnEntityFromTable("logic_timer",
	{
		targetname = "JockeyStealthTimer",
		RefireTime = 0.05,
		OnTimer = "!self,RunScriptCode,::CrazyJockeys.JockeyThinker()"
	});
}

// Called when any player spawns
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_player_spawn(params)
{
	if (!("userid" in params)) return;
	::CrazyJockeys.gameMode = Director.GetGameMode();
	::CrazyJockeys.gameMode2 = Director.GetGameModeBase();
	::CrazyJockeys.isVersusMode = (gameMode == "versus" || gameMode == "survivalversus" || gameMode == "scavenge" || gameMode == "teamversus" || gameMode == "teamscavenge" || gameMode2 == "versus");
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
				if (!(key in ::CrazyJockeys.ghostJockeyVariants) || !("variant" in ::CrazyJockeys.ghostJockeyVariants[key]))
				{
					local variant = ::CrazyJockeys.SelectJockeyVariant(); // Select a new variant
					local baseHealth = ::CrazyJockeys.GetVariantBaseHealth(variant);
					
					if (key in ::CrazyJockeys.ghostJockeyVariants && ::CrazyJockeys.GHOST_RESPAWN_HEALTH_RETENTION)
					{
						::CrazyJockeys.ghostJockeyVariants[key].variant <- variant;
						// baseHealth is already stored, keep it
					}
					else
					{
						local calculatedHealth = ::CrazyJockeys.CalculateVariantHealthWithMultipliers(variant, baseHealth);
						::CrazyJockeys.ghostJockeyVariants[key] <- { 
							variant = variant, 
							health = calculatedHealth,
							baseHealth = baseHealth 
						};
					}
					::CrazyJockeys.ghostVariantNotified[key] <- false;
				}
				// --- END FIX ---
				
				if (!::CrazyJockeys.ghostVariantNotified[key])
				{
					local variantData = ::CrazyJockeys.ghostJockeyVariants[key];
					if ("variant" in variantData) // Check if variant exists
					{
						::CrazyJockeys.NotifyGhostVariant(player, variantData.variant, variantData.baseHealth);
						::CrazyJockeys.ghostVariantNotified[key] = true;
					}
				}
			}
			else // Not a ghost, actually spawning
			{
				if (::CrazyJockeys.jockeyArray.find(player) == null)
				{
					::CrazyJockeys.jockeyArray.append(player);
					
					local appliedGhostData = ::CrazyJockeys.ApplyGhostVariantOnSpawn(player); 
					
					if (!appliedGhostData || !(player in ::CrazyJockeys.jockeyVariants))
					{
						local variant = ::CrazyJockeys.SelectJockeyVariant();
						::CrazyJockeys.jockeyVariants[player] <- variant;
					}

					local variant = ::CrazyJockeys.jockeyVariants[player];

					if (player.GetHealth() <= 1)
					{
						local baseHealth = ::CrazyJockeys.GetVariantBaseHealth(variant);
						local finalHealth = ::CrazyJockeys.CalculateVariantHealthWithMultipliers(variant, baseHealth);
						NetProps.SetPropInt(player, "m_iHealth", finalHealth);
						NetProps.SetPropInt(player, "m_iMaxHealth", finalHealth);
					}
					
					::CrazyJockeys.ApplyVariantStats(player, variant);
					::CrazyJockeys.NotifySpawnVariant(player, variant);
					
					if (variant == ::CrazyJockeys.JOCKEY_VARIANT_TANK)
					{
						if (::CrazyJockeys.isVersusMode)
						{
							::CrazyJockeys.versusTankJockeys[player] <- {
								spawnTime = Time(),
								notified_30s = false,
								lastNotifiedSecond = 0
							};
						}
						
						if (::CrazyJockeys.tankJockeyCount == 0)
						{
							::CrazyJockeys.originalSwingDuration = Convars.GetFloat("z_gun_swing_duration");
							// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_duration", 0.0);
							::CrazyJockeys.ClientPrintAll(3, "\x04" + "A menacing presence disables your shoves!");
							::CrazyJockeys.PlaySoundForAll("UI.BeepWarn");
						}
						::CrazyJockeys.tankJockeyCount++;
					}
				}

				player.SetContext("StunnedUntilInt", "0", 0);
				player.SetContext("SlowedUntilInt", "0", 0);
				player.SetContext("JockeyCleanedUp", "0", 0);
				player.SetContext("WasLunging", "0", 0);
				
				if (::CrazyJockeys.jockeyVariants[player] != ::CrazyJockeys.JOCKEY_VARIANT_TANK)
				{
					::CrazyJockeys.ApplyStealth(player);
				}
			}
		}
		else if (player.IsSurvivor() && ::CrazyJockeys.survivorSpawnPosition == null)
		{
			::CrazyJockeys.survivorSpawnPosition = player.GetOrigin();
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
		if (!::CrazyJockeys.JOCKEY_SHOULD_INCAP_AT_LEDGE)
		{
			DoEntFire("!self", "DisableLedgeHang", "", 0, victim, victim);
		}

		if (jockey in ::CrazyJockeys.jockeyVariants)
		{
			local variant = ::CrazyJockeys.jockeyVariants[jockey];

			::CrazyJockeys.ApplyVariantMountSpeed(jockey, victim, variant);
			switch (variant)
			{
				case ::CrazyJockeys.JOCKEY_VARIANT_AQUA:
					::CrazyJockeys.bunnyVictims[victim] <- true;
					NetProps.SetPropInt(jockey, "m_iHealth", 80);
					NetProps.SetPropInt(jockey, "m_iMaxHealth", 80);
					break;
				case ::CrazyJockeys.JOCKEY_VARIANT_DARK_GREEN:
					::CrazyJockeys.ApplyBoomerVomit(victim, 15.0);
					break;
				case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW_GREEN:
					DropSpit(victim.GetOrigin());
					break;
				case ::CrazyJockeys.JOCKEY_VARIANT_BLACK:
					g_rr.rr_PlaySoundFile(victim, 0, "ui/gift_drop.wav", 0, 0, 1, 0);
					if (::CrazyJockeys.TeleportSurvivorToHighestPoint(victim))
					{
						// Schedule delayed and repeated damage to victim to handle grace period
						::CrazyJockeys.blackVictims[victim] <- {startTime = Time() + 0.2, endTime = Time() + 5.5};
						jockey.TakeDamage(jockey.GetHealth() + 1, 0, null);
						g_rr.rr_PlaySoundFile(victim, 0, "music/flu/jukebox/all_i_want_for_xmas.wav", 0, 0, 1, 0);
						::CrazyJockeys.ClientPrintAll(3, "\x05"+ "Dark is the night... " + "\x04" +victim.GetPlayerName() + "\x05" + " will not return!");
					}
					break;
				case ::CrazyJockeys.JOCKEY_VARIANT_ORANGE:
					break;
				case ::CrazyJockeys.JOCKEY_VARIANT_BLUE:
					NetProps.SetPropInt(jockey, "m_iHealth", 80);
					NetProps.SetPropInt(jockey, "m_iMaxHealth", 80);
					break;
				case ::CrazyJockeys.JOCKEY_VARIANT_MAGENTA:
					if (::CrazyJockeys.survivorSpawnPosition != null)
					{
						victim.SetOrigin(::CrazyJockeys.survivorSpawnPosition);
						victim.SetVelocity(Vector(0, 0, 0));
						jockey.TakeDamage(jockey.GetHealth() + 1, 0, null);
						g_rr.rr_PlaySoundFile(victim, 0, "ui/gift_drop.wav", 0, 0, 1, 0);
						::CrazyJockeys.ClientPrintAll(3, "\x03" + victim.GetPlayerName() + " was teleported to the start!");
					}
					else
					{
					}
					break;
				case ::CrazyJockeys.JOCKEY_VARIANT_ROCKET:
					::CrazyJockeys.StartRocketJockeyLaunch(jockey, victim);
					break;
				case ::CrazyJockeys.JOCKEY_VARIANT_GRAY:
					::CrazyJockeys.ApplyIncapDeathEffect(victim);
					::CrazyJockeys.ClientPrintAll(3, "\x05" + "Warning: " + "\x03" + victim.GetPlayerName() + " will die instantly if incapacitated!");
					break;
				case ::CrazyJockeys.JOCKEY_VARIANT_VIOLET:
					break;
				case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW:
					break;
				case ::CrazyJockeys.JOCKEY_VARIANT_CYAN:
					::CrazyJockeys.StartDisarmSequence(jockey, victim);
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
		if (!::CrazyJockeys.JOCKEY_SHOULD_INCAP_AT_LEDGE)
		{
			DoEntFire("!self", "EnableLedgeHang", "", 0, victim, victim);
		}

		if (victim in ::CrazyJockeys.bunnyVictims)
		{
			::CrazyJockeys.bunnyVictims.rawdelete(victim);
		}

		if (victim in ::CrazyJockeys.vomitVictims)
		{
			::CrazyJockeys.CleanupVomitEffect(victim);
		}

		if (jockey && jockey.IsValid() && jockey in ::CrazyJockeys.jockeyVariants)
		{
			local variant = ::CrazyJockeys.jockeyVariants[jockey];
			if (variant == ::CrazyJockeys.JOCKEY_VARIANT_GRAY)
			{
				::CrazyJockeys.RestoreIncapCount(victim);
			}
		}
	}

	if (jockey && jockey.IsValid())
	{
		::CrazyJockeys.CleanupMountedJockey(jockey);
		if (jockey in ::CrazyJockeys.rocketJockeys)
		{
			::CrazyJockeys.CancelRocketJockeyLaunch(jockey);
		}

		::CrazyJockeys.StopDisarmSequence(jockey);
		if (jockey in ::CrazyJockeys.glowTimers)
		{
			::CrazyJockeys.glowTimers.rawdelete(jockey);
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
		if (key in ::CrazyJockeys.ghostJockeyVariants)
		{
			::CrazyJockeys.ghostJockeyVariants.rawdelete(key);
		}
		if (key in ::CrazyJockeys.ghostVariantNotified)
		{
			::CrazyJockeys.ghostVariantNotified.rawdelete(key);
		}
		
		if (player.GetZombieType() == 5)
		{
			::CrazyJockeys.CleanupJockey(player);
			::CrazyJockeys.CleanupMountedJockey(player);
			::CrazyJockeys.StopDisarmSequence(player);
			if (player in ::CrazyJockeys.rocketJockeys)
				::CrazyJockeys.CancelRocketJockeyLaunch(player);
			if (player in ::CrazyJockeys.jockeyVariants)
				::CrazyJockeys.jockeyVariants.rawdelete(player);
			if (player in ::CrazyJockeys.glowTimers)
				::CrazyJockeys.glowTimers.rawdelete(player);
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
			::CrazyJockeys.StoreJockeyHealthForRespawn(player); // This is now fixed
			
			if (player in ::CrazyJockeys.jockeyVariants)
			{
				local variant = ::CrazyJockeys.jockeyVariants[player];
				if (variant == ::CrazyJockeys.JOCKEY_VARIANT_ORANGE)
				{
					::CrazyJockeys.CreateOrangeJockeyExplosion(player);
				}
				else if (variant == ::CrazyJockeys.JOCKEY_VARIANT_GRAY)
				{
					if (player in ::CrazyJockeys.activeMountedJockeys)
					{
						local victim = ::CrazyJockeys.activeMountedJockeys[player].victim;
						if (victim && victim.IsValid())
						{
							::CrazyJockeys.RestoreIncapCount(victim);
						}
					}
				}
			}

			::CrazyJockeys.CleanupJockey(player);
			::CrazyJockeys.CleanupMountedJockey(player);
			::CrazyJockeys.StopDisarmSequence(player);
			if (player in ::CrazyJockeys.rocketJockeys)
				::CrazyJockeys.CancelRocketJockeyLaunch(player);
			if (player in ::CrazyJockeys.jockeyVariants)
				::CrazyJockeys.jockeyVariants.rawdelete(player);
			if (player in ::CrazyJockeys.glowTimers)
				::CrazyJockeys.glowTimers.rawdelete(player);
		}

		if (player in ::CrazyJockeys.bunnyVictims)
			::CrazyJockeys.bunnyVictims.rawdelete(player);

		if (player in ::CrazyJockeys.vomitVictims)
			::CrazyJockeys.CleanupVomitEffect(player);
		if (player in ::CrazyJockeys.incapVictims)
		{
			::CrazyJockeys.incapVictims.rawdelete(player);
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
		::CrazyJockeys.UpdateDifficultyStats(newDifficulty);
	}
}

// Centralized function to clean up all effects from a jockey
// ----------------------------------------------------------------------------------------------------------------------------
function CleanupJockey(player)
{
	if (player && player.IsValid())
	{
		NetProps.SetPropFloat(player, "m_flGravity", 1.0); 
			
		if (player in ::CrazyJockeys.jockeyVariants && ::CrazyJockeys.jockeyVariants[player] == ::CrazyJockeys.JOCKEY_VARIANT_TANK)
		{
			::CrazyJockeys.tankJockeyCount--;
			if (::CrazyJockeys.tankJockeyCount <= 0)
			{
				if(::CrazyJockeys.originalSwingDuration != null)
				{
					// KIRIN NO-CVAR: Convars.SetValue("z_gun_swing_duration", ::CrazyJockeys.originalSwingDuration);
					::CrazyJockeys.originalSwingDuration = null;
					::CrazyJockeys.ClientPrintAll(3, "\x05The menacing presence has faded. Your shoves are effective again!");
					::CrazyJockeys.PlaySoundForAll("UI.BeepClear");
				}
				::CrazyJockeys.tankJockeyCount = 0;
			}
		}
		
		if (player in ::CrazyJockeys.versusTankJockeys)
		{
			::CrazyJockeys.versusTankJockeys.rawdelete(player);
		}

		NetProps.SetPropInt(player, "m_Glow.m_iGlowType", 0);
		NetProps.SetPropInt(player, "m_nRenderMode", 0);
		DoEntFire("!self", "Alpha", "255", 0, player, player);
		player.SetContext("JockeyCleanedUp", "1", 99999);

		local index = ::CrazyJockeys.jockeyArray.find(player);
		if (index != null)
		{
			::CrazyJockeys.jockeyArray.remove(index);
		}
	}
}


// Event handlers for various stun types
// ----------------------------------------------------------------------------------------------------------------------------
function OnGameEvent_player_shoved(params) { ::CrazyJockeys.HandleStun(params); }
function OnGameEvent_entity_shoved(params) { ::CrazyJockeys.HandleStun(params); }

// Centralized function to handle jockey stun logic
// ----------------------------------------------------------------------------------------------------------------------------
function HandleStun(params)
{
    local jockey = ::CrazyJockeys.GetJockeyFromParams(params);
    if (!jockey || !jockey.IsValid() || jockey.GetZombieType() != 5 || jockey.GetContext("JockeyCleanedUp") == "1") return;
    local stun_end_time_int = (Time() + ::CrazyJockeys.STUN_DURATION) * 100;
    jockey.SetContext("StunnedUntilInt", format("%d", stun_end_time_int), 0);

    ::CrazyJockeys.RemoveStealth(jockey);
    if (jockey in ::CrazyJockeys.jockeyVariants)
    {
        local variant = ::CrazyJockeys.jockeyVariants[jockey];
        ::CrazyJockeys.ApplyVariantGlow(jockey, variant);
    }
    else
    {
        ::CrazyJockeys.ApplyGlow(jockey, ::CrazyJockeys.PRINCIPAL_GLOW_COLOR);
    }
}

// Main update loop (Thinker) for managing all active jockeys and effects
// ----------------------------------------------------------------------------------------------------------------------------
function JockeyThinker()
{
	::CrazyJockeys.gameMode = Director.GetGameMode();
	::CrazyJockeys.gameMode2 = Director.GetGameModeBase();
	::CrazyJockeys.isVersusMode = (gameMode == "versus" || gameMode == "survivalversus" || gameMode == "scavenge" || gameMode == "teamversus" || gameMode == "teamscavenge" || gameMode2 == "versus");	
	::CrazyJockeys.UpdateGhostVariantSystem();
	local currentTime = Time();
	
	if ((::CrazyJockeys.isVersusMode) && ::CrazyJockeys.versusTankJockeys.len() > 0)
	{
		local tanksToKill = [];
		foreach (jockey, data in ::CrazyJockeys.versusTankJockeys)
		{
			if (!jockey || !jockey.IsValid() || jockey.IsDead() || jockey.GetZombieType() != 5)
			{
				tanksToKill.append(jockey);
				continue;
			}
			
			local elapsedTime = currentTime - data.spawnTime;
			local remainingTime = ::CrazyJockeys.TANK_JOCKEY_VERSUS_LIFESPAN - elapsedTime;
			
			if (remainingTime <= 0.0)
			{
				ClientPrint(jockey, 3, "\x04[CRAZY JOCKEYS] \x05Your time is up!");
				::CrazyJockeys.PlaySoundForPlayer(jockey, "UI.BeepWarn");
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
					::CrazyJockeys.PlaySoundForPlayer(jockey, "UI.BeepClear");
					data.lastNotifiedSecond = remainingSecondsInt;
					data.notified_30s = true;
				}
			}
			else if (remainingTime <= 30.5 && !data.notified_30s)
			{
				ClientPrint(jockey, 3, "\x04[CRAZY JOCKEYS]"+"\x01"+" 30 seconds remaining!");
				::CrazyJockeys.PlaySoundForPlayer(jockey, "UI.BeepWarn");
				data.notified_30s = true;
			}
		}
		
		foreach (jockey in tanksToKill)
		{
			if (jockey in ::CrazyJockeys.versusTankJockeys)
				::CrazyJockeys.versusTankJockeys.rawdelete(jockey);
		}
	}

	foreach (victim, active in ::CrazyJockeys.bunnyVictims)
	{
		if (victim && victim.IsValid() && !victim.IsDead())
		{
			local flags = NetProps.GetPropInt(victim, "m_fFlags");
			if ((flags & 1) != 0)
			{
				local vel = victim.GetVelocity();
				vel.z = ::CrazyJockeys.BUNNY_JOCKEY_FORCE;
				victim.SetVelocity(vel);
			}
		}
	}

	local rocketJockeysToCheck = ::CrazyJockeys.rocketJockeys;
	foreach (jockey, rocketData in rocketJockeysToCheck)
	{
		if (!jockey || !jockey.IsValid() || jockey.IsDead())
		{
			::CrazyJockeys.CancelRocketJockeyLaunch(jockey);
			continue;
		}

		if (!rocketData.ascentActive)
		{
			::CrazyJockeys.UpdateRocketJockeyCountdown(jockey);
		}
		else
		{
			::CrazyJockeys.HandleRocketJockeyAscent(jockey);
		}
	}

	local jockeysToCheck = ::CrazyJockeys.jockeyArray.slice(0);
	foreach (player in jockeysToCheck)
	{
		if (!player.IsValid() || player.GetZombieType() != 5 || player.IsDead() || player.GetContext("JockeyCleanedUp") == "1")
		{
			if (player.IsValid()) ::CrazyJockeys.CleanupJockey(player);
			continue;
		}

		if (player.IsGhost())
		{
			::CrazyJockeys.CleanupJockey(player);
			continue;
		}

		local ability = NetProps.GetPropEntity(player, "m_customAbility");
		if (ability && ability.IsValid())
		{
			local isLunging = NetProps.GetPropInt(ability, "m_isLunging") == 1;
			local wasLunging = player.GetContext("WasLunging") == "1";

			if (isLunging && !wasLunging)
			{
				local jumpForce = ::CrazyJockeys.JOCKEY_DEFAULT_JUMP_FORCE;
				if (player in ::CrazyJockeys.jockeyVariants)
				{
					local variant = ::CrazyJockeys.jockeyVariants[player];
					switch (variant)
					{
						case ::CrazyJockeys.JOCKEY_VARIANT_AQUA: jumpForce = ::CrazyJockeys.JOCKEY_AQUA_JUMP_FORCE; break;
						case ::CrazyJockeys.JOCKEY_VARIANT_BLUE: jumpForce = ::CrazyJockeys.JOCKEY_BLUE_JUMP_FORCE; break;
						case ::CrazyJockeys.JOCKEY_VARIANT_DARK_GREEN: jumpForce = ::CrazyJockeys.JOCKEY_DARK_GREEN_JUMP_FORCE; break;
						case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW_GREEN: jumpForce = ::CrazyJockeys.JOCKEY_YELLOW_GREEN_JUMP_FORCE; break;
						case ::CrazyJockeys.JOCKEY_VARIANT_BLACK: jumpForce = ::CrazyJockeys.JOCKEY_BLACK_JUMP_FORCE; break;
						case ::CrazyJockeys.JOCKEY_VARIANT_ORANGE: jumpForce = ::CrazyJockeys.JOCKEY_ORANGE_JUMP_FORCE; break;
						case ::CrazyJockeys.JOCKEY_VARIANT_MAGENTA: jumpForce = ::CrazyJockeys.JOCKEY_MAGENTA_JUMP_FORCE; break;
						case ::CrazyJockeys.JOCKEY_VARIANT_GRAY: jumpForce = ::CrazyJockeys.JOCKEY_GRAY_JUMP_FORCE; break;
						case ::CrazyJockeys.JOCKEY_VARIANT_ROCKET: jumpForce = ::CrazyJockeys.JOCKEY_ROCKET_JUMP_FORCE; break;
						case ::CrazyJockeys.JOCKEY_VARIANT_VIOLET: jumpForce = ::CrazyJockeys.JOCKEY_VIOLET_JUMP_FORCE; break;
						case ::CrazyJockeys.JOCKEY_VARIANT_YELLOW: jumpForce = ::CrazyJockeys.JOCKEY_YELLOW_JUMP_FORCE; break;
						case ::CrazyJockeys.JOCKEY_VARIANT_CYAN: jumpForce = ::CrazyJockeys.JOCKEY_CYAN_JUMP_FORCE; break;
						case ::CrazyJockeys.JOCKEY_VARIANT_TANK: jumpForce = ::CrazyJockeys.JOCKEY_TANK_JUMP_FORCE; break;
					}
				}

				local vel = NetProps.GetPropVector(player, "m_vecAbsVelocity");
				vel.z = jumpForce;
				player.SetAbsVelocity(vel);
			}
			player.SetContext("WasLunging", isLunging ? "1" : "0", 0);
		}
		
		if (!(player in ::CrazyJockeys.jockeyVariants) || (::CrazyJockeys.jockeyVariants[player] != ::CrazyJockeys.JOCKEY_VARIANT_TANK))
		{
			::CrazyJockeys.ApplyStealth(player);
		}
		
		local stunnedUntilStr = player.GetContext("StunnedUntilInt");
		local isStunnedByContext = (stunnedUntilStr != null && stunnedUntilStr != "" && stunnedUntilStr != "0" && (currentTime * 100) < stunnedUntilStr.tointeger());
		local isStaggeredByEngine = player.IsStaggering();
		
		if (isStaggeredByEngine && !isStunnedByContext)
		{
			local stun_end_time_int = (currentTime + ::CrazyJockeys.STUN_DURATION) * 100;
			player.SetContext("StunnedUntilInt", format("%d", stun_end_time_int), 0);
			isStunnedByContext = true;
		}

		if (isStunnedByContext)
		{
			::CrazyJockeys.RemoveStealth(player);
			local blinkState = (currentTime / ::CrazyJockeys.BLINK_INTERVAL).tointeger() % 2;

			if (player in ::CrazyJockeys.jockeyVariants)
			{
				local variant = ::CrazyJockeys.jockeyVariants[player];
				::CrazyJockeys.ApplyVariantGlow(player, variant, blinkState == 1);
			}
			else
			{
				::CrazyJockeys.ApplyGlow(player, blinkState == 0 ? ::CrazyJockeys.PRINCIPAL_GLOW_COLOR : ::CrazyJockeys.SECONDARY_GLOW_COLOR);
			}
		}
		else
		{
			::CrazyJockeys.ManageProximityGlow(player);
			if (stunnedUntilStr != null && stunnedUntilStr != "" && stunnedUntilStr != "0")
				player.SetContext("StunnedUntilInt", "0", 0);
		}
	}

	// Handle delayed and repeated damage for black jockey victims
	local toRemove = [];
	foreach (victim, data in ::CrazyJockeys.blackVictims)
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
		::CrazyJockeys.blackVictims.rawdelete(rem);
	}
}



// Manages the proximity-based glow for a jockey
// ----------------------------------------------------------------------------------------------------------------------------
function ManageProximityGlow(player)
{
	if (player.GetContext("JockeyCleanedUp") == "1" || player.IsDead())
	{
		::CrazyJockeys.RemoveGlow(player);
		return;
	}


	if (player in ::CrazyJockeys.jockeyVariants && ::CrazyJockeys.jockeyVariants[player] == ::CrazyJockeys.JOCKEY_VARIANT_TANK)
	{
		::CrazyJockeys.ApplyVariantGlow(player, ::CrazyJockeys.JOCKEY_VARIANT_TANK, false);
		return;
	}

	local jockeyPos = player.GetOrigin();
	local survivor = Director.GetClosestSurvivor(jockeyPos, true, true);
	local variant = ::CrazyJockeys.jockeyVariants[player];

	if (::CrazyJockeys.isStormActive && variant != ::CrazyJockeys.JOCKEY_VARIANT_YELLOW)
	{
		::CrazyJockeys.ManageStormGlow(player, survivor);
		return;
	}

	if (player in ::CrazyJockeys.jockeyVariants)
	{
		local variant = ::CrazyJockeys.jockeyVariants[player];
		if (variant == ::CrazyJockeys.JOCKEY_VARIANT_VIOLET)
		{
			if (survivor && (jockeyPos - survivor.GetOrigin()).Length() <= ::CrazyJockeys.GLOW_DISTANCE_UNITS)
			{
				::CrazyJockeys.RemoveGlow(player);
			}
			else
			{
				::CrazyJockeys.ManageVioletVariantGlow(player);
			}
			return;
		}
		else if (variant == ::CrazyJockeys.JOCKEY_VARIANT_YELLOW)
		{
			::CrazyJockeys.ManageYellowVariantGlow(player, survivor);
			return;
		}
	}

	if (survivor && (jockeyPos - survivor.GetOrigin()).Length() <= ::CrazyJockeys.GLOW_DISTANCE_UNITS)
	{
		::CrazyJockeys.RemoveGlow(player);
	}
	else
	{
		if (player in ::CrazyJockeys.jockeyVariants)
		{
			local variant = ::CrazyJockeys.jockeyVariants[player];
			::CrazyJockeys.ApplyVariantGlow(player, variant, false);
		}
		else
		{
			::CrazyJockeys.ApplyGlow(player, ::CrazyJockeys.PRINCIPAL_GLOW_COLOR);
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
__CollectGameEventCallbacks(::CrazyJockeys);
