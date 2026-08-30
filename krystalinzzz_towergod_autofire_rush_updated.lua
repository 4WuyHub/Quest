--//====================================================
--// SERVER QUEST + AUTO TOWER + BATTLE TEST + AUTO FARM
--//====================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

--//====================================================
--// RAYFIELD
--//====================================================

local Rayfield = loadstring(
    game:HttpGet("https://sirius.menu/rayfield")
)()

local Window = Rayfield:CreateWindow({
    Name = "Server Quest",
    LoadingTitle = "Server Quest",
    LoadingSubtitle = "Automation + Battle Test",

    ConfigurationSaving = {
        Enabled = false
    },

    Discord = {
        Enabled = false
    },

    KeySystem = false
})

--//====================================================
--// REMOTES
--//====================================================

local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local Event = Remotes:WaitForChild("Clicked")
local ForestRemote = Remotes:WaitForChild("Forest")
local NotifyRemote = Remotes:WaitForChild("Notify")
local Battle = Remotes:WaitForChild("Battle")

--//====================================================
--// TABS
--//====================================================

local QuestTab = Window:CreateTab(
    "Server Quest",
    4483362458
)

local TowerTab = Window:CreateTab(
    "Auto Tower",
    4483362458
)

local FarmTab = Window:CreateTab(
    "Auto Farm",
    4483362458
)

--//====================================================
--// SERVER QUEST
--//====================================================

local AutoFire = false
local FireDelay = 1

QuestTab:CreateToggle({
    Name = "Auto Fire",
    CurrentValue = false,
    Flag = "AutoFire",

    Callback = function(Value)
        AutoFire = Value
    end
})

QuestTab:CreateSlider({
    Name = "Fire Delay",
    Range = {0.1, 10},
    Increment = 0.1,
    Suffix = " seconds",
    CurrentValue = 1,
    Flag = "FireDelay",

    Callback = function(Value)
        FireDelay = Value
    end
})

QuestTab:CreateParagraph({
    Title = "Server Quest Action",
    Content = "ServerQuest → GetQuest → Sect"
})

task.spawn(function()
    while true do
        if AutoFire then
            pcall(function()
                Event:FireServer(
                    "ServerQuest",
                    false,
                    "GetQuest",
                    "Sect"
                )
            end)

            task.wait(FireDelay)
        else
            task.wait(0.1)
        end
    end
end)

--//====================================================
--// AUTO TOWER / BATTLE
--//====================================================

local AutoTower = false
local TowerDelay = 1

local AutoAttack = false
local AutoFlee = false

local AttackInterval = 0.1

local FleeBeast = 51
local CurrentBeast = 1

local FleeTriggered = false
local FleeTargetText = "51"

local CurrentBeastLabel
local FleeTargetLabel

--//====================================================
--// FIRE TOWER
--//====================================================

local function FireTower()

    local success = pcall(function()

        Event:FireServer(
            "ServerQuest",
            false,
            "Tower"
        )

    end)

    return success

end

--//====================================================
--// ATTACK
--//====================================================

local function Attack()

    pcall(function()

        Event:FireServer(
            "ServerQuest",
            false,
            "Move",
            "1"
        )

    end)

end

--//====================================================
--// FLEE
--//====================================================

local function Flee()

    pcall(function()

        Event:FireServer(
            "ServerQuest",
            false,
            "flee"
        )

    end)

end

--//====================================================
--// CHECK FLEE TARGET
--//====================================================

local function CheckFleeTarget()

    if not AutoFlee then
        return
    end

    if FleeTriggered then
        return
    end

    if CurrentBeast ~= FleeBeast then
        return
    end

    FleeTriggered = true

    -- Auto Flee is the only automatic
    -- condition that disables Auto Attack.
    AutoAttack = false

    Rayfield:Notify({

        Title = "🏃 Auto Flee",

        Content =
            "TOWER BEAST "
            .. tostring(CurrentBeast)
            .. " reached!",

        Duration = 2

    })

    Flee()

end

--//====================================================
--// SET CURRENT BEAST
--//====================================================

local function SetCurrentBeast(Number)

    if not Number then
        return
    end

    Number = math.max(
        1,
        math.floor(Number)
    )

    CurrentBeast = Number

    if CurrentBeastLabel then

        CurrentBeastLabel:Set(
            "Current Beast: "
            .. tostring(CurrentBeast)
        )

    end

    print(
        "[Battle Test] Current Beast:",
        CurrentBeast
    )

    CheckFleeTarget()

