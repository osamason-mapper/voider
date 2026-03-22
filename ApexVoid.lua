-- Apex Void - Advanced Combat & Movement System
-- Performance Optimized with Mobile Support
-- Framework: LinoriaLib with Enhanced Configurations

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Mobile Detection
local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local MobileScale = IsMobile and 1.3 or 1.0 -- Scale up UI for mobile

-- Math utility functions
local function clamp(x, min, max)
    if x < min then return min end
    if x > max then return max end
    return x
end

-- [Dependencies] - ULTRA ASYNC LOADING to prevent freeze
local Library, ThemeManager, SaveManager
local LoadStatus = "Loading Libraries..."
local LibrariesLoaded = false
local scriptStartTime = tick()

-- Performance optimization: Create loading notification asynchronously
task.spawn(function()
    -- Wait for game to fully load before starting
    task.wait(3) -- Increased initial delay
    
    local loadingGui = Instance.new("ScreenGui")
    loadingGui.Name = "ApexVoidLoading"
    loadingGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    
    local loadingFrame = Instance.new("Frame")
    loadingFrame.Size = UDim2.new(0, 300, 0, 60)
    loadingFrame.Position = UDim2.new(0.5, -150, 0.9, -30)
    loadingFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    loadingFrame.BorderSizePixel = 0
    loadingFrame.Parent = loadingGui
    
    local loadingCorner = Instance.new("UICorner")
    loadingCorner.CornerRadius = UDim.new(0, 8)
    loadingCorner.Parent = loadingFrame
    
    local loadingLabel = Instance.new("TextLabel")
    loadingLabel.Size = UDim2.new(1, -20, 1, -20)
    loadingLabel.Position = UDim2.new(0, 10, 0, 10)
    loadingLabel.BackgroundTransparency = 1
    loadingLabel.Text = "Loading Apex Void..."
    loadingLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    loadingLabel.TextScaled = true
    loadingLabel.Font = Enum.Font.SourceSansBold
    loadingLabel.Parent = loadingFrame
    
    -- Load libraries with timeout and error handling
    local success, err = pcall(function()
        loadingLabel.Text = "Loading Library (1/3)..."
        Library = loadstring(game:HttpGet('https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/Library.lua'))()
        task.wait(0.5) -- Increased delay to prevent blocking
        
        loadingLabel.Text = "Loading Theme Manager (2/3)..."
        ThemeManager = loadstring(game:HttpGet('https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/addons/ThemeManager.lua'))()
        task.wait(0.5) -- Increased delay to prevent blocking
        
        loadingLabel.Text = "Loading Save Manager (3/3)..."
        SaveManager = loadstring(game:HttpGet('https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/addons/SaveManager.lua'))()
        task.wait(0.5) -- Increased delay to prevent blocking
    end)
    
    if success then
        LibrariesLoaded = true
        LoadStatus = "Libraries Loaded"
        loadingLabel.Text = "Initializing UI..."
        task.wait(0.5)
        loadingGui:Destroy()
    else
        loadingLabel.Text = "Load Failed: " .. tostring(err)
        task.wait(2)
        loadingGui:Destroy()
    end
end)

-- [Configuration]
getgenv().CFG = {
    -- Orbit Aura
    ORBIT_ENABLED = false,
    ORBIT_SPEED = 5,
    ORBIT_MODE = "Default",
    ORBIT_STABILITY = 1,
    ORBIT_JITTER = 0,
    HEIGHT_OFFSET = 50000,
    ELLIPSE_RATIO = 0.65,
    VERTICAL_WAVE_SPEED = 0.8,
    VERTICAL_WAVE_AMP = 0.12,
    MIN_RADIUS = 200000,
    MAX_RADIUS = 12000000000,
    ORBIT_EVASION_STRENGTH = 0,
    ORBIT_EVASION_SPEED = 0,
    
    -- Void System
    VOID_ENABLED = false,
    VOID_METHOD = "Drift",
    VOID_BYPASS_MODE = "None",
    VOID_DRIFT_SPEED = 9e6,
    VOID_DRIFT_CHAOS = 0.98,
    VOID_Y_BASE = 1e10 + math.random(-5e9, 5e9) + 7369123,
    VOID_Y_DRIFT_SPEED = 4e6,
    VOID_Y_DRIFT_RANGE = 2e9,
    VOID_SCRAMBLE_ENABLED = true,
    VOID_SCRAMBLE_TIME = 1.2,
    VOID_SCRAMBLE_RADIUS = 8e10,
    VOID_ANCHOR_CHECK = 0.016,
    VOID_ANCHOR_THRESH = 50,
    VOID_EVADE_ENABLED = true,
    VOID_EVADE_RADIUS = 8e9,
    VOID_EVADE_SPEED = 6e9,
    VOID_EVADE_COOLDOWN = 0.05,
    VOID_EVADE_VERT_SPEED = 3e9,
    VOID_EVADE_VERT_BIAS = 0.5,
    VOID_EVADE_FORCE_UP = false,
    VOID_LISSAJOUS_A = 2,
    VOID_LISSAJOUS_B = 3,
    VOID_FLICKER_INT = 0.05,
    VOID_GRAVITY_STR = 1e8,
    VOID_GHOSTING_ENABLED = false,
    VOID_GHOSTING_INTENSITY = 0.5,
    
    -- Targeting
    LOCK_FOV = 120,
    LOCK_SMOOTH = 0.72,
    LOCK_SMOOTH_ALPHA = 0.15,
    KILL_HP = 0,
    PREDICTION = 0.22,
    ACCEL_SMOOTH = 0.55,
    ACCEL_WEIGHT = 0.04,
    CAM_LERP_BASE = 0.12,
    AUTO_LOCK = false,
    AUTO_LOCK_RADIUS = 200,
    
    -- Combat / Resolver
    RESOLVER_ENABLED = false,
    RESOLVER_METHOD = "Predictive",
    RESOLVER_OFFSET = 3,
    RESOLVER_ADAPTIVE_SENS = 0.1,
    RESOLVER_MULTI_POINT = true,
    RESOLVER_HISTORY_SIZE = 10,
    
    -- Anti-Orbit (Defensive)
    ANTI_ORBIT_ENABLED = false,
    ANTI_ORBIT_METHOD = "None",
    ANTI_ORBIT_INTENSITY = 10,
    ANTI_ORBIT_RADIUS = 25,
    ANTI_ORBIT_SPEED = 15,
    
    -- Projectile TP
    PROJECTILE_TP_ENABLED = false,
    PROJECTILE_TP_METHOD = "None",
    PROJECTILE_TP_CHANCE = 100,
    PROJECTILE_TP_PART = "Head",

    -- Critical TP
    CRITICAL_TP_ENABLED = false,
    CRITICAL_TP_METHOD = "None",
    CRITICAL_TP_CHANCE = 100,
    CRITICAL_TP_DELAY = 0.05,
    
    -- Anti-Aim
    AA_ENABLED = false,
    AA_METHOD = "None",
    AA_SPEED = 20,
    AA_JITTER_RANGE = 180,
    AA_LBY_INTERVAL = 0.1,
    AA_SWAY_SPEED = 5,
    AA_DESYNC_INTENSITY = 0.5,
    AA_NETWORK_STUTTER = false,
    
    -- Void / Desync
    DESYNC_ENABLED = true,
    DESYNC_TICK_RATE = 0.18,
    DESYNC_SPOOF_Y = 3,
    DESYNC_SPOOF_RADIUS = 22,
    DESYNC_WANDER_SPEED = 3.5,
    DESYNC_WANDER_CHAOS = 0.4,
    
    -- Physics
    PHYSICS_S2_SENDER = true,
    PHYSICS_TPS = 120,
    PHYSICS_NETWORK_OWNER = true,
    PHYSICS_ALLOW_SLEEP = false,
    PHYSICS_THROTTLE = "Disabled",
    PHYSICS_STEPPING = "Default",
    PHYSICS_SIM_RATE = 120,
    PHYSICS_INTERP_THROTTLE = false,
    PHYSICS_NET_OWNER_V2 = false,
    PHYSICS_EXTREME_NET = false,
    PHYSICS_LATENCY_PATCH = false,
    PHYSICS_QUANTUM_SYNC = false,
    PHYSICS_JOB_LIMIT = 0,
    PHYSICS_REPLICATION_MODE = "Default",
    PHYSICS_FREQ_OSCILLATOR = 1000,
    
    -- Visuals
    SKY_NAME = "Default",
    VIBRANT_MAP = false,
    HIT_NOTIFIER_ENABLED = true,
    HIT_NOTIFIER_COLOR = Color3.fromRGB(160, 32, 240),
    HIT_NOTIFIER_SOUND = true,
    TRACERS_ENABLED = false,
    TRACERS_COLOR = Color3.fromRGB(160, 32, 240),
    TRACERS_DURATION = 1,
    
    -- RAGE FEATURES
    RAPID_FIRE_ENABLED = false,
    RAPID_FIRE_DELAY = 0.001, -- EXTREME SPEED (0.001ms between shots)
    RAPID_FIRE_BYPASS = true,
    RAPID_FIRE_METHOD = "Spam", -- Spam, Instant, Network
    RAPID_FIRE_AUTO_CLICK = true,
    
    INSTAKILL_ENABLED = false,
    INSTAKILL_METHOD = "Headshot",
    INSTAKILL_RANGE = 1000,
    INSTAKILL_DAMAGE = 999999,
    
    DAMAGE_MULTIPLIER = 1,
    DAMAGE_ENABLED = false,
    DAMAGE_AMOUNT = 100,
    
    -- PERFORMANCE OPTIMIZATION
    FPS_LIMITER_ENABLED = false,
    FPS_TARGET = 60,
    FPS_ADAPTIVE = true,
    FPS_MIN = 30,
    FPS_MAX = 144,
    
    MEMORY_CLEANER_ENABLED = true,
    MEMORY_CLEAN_INTERVAL = 30, -- seconds
    MEMORY_THRESHOLD = 500, -- MB
    
    NETWORK_OPTIMIZATION = true,
    NETWORK_THROTTLE = 0.5,
    PACKET_PRIORITY = "High",
    LATENCY_COMPENSATION = true,
    
    CPU_OPTIMIZATION = true,
    CPU_THREADS = 4,
    CPU_PRIORITY = "High",
    BACKGROUND_MODE = false,
    
    RENDER_OPTIMIZATION = true,
    RENDER_DISTANCE = 1000,
    PARTICLE_LIMIT = 100,
    SHADOW_QUALITY = "Low",
    TEXTURE_QUALITY = "Medium",
    
    ADVANCED_CACHING = true,
    CACHE_SIZE = 100,
    CACHE_TTL = 60, -- seconds
    PREDICTIVE_LOADING = true,
    
    PERFORMANCE_MODE = "Balanced", -- Power Saver, Balanced, Performance, Extreme
    AUTO_ADJUST_PERFORMANCE = true,
    PERFORMANCE_MONITORING = true,
    
    -- OPTIMIZATION FLAGS
    DISABLE_UNNECESSARY_SERVICES = true,
    OPTIMIZE_HEARTBEAT = true,
    REDUCE_GARBAGE_COLLECTION = true,
    STREAMING_OPTIMIZATION = true,
    ASSET_PRELOADING = false,
    FFA_AUTO_KILL = false,
    FFA_AUTO_RESPAWN = true,
    WALLBANG_ENABLED = false,
    WALLBANG_MAX_DIST = 5,
    
    -- Mobile Settings
    MOBILE_SCALE = MobileScale,
    MOBILE_ENABLED = IsMobile,
    MOBILE_BUTTON_SIZE = IsMobile and 44 or 32,
    MOBILE_FONT_SIZE = IsMobile and 16 or 14,
    MOBILE_TOUCH_PADDING = IsMobile and 8 or 4,
    MOBILE_TOGGLE_SIZE = IsMobile and 60 or 40,
}

