return{
    MIN_LEVEL = 1,
    MAX_LEVEL = 10,

    GENERATION_ATTEMPTS = 30, --Per loop
    PADDING = 5,
    MAX_PLATFORM_COUNT = 100, -- Max that can be spawned. Multiplied by the depth to add more!
    SPAWNPAD_TAG = "SPAWNABLE", --Used to distinguish spawn pads from normal parts! Some parts can spawn loot

    QUOTA_INCREASE = {1.5, 3.0}, --Range, use Random.new():NextNumber for this,
    STARTING_QUOTA = {10, 100} -- Use regular random (no decimals)
}