end

--//====================================================
--// AUTO TOWER UI
--//====================================================

TowerTab:CreateToggle({

    Name = "Auto Tower",

    CurrentValue = false,

    Flag = "AutoTower",

    Callback = function(Value)

        AutoTower = Value

        if Value then

            -- Fire immediately.
            FireTower()

            -- Start attack immediately.
            AutoAttack = true

            Rayfield:Notify({

                Title = "Auto Tower",

                Content =
                    "Tower fired — Auto Attack started.",

                Duration = 2

            })

        end

    end

})

TowerTab:CreateSlider({

    Name = "Tower Fire Delay",

    Range = {0.1, 30},

    Increment = 0.1,

    Suffix = " seconds",

    CurrentValue = 1,

    Flag = "TowerDelay",

    Callback = function(Value)

        TowerDelay = Value

    end

})

TowerTab:CreateButton({

    Name = "🏯 Fire Tower",

    Callback = function()

        FireTower()

        -- Manual Tower fire also starts attack.
        AutoAttack = true

        Rayfield:Notify({

            Title = "Tower",

            Content =
                "Tower fired — Auto Attack started.",

            Duration = 2

        })

    end

})

TowerTab:CreateParagraph({

    Title = "🏯 Tower Action",

    Content =
        "ServerQuest → Tower\n\n" ..
        "Every Tower fire starts Auto Attack immediately.\n\n" ..
        "Beast defeat does NOT stop Auto Attack."

})

--//====================================================
--// AUTO TOWER LOOP
--//====================================================

task.spawn(function()

    while true do

        if AutoTower then

            FireTower()

            -- Keep Auto Attack running.
            AutoAttack = true

            task.wait(TowerDelay)

        else

            task.wait(0.1)

        end

    end

end)

--//====================================================
--// BATTLE TEST UI
--//====================================================

TowerTab:CreateDivider()

TowerTab:CreateParagraph({

    Title = "⚔️ Battle Test",

    Content =
        "Auto Attack starts when Tower fires.\n\n" ..
        "Beast defeats do NOT stop Auto Attack.\n\n" ..
        "Turn off Auto Attack manually to stop it."

})

TowerTab:CreateButton({

    Name = "⚔️ Divine Slash",

    Callback = function()

        Attack()

    end

})

TowerTab:CreateToggle({

    Name = "🔁 Auto Attack (10/sec)",

    CurrentValue = false,

    Flag = "BattleAutoAttack",

    Callback = function(Value)

        AutoAttack = Value

    end

})

--//====================================================
--// AUTO ATTACK LOOP
--//====================================================

task.spawn(function()

    while true do

        if AutoAttack then

            -- Do NOT stop after a beast is defeated.
            -- Do NOT wait for another Tower fire.

            Attack()

            task.wait(AttackInterval)

        else

            task.wait(0.05)

        end

    end

end)

--//====================================================
--// FLEE TARGET INPUT
--//====================================================

TowerTab:CreateInput({

    Name = "🎯 Flee At Beast #",

    PlaceholderText = "Example: 51",

    CurrentValue = tostring(FleeBeast),

    RemoveTextAfterFocusLost = false,

    Callback = function(Value)

        local Number = tonumber(
            tostring(Value):match("%d+")
        )

        if not Number then
            return
        end

        Number = math.max(
            1,
            math.floor(Number)
        )

        FleeBeast = Number
        FleeTargetText = tostring(Number)

        FleeTriggered = false

        if FleeTargetLabel then

            FleeTargetLabel:Set(
                "Flee Target: Beast "
                .. tostring(FleeBeast)
            )

        end

        Rayfield:Notify({

            Title = "Flee Target",

            Content =
                "Target set to TOWER BEAST "
                .. tostring(FleeBeast),

            Duration = 2

        })

        task.defer(function()

            CheckFleeTarget()

        end)

    end

})

--//====================================================
--// FLEE NOW
--//====================================================

TowerTab:CreateButton({

    Name = "🏃 Flee Now",

    Callback = function()

        Flee()

    end

})

--//====================================================
--// AUTO FLEE
--//====================================================

TowerTab:CreateToggle({

    Name = "🏃 Auto Flee",

    CurrentValue = false,

    Flag = "BattleAutoFlee",

    Callback = function(Value)

        AutoFlee = Value

        FleeTriggered = false

        if Value then

            CheckFleeTarget()

        end

    end

})