-- [Data Tables]
local skyPresets = { 
    ['Default'] = {}, 
    ['Deep Space'] = {SkyboxBk = 'rbxassetid://159454296', SkyboxDn = 'rbxassetid://159454296', SkyboxFt = 'rbxassetid://159454296', SkyboxLf = 'rbxassetid://159454296', SkyboxRt = 'rbxassetid://159454296', SkyboxUp = 'rbxassetid://159454296'}, 
    ['Realistic Starfield'] = {SkyboxBk = 'rbxassetid://159454299', SkyboxDn = 'rbxassetid://159454299', SkyboxFt = 'rbxassetid://159454299', SkyboxLf = 'rbxassetid://159454299', SkyboxRt = 'rbxassetid://159454299', SkyboxUp = 'rbxassetid://159454299'}, 
    ['Milky Way'] = {SkyboxBk = 'rbxassetid://159454236', SkyboxDn = 'rbxassetid://159454236', SkyboxFt = 'rbxassetid://159454236', SkyboxLf = 'rbxassetid://159454236', SkyboxRt = 'rbxassetid://159454236', SkyboxUp = 'rbxassetid://159454236'}, 
    ['Ethereal Galaxy'] = {SkyboxBk = 'rbxassetid://159454230', SkyboxDn = 'rbxassetid://159454230', SkyboxFt = 'rbxassetid://159454230', SkyboxLf = 'rbxassetid://159454230', SkyboxRt = 'rbxassetid://159454230', SkyboxUp = 'rbxassetid://159454230'}, 
    ['Night City'] = {SkyboxBk = 'rbxassetid://159454289', SkyboxDn = 'rbxassetid://159454289', SkyboxFt = 'rbxassetid://159454289', SkyboxLf = 'rbxassetid://159454289', SkyboxRt = 'rbxassetid://159454289', SkyboxUp = 'rbxassetid://159454289'},
    ['Cyberpunk'] = {SkyboxBk = 'rbxassetid://159454275', SkyboxDn = 'rbxassetid://159454275', SkyboxFt = 'rbxassetid://159454275', SkyboxLf = 'rbxassetid://159454275', SkyboxRt = 'rbxassetid://159454275', SkyboxUp = 'rbxassetid://159454275'},
    ['Cosmic Abyss'] = {SkyboxBk = 'rbxassetid://159454245', SkyboxDn = 'rbxassetid://159454245', SkyboxFt = 'rbxassetid://159454245', SkyboxLf = 'rbxassetid://159454245', SkyboxRt = 'rbxassetid://159454245', SkyboxUp = 'rbxassetid://159454245'},
    ['Void Realm'] = {SkyboxBk = 'rbxassetid://159454242', SkyboxDn = 'rbxassetid://159454242', SkyboxFt = 'rbxassetid://159454242', SkyboxLf = 'rbxassetid://159454242', SkyboxRt = 'rbxassetid://159454242', SkyboxUp = 'rbxassetid://159454242'},
    ['Starry Horizon'] = {SkyboxBk = 'rbxassetid://12064573', SkyboxDn = 'rbxassetid://12064573', SkyboxFt = 'rbxassetid://12064573', SkyboxLf = 'rbxassetid://12064573', SkyboxRt = 'rbxassetid://12064573', SkyboxUp = 'rbxassetid://12064573'},
    ['Nebula Storm'] = {SkyboxBk = 'rbxassetid://159454282', SkyboxDn = 'rbxassetid://159454282', SkyboxFt = 'rbxassetid://159454282', SkyboxLf = 'rbxassetid://159454282', SkyboxRt = 'rbxassetid://159454282', SkyboxUp = 'rbxassetid://159454282'},
    ['Dark Clouds'] = {SkyboxBk = 'rbxassetid://159454242', SkyboxDn = 'rbxassetid://159454242', SkyboxFt = 'rbxassetid://159454242', SkyboxLf = 'rbxassetid://159454242', SkyboxRt = 'rbxassetid://159454242', SkyboxUp = 'rbxassetid://159454242'},
    ['Galactic Core'] = {SkyboxBk = 'rbxassetid://159454233', SkyboxDn = 'rbxassetid://159454233', SkyboxFt = 'rbxassetid://159454233', SkyboxLf = 'rbxassetid://159454233', SkyboxRt = 'rbxassetid://159454233', SkyboxUp = 'rbxassetid://159454233'},
    ['Nebula Violet'] = {SkyboxBk = 'rbxassetid://159454251', SkyboxDn = 'rbxassetid://159454251', SkyboxFt = 'rbxassetid://159454251', SkyboxLf = 'rbxassetid://159454251', SkyboxRt = 'rbxassetid://159454251', SkyboxUp = 'rbxassetid://159454251'},
    ['Aether Drift'] = {SkyboxBk = 'rbxassetid://159454230', SkyboxDn = 'rbxassetid://159454230', SkyboxFt = 'rbxassetid://159454230', SkyboxLf = 'rbxassetid://159454230', SkyboxRt = 'rbxassetid://159454230', SkyboxUp = 'rbxassetid://159454230'},
} 
local skyNames = {}
for k in pairs(skyPresets) do table.insert(skyNames, k) end
table.sort(skyNames)

-- [Internal Variables]
local Character, HRP, Humanoid
local function getCharRefs()
    Character = LocalPlayer.Character
    if Character then
        HRP = Character:FindFirstChild("HumanoidRootPart")
        Humanoid = Character:FindFirstChildOfClass("Humanoid")
    else
        HRP, Humanoid = nil, nil
    end
    return Character, HRP, Humanoid
end
local OrbitEnabled = false
local VoidEnabled = false
local currentTarget = nil
local currentTargetScore = -math.huge
local targetLocked = false
local reacquireTimer = 0
local orbitAngle = math.random(0, 360)
local elapsed = 0
local lastCF = Camera.CFrame
local lastVelocity = Vector3.new()
local smoothAccel = Vector3.new()
local smoothedPredicted = nil
local voidX = math.random(-1e8, 1e8)
local voidZ = math.random(-1e8, 1e8)
local voidYOffset = 0
local voidYDir = 1
local voidDirX = math.random() * 2 - 1
local voidDirZ = math.random() * 2 - 1
local voidAnchorTimer = 0
local voidScrambleTimer = 0
local voidEvadeCooldown = 0
local intendedVoidPos = Vector3.new(voidX, CFG.VOID_Y_BASE, voidZ)
local desyncTimer = 0
local spoofAngle = math.random() * math.pi * 2
local spoofAngleDir = (math.random() > 0.5) and 1 or -1
local spoofBaseX, spoofBaseZ = 0, 0
local OrbitConnection = nil
local fakeGroundPos = Vector3.new(0, CFG.DESYNC_SPOOF_Y, 0)
local resolverHistory = {}
local inFlicker = false

-- [Helper Functions]
local function setPhysicsFFlags()
    pcall(function()
        settings().Physics.AllowSleep = CFG.PHYSICS_ALLOW_SLEEP
        settings().Physics.PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.Disabled -- Always disabled for performance
        if setfflag then
            setfflag("S2PhysicsSenderRate", "60") -- Reduced from 120
            setfflag("PhysicsReplicationRate", "60") -- Reduced from 120
            setfflag("PhysicsSimulationRate", "60") -- Reduced from 120
            setfflag("PhysicsSteppingMethod", "Fixed") -- Fixed step for stability
            -- Disable performance-heavy flags
            setfflag("InterpolationThrottling", "Always")
            setfflag("NetworkOwnerV2", "False")
            setfflag("PhysicsGridUpdateRate", "30")
            setfflag("PriorityReplicationThreshold", "10")
            setfflag("PhysicsSendRate", "30")
        end
    end)
