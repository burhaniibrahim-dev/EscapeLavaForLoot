return{
    MIN_LEVEL = 1,
    MAX_LEVEL = 10,

    GENERATION_ATTEMPTS = 30, --Per loop
    PLATFORM_COUNT = 40, -- Max that can be spawned. Multiplied by the depth to add more!

    QUOTA_INCREASE = {1.5, 3.0}, --Range, use Random.new():NextNumber for this,
    STARTING_QUOTA = {10, 100} -- Use regular random (no decimals)
}