--//====================================================
--// BATTLE EVENTS
--//====================================================

Battle.OnClientEvent:Connect(
    function(EventName, Data)

        --================================================
        -- BEAST DEFEATED
        --================================================

        if EventName == "Message"
            and type(Data) == "string" then

            local DefeatedNumber =
                tonumber(
                    Data:match(
                        "^TOWER BEAST (%d+) has been defeated"
                    )
                )

            if DefeatedNumber then

                print(
                    "[Battle Test] TOWER BEAST "
                    .. tostring(DefeatedNumber)
                    .. " defeated"
                )

                -- Reset flee state for next beast.
                FleeTriggered = false

                -- IMPORTANT:
                -- AutoAttack is NOT changed here.
                --
                -- It keeps attacking automatically.

                SetCurrentBeast(
                    DefeatedNumber + 1
                )

            end

            return

        end

        --================================================
        -- FIGHTER SWAPPED
        --================================================

        if EventName == "FighterSwapped"
            and type(Data) == "table" then

            local BeastName =
                Data.NewFighter

            if BeastName then

                local Number =
                    tonumber(
                        tostring(BeastName):match(
                            "^TOWER BEAST (%d+)$"
                        )
                    )

                if Number then

                    FleeTriggered = false

                    SetCurrentBeast(
                        Number
                    )

                end

            end

            return

        end

        --================================================
        -- TURN START
        --================================================

        if EventName == "TurnStart"
            and type(Data) == "table" then

            if type(Data.Names) == "table" then

                local BeastName =
                    Data.Names[2]

                if BeastName then

                    local Number =
                        tonumber(
                            tostring(BeastName):match(
                                "^TOWER BEAST (%d+)$"
                            )
                        )

                    if Number then

                        FleeTriggered = false

                        SetCurrentBeast(
                            Number
                        )

                    end

                end

            end

            return

        end

        --================================================
        -- ATTACK ANIMATION
        --================================================

        if EventName == "AttackAnim"
            and type(Data) == "table" then

            print(
                "[Battle Test] Attack:",
                tostring(Data.Attacker),
                tostring(Data.Move),
                tostring(Data.Damage)
            )

            return

        end

    end
)

--//====================================================
--// BATTLE STATUS
--//====================================================

TowerTab:CreateDivider()

CurrentBeastLabel =
    TowerTab:CreateLabel(
        "Current Beast: "
        .. tostring(CurrentBeast)
    )

FleeTargetLabel =
    TowerTab:CreateLabel(
        "Flee Target: Beast "
        .. tostring(FleeBeast)
    )

TowerTab:CreateLabel(
    "Attack Rate: 10/sec"
)

--//====================================================
--// AUTO FARM
--//====================================================

local AutoFarm = false
local AutoForest = false

local IsProcessing = false

local TeleportDelay = 1
local HeightOffset = 3

local RescanInterval = 2

local PromptSpamDuration = 1
local PromptSpamRate = 0.2

local ForestActive = false
local ForestCreating = false
local ForestDestroying = false

local ForestCooldown = false
local ForestCooldownUntil = 0

local WatchdogEnabled = true
local WatchdogTimeout = 3

local LastSuccessfulTeleport =
    os.clock()

local HasAttemptedFarm = false

local CurrentModels = {}

--//====================================================
--// CHARACTER
--//====================================================

local Character =
    LocalPlayer.Character
    or LocalPlayer.CharacterAdded:Wait()

LocalPlayer.CharacterAdded:Connect(
    function(character)

        Character = character

    end
)

local function getRoot()

    Character =
        LocalPlayer.Character

    if not Character then
        return nil
    end

    return Character:FindFirstChild(
        "HumanoidRootPart"
    )

end

--//====================================================
--// MAP
--//====================================================

local function getMap()

    return workspace:FindFirstChild(
        "krystalinzzz_Map"
    )

end

--//====================================================
--// PROMPT
--//====================================================

local function getPrompt(model)

    if not model
        or not model.Parent then

        return nil

    end

    return model:FindFirstChildWhichIsA(
        "ProximityPrompt",
        true
    )

end

--//====================================================
--// MODEL FROM PROMPT
--//====================================================

local function getModelFromPrompt(
    prompt,
    map
)

    local current =
        prompt.Parent

    while current
        and current ~= map do

        if current:IsA("Model") then

            return current

        end

        current =
            current.Parent

    end

    return nil

end

--//====================================================
--// TELEPORT PART
--//====================================================