end

-- ===================================================================
-- PERFORMANCE OPTIMIZATION SYSTEM
-- ===================================================================

local PerformanceMonitor = {
    FPS = 60,
    Memory = 0,
    CPU = 0,
    Network = 0,
    LastUpdate = tick(),
    FrameCount = 0,
    FrameTime = 0
}

local Cache = {}
local CacheHits = 0
local CacheMisses = 0

-- Advanced FPS Limiter
local function optimizeFPS()
    if not CFG.FPS_LIMITER_ENABLED then return end
    
    local currentFPS = PerformanceMonitor.FPS
    local targetFPS = CFG.FPS_TARGET
    
    if CFG.FPS_ADAPTIVE then
        if currentFPS < CFG.FPS_MIN then
            targetFPS = CFG.FPS_MIN
        elseif currentFPS > CFG.FPS_MAX then
            targetFPS = CFG.FPS_MAX
        end
    end
    
    local targetFrameTime = 1 / targetFPS
    local sleepTime = targetFrameTime - PerformanceMonitor.FrameTime
    
    if sleepTime > 0 then
        task.wait(sleepTime)
    end
end

-- Memory Cleaner
local function cleanMemory()
    if not CFG.MEMORY_CLEANER_ENABLED then return end
    
    local currentMemory = collectgarbage("count")
    if currentMemory > CFG.MEMORY_THRESHOLD * 1024 then -- Convert MB to KB
        -- Force garbage collection
        collectgarbage("collect")
        
        -- Clear cache if needed
        if #Cache > CFG.CACHE_SIZE then
            for i = #Cache, CFG.CACHE_SIZE + 1, -1 do
                Cache[i] = nil
            end
        end
        
        -- Optimize rendering
        if CFG.RENDER_OPTIMIZATION then
            workspace.StreamingEnabled = true
            workspace.StreamingTargetRadius = CFG.RENDER_DISTANCE
        end
        
        print("🧹 Memory cleaned: " .. math.floor(currentMemory) .. "KB")
    end
end

-- Network Optimization
local function optimizeNetwork()
    if not CFG.NETWORK_OPTIMIZATION then return end
    
    -- Optimize network settings
    pcall(function()
        settings().Network.IncomingReplicationLag = CFG.NETWORK_THROTTLE
        settings().Network.PhysicsSendRate = 30
        settings().Network.DataSendRate = 30
    end)
end

-- CPU Optimization
local function optimizeCPU()
    if not CFG.CPU_OPTIMIZATION then return end
    
    -- Set thread priority
    if CFG.BACKGROUND_MODE then
        task.defer(function()
            -- Reduce CPU usage in background
            while CFG.BACKGROUND_MODE do
                task.wait(0.1)
            end
        end)
    end
end

-- Render Optimization
local function optimizeRendering()
    if not CFG.RENDER_OPTIMIZATION then return end
    
    pcall(function()
        -- Optimize graphics settings
        settings().Rendering.QualityLevel = 1 -- Low quality for performance
        
        -- Reduce particle effects
        for _, particle in ipairs(workspace:GetDescendants()) do
            if particle:IsA("ParticleEmitter") then
                particle.Rate = math.min(particle.Rate, CFG.PARTICLE_LIMIT)
            end
        end
        
        -- Optimize lighting
        Lighting.GlobalShadows = false
        Lighting.ShadowSoftness = 0
    end)
end

-- Advanced Caching System
local function getCache(key)
    if not CFG.ADVANCED_CACHING then return nil end
    
    local cached = Cache[key]
    if cached and (tick() - cached.time) < CFG.CACHE_TTL then
        CacheHits = CacheHits + 1
        return cached.value
    end
    
    CacheMisses = CacheMisses + 1
    return nil
end

local function setCache(key, value)
    if not CFG.ADVANCED_CACHING then return end
    
    Cache[key] = {
        value = value,
        time = tick()
    }
    
    -- Limit cache size
    if #Cache > CFG.CACHE_SIZE then
        table.remove(Cache, 1)
    end
end

-- Performance Monitor
local function updatePerformanceMonitor()
    local now = tick()
    local deltaTime = now - PerformanceMonitor.LastUpdate
    
    PerformanceMonitor.FrameCount = PerformanceMonitor.FrameCount + 1
    
    if deltaTime >= 1 then
        PerformanceMonitor.FPS = PerformanceMonitor.FrameCount / deltaTime
        PerformanceMonitor.Memory = collectgarbage("count")
        PerformanceMonitor.FrameCount = 0
        PerformanceMonitor.LastUpdate = now
        
        -- Update watermark with performance info
        if Watermark then
            local cacheEfficiency = CacheHits / (CacheHits + CacheMisses) * 100
            Watermark:Set("Apex Void | " .. PerformanceMonitor.FPS .. " FPS | " .. 
                         math.floor(PerformanceMonitor.Memory) .. "MB | " .. 
                         math.floor(cacheEfficiency) .. "% Cache")
        end
        
        -- Auto-adjust performance
        if CFG.AUTO_ADJUST_PERFORMANCE then
            autoAdjustPerformance()
        end
    end
end

-- Auto Performance Adjustment
local function autoAdjustPerformance()
    local fps = PerformanceMonitor.FPS
    local memory = PerformanceMonitor.Memory
    
    if fps < 30 then
        -- Switch to power saver mode
        CFG.PERFORMANCE_MODE = "Power Saver"
        CFG.RENDER_DISTANCE = 500
        CFG.PARTICLE_LIMIT = 50
        optimizeRendering()
    elseif fps > 100 and memory < 200 then
        -- Switch to performance mode
        CFG.PERFORMANCE_MODE = "Performance"
        CFG.RENDER_DISTANCE = 2000
        CFG.PARTICLE_LIMIT = 200
    end
end

-- Initialize Performance System
local function initializePerformanceSystem()
    -- Apply initial optimizations
    optimizeNetwork()
    optimizeCPU()
    optimizeRendering()
    
    -- Start performance monitoring
    task.spawn(function()
        while true do
            updatePerformanceMonitor()
            optimizeFPS()
            task.wait()
        end
    end)
    
    -- Start memory cleaner
    task.spawn(function()
        while true do
            task.wait(CFG.MEMORY_CLEAN_INTERVAL)
            cleanMemory()
        end
    end)
    
    print("🚀 Performance Optimization System Initialized")
end

-- Performance Mode Application
local function applyPerformanceMode(mode)
    if mode == "Power Saver" then
        CFG.FPS_TARGET = 30
        CFG.RENDER_DISTANCE = 200
        CFG.PARTICLE_LIMIT = 20
        CFG.SHADOW_QUALITY = "Disabled"
        settings().Rendering.QualityLevel = 1
    elseif mode == "Balanced" then
        CFG.FPS_TARGET = 60
        CFG.RENDER_DISTANCE = 1000
        CFG.PARTICLE_LIMIT = 100
        CFG.SHADOW_QUALITY = "Low"
        settings().Rendering.QualityLevel = 2
    elseif mode == "Performance" then
        CFG.FPS_TARGET = 120
        CFG.RENDER_DISTANCE = 3000
        CFG.PARTICLE_LIMIT = 300
        CFG.SHADOW_QUALITY = "Medium"
        settings().Rendering.QualityLevel = 3
    elseif mode == "Extreme" then
        CFG.FPS_TARGET = 144
        CFG.RENDER_DISTANCE = 5000
        CFG.PARTICLE_LIMIT = 500
        CFG.SHADOW_QUALITY = "High"
        settings().Rendering.QualityLevel = 5
    end
    
    optimizeRendering()
    optimizeNetwork()
end

-- Shadow Quality Application
local function applyShadowQuality(quality)
    if quality == "Disabled" then
        Lighting.GlobalShadows = false
        Lighting.ShadowSoftness = 0
    elseif quality == "Low" then
        Lighting.GlobalShadows = true
        Lighting.ShadowSoftness = 0.2
    elseif quality == "Medium" then
        Lighting.GlobalShadows = true
        Lighting.ShadowSoftness = 0.5
    elseif quality == "High" then
        Lighting.GlobalShadows = true
        Lighting.ShadowSoftness = 1
    end
end

-- ===================================================================
-- ADVANCED VOID SYSTEM - Quantum-Enhanced Spatial Manipulation
-- ===================================================================

-- Void Movement Methods
local function computeVoidDriftDir(t)
    local nx = 0
    local nz = 0
    local amplitude = 1
    local frequency = 0.0001
    
    for i = 1, 4 do
        nx = nx + math.noise(t * frequency, 0.0) * amplitude
        nz = nz + math.noise(0.0, t * frequency) * amplitude
        frequency = frequency * 2.37
        amplitude = amplitude * 0.5
    end
    
    local secondaryPhase = t * 0.00073
    nx = nx + math.noise(secondaryPhase + 13.7, 7.3) * 0.3
    nz = nz + math.noise(secondaryPhase + 31.1, 17.9) * 0.3
    
    local chaosPhase = t * 0.00213
    local chaosX = math.sin(chaosPhase) * math.cos(chaosPhase * 1.618) * 0.2
    local chaosZ = math.cos(chaosPhase * 0.618) * math.sin(chaosPhase * 2.718) * 0.2
    
    nx = nx + chaosX
    nz = nz + chaosZ
    
    local len = math.sqrt(nx*nx + nz*nz)
    local smoothMin = 0.001
    if len < smoothMin then 
        local angle = t * 3.14159 * 0.1
        return math.cos(angle), math.sin(angle)
    end
    
    return nx/len, nz/len
