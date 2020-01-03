-- Core API functions implemented in Lua
dofile('data/lib/core/core.lua')

-- Compatibility library for our old Lua API
dofile('data/lib/compat/compat.lua')

-- Actual game structure for thebattle royale
dofile('data/lib/royale.lua')

-- Custom global functions for TibiaRoyale
dofile('data/lib/royale_lib.lua')

-- Constants for TibiaRoyale
dofile('data/lib/royale_constants.lua')