local function getTeleportPart(
    model,
    prompt
)

    if prompt
        and prompt.Parent
        and prompt.Parent:IsA("BasePart") then

        return prompt.Parent

    end

    if model.PrimaryPart then

        return model.PrimaryPart

    end

    return model:FindFirstChildWhichIsA(
        "BasePart",
        true
    )

end

--//====================================================
--// SCAN
--//====================================================

local function scanWorkspace()

    local map =
        getMap()

    if not map then

        CurrentModels = {}

        return

    end

    local found = {}
    local added = {}

    for _, object in ipairs(
        map:GetDescendants()
    ) do

        if object:IsA(
            "ProximityPrompt"
        ) then

            local model =
                getModelFromPrompt(
                    object,
                    map
                )

            if model
                and not added[model] then

                added[model] = true

                table.insert(
                    found,
                    model
                )

            end

        end

    end

    table.sort(
        found,

        function(a, b)

            return a:GetFullName()
                < b:GetFullName()

        end
    )

    CurrentModels =
        found

end

--//====================================================
--// FOREST CREATE
--//====================================================

local function createForest()

    if not AutoForest then
        return
    end

    if ForestActive then
        return
    end

    if ForestCreating then
        return
    end

    if ForestDestroying then
        return
    end

    if ForestCooldown then

        if os.clock()
            < ForestCooldownUntil then

            return

        end

        ForestCooldown = false
        ForestCooldownUntil = 0

    end

    ForestCreating = true

    pcall(function()

        Event:FireServer(
            "Forest",
            false,
            "Create"
        )

    end)

end

--//====================================================
--// FOREST DESTROY
--//====================================================

local function destroyForest()

    if ForestDestroying then
        return
    end

    if not ForestActive then
        return
    end

    ForestDestroying = true

    pcall(function()

        Event:FireServer(
            "Forest",
            false,
            "Destroy"
        )

    end)

    ForestActive = false
    ForestCreating = false
    ForestDestroying = false

end

--//====================================================
--// FOREST READY
--//====================================================

ForestRemote.OnClientEvent:Connect(
    function(Status)

        if Status ~= "Ready" then
            return
        end

        ForestActive = true
        ForestCreating = false
        ForestDestroying = false
        ForestCooldown = false
        ForestCooldownUntil = 0

    end
)

--//====================================================
--// FOREST COOLDOWN
--//====================================================

NotifyRemote.OnClientEvent:Connect(
    function(Status, Message)

        if Status ~= "COOLDOWN" then
            return
        end

        if typeof(Message) ~= "string" then
            return
        end

        local seconds =
            tonumber(
                string.match(
                    Message,
                    "(%d+)"
                )
            )

        if not seconds then
            return
        end

        ForestCreating = false
        ForestCooldown = true

        ForestCooldownUntil =
            os.clock()
            + seconds
            + 0.5

        Rayfield:Notify({

            Title = "Forest Cooldown",

            Content =
                "Waiting "
                .. seconds
                .. " seconds.",

            Duration = 3

        })

    end
)

--//====================================================
--// TELEPORT
--//====================================================

local function markTeleportSuccess()

    LastSuccessfulTeleport =
        os.clock()

    HasAttemptedFarm = true

end

local function teleportTo(model)

    if not AutoFarm then
        return false
    end

    if not model
        or not model.Parent then

        return false

    end

    local prompt =
        getPrompt(model)

    local root =
        getRoot()

    local part =
        getTeleportPart(
            model,
            prompt
        )

    if not root
        or not part then

        return false

    end

    HasAttemptedFarm = true

    root.CFrame =
        part.CFrame
        + Vector3.new(
            0,
            HeightOffset,
            0
        )

    markTeleportSuccess()

    return true

end

--//====================================================
--// PROMPT SPAM
--//====================================================

local function spamPrompt(prompt)

    if not AutoFarm then
        return
    end

    if not prompt
        or not prompt.Parent
        or not prompt:IsDescendantOf(game)
        or not prompt.Enabled then

        return

    end

    local startTime =
        os.clock()

    while AutoFarm
        and prompt.Parent
        and prompt.Enabled
        and os.clock() - startTime
            < PromptSpamDuration do

        if typeof(
            fireproximityprompt
        ) == "function" then

            pcall(function()

                fireproximityprompt(
                    prompt
                )

            end)

        end

        task.wait(
            PromptSpamRate
        )

    end

end

--//====================================================
--// PROCESS TARGET
--//====================================================