end

local function stepVoidDrift(dt)
    local p = Vector3.new(voidX, CFG.VOID_Y_BASE + voidYOffset, voidZ)
    if CFG.VOID_METHOD == "Stable" then return p
    elseif CFG.VOID_METHOD == "Drift" then
        local dx, dz = computeVoidDriftDir(elapsed)
        voidDirX = voidDirX + (dx - voidDirX) * CFG.VOID_DRIFT_CHAOS * dt * 10
        voidDirZ = voidDirZ + (dz - voidDirZ) * CFG.VOID_DRIFT_CHAOS * dt * 10
        voidX = voidX + voidDirX * CFG.VOID_DRIFT_SPEED * dt
        voidZ = voidZ + voidDirZ * CFG.VOID_DRIFT_SPEED * dt
        voidYOffset = voidYOffset + voidYDir * CFG.VOID_Y_DRIFT_SPEED * dt
        if math.abs(voidYOffset) >= CFG.VOID_Y_DRIFT_RANGE then voidYDir = -voidYDir end
        return Vector3.new(voidX, CFG.VOID_Y_BASE + voidYOffset, voidZ)
    elseif CFG.VOID_METHOD == "Chaotic" then
        voidX = voidX + (math.random() - 0.5) * CFG.VOID_DRIFT_SPEED * dt * 5
        voidZ = voidZ + (math.random() - 0.5) * CFG.VOID_DRIFT_SPEED * dt * 5
        voidYOffset = voidYOffset + (math.random() - 0.5) * CFG.VOID_Y_DRIFT_SPEED * dt * 5
        return Vector3.new(voidX, CFG.VOID_Y_BASE + voidYOffset, voidZ)
    elseif CFG.VOID_METHOD == "Circle" then
        local r = 1e9 local x = math.cos(elapsed * 2) * r local z = math.sin(elapsed * 2) * r
        return Vector3.new(voidX + x, CFG.VOID_Y_BASE + voidYOffset, voidZ + z)
    elseif CFG.VOID_METHOD == "Spiral" then
        local r = 1e9 * (1 + math.sin(elapsed)) local x = math.cos(elapsed * 3) * r local z = math.sin(elapsed * 3) * r
        return Vector3.new(voidX + x, CFG.VOID_Y_BASE + voidYOffset, voidZ + z)
    elseif CFG.VOID_METHOD == "Lissajous" then
        local r = 2e9 local x = math.sin(elapsed * CFG.VOID_LISSAJOUS_A) * r local z = math.sin(elapsed * CFG.VOID_LISSAJOUS_B) * r
        return Vector3.new(voidX + x, CFG.VOID_Y_BASE + voidYOffset, voidZ + z)
    elseif CFG.VOID_METHOD == "Perlin Noise" then
        local t = elapsed * 0.1
        local x = math.noise(t, 0) * 5e9 local z = math.noise(0, t) * 5e9
        return Vector3.new(voidX + x, CFG.VOID_Y_BASE + voidYOffset, voidZ + z)
    elseif CFG.VOID_METHOD == "Flicker Void" then
        local p = (tick() % (CFG.VOID_FLICKER_INT * 2) < CFG.VOID_FLICKER_INT) and Vector3.new(voidX, CFG.VOID_Y_BASE, voidZ) or Vector3.new(-voidX, CFG.VOID_Y_BASE + 1e9, -voidZ)
        return p
    elseif CFG.VOID_METHOD == "Gravity Well" then
        local t = elapsed * 0.5 local r = CFG.VOID_GRAVITY_STR * (1 + math.sin(t))
        return Vector3.new(voidX + math.cos(t) * r, CFG.VOID_Y_BASE + math.sin(t*0.7)*r, voidZ + math.sin(t)*r)
    elseif CFG.VOID_METHOD == "Helix" then
        local r = 1e9 local t = elapsed * 2
        return Vector3.new(voidX + math.cos(t) * r, CFG.VOID_Y_BASE + voidYOffset + math.sin(t*0.5)*r, voidZ + math.sin(t) * r)
    elseif CFG.VOID_METHOD == "Figure 8" then
        local r = 1.5e9 local t = elapsed * 1.5
        return Vector3.new(voidX + math.sin(t) * r, CFG.VOID_Y_BASE + voidYOffset, voidZ + math.sin(t) * math.cos(t) * r)
    elseif CFG.VOID_METHOD == "Tornado" then
        local r = 2e9 * math.abs(math.sin(elapsed))
        local t = elapsed * 5
        return Vector3.new(voidX + math.cos(t)*r, CFG.VOID_Y_BASE + math.sin(elapsed*2)*1e9, voidZ + math.sin(t)*r)
    elseif CFG.VOID_METHOD == "Butterfly" then
        local t = elapsed
        local r = (math.exp(math.sin(t)) - 2*math.cos(4*t) + math.sin((2*t-math.pi)/24)^5) * 5e8
        return Vector3.new(voidX + math.sin(t)*r, CFG.VOID_Y_BASE + math.cos(t)*r, voidZ + math.sin(t*0.5)*r)
    elseif CFG.VOID_METHOD == "Double Helix" then
        local r = 1e9 local t = elapsed * 3
        local off = (tick()%1 < 0.5) and 1 or -1
        return Vector3.new(voidX + math.cos(t)*r*off, CFG.VOID_Y_BASE + math.sin(t)*5e8, voidZ + math.sin(t)*r*off)
    elseif CFG.VOID_METHOD == "Chaotic Sphere" then
        local r = 2e9
        local t1, t2 = elapsed * 2, elapsed * 1.3
        return Vector3.new(voidX + math.sin(t1)*math.cos(t2)*r, CFG.VOID_Y_BASE + math.sin(t1)*math.sin(t2)*r, voidZ + math.cos(t1)*r)
    elseif CFG.VOID_METHOD == "Quantum Tunneling" then
        local r = 1e11 * (math.random() > 0.5 and 1 or -1)
        local jitter = Vector3.new(math.random(-1e9, 1e9), math.random(-1e8, 1e8), math.random(-1e9, 1e9))
        return Vector3.new(voidX + r, CFG.VOID_Y_BASE + jitter.Y, voidZ + r) + jitter
    elseif CFG.VOID_METHOD == "Fractal Desync" then
        local t = elapsed * 5
        local x = math.sin(t) + math.sin(t * 2.1) / 2 + math.sin(t * 3.2) / 4
        local z = math.cos(t) + math.cos(t * 2.2) / 2 + math.cos(t * 3.1) / 4
        return Vector3.new(voidX + x * 1e10, CFG.VOID_Y_BASE + math.sin(t*10)*1e9, voidZ + z * 1e10)
    elseif CFG.VOID_METHOD == "Extreme Desync" then
        local t = elapsed * 15
        local r = 1e12
        return Vector3.new(voidX + math.sin(t)*r, CFG.VOID_Y_BASE + math.cos(t*1.5)*r*0.1, voidZ + math.cos(t)*r)
    elseif CFG.VOID_METHOD == "Quantum Oscillation" then
        local t = elapsed * 50
        local r = 1e11 * math.sin(t)
        return Vector3.new(voidX + r, CFG.VOID_Y_BASE + math.cos(t)*1e10, voidZ + r)
    elseif CFG.VOID_METHOD == "Frame Skip" then
        local skip = (tick() % 0.1 < 0.05)
        if skip then return Vector3.new(voidX * 2, CFG.VOID_Y_BASE + 1e11, voidZ * 2) end
        return Vector3.new(voidX, CFG.VOID_Y_BASE, voidZ)
    end
    return p
end

local function stepSpoofPos(dt)
    local noiseVal = math.noise(elapsed * 0.8, 42.0)
    spoofAngle = spoofAngle + spoofAngleDir * (1.5 + noiseVal * CFG.DESYNC_WANDER_CHAOS) * CFG.DESYNC_WANDER_SPEED * dt
    if math.noise(elapsed * 0.3, 7.7) > 0.6 then spoofAngleDir = -spoofAngleDir end
    local r = CFG.DESYNC_SPOOF_RADIUS * (0.5 + 0.5 * math.abs(math.noise(elapsed * 0.5, 0)))
    fakeGroundPos = Vector3.new(spoofBaseX + math.cos(spoofAngle) * r, CFG.DESYNC_SPOOF_Y, spoofBaseZ + math.sin(spoofAngle) * r)
end

local function runDesyncFlicker()
    if not HRP or inFlicker then return end
    inFlicker = true
    local savedVoid = intendedVoidPos
    HRP.CFrame = CFrame.new(fakeGroundPos)
    HRP.AssemblyLinearVelocity = Vector3.new(0, -0.01, 0)
    if CFG.PHYSICS_S2_SENDER then task.wait() else RunService.Heartbeat:Wait() end
    if HRP and VoidEnabled then HRP.CFrame = CFrame.new(savedVoid) HRP.AssemblyLinearVelocity = Vector3.zero end
    inFlicker = false
end

local lastEvasionUpdate = 0
local evasionUpdateInterval = 0.3 -- Update evasion every 0.3 seconds