local function processModel(model)

    if not AutoFarm then
        return
    end

    if not model
        or not model.Parent then

        return

    end

    local prompt =
        getPrompt(model)

    if not prompt
        or not prompt.Enabled then

        return

    end

    local success =
        teleportTo(model)

    if not success then
        return
    end

    task.wait(0.2)

    if not AutoFarm then
        return
    end

    spamPrompt(prompt)

end

--//====================================================
--// RESCAN LOOP
--//====================================================

task.spawn(function()

    while true do

        if not IsProcessing then

            scanWorkspace()

        end

        task.wait(
            RescanInterval
        )

    end

end)

--//====================================================
--// AUTO FARM LOOP
--//====================================================

task.spawn(function()

    while true do

        if not AutoFarm then

            task.wait(0.25)

            continue

        end

        if IsProcessing then

            task.wait(0.1)

            continue

        end

        IsProcessing = true

        scanWorkspace()

        if #CurrentModels == 0 then

            destroyForest()

            IsProcessing = false

            task.wait(1)

            continue

        end

        for _, model in ipairs(
            CurrentModels
        ) do

            if not AutoFarm then
                break
            end

            if model
                and model.Parent
                and getPrompt(model) then

                processModel(model)

                task.wait(
                    TeleportDelay
                )

            end

        end

        IsProcessing = false

        task.wait(0.25)

    end

end)

--//====================================================
--// FOREST STATE MACHINE
--//====================================================

task.spawn(function()

    while true do

        if not AutoForest then

            task.wait(0.25)

            continue

        end

        if ForestCooldown then

            local remaining =
                ForestCooldownUntil
                - os.clock()

            if remaining > 0 then

                task.wait(
                    math.min(
                        remaining,
                        1
                    )
                )

                continue

            end

            ForestCooldown = false
            ForestCooldownUntil = 0

        end

        if not ForestActive
            and not ForestCreating
            and not ForestDestroying then

            createForest()

        end

        task.wait(0.25)

    end

end)

--//====================================================
--// WATCHDOG
--//====================================================

task.spawn(function()

    while true do

        if AutoFarm
            and WatchdogEnabled
            and HasAttemptedFarm
            and not IsProcessing then

            local elapsed =
                os.clock()
                - LastSuccessfulTeleport

            if elapsed >= WatchdogTimeout then

                Rayfield:Notify({

                    Title = "Farm Watchdog",

                    Content =
                        "Resetting forest and rescanning.",

                    Duration = 2

                })

                destroyForest()

                LastSuccessfulTeleport =
                    os.clock()

                HasAttemptedFarm = false

                CurrentModels = {}

                task.wait(1)

                scanWorkspace()

            end

        end

        task.wait(0.25)

    end

end)

--//====================================================
--// AUTO FARM UI
--//====================================================

FarmTab:CreateToggle({

    Name = "Auto Teleport + Prompt Spam",

    CurrentValue = false,

    Flag = "AutoFarm",

    Callback = function(Value)

        AutoFarm = Value

        if Value then

            LastSuccessfulTeleport =
                os.clock()

            HasAttemptedFarm = false

            scanWorkspace()

            Rayfield:Notify({

                Title = "Auto Farm",

                Content =
                    "Started. Found "
                    .. #CurrentModels
                    .. " targets.",

                Duration = 3

            })

        else

            HasAttemptedFarm = false

            destroyForest()

            Rayfield:Notify({

                Title = "Auto Farm",

                Content = "Stopped.",

                Duration = 2

            })

        end

    end

})

FarmTab:CreateSlider({

    Name = "Teleport Delay",

    Range = {0.5, 10},

    Increment = 0.5,

    Suffix = " sec",

    CurrentValue = 1,

    Flag = "TeleportDelay",

    Callback = function(Value)

        TeleportDelay = Value

    end

})

FarmTab:CreateSlider({

    Name = "Height Offset",

    Range = {0, 15},

    Increment = 1,

    Suffix = " studs",

    CurrentValue = 3,

    Flag = "HeightOffset",

    Callback = function(Value)

        HeightOffset = Value

    end

})

FarmTab:CreateSlider({

    Name = "Rescan Interval",

    Range = {1, 10},

    Increment = 1,

    Suffix = " sec",

    CurrentValue = 2,

    Flag = "RescanInterval",

    Callback = function(Value)

        RescanInterval = Value

    end

})

FarmTab:CreateSlider({

    Name = "Prompt Spam Duration",

    Range = {0.2, 5},

    Increment = 0.1,

    Suffix = " sec",

    CurrentValue = 1,

    Flag = "PromptSpamDuration",

    Callback = function(Value)

        PromptSpamDuration = Value

    end

})

FarmTab:CreateSlider({

    Name = "Prompt Spam Rate",

    Range = {0.1, 1},

    Increment = 0.05,

    Suffix = " sec",

    CurrentValue = 0.2,

    Flag = "PromptSpamRate",

    Callback = function(Value)

        PromptSpamRate = Value

    end

})

FarmTab:CreateToggle({

    Name = "Farm Watchdog",

    CurrentValue = true,

    Flag = "FarmWatchdog",

    Callback = function(Value)

        WatchdogEnabled = Value

        LastSuccessfulTeleport =
            os.clock()

    end

})

FarmTab:CreateButton({

    Name = "Rescan Now",

    Callback = function()

        scanWorkspace()

        Rayfield:Notify({

            Title = "Rescan",

            Content =
                "Found "
                .. #CurrentModels
                .. " targets.",

            Duration = 2

        })

    end

})

--//====================================================
--// AUTO FOREST
--//====================================================

FarmTab:CreateToggle({

    Name = "Auto Forest",

    CurrentValue = false,

    Flag = "AutoForest",

    Callback = function(Value)

        AutoForest = Value

        if Value then

            ForestActive = false
            ForestCreating = false
            ForestDestroying = false
            ForestCooldown = false
            ForestCooldownUntil = 0

            createForest()

            Rayfield:Notify({

                Title = "Auto Forest",

                Content =
                    "Creating forest...",

                Duration = 2

            })

        else

            destroyForest()

            ForestCreating = false
            ForestCooldown = false
            ForestCooldownUntil = 0

            Rayfield:Notify({

                Title = "Auto Forest",

                Content = "Stopped.",

                Duration = 2

            })

        end

    end

})

FarmTab:CreateParagraph({

    Title = "Auto Farm",

    Content =
        "Auto Teleport scans krystalinzzz_Map for " ..
        "ProximityPrompts, teleports to each target, " ..
        "and activates its prompt."

})

--//====================================================
--// SERVER QUEST - AUTO BEGIN SECT-40
--//====================================================

local AutoBeginSect40 = false
local BeginSect40Delay = 1

QuestTab:CreateToggle({
    Name = "Auto Fire Sect-40",
    CurrentValue = false,
    Flag = "AutoBeginSect40",

    Callback = function(Value)
        AutoBeginSect40 = Value
    end
})

QuestTab:CreateSlider({
    Name = "Sect-40 Fire Delay",
    Range = {0.1, 10},
    Increment = 0.1,
    Suffix = " seconds",
    CurrentValue = 1,
    Flag = "BeginSect40Delay",

    Callback = function(Value)
        BeginSect40Delay = Value
    end
})

QuestTab:CreateParagraph({
    Title = "Server Quest → Begin",
    Content = 'Repeats: "ServerQuest", false, "Begin", "Sect-40", 1'
})

task.spawn(function()
    while true do
        if AutoBeginSect40 then
            pcall(function()
                Event:FireServer(
                    "ServerQuest",
                    false,
                    "Begin",
                    "Sect-40",
                    1
                )
            end)

            task.wait(BeginSect40Delay)
        else
            task.wait(0.1)
        end
    end
end)


--//====================================================
--// SERVER QUEST - AUTO RUSH
--//====================================================

local AutoRush = false
local RushDelay = 1

QuestTab:CreateToggle({
    Name = "Auto Rush",
    CurrentValue = false,
    Flag = "AutoRush",

    Callback = function(Value)
        AutoRush = Value
    end
})

QuestTab:CreateSlider({
    Name = "Rush Delay",
    Range = {0.1, 10},
    Increment = 0.1,
    Suffix = " seconds",
    CurrentValue = 1,
    Flag = "RushDelay",

    Callback = function(Value)
        RushDelay = Value
    end
})

QuestTab:CreateParagraph({
    Title = "Server Quest → Rush",
    Content = 'Repeats: "ServerQuest", false, "Rush"'
})

task.spawn(function()
    while true do
        if AutoRush then
            pcall(function()
                Event:FireServer(
                    "ServerQuest",
                    false,
                    "Rush"
                )
            end)

            task.wait(RushDelay)
        else
            task.wait(0.1)
        end
    end
end)