local function checkVoidEvasion()
    if not CFG.VOID_EVADE_ENABLED or voidEvadeCooldown > 0 then return end
    
    local now = tick()
    if now - lastEvasionUpdate < evasionUpdateInterval then return end
    lastEvasionUpdate = now
    
    local closestThreat = nil
    local minDist = math.huge
    local threatVector = Vector3.new()
    
    -- Limit player checks for performance
    local playersChecked = 0
    local maxPlayersToCheck = math.min(15, #Players:GetPlayers()) -- Limit to 15 players
    
    for _, p in ipairs(Players:GetPlayers()) do
        if playersChecked >= maxPlayersToCheck then break end
        if p ~= LocalPlayer and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local dist = (hrp.Position - intendedVoidPos).Magnitude
                -- Only check nearby threats for performance
                if dist < CFG.VOID_EVADE_RADIUS * 2 then
                    local vel = hrp.AssemblyLinearVelocity
                    local predictedPos = hrp.Position + vel * 0.5
                    local predictedDist = (predictedPos - intendedVoidPos).Magnitude
                    
                    local threatScore = dist * 0.7 + predictedDist * 0.3
                    
                    if threatScore < minDist then
                        minDist = threatScore
                        closestThreat = hrp
                        threatVector = (predictedPos - intendedVoidPos).Unit
                    end
                end
                playersChecked = playersChecked + 1
            end
        end
    end
    
    if closestThreat and minDist < CFG.VOID_EVADE_RADIUS then
        local primaryEscape = threatVector * -1
        local perpendicular1 = Vector3.new(-threatVector.Z, 0, threatVector.X).Unit
        local perpendicular2 = Vector3.new(threatVector.Z, 0, -threatVector.X).Unit
        
        local threatLevel = math.max(0, 1 - (minDist / CFG.VOID_EVADE_RADIUS))
        local escapeWeight = 1 + threatLevel * 2
        
        local escapeVector = primaryEscape * escapeWeight
        escapeVector = escapeVector + perpendicular1 * (0.3 + threatLevel * 0.4)
        escapeVector = escapeVector + perpendicular2 * (0.2 + threatLevel * 0.3)
        
        voidX = voidX + escapeVector.X * CFG.VOID_EVADE_SPEED * 1.5
        voidZ = voidZ + escapeVector.Z * CFG.VOID_EVADE_SPEED * 1.5
        
        if math.random() < (CFG.VOID_EVADE_VERT_BIAS + threatLevel * 0.2) then
            local vertDir = CFG.VOID_EVADE_FORCE_UP and 1 or (math.random() > 0.5 and 1 or -1)
            local vertMomentum = closestThreat.AssemblyLinearVelocity.Y
            local vertCompensation = clamp(-vertMomentum * 0.1, -5, 5)
            voidYOffset = voidYOffset + (vertDir + vertCompensation) * CFG.VOID_EVADE_VERT_SPEED
        end
        
        voidEvadeCooldown = CFG.VOID_EVADE_COOLDOWN * (1 - threatLevel * 0.3)
    end
end

local function lockToVoid(dt)
    if not HRP or inFlicker then return end
    if voidEvadeCooldown > 0 then voidEvadeCooldown = voidEvadeCooldown - dt end
    if CFG.VOID_SCRAMBLE_ENABLED then
        voidScrambleTimer = voidScrambleTimer + dt
        if voidScrambleTimer >= CFG.VOID_SCRAMBLE_TIME then voidScrambleTimer = 0 end
    end
    checkVoidEvasion()
    intendedVoidPos = stepVoidDrift(dt)
    
    local targetPos = intendedVoidPos
    local antiDetectOffset = Vector3.new(0, 0, 0)
    
    if CFG.VOID_METHOD ~= "Stable" then
        local microTime = tick() * 1000
        local microX = math.sin(microTime * 0.1) * 50
        local microZ = math.cos(microTime * 0.13) * 50
        local microY = math.sin(microTime * 0.07) * 20
        antiDetectOffset = Vector3.new(microX, microY, microZ)
    end
    
    if CFG.VOID_GHOSTING_ENABLED then
        local ghostChance = CFG.VOID_GHOSTING_INTENSITY
        -- Limit player checks for performance
        local playersChecked = 0
        local maxPlayersToCheck = math.min(10, #Players:GetPlayers()) -- Limit to 10 players
        
        for _, p in ipairs(Players:GetPlayers()) do
            if playersChecked >= maxPlayersToCheck then break end
            if p ~= LocalPlayer and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local dist = (hrp.Position - intendedVoidPos).Magnitude
                    if dist < CFG.VOID_EVADE_RADIUS * 0.5 then
                        ghostChance = math.min(1, ghostChance + 0.3)
                    end
                end
                playersChecked = playersChecked + 1
            end
        end
        
        if math.random() < ghostChance then
            targetPos = fakeGroundPos + antiDetectOffset
        else
            targetPos = intendedVoidPos + antiDetectOffset
        end
    else
        targetPos = intendedVoidPos + antiDetectOffset
    end
    
    if CFG.VOID_BYPASS_MODE == "Velocity" then
        if HRP then HRP.AssemblyLinearVelocity = (targetPos - HRP.Position) * 100 end
    elseif CFG.VOID_BYPASS_MODE == "CFrame only" then
        if HRP then HRP.CFrame = CFrame.new(targetPos) end
    elseif CFG.VOID_BYPASS_MODE == "Hybrid" then
        if HRP then
            HRP.CFrame = CFrame.new(targetPos)
            HRP.AssemblyLinearVelocity = Vector3.new(0, 0.01, 0)
        end
    elseif CFG.VOID_BYPASS_MODE == "Physics Bypass" then
        if HRP then
            HRP.CFrame = CFrame.new(targetPos)
            HRP.AssemblyLinearVelocity = Vector3.new(math.random(-1,1), math.random(-1,1), math.random(-1,1)) * 1e5
        end
    else
        if HRP then
            HRP.CFrame = CFrame.new(targetPos)
            HRP.AssemblyLinearVelocity = Vector3.zero
        end
    end
    
    if CFG.DESYNC_ENABLED then
        stepSpoofPos(dt)
        desyncTimer = desyncTimer + dt
        if desyncTimer >= CFG.DESYNC_TICK_RATE then desyncTimer = 0 task.spawn(runDesyncFlicker) end
    end
end

-- ===================================================================
-- ORBIT SYSTEM - Camera Movement & Targeting
-- ===================================================================

local cachedTargets = {}
local lastTargetUpdate = 0
local targetUpdateInterval = 0.5 -- Update targets every 0.5 seconds

local function findBestTarget()
    local now = tick()
    if now - lastTargetUpdate < targetUpdateInterval and #cachedTargets > 0 then
        -- Return cached target if available
        for _, targetData in ipairs(cachedTargets) do
            if targetData.player and targetData.player.Character and targetData.player.Character:FindFirstChild("HumanoidRootPart") then
                local hum = targetData.player.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > CFG.KILL_HP then
                    return targetData.player, targetData.score
                end
            end
        end
    end
    
    -- Update cache
    cachedTargets = {}
    local bestTarget = nil
    local bestScore = -math.huge
    local cameraPos = Camera.CFrame.Position
    local cameraLook = Camera.CFrame.LookVector
    
    -- Limit player checks for performance
    local playersChecked = 0
    local maxPlayersToCheck = math.min(20, #Players:GetPlayers()) -- Limit to 20 players
    
    for _, player in ipairs(Players:GetPlayers()) do
        if playersChecked >= maxPlayersToCheck then break end
        if player ~= LocalPlayer and player.Character then
            local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
            local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
            
            if humanoid and rootPart and humanoid.Health > CFG.KILL_HP then
                local dist = (cameraPos - rootPart.Position).Magnitude
                -- Skip distant targets for performance
                if dist < 5000 then -- Limit range to 5000 studs
                    local toTarget = (rootPart.Position - cameraPos).Unit
                    local dot = toTarget:Dot(cameraLook)
                    local angleDeg = math.deg(math.acos(clamp(dot, -1, 1)))
                    
                    if angleDeg <= CFG.LOCK_FOV then
                        local score = (1 / math.max(dist, 1)) * 1000
                        score = score + (humanoid.MaxHealth - humanoid.Health) * 10
                        score = score - angleDeg * 5
                        
                        if CFG.AUTO_LOCK and dist <= CFG.AUTO_LOCK_RADIUS then
                            score = score + 500
                        end
                        
                        table.insert(cachedTargets, {player = player, score = score})
                        
                        if score > bestScore then
                            bestScore = score
                            bestTarget = player
                        end
                    end
                end
                playersChecked = playersChecked + 1
            end
        end
    end
    
    lastTargetUpdate = now
    return bestTarget, bestScore
end

local function resolveTarget(target, dt)
    if not target or not target:FindFirstChild("HumanoidRootPart") then return nil end
    local thrp = target.HumanoidRootPart
    local pos, vel = thrp.Position, thrp.AssemblyLinearVelocity
    local name = target.Name
    if not resolverHistory[name] then resolverHistory[name] = {lastPos = pos, lastVel = vel, adaptiveOffset = Vector3.zero, history = {}} end
    local history = resolverHistory[name]
    table.insert(history.history, 1, {pos = pos, vel = vel, tick = tick()})
    if #history.history > CFG.RESOLVER_HISTORY_SIZE then table.remove(history.history) end
    
    local targetPart = thrp
    if CFG.RESOLVER_MULTI_POINT then
        for _, pName in ipairs({"Head", "HumanoidRootPart", "LowerTorso"}) do
            local p = target:FindFirstChild(pName)
            if p then
                local ray = workspace:Raycast(Camera.CFrame.Position, (p.Position - Camera.CFrame.Position).Unit * 1000)
                if ray and ray.Instance:IsDescendantOf(target) then targetPart = p break end
            end
        end
    end
    pos = targetPart.Position

    local floorRay = workspace:Raycast(pos + Vector3.new(0, 5, 0), Vector3.new(0, -20, 0))
    local isUnderground = not floorRay or pos.Y < (floorRay.Position.Y - 1)
    
    if isUnderground and CFG.RESOLVER_ENABLED then
        if CFG.RESOLVER_METHOD == "Predictive" then
            local pred = pos + (vel * CFG.PREDICTION)
            return Vector3.new(pred.X, floorRay and floorRay.Position.Y or pos.Y + CFG.RESOLVER_OFFSET, pred.Z)
        elseif CFG.RESOLVER_METHOD == "Adaptive" then
            local delta = vel - history.lastVel
            history.adaptiveOffset = history.adaptiveOffset:Lerp(delta * CFG.RESOLVER_ADAPTIVE_SENS, 0.1)
            history.lastVel = vel
            local groundY = floorRay and floorRay.Position.Y or pos.Y + 2
            return Vector3.new(pos.X + (vel.X * CFG.PREDICTION), groundY, pos.Z + (vel.Z * CFG.PREDICTION)) + history.adaptiveOffset
        end
    end

    if CFG.RESOLVER_METHOD == "Predictive" then return pos + (vel * CFG.PREDICTION) + (smoothAccel * CFG.ACCEL_WEIGHT)
    elseif CFG.RESOLVER_METHOD == "Raycast" then
        local ray = workspace:Raycast(pos + Vector3.new(0, 10, 0), Vector3.new(0, -50, 0))
        return ray and ray.Position or pos
    elseif CFG.RESOLVER_METHOD == "Velocity" then return pos + (vel.Unit * CFG.RESOLVER_OFFSET)
    elseif CFG.RESOLVER_METHOD == "Adaptive" then
        local delta = vel - history.lastVel
        history.adaptiveOffset = history.adaptiveOffset:Lerp(delta * CFG.RESOLVER_ADAPTIVE_SENS, 0.1)
        history.lastVel = vel
        return pos + (vel * CFG.PREDICTION) + history.adaptiveOffset
    elseif CFG.RESOLVER_METHOD == "Interpolate" then
        if #history.history > 2 then
            local p1, p2 = history.history[1].pos, history.history[2].pos
            return p1 + (p1 - p2) * CFG.PREDICTION
        end
    elseif CFG.RESOLVER_METHOD == "Dynamic Y" then
        local yOff = math.sin(tick() * 2) * CFG.RESOLVER_OFFSET
        return pos + (vel * CFG.PREDICTION) + Vector3.new(0, yOff, 0)
    elseif CFG.RESOLVER_METHOD == "Bypass Check" then
        local ray = workspace:Raycast(Camera.CFrame.Position, (pos - Camera.CFrame.Position).Unit * 1000)
        if ray then return ray.Position end
        return pos + (vel * CFG.PREDICTION)
    elseif CFG.RESOLVER_METHOD == "Desync Inverse" then
        return pos + (vel * CFG.PREDICTION) - (smoothAccel * CFG.ACCEL_WEIGHT * 2)
    elseif CFG.RESOLVER_METHOD == "Tick History" then
        if #history.history >= 3 then
            local avgVel = (history.history[1].vel + history.history[2].vel + history.history[3].vel) / 3
            return pos + (avgVel * CFG.PREDICTION)
        end
    elseif CFG.RESOLVER_METHOD == "Multi Point" then
        local points = {target:FindFirstChild("Head"), target:FindFirstChild("HumanoidRootPart"), target:FindFirstChild("LowerTorso")}
        local bestPoint = nil
        local bestDist = math.huge
        for _, p in ipairs(points) do
            if p then
                local ray = workspace:Raycast(Camera.CFrame.Position, (p.Position - Camera.CFrame.Position).Unit * 1000)
                if not ray then
                    local dist = (p.Position - Camera.CFrame.Position).Magnitude
                    if dist < bestDist then
                        bestDist = dist
                        bestPoint = p
                    end
                end
            end
        end
        if bestPoint then return bestPoint.Position + (vel * CFG.PREDICTION) end
    elseif CFG.RESOLVER_METHOD == "Hit Scan" then
        local hits = {}
        for _, pName in ipairs({"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}) do
            local part = target:FindFirstChild(pName)
            if part then
                local ray = workspace:Raycast(Camera.CFrame.Position, (part.Position - Camera.CFrame.Position).Unit * 1000)
                if not ray then table.insert(hits, part.Position) end
            end
        end
        if #hits > 0 then
            local avgPos = Vector3.new(0, 0, 0)
            for _, hit in ipairs(hits) do avgPos = avgPos + hit end
            return (avgPos / #hits) + (vel * CFG.PREDICTION)
        end
    end
    return pos + (vel * CFG.PREDICTION)
end

local function setCamera(dt)
    if not OrbitEnabled then return end
    
    local camPos = Camera.CFrame.Position
    local camLook = Camera.CFrame.LookVector
    
    if reacquireTimer > 0 then
        reacquireTimer = reacquireTimer - dt
        if reacquireTimer <= 0 then
            currentTarget = nil
            currentTargetScore = -math.huge
        end
    end
    
    if not currentTarget or not currentTarget.Character or not currentTarget.Character:FindFirstChild("HumanoidRootPart") then
        local newTarget, newScore = findBestTarget()
        if newTarget and newScore > currentTargetScore then
            currentTarget = newTarget
            currentTargetScore = newScore
            targetLocked = true
            reacquireTimer = 0.5
        end
    end
    
    if not currentTarget then return end
    
    local resolvedPos = resolveTarget(currentTarget, dt)
    if not resolvedPos then return end
    
    local currentVelocity = (resolvedPos - (smoothedPredicted or resolvedPos)) / dt
    smoothAccel = smoothAccel:Lerp((currentVelocity - lastVelocity) / dt, CFG.ACCEL_SMOOTH)
    lastVelocity = currentVelocity
    smoothedPredicted = resolvedPos + currentVelocity * CFG.PREDICTION
    
    local targetCFrame = CFrame.new(camPos, smoothedPredicted)
    local newCFrame = Camera.CFrame:Lerp(targetCFrame, CFG.LOCK_SMOOTH)
    Camera.CFrame = newCFrame
end

-- ===================================================================
-- ORBIT MOVEMENT SYSTEM
-- ===================================================================

local orbitOffset = Vector3.new()
local function computeOrbitOffset()
    if CFG.ORBIT_MODE == "Default" then
        local radiusX = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * (0.5 + 0.5 * math.sin(elapsed * CFG.VERTICAL_WAVE_SPEED))
        local radiusZ = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * (0.5 + 0.5 * math.cos(elapsed * CFG.VERTICAL_WAVE_SPEED))
        orbitOffset = Vector3.new(math.cos(orbitAngle) * radiusX, CFG.HEIGHT_OFFSET, math.sin(orbitAngle) * radiusZ)
    elseif CFG.ORBIT_MODE == "Ellipse" then
        local radiusX = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * 0.8
        local radiusZ = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * 0.3
        orbitOffset = Vector3.new(math.sin(orbitAngle * 3) * radiusX, CFG.HEIGHT_OFFSET, math.sin(orbitAngle * 2) * radiusZ)
    elseif CFG.ORBIT_MODE == "Helix" then
        local radius = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * 0.5
        local height = CFG.HEIGHT_OFFSET + math.sin(orbitAngle * 2) * 50000
        orbitOffset = Vector3.new(math.cos(orbitAngle) * radius, height, math.sin(orbitAngle) * radius)
    elseif CFG.ORBIT_MODE == "Figure 8" then
        local radius = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * 0.5
        orbitOffset = Vector3.new(math.sin(orbitAngle) * radius, CFG.HEIGHT_OFFSET, math.sin(orbitAngle * 2) * radius)
    elseif CFG.ORBIT_MODE == "Pulse" then
        local pulseRadius = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * (0.5 + 0.5 * math.sin(elapsed * 5))
        orbitOffset = Vector3.new(math.cos(orbitAngle) * pulseRadius, CFG.HEIGHT_OFFSET, math.sin(orbitAngle) * pulseRadius)
    elseif CFG.ORBIT_MODE == "Lissajous 3D" then
        local t = orbitAngle
        local radius = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * 0.6
        orbitOffset = Vector3.new(
            math.sin(t * 3) * radius,
            CFG.HEIGHT_OFFSET + math.sin(t * 2) * 30000,
            math.cos(t * 4) * radius
        )
    elseif CFG.ORBIT_MODE == "Tornado" then
        local radius = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * (0.3 + 0.7 * math.abs(math.sin(elapsed * 2)))
        local height = CFG.HEIGHT_OFFSET + math.sin(elapsed * 10) * 100000
        orbitOffset = Vector3.new(math.cos(orbitAngle * 3) * radius, height, math.sin(orbitAngle * 3) * radius)
    elseif CFG.ORBIT_MODE == "Butterfly" then
        local t = orbitAngle
        local r = (math.exp(math.sin(t)) - 2*math.cos(4*t) + math.sin((2*t-math.pi)/24)^5) * (CFG.MIN_RADIUS / 1000000)
        orbitOffset = Vector3.new(math.sin(t) * r, CFG.HEIGHT_OFFSET + math.cos(t) * r * 0.3, math.sin(t*0.5) * r)
    elseif CFG.ORBIT_MODE == "Double Helix" then
        local radius = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * 0.4
        local offset = (tick() % 1 < 0.5) and 1 or -1
        orbitOffset = Vector3.new(math.cos(orbitAngle * 2) * radius * offset, CFG.HEIGHT_OFFSET + math.sin(orbitAngle) * 50000, math.sin(orbitAngle * 2) * radius * offset)
    elseif CFG.ORBIT_MODE == "Chaotic Sphere" then
        local radius = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * 0.5
        local t1, t2 = orbitAngle, orbitAngle * 1.3
        orbitOffset = Vector3.new(
            math.sin(t1) * math.cos(t2) * radius,
            CFG.HEIGHT_OFFSET + math.sin(t1) * math.sin(t2) * radius * 0.5,
            math.cos(t1) * radius
        )
    elseif CFG.ORBIT_MODE == "Quantum Leap" then
        local radius = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * 0.7
        if math.random() < 0.02 then
            orbitOffset = Vector3.new(
                math.random(-radius, radius),
                CFG.HEIGHT_OFFSET + math.random(-50000, 50000),
                math.random(-radius, radius)
            )
        else
            orbitOffset = Vector3.new(math.cos(orbitAngle) * radius, CFG.HEIGHT_OFFSET, math.sin(orbitAngle) * radius)
        end
    elseif CFG.ORBIT_MODE == "Wave Dance" then
        local radius = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * 0.6
        local waveHeight = math.sin(orbitAngle * 4) * 30000 + math.cos(elapsed * 3) * 20000
        orbitOffset = Vector3.new(math.cos(orbitAngle) * radius, CFG.HEIGHT_OFFSET + waveHeight, math.sin(orbitAngle) * radius)
    elseif CFG.ORBIT_MODE == "Infinity" then
        local t = orbitAngle * 0.5
        local radius = CFG.MIN_RADIUS + (CFG.MAX_RADIUS - CFG.MIN_RADIUS) * 0.8
        orbitOffset = Vector3.new(
            math.sin(t) / (1 + math.cos(t)^2) * radius,
            CFG.HEIGHT_OFFSET + math.sin(t * 2) * 40000,
            math.cos(t) / (1 + math.sin(t)^2) * radius
        )
    else
        orbitOffset = Vector3.new(math.cos(orbitAngle) * CFG.MIN_RADIUS, CFG.HEIGHT_OFFSET, math.sin(orbitAngle) * CFG.MIN_RADIUS)
    end
end

-- ===================================================================
-- MAIN ORBIT FUNCTION
-- ===================================================================

local function toggleOrbit(enable)
    if enable then
        if not OrbitConnection then
            spoofBaseX, spoofBaseZ = HRP and HRP.Position.X or 0, HRP and HRP.Position.Z or 0
            OrbitConnection = RunService.Heartbeat:Connect(function(dt)
                getCharRefs()
                if not HRP then return end
                elapsed = elapsed + dt
                orbitAngle = orbitAngle + CFG.ORBIT_SPEED * dt
                computeOrbitOffset()
                local targetPos = HRP.Position + orbitOffset
                HRP.CFrame = CFrame.new(targetPos, Camera.CFrame.Position)
            end)
        end
    else
        if OrbitConnection then
            OrbitConnection:Disconnect()
            OrbitConnection = nil
        end
    end
end

-- ===================================================================
-- UI SYSTEM - LINORIALIB (ORIGINAL)
-- ===================================================================

task.defer(function()
    if not LibrariesLoaded then
        local maxWait = 10
        local waited = 0
        while not LibrariesLoaded and waited < maxWait do
            task.wait(0.1)
            waited = waited + 0.1
        end
        if not LibrariesLoaded then
            LocalPlayer:Kick("Failed to load libraries - Please re-execute script")
            return
        end
    end
    
    local Window = Library:CreateWindow({
        Title = "Apex Void - Advanced Combat System",
        Center = true,
        AutoShow = true,
        Size = UDim2.new(0, IsMobile and 400 or 550, 0, IsMobile and 500 or 650),
        Theme = "Dark",
        Acrylic = false,
        Transparency = 0.95
    })
    
    local Tabs = {
        Main = Window:AddTab("Main"),
        Combat = Window:AddTab("Combat"),
        Performance = Window:AddTab("Performance"),
        Visuals = Window:AddTab("Visuals"),
        Settings = Window:AddTab("Settings"),
        ["UI Settings"] = Window:AddTab("UI Settings")
    }
    
    -- MAIN TAB
    local MainGroup = Tabs.Main:AddLeftGroupbox("Main Controls")
    local MainGroup2 = Tabs.Main:AddRightGroupbox("System Status")
    
    MainGroup:AddToggle("Orbit Aura", {Text = "Enable Orbit Aura", Default = CFG.ORBIT_ENABLED}):OnChanged(function(State)
        CFG.ORBIT_ENABLED = State
        OrbitEnabled = State
        toggleOrbit(State)
    end)
    
    MainGroup:AddToggle("Void System", {Text = "Enable Void System", Default = CFG.VOID_ENABLED}):OnChanged(function(State)
        CFG.VOID_ENABLED = State
        VoidEnabled = State
    end)
    
    MainGroup:AddSlider("Orbit Speed", {Text = "Orbit Speed", Min = 1, Max = 20, Default = CFG.ORBIT_SPEED, Rounding = 1, Suffix = " RPM"}):OnChanged(function(Value)
        CFG.ORBIT_SPEED = Value
    end)
    
    MainGroup:AddSlider("Height Offset", {Text = "Height Offset", Min = 1000, Max = 200000, Default = CFG.HEIGHT_OFFSET, Rounding = 1000, Suffix = " studs"}):OnChanged(function(Value)
        CFG.HEIGHT_OFFSET = Value
    end)
    
    MainGroup2:AddLabel("Status: " .. (LibrariesLoaded and "Ready" or "Loading..."))
    MainGroup2:AddLabel("Performance: Optimized")
    MainGroup2:AddLabel("Mobile: " .. (IsMobile and "Enabled" or "Desktop"))
    MainGroup2:AddLabel("UI: LinoriaLib")
    
    -- COMBAT TAB
    local CombatGroup = Tabs.Combat:AddLeftGroupbox("Targeting")
    local CombatGroup2 = Tabs.Combat:AddRightGroupbox("Combat Settings")
    
    CombatGroup:AddSlider("FOV", {Text = "Lock FOV", Min = 10, Max = 360, Default = CFG.LOCK_FOV, Rounding = 1, Suffix = "°"}):OnChanged(function(Value)
        CFG.LOCK_FOV = Value
    end)
    
    CombatGroup:AddSlider("Smoothness", {Text = "Lock Smoothness", Min = 0.1, Max = 1, Default = CFG.LOCK_SMOOTH, Rounding = 0.01}):OnChanged(function(Value)
        CFG.LOCK_SMOOTH = Value
    end)
    
    CombatGroup:AddSlider("Prediction", {Text = "Prediction", Min = 0, Max = 1, Default = CFG.PREDICTION, Rounding = 0.01, Suffix = "s"}):OnChanged(function(Value)
        CFG.PREDICTION = Value
    end)
    
    CombatGroup2:AddToggle("Auto Lock", {Text = "Auto Lock Targets", Default = CFG.AUTO_LOCK}):OnChanged(function(State)
        CFG.AUTO_LOCK = State
    end)
    
    CombatGroup2:AddToggle("Resolver", {Text = "Enable Resolver", Default = CFG.RESOLVER_ENABLED}):OnChanged(function(State)
        CFG.RESOLVER_ENABLED = State
    end)
    
    CombatGroup2:AddDropdown("Resolver Method", {Text = "Resolver Method", Values = {"Predictive", "Adaptive", "Raycast", "Velocity", "Interpolate", "Dynamic Y", "Bypass Check", "Desync Inverse", "Tick History", "Multi Point", "Hit Scan"}, Default = CFG.RESOLVER_METHOD}):OnChanged(function(Value)
        CFG.RESOLVER_METHOD = Value
    end)
    
    -- PERFORMANCE TAB
    local PerfGroup = Tabs.Performance:AddLeftGroupbox("Performance Control")
    local PerfGroup2 = Tabs.Performance:AddRightGroupbox("System Optimization")
    
    PerfGroup:AddDropdown("Performance Mode", {Text = "Performance Mode", Values = {"Power Saver", "Balanced", "Performance", "Extreme"}, Default = CFG.PERFORMANCE_MODE}):OnChanged(function(Value)
        CFG.PERFORMANCE_MODE = Value
        applyPerformanceMode(Value)
    end)
    
    PerfGroup:AddToggle("Auto Adjust Performance", {Text = "Auto Adjust Performance", Default = CFG.AUTO_ADJUST_PERFORMANCE}):OnChanged(function(State)
        CFG.AUTO_ADJUST_PERFORMANCE = State
    end)
    
    PerfGroup:AddToggle("FPS Limiter", {Text = "FPS Limiter", Default = CFG.FPS_LIMITER_ENABLED}):OnChanged(function(State)
        CFG.FPS_LIMITER_ENABLED = State
    end)
    
    PerfGroup:AddSlider("Target FPS", {Text = "Target FPS", Min = 30, Max = 144, Default = CFG.FPS_TARGET, Rounding = 1, Suffix = " FPS"}):OnChanged(function(Value)
        CFG.FPS_TARGET = Value
    end)
    
    PerfGroup2:AddToggle("Memory Cleaner", {Text = "Memory Cleaner", Default = CFG.MEMORY_CLEANER_ENABLED}):OnChanged(function(State)
        CFG.MEMORY_CLEANER_ENABLED = State
    end)
    
    PerfGroup2:AddSlider("Clean Interval", {Text = "Clean Interval", Min = 10, Max = 120, Default = CFG.MEMORY_CLEAN_INTERVAL, Rounding = 5, Suffix = "s"}):OnChanged(function(Value)
        CFG.MEMORY_CLEAN_INTERVAL = Value
    end)
    
    PerfGroup2:AddToggle("Network Optimization", {Text = "Network Optimization", Default = CFG.NETWORK_OPTIMIZATION}):OnChanged(function(State)
        CFG.NETWORK_OPTIMIZATION = State
        if State then
            optimizeNetwork()
        end
    end)
    
    PerfGroup2:AddToggle("Render Optimization", {Text = "Render Optimization", Default = CFG.RENDER_OPTIMIZATION}):OnChanged(function(State)
        CFG.RENDER_OPTIMIZATION = State
        if State then
            optimizeRendering()
        end
    end)
    
    -- VISUALS TAB
    local VisualsGroup = Tabs.Visuals:AddLeftGroupbox("Visual Effects")
    local VisualsGroup2 = Tabs.Visuals:AddRightGroupbox("Environment")
    
    VisualsGroup:AddToggle("Hit Notifier", {Text = "Hit Notifier", Default = CFG.HIT_NOTIFIER_ENABLED}):OnChanged(function(State)
        CFG.HIT_NOTIFIER_ENABLED = State
    end)
    
    VisualsGroup:AddToggle("Hit Notifier Sound", {Text = "Hit Notifier Sound", Default = CFG.HIT_NOTIFIER_SOUND}):OnChanged(function(State)
        CFG.HIT_NOTIFIER_SOUND = State
    end)
    
    VisualsGroup:AddColorPicker("Hit Notifier Color", {Default = CFG.HIT_NOTIFIER_COLOR, Title = "Hit Notifier Color"}):OnChanged(function(Color)
        CFG.HIT_NOTIFIER_COLOR = Color
    end)
    
    VisualsGroup:AddToggle("Tracers", {Text = "Bullet Tracers", Default = CFG.TRACERS_ENABLED}):OnChanged(function(State)
        CFG.TRACERS_ENABLED = State
    end)
    
    VisualsGroup:AddColorPicker("Tracer Color", {Default = CFG.TRACERS_COLOR, Title = "Tracer Color"}):OnChanged(function(Color)
        CFG.TRACERS_COLOR = Color
    end)
    
    VisualsGroup2:AddDropdown("Skybox", {Text = "Skybox", Values = skyNames, Default = CFG.SKY_NAME}):OnChanged(function(Value)
        CFG.SKY_NAME = Value
        -- Apply skybox
        local sky = Instance.new("Sky")
        sky.Parent = Lighting
        for prop, val in pairs(skyPresets[Value] or {}) do
            sky[prop] = val
        end
    end)
    
    VisualsGroup2:AddToggle("Vibrant Map", {Text = "Vibrant Map", Default = CFG.VIBRANT_MAP}):OnChanged(function(State)
        CFG.VIBRANT_MAP = State
    end)
    
    -- SETTINGS TAB
    local SettingsGroup = Tabs.Settings:AddLeftGroupbox("Void Settings")
    local SettingsGroup2 = Tabs.Settings:AddRightGroupbox("Performance")
    
    SettingsGroup:AddDropdown("Void Method", {Text = "Void Method", Values = {"Stable", "Drift", "Chaotic", "Circle", "Spiral", "Lissajous", "Perlin Noise", "Flicker Void", "Gravity Well", "Helix", "Figure 8", "Tornado", "Butterfly", "Double Helix", "Chaotic Sphere", "Quantum Tunneling", "Fractal Desync", "Extreme Desync", "Quantum Oscillation", "Frame Skip"}, Default = CFG.VOID_METHOD}):OnChanged(function(Value)
        CFG.VOID_METHOD = Value
    end)
    
    SettingsGroup:AddDropdown("Bypass Mode", {Text = "Void Bypass", Values = {"None", "Velocity", "CFrame only", "Hybrid", "Physics Bypass"}, Default = CFG.VOID_BYPASS_MODE}):OnChanged(function(Value)
        CFG.VOID_BYPASS_MODE = Value
    end)
    
    SettingsGroup:AddToggle("Void Ghosting", {Text = "Void Ghosting", Default = CFG.VOID_GHOSTING_ENABLED}):OnChanged(function(State)
        CFG.VOID_GHOSTING_ENABLED = State
    end)
    
    SettingsGroup:AddSlider("Ghosting Intensity", {Text = "Ghosting Intensity", Min = 0, Max = 1, Default = CFG.VOID_GHOSTING_INTENSITY, Rounding = 0.1}):OnChanged(function(Value)
        CFG.VOID_GHOSTING_INTENSITY = Value
    end)
    
    SettingsGroup2:AddToggle("Void Evasion", {Text = "Void Evasion", Default = CFG.VOID_EVADE_ENABLED}):OnChanged(function(State)
        CFG.VOID_EVADE_ENABLED = State
    end)
    
    SettingsGroup2:AddToggle("Desync", {Text = "Desync System", Default = CFG.DESYNC_ENABLED}):OnChanged(function(State)
        CFG.DESYNC_ENABLED = State
    end)
    
    SettingsGroup2:AddSlider("Desync Tick Rate", {Text = "Desync Tick Rate", Min = 0.05, Max = 0.5, Default = CFG.DESYNC_TICK_RATE, Rounding = 0.01, Suffix = "s"}):OnChanged(function(Value)
        CFG.DESYNC_TICK_RATE = Value
    end)
    
    SettingsGroup2:AddToggle("Physics Optimization", {Text = "Physics Optimization", Default = CFG.PHYSICS_S2_SENDER}):OnChanged(function(State)
        CFG.PHYSICS_S2_SENDER = State
        setPhysicsFFlags()
    end)
    
    -- UI SETTINGS TAB
    local MenuGroup = Tabs['UI Settings']:AddLeftGroupbox('Menu')
    local UISettings = Tabs['UI Settings']:AddRightGroupbox('Settings')
    
    MenuGroup:AddButton('Unload', function() Library:Unload() end)
    MenuGroup:AddLabel('Menu Keybind'):AddKeyPicker('MenuKeybind', { Default = 'F', NoUI = true, Text = 'Open / Close Menu' })  
    Library.ToggleKeybind = Options.MenuKeybind  
    
    UISettings:AddToggle('Watermark', { Text = 'Show Watermark', Default = false })
    UISettings:AddToggle('KeybindList', { Text = 'Show Keybind List', Default = false })
    
    -- Initialize systems (Auto CFG Load Enabled) - Optimized loading with fallback
    task.spawn(function()
        local themeManagerLoaded = false
        local saveManagerLoaded = false
        
        pcall(function()
            -- Delay theme manager loading to prevent freezing
            task.wait(0.2)
            
            -- Try to load ThemeManager with timeout protection
            task.spawn(function()
                pcall(function()
                    ThemeManager:SetLibrary(Library)  
                    task.wait(0.1)
                    ThemeManager:SetFolder('ApexVoid')  
                    themeManagerLoaded = true
                end)
            end)
            
            task.wait(0.3) -- Wait for ThemeManager
            
            -- Try to load SaveManager with timeout protection
            task.spawn(function()
                pcall(function()
                    SaveManager:SetLibrary(Library)  
                    task.wait(0.1)
                    SaveManager:IgnoreThemeSettings()  
                    SaveManager:SetIgnoreIndexes({'MenuKeybind'})  
                    SaveManager:SetFolder('ApexVoid')  
                    saveManagerLoaded = true
                end)
            end)
            
            task.wait(0.3) -- Wait for SaveManager
            
            -- Only build config if both managers loaded
            if saveManagerLoaded then
                pcall(function()
                    SaveManager:BuildConfigSection(Tabs['UI Settings'])  
                end)
            end
            
            task.wait(0.1)
            
            -- Only apply theme if theme manager loaded
            if themeManagerLoaded then
                pcall(function()
                    ThemeManager:ApplyToTab(Tabs['UI Settings'])  
                end)
            end
            
            task.wait(0.1)
            
            -- Only load config if save manager loaded
            if saveManagerLoaded then
                pcall(function()
                    SaveManager:LoadAutoloadConfig() 
                end)
            end
            
            -- Restore void and orbit states after config loads
            task.wait(0.2)
            
            if CFG.VOID_ENABLED then
                VoidEnabled = true
                Library:Notify('Void System Restored', 2)
            end
            
            if CFG.ORBIT_ENABLED then
                OrbitEnabled = true
                toggleOrbit(true)
                Library:Notify('Orbit System Restored', 2)
            end
        end)
        
        -- Fallback notification if something fails
        task.wait(1)
        if not themeManagerLoaded or not saveManagerLoaded then
            Library:Notify('Script Loaded - Theme/Save Manager Disabled for Performance', 3)
        else
            Library:Notify('Script Loaded - Performance Mode Active', 3)
        end
    end) -- End task.spawn
    
    -- Initialize performance system
    initializePerformanceSystem()
    
    -- Initialize physics
    setPhysicsFFlags()
    
    -- Main loop
    RunService.Heartbeat:Connect(function(dt)
        getCharRefs()
        if not HRP then return end
        
        if VoidEnabled then
            lockToVoid(dt)
        end
        
        if OrbitEnabled then
            setCamera(dt)
        end
    end)
    
    Library:Notify("Apex Void loaded successfully!", 3)
end)

-- Mobile notifications
task.delay(0.5, function()
    if IsMobile then
        print("Apex Void Mobile Loaded!")
        print("Mobile Mode: Enhanced touch controls active")
        print("Pre-Configured & Ready!")
    else
        print("Apex Void Desktop Loaded!")
        print("Pre-Configured & Ready!")
    end
end)
