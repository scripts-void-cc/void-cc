--==================================================
-- void.cc | Combined Hover Follow + Camera Lock
-- Roblox Studio LocalScript for your own experience
-- Place in StarterPlayer > StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Live theme colors (changed from Settings > Theme)
local Theme = {
    Name = "Pink",
    Accent = Color3.fromRGB(255,79,109),
    Light = Color3.fromRGB(255,125,150),
    Divider = Color3.fromRGB(110,40,62),
}

-- SETTINGS
local MAX_RANGE = 200
local HEIGHT_ABOVE_TARGET = 8
local REFRESH_TARGET = 0.25
local CAMERA_STEP_NAME = "VoidCCCameraLock"

local hoverEnabled = false
local cameraEnabled = false
local hoverTarget = nil
local hoverConnection = nil
local targetTimer = 0

-- Remove previous copy of this UI and its camera binding
local oldGui = PlayerGui:FindFirstChild("VoidCC")
if oldGui then
    oldGui:Destroy()
end
RunService:UnbindFromRenderStep(CAMERA_STEP_NAME)

-- UI
local Gui = Instance.new("ScreenGui")
Gui.Name = "VoidCC"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = false
Gui.DisplayOrder = 999
Gui.Parent = PlayerGui

local settings = {FOV=160,Smooth=0.2,Prediction=0,FlySpeed=45,JumpVelocity=50,PanicMin=70,PanicMax=100,PanicInterval=0.25,ESPThroughWalls=true,ESPTeam=false,ESPBox=true,ESPFrame=true,ESPTracers=true,HideWatermark=false,ShootSound=false,PistolSound=false,AK47Sound=false,PearlSound=false,KillTextOn=false,KillTextValue="void.cc owns {name}",KillShowName=true,KillColorOn=false,KillColor="FF4F6D",KillFont="Default",SoundVolume=1,SoundDelay=0.1,WallCheck=true}
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(570, 440)
Main.Position = UDim2.new(0.5, -285, 0.5, -220)
Main.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = Gui
Main.Visible = false

-- LOADING SCREEN -------------------------------------------------------------
task.spawn(function()
    local TweenService = game:GetService("TweenService")
    local old = PlayerGui:FindFirstChild("VoidCCLoader")
    if old then old:Destroy() end
    local Loader = Instance.new("ScreenGui")
    Loader.Name = "VoidCCLoader"
    Loader.ResetOnSpawn = false
    Loader.IgnoreGuiInset = true
    Loader.DisplayOrder = 1000
    Loader.Parent = PlayerGui
    Gui.Destroying:Connect(function() Loader:Destroy() end)

    local Root = Instance.new("CanvasGroup")
    Root.Size = UDim2.fromScale(1, 1)
    Root.BackgroundColor3 = Color3.fromRGB(9, 9, 13)
    Root.BorderSizePixel = 0
    Root.GroupTransparency = 1
    Root.Parent = Loader

    local bg = Instance.new("UIGradient")
    bg.Rotation = 90
    bg.Color = ColorSequence.new(Color3.fromRGB(20, 12, 18), Color3.fromRGB(7, 7, 10))
    bg.Parent = Root

    local Card = Instance.new("Frame")
    Card.AnchorPoint = Vector2.new(0.5, 0.5)
    Card.Position = UDim2.fromScale(0.5, 0.5)
    Card.Size = UDim2.fromOffset(360, 190)
    Card.BackgroundTransparency = 1
    Card.Parent = Root
    local scale = Instance.new("UIScale")
    scale.Scale = 0.85
    scale.Parent = Card

    local Logo = Instance.new("TextLabel")
    Logo.BackgroundTransparency = 1
    Logo.Size = UDim2.new(1, 0, 0, 70)
    Logo.Text = '<font color="#FF4F6D">void</font><font color="#FFFFFF">.cc</font>'
    Logo.RichText = true
    Logo.Font = Enum.Font.GothamBlack
    Logo.TextSize = 60
    Logo.TextColor3 = Color3.new(1, 1, 1)
    Logo.Parent = Card
    local glow = Instance.new("UIStroke")
    glow.Color = Theme.Accent
    glow.Thickness = 0
    glow.Transparency = 0.6
    glow.Parent = Logo

    local Tag = Instance.new("TextLabel")
    Tag.BackgroundTransparency = 1
    Tag.Position = UDim2.fromOffset(0, 72)
    Tag.Size = UDim2.new(1, 0, 0, 16)
    Tag.Text = "P R E M I U M   U T I L I T Y"
    Tag.Font = Enum.Font.GothamMedium
    Tag.TextSize = 10
    Tag.TextColor3 = Color3.fromRGB(150, 150, 165)
    Tag.Parent = Card

    local Track = Instance.new("Frame")
    Track.AnchorPoint = Vector2.new(0.5, 0)
    Track.Position = UDim2.new(0.5, 0, 0, 120)
    Track.Size = UDim2.fromOffset(300, 5)
    Track.BackgroundColor3 = Color3.fromRGB(35, 35, 44)
    Track.BorderSizePixel = 0
    Track.Parent = Card
    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = Track
    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.fromScale(0, 1)
    Fill.BackgroundColor3 = Color3.new(1, 1, 1)
    Fill.BorderSizePixel = 0
    Fill.Parent = Track
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = Fill
    local fillGradient = Instance.new("UIGradient")
    fillGradient.Color = ColorSequence.new(Theme.Accent, Theme.Light)
    fillGradient.Parent = Fill

    local Step = Instance.new("TextLabel")
    Step.BackgroundTransparency = 1
    Step.Position = UDim2.fromOffset(30, 134)
    Step.Size = UDim2.fromOffset(240, 18)
    Step.Text = "Starting..."
    Step.Font = Enum.Font.Gotham
    Step.TextSize = 11
    Step.TextXAlignment = Enum.TextXAlignment.Left
    Step.TextColor3 = Color3.fromRGB(190, 190, 202)
    Step.Parent = Card
    local Percent = Instance.new("TextLabel")
    Percent.BackgroundTransparency = 1
    Percent.Position = UDim2.fromOffset(250, 134)
    Percent.Size = UDim2.fromOffset(80, 18)
    Percent.Text = "0%"
    Percent.Font = Enum.Font.GothamBold
    Percent.TextSize = 11
    Percent.TextXAlignment = Enum.TextXAlignment.Right
    Percent.TextColor3 = Theme.Light
    Percent.Parent = Card

    TweenService:Create(Root, TweenInfo.new(0.4), {GroupTransparency = 0}):Play()
    TweenService:Create(scale, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
    TweenService:Create(glow, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Thickness = 2.5, Transparency = 0.85}):Play()
    task.spawn(function()
        while Loader.Parent do
            TweenService:Create(fillGradient, TweenInfo.new(0.9, Enum.EasingStyle.Linear), {Offset = Vector2.new(0.3, 0)}):Play()
            task.wait(0.9)
            TweenService:Create(fillGradient, TweenInfo.new(0.9, Enum.EasingStyle.Linear), {Offset = Vector2.new(-0.3, 0)}):Play()
            task.wait(0.9)
        end
    end)

    local steps = {
        {"Initializing core...", 0.18},
        {"Loading visuals...", 0.42},
        {"Hooking input...", 0.63},
        {"Building interface...", 0.84},
        {"Ready", 1},
    }
    local shown = 0
    for _, info in ipairs(steps) do
        Step.Text = info[1]
        TweenService:Create(Fill, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {Size = UDim2.fromScale(info[2], 1)}):Play()
        local from, to = shown, math.floor(info[2] * 100)
        for v = from, to, 2 do
            Percent.Text = v .. "%"
            task.wait(0.012)
        end
        Percent.Text = to .. "%"
        shown = to
        task.wait(0.22 + math.random() * 0.2)
    end
    task.wait(0.25)

    Main.Visible = true
    local out = TweenService:Create(Root, TweenInfo.new(0.5), {GroupTransparency = 1})
    TweenService:Create(scale, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 1.12}):Play()
    out:Play()
    out.Completed:Wait()
    Loader:Destroy()
end)
-------------------------------------------------------------------------------

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 9)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Theme.Accent
MainStroke.Thickness = 1.5
MainStroke.Parent = Main

local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 43)
Header.BackgroundColor3 = Color3.fromRGB(30,12,20)
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 9)
HeaderCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Position = UDim2.fromOffset(14, 0)
Title.Size = UDim2.fromOffset(120, 43)
Title.BackgroundTransparency = 1
Title.Text = '<font color="#FF4F6D">void</font><font color="#FFFFFF">.cc</font>'
Title.RichText = true
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 22
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Subtitle = Instance.new("TextLabel")
Subtitle.Position = UDim2.fromOffset(14, 52)
Subtitle.Size = UDim2.new(1, -28, 0, 20)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "CONTROLS"
Subtitle.TextColor3 = Color3.fromRGB(180, 180, 190)
Subtitle.TextSize = 12
Subtitle.Font = Enum.Font.GothamMedium
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.Parent = Main

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0,62,1,-43)
Sidebar.Position = UDim2.fromOffset(0,43)
Sidebar.BackgroundColor3 = Color3.fromRGB(28,12,19)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main
local sidebarText = Instance.new("TextLabel")
sidebarText.Size = UDim2.new(1,0,0,50)
sidebarText.BackgroundTransparency = 1
sidebarText.Text = "Main"
sidebarText.TextSize = 11
sidebarText.Font = Enum.Font.Gotham
sidebarText.TextColor3 = Theme.Accent
sidebarText.Parent = Sidebar
Subtitle.Position = UDim2.fromOffset(76,52)
local ButtonList = Instance.new("ScrollingFrame")
ButtonList.Position = UDim2.fromOffset(76,80)
ButtonList.Size = UDim2.new(1,-90,1,-120)
ButtonList.BackgroundTransparency = 1
ButtonList.BorderSizePixel = 0
ButtonList.ScrollBarThickness = 3
ButtonList.ScrollBarImageColor3 = Theme.Accent
ButtonList.CanvasSize = UDim2.fromOffset(0,0)
ButtonList.Parent = Main
local buttonCount = 0
local function makeToggle(name,text,y)
    buttonCount += 1
    local button = Instance.new("TextButton")
    button.Name = name
    button.Position = UDim2.fromOffset(0,(buttonCount-1)*39)
    button.Size = UDim2.new(1,-5,0,32)
    button.BackgroundColor3 = Color3.fromRGB(40,17,28)
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Color3.fromRGB(240,230,230)
    button.TextSize = 11
    button.Font = Enum.Font.Gotham
    button.Parent = ButtonList
    local signal=Instance.new("BindableEvent")
    signal.Name="ApplyToggle"
    signal.Parent=button
    button.Activated:Connect(function() signal:Fire() end)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0,4)
    corner.Parent = button
    ButtonList.CanvasSize = UDim2.fromOffset(0,buttonCount*39)
    return button
end

local HoverToggle = makeToggle("HoverToggle", "HOVER FOLLOW: OFF", 82)
local CameraToggle = makeToggle("CameraToggle", "AIMBOT: OFF", 132)
local TornadoToggle = makeToggle("TornadoToggle", "TORNADO: OFF", 210)

local Status = Instance.new("TextLabel")
Status.Name = "Status"
Status.Position = UDim2.new(0,76,1,-30)
Status.Size = UDim2.new(1, -28, 0, 23)
Status.BackgroundTransparency = 1
Status.Text = "Status: Ready"
Status.TextColor3 = Color3.fromRGB(190, 190, 200)
Status.TextSize = 12
Status.Font = Enum.Font.Gotham
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.TextTruncate = Enum.TextTruncate.AtEnd
Status.Parent = Main

local Footer = Instance.new("TextLabel")
Footer.Position = UDim2.fromOffset(14, 668)
Footer.Size = UDim2.new(1, -28, 0, 20)
Footer.BackgroundTransparency = 1
Footer.Text = "TARGET RANGE: 200 STUDS"
Footer.TextColor3 = Color3.fromRGB(255, 75, 125)
Footer.TextSize = 10
Footer.Font = Enum.Font.GothamMedium
Footer.TextXAlignment = Enum.TextXAlignment.Left
Footer.Parent = Main
Footer.Visible = false

-- CHARACTER HELPERS
local function getCharacter(plr)
    return plr and plr.Character
end

local function getRoot(plr)
    local character = getCharacter(plr)
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function getAliveCharacter(plr)
    local character = getCharacter(plr)
    if not character then return nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return nil end
    return character
end

local function findClosestPlayer()
    local myRoot = getRoot(LocalPlayer)
    if not myRoot then return nil end

    local closestPlayer = nil
    local closestDistance = MAX_RANGE

    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= LocalPlayer and getAliveCharacter(other) then
            local otherRoot = getRoot(other)
            if otherRoot then
                local distance = (otherRoot.Position - myRoot.Position).Magnitude
                if distance < closestDistance then
                    closestDistance = distance
                    closestPlayer = other
                end
            end
        end
    end

    return closestPlayer
end

local function updateHoverButton()
    HoverToggle.Text = hoverEnabled and "HOVER FOLLOW: ON" or "HOVER FOLLOW: OFF"
    HoverToggle.BackgroundColor3 = hoverEnabled
        and Theme.Accent
        or Color3.fromRGB(40,17,28)
end

local function updateCameraButton()
    CameraToggle.Text = cameraEnabled and "AIMBOT: ON" or "AIMBOT: OFF"
    CameraToggle.BackgroundColor3 = cameraEnabled
        and Theme.Accent
        or Color3.fromRGB(40,17,28)
end

-- HOVER FOLLOW
local function stopHover(message)
    hoverEnabled = false
    hoverTarget = nil
    targetTimer = 0

    if hoverConnection then
        hoverConnection:Disconnect()
        hoverConnection = nil
    end

    updateHoverButton()
    Status.Text = message or "Status: Ready"
end

local function startHover()
    if hoverEnabled then
        stopHover("Status: Hover stopped")
        return
    end

    hoverTarget = findClosestPlayer()
    if not hoverTarget then
        Status.Text = "Status: No target in range"
        return
    end

    hoverEnabled = true
    targetTimer = 0
    updateHoverButton()
    Status.Text = "Hover target: " .. hoverTarget.Name

    hoverConnection = RunService.Heartbeat:Connect(function(dt)
        if not hoverEnabled then return end

        local myCharacter = getCharacter(LocalPlayer)
        local myRoot = getRoot(LocalPlayer)
        local myHumanoid = myCharacter and myCharacter:FindFirstChildOfClass("Humanoid")

        if not myRoot or not myHumanoid or myHumanoid.Health <= 0 then
            stopHover("Status: Character unavailable")
            return
        end

        targetTimer += dt
        if not hoverTarget or not getAliveCharacter(hoverTarget) then
            targetTimer = REFRESH_TARGET
        end

        if targetTimer >= REFRESH_TARGET then
            targetTimer = 0
            if not hoverTarget or not getAliveCharacter(hoverTarget) then
                hoverTarget = findClosestPlayer()
            end
            if not hoverTarget then
                Status.Text = "Status: No valid hover target"
                return
            end
            Status.Text = "Hover target: " .. hoverTarget.Name
        end

        local targetRoot = getRoot(hoverTarget)
        if not targetRoot then return end

        local abovePosition = targetRoot.Position + Vector3.new(0, HEIGHT_ABOVE_TARGET, 0)
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
        myRoot.CFrame = CFrame.lookAt(abovePosition, targetRoot.Position)
    end)
end

-- CAMERA LOCK
local function aimHead()
    local camera=workspace.CurrentCamera
    if not camera then return end
    local center=camera.ViewportSize/2
    local best,distance=nil,settings.FOV
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr~=LocalPlayer and getAliveCharacter(plr) and (LocalPlayer.Neutral or plr.Neutral or plr.Team~=LocalPlayer.Team) then
            local head=plr.Character:FindFirstChild("Head")
            if head then
                local position,visible=camera:WorldToViewportPoint(head.Position)
                local d=(Vector2.new(position.X,position.Y)-center).Magnitude
                if visible and position.Z>0 and d<distance then
                    local visible = true
                    if settings.WallCheck then
                        local params=RaycastParams.new()
                        params.FilterType=Enum.RaycastFilterType.Exclude
                        params.FilterDescendantsInstances={LocalPlayer.Character,camera}
                        local hit=workspace:Raycast(camera.CFrame.Position,head.Position-camera.CFrame.Position,params)
                        visible = not hit or hit.Instance:IsDescendantOf(plr.Character)
                    end
                    if visible then best=head;distance=d end
                end
            end
        end
    end
    return best
end
local function updateCamera()
    if not cameraEnabled then return end
    local Input=game:GetService("UserInputService")
    if Input:GetFocusedTextBox() or not Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
    local camera=workspace.CurrentCamera
    local head=aimHead()
    if camera and head then
        local point=head.Position+head.AssemblyLinearVelocity*settings.Prediction
        local alpha=settings.Smooth
        camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(camera.CFrame.Position,point),alpha)
    end
end

local function setCameraEnabled(state)
    cameraEnabled = state
    updateCameraButton()
    RunService:UnbindFromRenderStep(CAMERA_STEP_NAME)

    if cameraEnabled then
        RunService:BindToRenderStep(
            CAMERA_STEP_NAME,
            Enum.RenderPriority.Camera.Value + 1,
            updateCamera
        )
        Status.Text = "Status: Camera lock enabled"
    elseif not hoverEnabled then
        Status.Text = "Status: Ready"
    end
end

-- BUTTONS
HoverToggle.ApplyToggle.Event:Connect(startHover)
CameraToggle.ApplyToggle.Event:Connect(function()
    setCameraEnabled(not cameraEnabled)
end)


-- Catalog emote: resolve its Animation rather than treating the catalog ID
-- as an animation ID. Loading and playback remain subject to asset permissions.
local tornadoTrack = nil
local tornadoBusy = false
local function stopTornado()
    if tornadoTrack then
        tornadoTrack:Stop(0.15)
        tornadoTrack:Destroy()
        tornadoTrack = nil
    end
    TornadoToggle.Text = "TORNADO: OFF"
    TornadoToggle.BackgroundColor3 = Color3.fromRGB(40,17,28)
end
TornadoToggle.ApplyToggle.Event:Connect(function()
    if tornadoBusy then return end
    if tornadoTrack then stopTornado(); return end
    tornadoBusy = true
    TornadoToggle.Text = "TORNADO: LOADING..."
    local loaded = {}
    local ok, err = pcall(function()
        local character = LocalPlayer.Character
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        assert(animator and hum.Health > 0, "Wait for your character to spawn")
        loaded = game:GetObjects("rbxassetid://82995540773684")
        local animation
        for _, object in ipairs(loaded) do
            animation = object:IsA("Animation") and object or object:FindFirstChildWhichIsA("Animation", true)
            if animation then break end
        end
        assert(animation, "The catalog did not return a usable Animation")
        local track = animator:LoadAnimation(animation)
        track.Looped = true
        track.Priority = Enum.AnimationPriority.Action
        track:Play(0.15)
        tornadoTrack = track
    end)
    for _, object in ipairs(loaded) do object:Destroy() end
    tornadoBusy = false
    if not Gui.Parent then stopTornado(); return end
    if ok then
        TornadoToggle.Text = "TORNADO: ON"
        TornadoToggle.BackgroundColor3 = Theme.Accent
        Status.Text = "Tornado: playback requested"
    else
        stopTornado()
        Status.Text = "Tornado: failed to load (check console)"
        warn("Tornado: " .. tostring(err))
    end
end)
LocalPlayer.CharacterAdded:Connect(stopTornado)
Gui.Destroying:Connect(stopTornado)

-- RESPAWN / CLEANUP
LocalPlayer.CharacterAdded:Connect(function()
    if hoverEnabled then
        stopHover("Status: Respawned — toggle hover again")
    end
end)

Gui.Destroying:Connect(function()
    if hoverConnection then
        hoverConnection:Disconnect()
        hoverConnection = nil
    end
    RunService:UnbindFromRenderStep(CAMERA_STEP_NAME)
end)

print("void.cc combined loaded | Hover Follow + Camera Lock | Range: 200 studs")

-- Additional movement controls
;(function()
    local Input = game:GetService("UserInputService")
    local enabled = {Fly = false, Jump = false, Noclip = false}
    local buttons = {}
    local connections = {}
    local collisions = {}
    local attachment, velocity, orientation
    local lastJump = 0
    local function restoreCollisions()
        for part, value in pairs(collisions) do
            if part.Parent then part.CanCollide = value end
        end
        table.clear(collisions)
    end
    local function stopFly()
        if velocity then velocity:Destroy(); velocity = nil end
        if orientation then orientation:Destroy(); orientation = nil end
        if attachment then attachment:Destroy(); attachment = nil end
    end
    local function refresh(key, label)
        buttons[key].Text = label .. (enabled[key] and ": ON" or ": OFF")
        buttons[key].BackgroundColor3 = enabled[key] and Theme.Accent or Color3.fromRGB(40,17,28)
    end
    local options = {{"Fly","FLY",232},{"Jump","INFINITE JUMP",332},{"Noclip","NOCLIP",382}}
    for _, option in ipairs(options) do
        local key, label = option[1], option[2]
        buttons[key] = makeToggle(key, label .. ": OFF", option[3])
        table.insert(connections, buttons[key].ApplyToggle.Event:Connect(function()
            enabled[key] = not enabled[key]
            if key == "Fly" and not enabled[key] then stopFly() end
            if key == "Noclip" and not enabled[key] then restoreCollisions() end
            refresh(key, label)
        end))
    end
    table.insert(connections, Input.JumpRequest:Connect(function()
        if not enabled.Jump or Input:GetFocusedTextBox() or os.clock()-lastJump < 0.15 then return end
        local character = LocalPlayer.Character
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if hum and root and hum.Health > 0 and not hum.Sit then
            lastJump = os.clock()
            root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X,settings.JumpVelocity,root.AssemblyLinearVelocity.Z)
        end
    end))
    table.insert(connections, RunService.PreSimulation:Connect(function()
        local character = LocalPlayer.Character
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 then stopFly(); return end
        if enabled.Noclip then
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    if collisions[part] == nil then collisions[part] = part.CanCollide end
                    part.CanCollide = false
                end
            end
        end
        if enabled.Fly then
            if attachment and attachment.Parent ~= root then stopFly() end
            if not attachment then
                attachment = Instance.new("Attachment")
                attachment.Parent = root
                velocity = Instance.new("LinearVelocity")
                velocity.Attachment0 = attachment
                velocity.RelativeTo = Enum.ActuatorRelativeTo.World
                velocity.MaxForce = math.huge
                velocity.Parent = root
                orientation = Instance.new("AlignOrientation")
                orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
                orientation.Attachment0 = attachment
                orientation.MaxTorque = math.huge
                orientation.Responsiveness = 20
                orientation.Parent = root
            end
            local camera = workspace.CurrentCamera
            local movement = hum.MoveDirection
            local vertical = 0
            if not Input:GetFocusedTextBox() then
                if Input:IsKeyDown(Enum.KeyCode.Space) then vertical += 1 end
                if Input:IsKeyDown(Enum.KeyCode.LeftControl) then vertical -= 1 end
            end
            velocity.VectorVelocity = movement * settings.FlySpeed + Vector3.new(0,vertical*settings.FlySpeed,0)
            if camera then
                local look = Vector3.new(camera.CFrame.LookVector.X,0,camera.CFrame.LookVector.Z)
                if look.Magnitude > 0.001 then orientation.CFrame = CFrame.lookAt(Vector3.zero,look) end
            end
        end
    end))
    table.insert(connections, LocalPlayer.CharacterAdded:Connect(function()
        stopFly(); restoreCollisions()
    end))
    Gui.Destroying:Connect(function()
        for _, connection in ipairs(connections) do connection:Disconnect() end
        stopFly(); restoreCollisions()
    end)
end)()

local stopVoidMovement
-- Void and orbital teleport: movement only, no invulnerability.
;(function()
    local mode, origin, originCharacter, target = nil, nil, nil, nil
    local angle, timer = 0, 0
    local voidButton = makeToggle("Void", "VOID: OFF", 432)
    local orbitButton = makeToggle("Orbital", "ORBITAL TP: OFF", 482)
    local connections = {}
    local function refresh()
        voidButton.Text = mode == "Void" and "VOID: ON" or "VOID: OFF"
        orbitButton.Text = mode == "Orbit" and "ORBITAL TP: ON" or "ORBITAL TP: OFF"
        voidButton.BackgroundColor3 = mode == "Void" and Theme.Accent or Color3.fromRGB(40,17,28)
        orbitButton.BackgroundColor3 = mode == "Orbit" and Theme.Accent or Color3.fromRGB(40,17,28)
    end
    local function stop(restore)
        mode = nil
        Gui:SetAttribute("VoidOrigin",nil)
        Gui:SetAttribute("VoidDestination",nil)
        local root = getRoot(LocalPlayer)
        if restore and root and LocalPlayer.Character == originCharacter and origin then
            root.CFrame = origin
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
        origin, originCharacter, target = nil, nil, nil
        refresh()
    end
    stopVoidMovement=stop
    local function toggle(nextMode)
        if mode == nextMode then stop(true); return end
        stop(true)
        local root = getRoot(LocalPlayer)
        if not root or not getAliveCharacter(LocalPlayer) then
            Status.Text = "Wait for your character to spawn"; return
        end
        if nextMode == "Orbit" then
            target = findClosestPlayer()
            if not target then Status.Text = "Orbital: no nearby player"; return end
        end
        stopHover()
        -- Turn off Fly to avoid opposing movement constraints.
        local flyButton = ButtonList:FindFirstChild("Fly")
        if flyButton and flyButton.Text == "FLY: ON" then
            Status.Text = "Turn off FLY before using Void or Orbital"
            return
        end
        origin, originCharacter = root.CFrame, LocalPlayer.Character
        mode, angle, timer = nextMode, 0, 0
        refresh()
        Status.Text = nextMode == "Void" and "Void: moving below the map" or "Orbital: " .. target.Name
    end
    table.insert(connections, voidButton.ApplyToggle.Event:Connect(function() toggle("Void") end))
    table.insert(connections, orbitButton.ApplyToggle.Event:Connect(function() toggle("Orbit") end))
    table.insert(connections, RunService.Heartbeat:Connect(function(dt)
        if not mode or Gui:GetAttribute("WallbangActive") or Gui:GetAttribute("PanicTPActive") then return end
        local root = getRoot(LocalPlayer)
        if not root or not getAliveCharacter(LocalPlayer) or LocalPlayer.Character ~= originCharacter then
            stop(false); return
        end
        if hoverEnabled then stopHover() end
        local flyButton = ButtonList:FindFirstChild("Fly")
        if flyButton and flyButton.Text == "FLY: ON" then stop(true); return end
        local position
        if mode == "Void" then
            local floor = workspace.FallenPartsDestroyHeight
            local y = origin.Position.Y - 60
            if floor == floor and floor > -math.huge then y = math.max(y, floor + 25) end
            if y >= origin.Position.Y then
                stop(true); Status.Text = "Void: no room above the destruction limit"; return
            end
            local destination=CFrame.new(origin.Position.X,y,origin.Position.Z) * origin.Rotation
            Gui:SetAttribute("VoidOrigin",origin)
            Gui:SetAttribute("VoidDestination",destination)
            root.CFrame = destination
        else
            timer += dt
            if not target or not getAliveCharacter(target) then
                if timer < 0.25 then return end
                timer = 0
                target = findClosestPlayer()
            end
            local targetRoot = target and getRoot(target)
            if not targetRoot then Status.Text = "Orbital: waiting for a player"; return end
            angle = (angle + dt*2.5) % (math.pi*2)
            position = targetRoot.Position + Vector3.new(math.cos(angle)*8,3,math.sin(angle)*8)
            root.CFrame = CFrame.lookAt(position,targetRoot.Position)
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end))
    table.insert(connections, LocalPlayer.CharacterAdded:Connect(function() stop(false) end))
    Gui.Destroying:Connect(function()
        for _, connection in ipairs(connections) do connection:Disconnect() end
        stop(true)
    end)
end)()

-- Wallbang is a temporary behind-target teleport, not bullet penetration.
;(function()
    local Input = game:GetService("UserInputService")
    local button = makeToggle("Wallbang", "WALLBANG: OFF", 532)
    local enabled, active = false, false
    local origin, character, target, camera, cameraFrame, cameraType, cameraSubject
    local previousCameraLock = false
    local connections = {}
    local binding = "VoidCCWallbangCamera"
    local function finish()
        if not active then return end
        active = false
        Gui:SetAttribute("WallbangActive", false)
        RunService:UnbindFromRenderStep(binding)
        local root = getRoot(LocalPlayer)
        if root and LocalPlayer.Character == character and origin then
            root.CFrame = origin
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
        if camera and camera.Parent then
            camera.CameraType = cameraType
            camera.CameraSubject = cameraSubject
            camera.CFrame = cameraFrame
        end
        if previousCameraLock and Gui.Parent then setCameraEnabled(true) end
        origin, character, target, camera = nil,nil,nil,nil
        previousCameraLock = false
    end
    local function start()
        if not enabled or active or Input:GetFocusedTextBox() then return end
        local root = getRoot(LocalPlayer)
        local selected = findClosestPlayer()
        if not root or not getAliveCharacter(LocalPlayer) or not selected then
            Status.Text = "Wallbang: no nearby target"; return
        end
        local fly = ButtonList:FindFirstChild("Fly")
        if fly and fly.Text == "FLY: ON" then
            Status.Text = "Wallbang: turn off Fly first"; return
        end
        camera = workspace.CurrentCamera
        if not camera then return end
        origin, character, target = root.CFrame, LocalPlayer.Character, selected
        cameraFrame, cameraType, cameraSubject = camera.CFrame, camera.CameraType, camera.CameraSubject
        previousCameraLock = cameraEnabled
        if cameraEnabled then setCameraEnabled(false) end
        stopHover()
        active = true
        Gui:SetAttribute("WallbangActive", true)
        camera.CameraType = Enum.CameraType.Scriptable
        RunService:BindToRenderStep(binding, Enum.RenderPriority.Camera.Value + 2, function()
            if active and camera then camera.CFrame = cameraFrame end
        end)
        Status.Text = "Wallbang: behind " .. selected.Name
    end
    table.insert(connections, button.ApplyToggle.Event:Connect(function()
        enabled = not enabled
        if not enabled then finish() end
        button.Text = enabled and "WALLBANG: ON" or "WALLBANG: OFF"
        button.BackgroundColor3 = enabled and Theme.Accent or Color3.fromRGB(40,17,28)
    end))
    table.insert(connections, Input.InputBegan:Connect(function(input, processed)
        if not processed and input.UserInputType == Enum.UserInputType.MouseButton1 then start() end
    end))
    table.insert(connections, Input.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then finish() end
    end))
    table.insert(connections, Input.WindowFocusReleased:Connect(finish))
    table.insert(connections, RunService.Heartbeat:Connect(function()
        if not active then return end
        local root, enemyRoot = getRoot(LocalPlayer), getRoot(target)
        if LocalPlayer.Character ~= character or not root or not enemyRoot
            or not getAliveCharacter(LocalPlayer) or not getAliveCharacter(target) then
            finish(); return
        end
        local position = (enemyRoot.CFrame * CFrame.new(0,0,3)).Position
        root.CFrame = CFrame.lookAt(position, enemyRoot.Position)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end))
    table.insert(connections, LocalPlayer.CharacterAdded:Connect(finish))
    Gui.Destroying:Connect(function()
        enabled = false
        finish()
        RunService:UnbindFromRenderStep(binding)
        for _, connection in ipairs(connections) do connection:Disconnect() end
    end)
end)()

-- Reference picture attached to the upper-right corner of the panel.


-- ESP: boxed player tags with a health bar, name and studs pills, outline highlight and tracers.
;(function()
    local Run=game:GetService("RunService")
    local Tween=game:GetService("TweenService")
    local GuiService=game:GetService("GuiService")
    local gui=Gui
    local esp={Enabled=false}
    local WHITE,BLACK=Color3.new(1,1,1),Color3.new(0,0,0)
    local function make(class,parent,properties)
        local object=Instance.new(class)
        for key,value in pairs(properties) do object[key]=value end
        object.Parent=parent
        return object
    end
    local function escape(text)
        return (tostring(text):gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;"))
    end
    local function healthColor(fraction)
        if fraction>0.5 then return Color3.fromRGB(255,205,70):Lerp(Color3.fromRGB(80,225,120),(fraction-0.5)*2) end
        return Color3.fromRGB(240,65,65):Lerp(Color3.fromRGB(255,205,70),fraction*2)
    end
    local toggle=makeToggle("ESP", "ESP: OFF", 582)
    toggle.ApplyToggle.Event:Connect(function()
        esp.Enabled=not esp.Enabled
        toggle.Text=esp.Enabled and "ESP: ON" or "ESP: OFF"
        toggle.BackgroundColor3=esp.Enabled and Theme.Accent or Color3.fromRGB(40,17,28)
    end)
    local me=Players.LocalPlayer
    local items,elapsed={},0
    local tracerLayer=make("Frame",gui,{Name="Tracers",BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),ZIndex=0})
    local function pill(parent,anchorY,position)
        local frame=make("Frame",parent,{AnchorPoint=Vector2.new(0.5,anchorY),Position=position,Size=UDim2.fromOffset(0,17),AutomaticSize=Enum.AutomaticSize.X,BackgroundColor3=Color3.fromRGB(16,16,20),BackgroundTransparency=0.15,BorderSizePixel=0})
        make("UICorner",frame,{CornerRadius=UDim.new(0,5)})
        local stroke=make("UIStroke",frame,{Color=Theme.Accent,Thickness=1,Transparency=0.45})
        make("UIPadding",frame,{PaddingLeft=UDim.new(0,7),PaddingRight=UDim.new(0,7)})
        local label=make("TextLabel",frame,{Size=UDim2.new(0,0,1,0),AutomaticSize=Enum.AutomaticSize.X,BackgroundTransparency=1,RichText=true,Text="",TextColor3=WHITE,TextSize=12,Font=Enum.Font.GothamMedium})
        return frame,label,stroke
    end
    -- Box height comes from the body parts only, so long guns / accessories don't stretch the box.
    local function measure(character,root)
        local top,bottom=-math.huge,math.huge
        for _,part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                top=math.max(top,part.Position.Y+part.Size.Y/2)
                bottom=math.min(bottom,part.Position.Y-part.Size.Y/2)
            end
        end
        if top==-math.huge or top-bottom<2 then return 6,0 end
        return top-bottom,(top+bottom)/2-root.Position.Y
    end
    local function findRoot(character,hum)
        return character:FindFirstChild("HumanoidRootPart") or (hum and hum.RootPart) or character.PrimaryPart
            or character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
    end
    local function build(character,root)
        local billboard=make("BillboardGui",gui,{Adornee=root,Size=UDim2.fromScale(4,6),AlwaysOnTop=true,MaxDistance=2500,Active=false})
        local shadow=make("Frame",billboard,{BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1)})
        make("UIStroke",shadow,{Color=BLACK,Thickness=3,Transparency=0.5})
        local box=make("Frame",billboard,{BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1)})
        local boxStroke=make("UIStroke",box,{Color=Theme.Accent,Thickness=1.4})
        local highlight=make("Highlight",gui,{Adornee=character,FillTransparency=0.85,OutlineTransparency=0,FillColor=Theme.Accent,OutlineColor=Theme.Accent})
        local line=make("Frame",tracerLayer,{AnchorPoint=Vector2.new(0.5,0.5),BorderSizePixel=0,BackgroundColor3=Theme.Accent,BackgroundTransparency=0.1,Size=UDim2.fromOffset(0,1.5),Visible=false})
        return {character=character,root=root,billboard=billboard,shadow=shadow,box=box,boxStroke=boxStroke,highlight=highlight,line=line,active=false}
    end
    local function remove(plr)
        local item=items[plr]
        if item then item.highlight:Destroy();item.billboard:Destroy();item.line:Destroy();items[plr]=nil end
    end
    local removing=Players.PlayerRemoving:Connect(remove)
    local heartbeat=Run.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 0.1 then return end
        elapsed=0
        local myCharacter=me.Character
        local myRoot=myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
        -- Teams only matter when the server really has more than one team; if everyone shares a
        -- single default team the old check hid every player.
        local teamSet,teamCount={},0
        for _,other in ipairs(Players:GetPlayers()) do
            if other.Team and not teamSet[other.Team] then teamSet[other.Team]=true;teamCount+=1 end
        end
        local teamsMatter=teamCount>=2
        for _,plr in ipairs(Players:GetPlayers()) do
            if plr~=me then
                local character=plr.Character
                local hum=character and (character:FindFirstChildOfClass("Humanoid") or character:FindFirstChildWhichIsA("Humanoid",true))
                local root=character and findRoot(character,hum)
                local sameTeam=teamsMatter and me.Team~=nil and plr.Team==me.Team
                local valid=esp.Enabled and hum and hum.Health>0 and root and (settings.ESPTeam or not sameTeam)
                local item=items[plr]
                if item and (item.character~=character or item.root~=root) then remove(plr);item=nil end
                if valid then
                    if not item then item=build(character,root);items[plr]=item end
                    item.active=true
                    local accent=Theme.Accent
                    local height,offsetY=measure(character,root)
                    item.billboard.Size=UDim2.fromScale(math.clamp(height*0.55,2,8),math.clamp(height+0.3,4,14))
                    item.billboard.StudsOffsetWorldSpace=Vector3.new(0,offsetY,0)
                    item.billboard.Enabled=true
                    item.billboard.AlwaysOnTop=settings.ESPThroughWalls
                    item.highlight.Enabled=settings.ESPBox
                    item.highlight.FillColor=accent
                    item.highlight.OutlineColor=accent
                    item.highlight.DepthMode=settings.ESPThroughWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
                    item.shadow.Visible=settings.ESPFrame
                    item.box.Visible=settings.ESPFrame
                    item.boxStroke.Color=accent
                elseif item then
                    item.active=false
                    item.highlight.Enabled=false
                    item.billboard.Enabled=false
                    item.line.Visible=false
                end
            end
        end
    end)
    -- Tracers are redrawn every frame so they stay glued to the player while moving.
    local render=Run.RenderStepped:Connect(function()
        local camera=workspace.CurrentCamera
        if not camera then return end
        local inset=GuiService:GetGuiInset()
        local view=camera.ViewportSize
        local origin=Vector2.new(view.X/2,view.Y)-inset
        for _,item in pairs(items) do
            local line,root=item.line,item.root
            if item.active and settings.ESPTracers and root and root.Parent then
                local point=camera:WorldToViewportPoint(root.Position-Vector3.new(0,3,0))
                if point.Z>0 then
                    local delta=Vector2.new(point.X,point.Y)-inset-origin
                    line.Position=UDim2.fromOffset(origin.X+delta.X/2,origin.Y+delta.Y/2)
                    line.Size=UDim2.fromOffset(delta.Magnitude,1.5)
                    line.Rotation=math.deg(math.atan2(delta.Y,delta.X))
                    line.BackgroundColor3=Theme.Accent
                    line.Visible=true
                else
                    line.Visible=false
                end
            else
                line.Visible=false
            end
        end
    end)
    gui.Destroying:Connect(function()
        heartbeat:Disconnect();render:Disconnect();removing:Disconnect()
        for plr in pairs(items) do remove(plr) end
    end)
end)()

-- Panic V3: bounded horizontal random teleports around the Void destination.
;(function()
    local button=makeToggle("PanicTP","PANIC V3 TP: OFF",0)
    local enabled=false
    local origin,destination,character,lastHealth
    local currentDestination,timer
    local random=Random.new()
    local MIN_DISTANCE,MAX_DISTANCE=70,100
    local TELEPORT_INTERVAL=0.25
    local function stop(restore,message)
        enabled=false
        Gui:SetAttribute("PanicTPActive",false)
        local root=getRoot(LocalPlayer)
        if restore and root and getAliveCharacter(LocalPlayer) and LocalPlayer.Character==character and origin then
            root.CFrame=origin
            root.AssemblyLinearVelocity=Vector3.zero
            root.AssemblyAngularVelocity=Vector3.zero
        end
        button.Text="PANIC V3 TP: OFF"
        button.BackgroundColor3=Color3.fromRGB(40,17,28)
        if message then Status.Text=message end
    end
    button.ApplyToggle.Event:Connect(function()
        if enabled then stop(true,"Panic TP: disabled");return end
        local root=getRoot(LocalPlayer)
        local alive=getAliveCharacter(LocalPlayer)
        if not root or not alive then return end
        local fly=ButtonList:FindFirstChild("Fly")
        if fly and fly.Text=="FLY: ON" then Status.Text="Panic TP: turn off Fly first";return end
        local voidOrigin=Gui:GetAttribute("VoidOrigin")
        local voidDestination=Gui:GetAttribute("VoidDestination")
        origin=voidOrigin or root.CFrame
        destination=voidDestination
        if not destination then
            local floor=workspace.FallenPartsDestroyHeight
            local y=origin.Position.Y-60
            if floor==floor and floor>-math.huge then y=math.max(y,floor+25) end
            if y>=origin.Position.Y then Status.Text="Panic TP: no room for Void";return end
            destination=CFrame.new(origin.Position.X,y,origin.Position.Z)*origin.Rotation
        end
        if stopVoidMovement then stopVoidMovement(false) end
        stopHover()
        character=LocalPlayer.Character
        lastHealth=alive:FindFirstChildOfClass("Humanoid").Health
        currentDestination=destination
        timer=0
        enabled=true
        Gui:SetAttribute("PanicTPActive",true)
        button.Text="PANIC V3 TP: ON"
        button.BackgroundColor3=Theme.Accent
        Status.Text="Panic TP: random teleports around VOID"
    end)
    local heartbeat=RunService.Heartbeat:Connect(function(dt)
        if not enabled then return end
        local root=getRoot(LocalPlayer)
        local alive=getAliveCharacter(LocalPlayer)
        if not root or not alive or LocalPlayer.Character~=character then stop(false);return end
        local hum=alive:FindFirstChildOfClass("Humanoid")
        if hum.Health<lastHealth then stop(true,"Panic TP: stopped after losing health");return end
        lastHealth=hum.Health
        local fly=ButtonList:FindFirstChild("Fly")
        if fly and fly.Text=="FLY: ON" then stop(true,"Panic TP: stopped because Fly is on");return end
        if Gui:GetAttribute("WallbangActive") then return end
        if hoverEnabled then stopHover() end
        timer-=dt
        if timer<=0 then
            timer=settings.PanicInterval
            local angle=random:NextNumber(0,math.pi*2)
            local distance=random:NextNumber(settings.PanicMin,settings.PanicMax)
            local point=destination.Position+Vector3.new(math.cos(angle)*distance,0,math.sin(angle)*distance)
            currentDestination=CFrame.new(point)*destination.Rotation
        end
        root.CFrame=currentDestination
        root.AssemblyLinearVelocity=Vector3.zero
        root.AssemblyAngularVelocity=Vector3.zero
    end)
    local respawn=LocalPlayer.CharacterAdded:Connect(function() stop(false) end)
    Gui.Destroying:Connect(function() heartbeat:Disconnect();respawn:Disconnect();stop(true) end)
end)()

-- void.cc sections, settings and configuration files.
;(function()
    local Input=game:GetService("UserInputService")
    local Http=game:GetService("HttpService")
    local sections={"Combat","Visuals","Movement","Profile","Configs"}
    local current="Aim"
    local navOf={Aim="Combat",Ragebot="Combat",Visuals="Visuals",Sound="Visuals",KillText="Visuals",Configs="Configs",Keybinds="Configs",Themes="Configs",Profile="Profile"}
    local combatTabs={}
    local rows,nav,fields={},{},{}
    local mapping={CameraToggle="Aim",HoverToggle="Ragebot",PanicTP="Ragebot",Wallbang="Ragebot",ESP="Visuals",Fly="Movement",Jump="Movement",Noclip="Movement",Void="Movement",Orbital="Movement",TornadoToggle="Movement"}
    local defaults=table.clone(settings)
    local binds,listening={},nil
    local bindDefs={{"Hover follow","HoverToggle"},{"Panic V3 TP","PanicTP"},{"Wallbang","Wallbang"},{"Void","Void"},{"Orbital TP","Orbital"}}
    local validBind={}
    for _,def in ipairs(bindDefs) do validBind[def[2]]=true end
    local setAccent,applyPreset,applyCustom,syncThemeUI,refreshBinds
    local function style(button)
        button.BackgroundColor3=Color3.fromRGB(23,23,29)
        button.TextColor3=Color3.fromRGB(225,225,232)
        button.TextSize=10
        button.Font=Enum.Font.Gotham
    end
    for _,object in ipairs(ButtonList:GetChildren()) do
        if object:IsA("TextButton") then
            object:SetAttribute("Section",mapping[object.Name] or "Movement")
            table.insert(rows,object);style(object)
        end
    end
    local function layout()
        local y,column=0,0
        for _,row in ipairs(rows) do
            row.Visible=row:GetAttribute("Section")==current
            if row.Visible then
                if row:GetAttribute("Full") then
                    if column==1 then column=0;y+=30 end
                    local height=row:GetAttribute("H") or 26
                    row.Position=UDim2.fromOffset(0,y)
                    row.Size=UDim2.new(1,-10,0,height)
                    y+=height+4
                else
                    row.Position=UDim2.new(column*0.5,0,0,y)
                    row.Size=UDim2.new(0.5,-10,0,26)
                    if column==1 then column=0;y+=30 else column=1 end
                end
            end
        end
        if column==1 then y+=30 end
        ButtonList.CanvasSize=UDim2.fromOffset(0,y)
        ButtonList.CanvasPosition=Vector2.zero
        local group=navOf[current] or current
        Subtitle.Text=group=="Configs" and "Settings" or group
        for name,button in pairs(combatTabs) do
            button.Visible=navOf[name]==group
            button.TextColor3=name==current and Theme.Accent or Color3.fromRGB(160,160,175)
        end
        for name,button in pairs(nav) do button.TextColor3=name==group and Theme.Accent or Color3.fromRGB(145,145,155) end
    end
    sidebarText:Destroy()
    Sidebar.Size=UDim2.new(0,48,1,-43)
    Sidebar.BackgroundColor3=Color3.fromRGB(14,14,19)
    Subtitle.Position=UDim2.fromOffset(212,8)
    Subtitle.Size=UDim2.fromOffset(150,27)
    ButtonList.Position=UDim2.fromOffset(62,91)
    ButtonList.Size=UDim2.new(1,-72,1,-128)
    Status.Position=UDim2.new(0,62,1,-29)
    Status.Size=UDim2.new(1,-72,0,23)
    Header.BackgroundColor3=Color3.fromRGB(17,17,23)
    for i,name in ipairs(sections) do
        local button=Instance.new("TextButton")
        button.Size=UDim2.new(1,-10,0,34)
        button.Position=UDim2.fromOffset(5,8+(i-1)*38)
        button.Text=({Combat="◎",Visuals="◉",Movement="+",Configs="⚙",Profile="※"})[name];button.TextColor3=Color3.fromRGB(175,175,185);button.BackgroundTransparency=1;button.Font=Enum.Font.Gotham;button.TextSize=18;button.TextScaled=false;button.TextWrapped=false;button.AutoButtonColor=true;button:SetAttribute("NavSection",name);button:SetAttribute("HasIcon",true)
        button.Parent=Sidebar;nav[name]=button
        button.Activated:Connect(function() current=name=="Combat" and "Aim" or name;layout() end)
    end
    local function row(section,label)
        local frame=Instance.new("Frame")
        frame.BackgroundColor3=Color3.fromRGB(21,21,27);frame.BorderSizePixel=0
        frame:SetAttribute("Section",section);frame.Parent=ButtonList
        local text=Instance.new("TextLabel")
        text.Position=UDim2.fromOffset(10,0);text.Size=UDim2.new(1,-65,1,0)
        text.BackgroundTransparency=1;text.Text=label;text.TextColor3=Color3.fromRGB(205,205,216)
        text.Font=Enum.Font.Gotham;text.TextSize=10;text.TextXAlignment=Enum.TextXAlignment.Left;text.TextTruncate=Enum.TextTruncate.AtEnd;text.Parent=frame
        table.insert(rows,frame);return frame,text
    end
    local function number(section,label,key,min,max)
        local frame=row(section,label)
        local box=Instance.new("TextBox")
        box.Size=UDim2.fromOffset(52,20);box.Position=UDim2.new(1,-58,0,3)
        box.BackgroundColor3=Color3.fromRGB(33,33,41);box.TextColor3=Theme.Light
        box.TextSize=10;box.Font=Enum.Font.Gotham;box.ClearTextOnFocus=false;box.Text=tostring(settings[key]);box.Parent=frame
        fields[key]=box
        box.FocusLost:Connect(function()
            local value=tonumber(box.Text)
            if value and value==value then settings[key]=math.clamp(value,min,max) end
            if settings.PanicMax<settings.PanicMin then settings.PanicMax=settings.PanicMin end
            box.Text=tostring(settings[key])
        end)
    end
    local function option(section,label,key)
        local frame=row(section,label)
        local button=Instance.new("TextButton")
        button.Size=UDim2.fromOffset(52,20);button.Position=UDim2.new(1,-58,0,3);style(button);button.Parent=frame
        fields[key]=button
        local function refresh() button.Text=settings[key] and "ON" or "OFF" end
        button.Activated:Connect(function() settings[key]=not settings[key];refresh() end);refresh()
    end
    local function action(section,label,callback)
        local button=Instance.new("TextButton");button.Text=label;style(button);button.BorderSizePixel=0
        button:SetAttribute("Section",section);button.Parent=ButtonList;table.insert(rows,button)
        button.Activated:Connect(callback);return button
    end
    number("Aim","FOV radius (pixels)","FOV",20,600)
    number("Aim","Smoothing (1 = instant)","Smooth",0.01,1)
    number("Aim","Prediction (seconds)","Prediction",0,0.5)
option("Aim","Wall check","WallCheck")
    local note=row("Aim","Aimbot: hold right mouse to aim at the head")
    note:FindFirstChildOfClass("TextLabel").Size=UDim2.new(1,-20,1,0)
    number("Ragebot","Panic minimum distance","PanicMin",1,250)
    number("Ragebot","Panic maximum distance","PanicMax",1,300)
    number("Ragebot","Panic interval (seconds)","PanicInterval",0.1,3)
    option("Visuals","Through walls","ESPThroughWalls");option("Visuals","Include teammates","ESPTeam");option("Visuals","Outline highlight","ESPBox");option("Visuals","Box","ESPFrame");option("Visuals","Tracers","ESPTracers")
    -- SOUND tab (inside Visuals): plays shot sounds on left click / while holding left click
    option("Sound","Boneclaw rifle sound","ShootSound")
    option("Sound","Soul pistols sound","PistolSound")
    option("Sound","AKEY-47 sound","AK47Sound")
    option("Sound","Pearl rifle sound","PearlSound")
    number("Sound","Volume (0-3)","SoundVolume",0,3)
    number("Sound","Hold repeat delay (sec)","SoundDelay",0.03,1)
    do
        local volumeNote,volumeLabel=row("Sound","Must turn your game volume for RIVALS to 0 to hear the sounds perfectly.")
        volumeNote:SetAttribute("Full",true);volumeNote:SetAttribute("H",34)
        volumeLabel.Size=UDim2.new(1,-20,1,0)
        volumeLabel.TextWrapped=true;volumeLabel.TextTruncate=Enum.TextTruncate.None
        volumeLabel.TextColor3=Theme.Light
    end
    do
        local SoundService=game:GetService("SoundService")
        local holding=false
        local holdId=0
        local pistolCooldown=0

        local function make(id,vol,pitch)
            local sound=Instance.new("Sound")
            sound.SoundId=id
            sound.Volume=vol*settings.SoundVolume
            sound.PlaybackSpeed=pitch
            sound.Parent=SoundService
            sound.Ended:Once(function() sound:Destroy() end)
            sound:Play()
            task.delay(5,function() if sound.Parent then sound:Destroy() end end)
        end
        local function anySound() return settings.ShootSound or settings.PistolSound or settings.AK47Sound or settings.PearlSound end
        local function playShot()
            if settings.PearlSound then
                make("rbxassetid://13087362838",1,2.4+0.2*math.random())
                make("rbxassetid://13087362838",0.5,1+0.2*math.random())
                make("rbxassetid://126250530419268",0.875,0.9+0.1*math.random())
            end
            if settings.AK47Sound then
                make("rbxassetid://17662574783",0.875,1+0.2*math.random())
                make("rbxassetid://90757583550672",0.4,2+0.2*math.random())
                make("rbxassetid://110122962237431",1.25,1+0.1*math.random())
            end
            if settings.ShootSound then
                make("rbxassetid://111386960247596",0.875,1+0.2*math.random())
                make("rbxassetid://104731232227748",0.5,1.75+0.25*math.random())
            end
            if settings.PistolSound and tick()>=pistolCooldown then
                pistolCooldown=tick()+0.05
                make("rbxassetid://120386834342865",0.625,1+0.2*math.random())
                make("rbxassetid://132138482130551",0.625,1+0.2*math.random())
            end
        end

        local sConns={}
        sConns[#sConns+1]=Input.InputBegan:Connect(function(input,processed)
            if processed or input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
            if not anySound() then return end
            holding=true
            holdId+=1
            local myId=holdId
            task.spawn(function()
                while holding and holdId==myId and anySound() and Gui.Parent do
                    playShot()
                    task.wait(math.max(0.03,settings.SoundDelay))
                end
            end)
        end)
        sConns[#sConns+1]=Input.InputEnded:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 then holding=false end
        end)
        sConns[#sConns+1]=Input.WindowFocusReleased:Connect(function() holding=false end)
        Gui.Destroying:Connect(function()
            holding=false
            for _,c in ipairs(sConns) do c:Disconnect() end
        end)
    end
    -- KILL TEXT tab (inside Visuals): replaces the on-screen elimination text with your own
    option("KillText","Custom kill text","KillTextOn")
    option("KillText","Show username","KillShowName")
    option("KillText","Custom color","KillColorOn")
    do
        local textRow=row("KillText","Text ({name} victim, {me} you)")
        textRow:SetAttribute("Full",true);textRow:SetAttribute("H",26)
        local box=Instance.new("TextBox")
        box.Size=UDim2.fromOffset(150,20);box.Position=UDim2.new(1,-156,0,3)
        box.BackgroundColor3=Color3.fromRGB(33,33,41);box.TextColor3=Theme.Light
        box.TextSize=10;box.Font=Enum.Font.Gotham;box.ClearTextOnFocus=false
        box.Text=settings.KillTextValue;box.Parent=textRow
        fields.KillTextValue=box
        box.FocusLost:Connect(function()
            local value=box.Text:sub(1,40)
            if #value<1 then value="void.cc owns {name}" end
            settings.KillTextValue=value;box.Text=value
        end)
        local colorRow=row("KillText","Text color (hex)")
        colorRow:SetAttribute("Full",true);colorRow:SetAttribute("H",26)
        local swatch=Instance.new("Frame")
        swatch.Size=UDim2.fromOffset(20,20);swatch.Position=UDim2.new(1,-26,0,3);swatch.BorderSizePixel=0;swatch.Parent=colorRow
        local swatchCorner=Instance.new("UICorner");swatchCorner.CornerRadius=UDim.new(0,4);swatchCorner.Parent=swatch
        local colorBox=Instance.new("TextBox")
        colorBox.Size=UDim2.fromOffset(70,20);colorBox.Position=UDim2.new(1,-102,0,3)
        colorBox.BackgroundColor3=Color3.fromRGB(33,33,41);colorBox.TextColor3=Theme.Light
        colorBox.TextSize=10;colorBox.Font=Enum.Font.Gotham;colorBox.ClearTextOnFocus=false;colorBox.Parent=colorRow
        fields.KillColor=colorBox
        local function parseHex(hex)
            hex=tostring(hex):gsub("#","")
            if #hex==6 and hex:match("^%x+$") then
                return Color3.fromRGB(tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5,6),16))
            end
            return nil
        end
        local function refreshSwatch()
            swatch.BackgroundColor3=parseHex(settings.KillColor) or Color3.new(1,1,1)
        end
        refreshSwatch()
        local fontNames={"Default","Arcade","Code","Bangers","Creepster","Fantasy","PermanentMarker","SpecialElite","Antique","Cartoon","Michroma","Oswald","Jura","Sarpanch","Bodoni","Highway","GothamBlack","SourceSansBold","Arial"}
        local fontList={"Default"}
        for _,name in ipairs(fontNames) do
            if name~="Default" and pcall(function() return Enum.Font[name] end) then table.insert(fontList,name) end
        end
        local fontRow=row("KillText","Font (pixel = Arcade)")
        fontRow:SetAttribute("Full",true);fontRow:SetAttribute("H",26)
        local fontButton=Instance.new("TextButton")
        fontButton.Size=UDim2.fromOffset(110,20);fontButton.Position=UDim2.new(1,-116,0,3);style(fontButton)
        fontButton.Parent=fontRow
        fields.KillFont=fontButton
        local function resolveFont()
            local name=settings.KillFont
            if name=="Default" then return nil end
            local ok,font=pcall(function() return Enum.Font[name] end)
            return ok and font or nil
        end
        local noteRow,noteLabel=row("KillText","Replaces text containing 'eliminated' or 'killed'. Turn off to restore.")
        noteRow:SetAttribute("Full",true);noteRow:SetAttribute("H",34)
        noteLabel.Size=UDim2.new(1,-20,1,0);noteLabel.TextWrapped=true;noteLabel.TextTruncate=Enum.TextTruncate.None
        noteLabel.TextColor3=Theme.Light

        local originals,originalFonts,originalColors,lastSet,conns={},{},{},{},{}
        local keywords={"eliminated","killed"}
        local function ours(label)
            return label:IsDescendantOf(Gui) or (PlayerGui:FindFirstChild("VoidCCLoader") and label:IsDescendantOf(PlayerGui.VoidCCLoader))
        end
        local function victimName(text,keyword,index)
            local rest=text:sub(index+#keyword)
            rest=rest:gsub("<[^>]+>",""):gsub("^[%s:%-@]+",""):gsub("[%s!%.]+$","")
            local lowerRest=rest:lower()
            -- exact username / display name match first
            for _,plr in ipairs(Players:GetPlayers()) do
                if plr~=LocalPlayer and (lowerRest==plr.Name:lower() or lowerRest==plr.DisplayName:lower()) then return plr.Name end
            end
            -- otherwise look for any other player's name inside the text
            local lowerText=text:lower()
            for _,plr in ipairs(Players:GetPlayers()) do
                if plr~=LocalPlayer then
                    if (#plr.Name>=3 and lowerText:find(plr.Name:lower(),1,true)) or (#plr.DisplayName>=3 and lowerText:find(plr.DisplayName:lower(),1,true)) then
                        return plr.Name
                    end
                end
            end
            return rest
        end
        local function styleLabel(label)
            local font=resolveFont()
            if font then
                if originalFonts[label]==nil then originalFonts[label]=label.Font end
                label.Font=font
            elseif originalFonts[label] then label.Font=originalFonts[label] end
            local color=settings.KillColorOn and parseHex(settings.KillColor)
            if color then
                if originalColors[label]==nil then originalColors[label]=label.TextColor3 end
                label.TextColor3=color
            elseif originalColors[label] then label.TextColor3=originalColors[label] end
        end
        local function apply(label)
            if not settings.KillTextOn or ours(label) then return end
            local text=label.Text
            if lastSet[label]==text then return end
            local lower=text:lower()
            for _,keyword in ipairs(keywords) do
                local index=lower:find(keyword,1,true)
                if index then
                    if originals[label]==nil then originals[label]=text end
                    local victim=victimName(text,keyword,index)
                    local value=settings.KillTextValue
                    local hasName=value:find("{name}",1,true)~=nil
                    local replaced=value:gsub("{name}",function() return victim end)
                    replaced=replaced:gsub("{me}",function() return LocalPlayer.Name end)
                    if settings.KillShowName and not hasName and victim~="" then replaced=replaced.." "..victim end
                    lastSet[label]=replaced
                    label.Text=replaced
                    styleLabel(label)
                    return
                end
            end
        end
        local function watch(object)
            if not object:IsA("TextLabel") or conns[object] then return end
            conns[object]=object:GetPropertyChangedSignal("Text"):Connect(function() apply(object) end)
            apply(object)
        end
        local function restore()
            for label,text in pairs(originals) do
                if label.Parent then label.Text=text end
            end
            for label,font in pairs(originalFonts) do
                if label.Parent then label.Font=font end
            end
            for label,color in pairs(originalColors) do
                if label.Parent then label.TextColor3=color end
            end
            table.clear(originals);table.clear(originalFonts);table.clear(originalColors);table.clear(lastSet)
        end
        local function refreshFontButton()
            fontButton.Text=settings.KillFont
            local font=resolveFont()
            box.Font=font or Enum.Font.Gotham
        end
        fontButton.Activated:Connect(function()
            local index=table.find(fontList,settings.KillFont) or 1
            settings.KillFont=fontList[index%#fontList+1]
            refreshFontButton()
            if settings.KillTextOn then
                for label in pairs(originals) do if label.Parent then styleLabel(label) end end
            end
        end)
        colorBox.Text=settings.KillColor
        colorBox.FocusLost:Connect(function()
            local clean=colorBox.Text:gsub("#",""):upper()
            if parseHex(clean) then settings.KillColor=clean end
            colorBox.Text=settings.KillColor
            refreshSwatch()
            if settings.KillTextOn then
                for label in pairs(originals) do if label.Parent then styleLabel(label) end end
            end
        end)
        refreshFontButton()
        for _,object in ipairs(PlayerGui:GetDescendants()) do watch(object) end
        local addConn=PlayerGui.DescendantAdded:Connect(watch)
        local wasOn=false
        local wasColor=settings.KillColorOn
        task.spawn(function()
            while Gui.Parent do
                if settings.KillColorOn~=wasColor then
                    wasColor=settings.KillColorOn
                    for label in pairs(originals) do if label.Parent then styleLabel(label) end end
                end
                refreshSwatch()
                if settings.KillTextOn~=wasOn then
                    wasOn=settings.KillTextOn
                    if wasOn then
                        for label in pairs(conns) do if label.Parent then apply(label) end end
                    else
                        restore()
                    end
                end
                task.wait(0.25)
            end
        end)
        Gui.Destroying:Connect(function()
            addConn:Disconnect()
            for _,c in pairs(conns) do c:Disconnect() end
            restore()
        end)
    end
    number("Movement","Fly speed","FlySpeed",5,120)
    number("Movement","Infinite jump velocity","JumpVelocity",20,80)
    -- Config manager: expandable saved-config picker with explicit Load/Delete actions.
    local configPanel=row("Configs","")
    configPanel:SetAttribute("Full",true);configPanel:SetAttribute("H",154)
    configPanel.BackgroundColor3=Color3.fromRGB(19,19,26)
    local panelCorner=Instance.new("UICorner");panelCorner.CornerRadius=UDim.new(0,7);panelCorner.Parent=configPanel
    local panelStroke=Instance.new("UIStroke");panelStroke.Color=Color3.fromRGB(48,48,61);panelStroke.Thickness=1;panelStroke.Parent=configPanel
    local panelTitle=Instance.new("TextLabel");panelTitle.Position=UDim2.fromOffset(9,5);panelTitle.Size=UDim2.new(1,-18,0,16);panelTitle.BackgroundTransparency=1
    panelTitle.Text="CONFIG MANAGER";panelTitle.TextColor3=Theme.Accent;panelTitle.Font=Enum.Font.GothamBold;panelTitle.TextSize=11;panelTitle.TextXAlignment=Enum.TextXAlignment.Left;panelTitle.Parent=configPanel
    local configName=Instance.new("TextBox");configName.Position=UDim2.fromOffset(9,25);configName.Size=UDim2.new(1,-18,0,22)
    configName.Text="default";configName.PlaceholderText="Name your config";configName.ClearTextOnFocus=false;configName.TextSize=10;configName.Font=Enum.Font.Gotham
    configName.BackgroundColor3=Color3.fromRGB(30,30,39);configName.TextColor3=Color3.new(1,1,1);configName.BorderSizePixel=0;configName.Parent=configPanel
    local nameCorner=Instance.new("UICorner");nameCorner.CornerRadius=UDim.new(0,5);nameCorner.Parent=configName
    local function makeConfigButton(text,x,y,w,parent)
        local b=Instance.new("TextButton");b.Position=UDim2.fromOffset(x,y);b.Size=UDim2.new(w,0,0,25);b.BackgroundColor3=Color3.fromRGB(31,31,41);b.BorderSizePixel=0
        b.Text=text;b.TextColor3=Color3.fromRGB(235,235,242);b.TextSize=10;b.Font=Enum.Font.GothamMedium;b.AutoButtonColor=true;b.Parent=parent
        local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,5);c.Parent=b;return b
    end
    local dropdown=makeConfigButton("Saved configs (0)",9,51,1,configPanel)
    dropdown.Size=UDim2.new(1,-18,0,23)
    local listFrame=Instance.new("ScrollingFrame");listFrame.Position=UDim2.fromOffset(9,77);listFrame.Size=UDim2.new(1,-18,0,45);listFrame.BackgroundColor3=Color3.fromRGB(14,14,19);listFrame.BorderSizePixel=0;listFrame.ScrollBarThickness=3;listFrame.ScrollBarImageColor3=Theme.Accent;listFrame.CanvasSize=UDim2.fromOffset(0,0);listFrame.Visible=false;listFrame.Parent=configPanel
    local listCorner=Instance.new("UICorner");listCorner.CornerRadius=UDim.new(0,5);listCorner.Parent=listFrame
    local selectedLabel=Instance.new("TextLabel");selectedLabel.Position=UDim2.fromOffset(9,80);selectedLabel.Size=UDim2.new(1,-18,0,15);selectedLabel.BackgroundTransparency=1;selectedLabel.Text="Selected: none";selectedLabel.TextColor3=Color3.fromRGB(165,165,180);selectedLabel.Font=Enum.Font.Gotham;selectedLabel.TextSize=10;selectedLabel.TextXAlignment=Enum.TextXAlignment.Left;selectedLabel.Parent=configPanel
    local saveButton=makeConfigButton("SAVE",9,123,0.32,configPanel)
    local loadButton=makeConfigButton("LOAD",0,123,0.32,configPanel);loadButton.Position=UDim2.new(0.34,0,0,123)
    local deleteButton=makeConfigButton("DELETE",0,123,0.32,configPanel);deleteButton.Position=UDim2.new(0.68,0,0,123);deleteButton.BackgroundColor3=Color3.fromRGB(55,27,35)
    local selectedConfig=nil
    local function configPath(name)
        if #name<1 or #name>32 or name:find("[^%w_-]") then error("Use 1-32 letters, numbers, _ or -") end
        return "kh_config_"..name..".json"
    end
    local function listConfigs()
        local found={}
        if type(listfiles)~="function" then return found end
        local ok,files=pcall(listfiles,".")
        if not ok or type(files)~="table" then return found end
        for _,file in ipairs(files) do
            local base=tostring(file):match("([^/\\]+)$") or tostring(file)
            local name=base:match("^kh_config_([%w_-]+)%.json$")
            if name then table.insert(found,name) end
        end
        table.sort(found,function(a,b) return a:lower()<b:lower() end)
        return found
    end
    local function refreshConfigList()
        for _,child in ipairs(listFrame:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
        local configs=listConfigs()
        for i,name in ipairs(configs) do
            local item=Instance.new("TextButton");item.Position=UDim2.fromOffset(4,(i-1)*25+3);item.Size=UDim2.new(1,-10,0,22);item.BackgroundColor3=name==selectedConfig and Color3.fromRGB(65,31,45) or Color3.fromRGB(26,26,34);item.BorderSizePixel=0
            item.Text="  "..name;item.TextColor3=name==selectedConfig and Theme.Light or Color3.fromRGB(220,220,230);item.TextSize=10;item.Font=Enum.Font.Gotham;item.TextXAlignment=Enum.TextXAlignment.Left;item.Parent=listFrame
            local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,4);corner.Parent=item
            item.Activated:Connect(function() selectedConfig=name;configName.Text=name;selectedLabel.Text="Selected: "..name;dropdown.Text=name;refreshConfigList() end)
        end
        listFrame.CanvasSize=UDim2.fromOffset(0,#configs*25+6)
        if #configs==0 then
            local empty=Instance.new("TextLabel");empty.Size=UDim2.new(1,-8,0,28);empty.Position=UDim2.fromOffset(4,3);empty.BackgroundTransparency=1;empty.Text="No saved configs found";empty.TextColor3=Color3.fromRGB(135,135,150);empty.Font=Enum.Font.Gotham;empty.TextSize=10;empty.Parent=listFrame
        end
        dropdown.Text="▾  "..(selectedConfig or ("Saved configs ("..#configs..")"))
    end
    dropdown.Activated:Connect(function() listFrame.Visible=not listFrame.Visible;refreshConfigList() end)
    local safeToggleNames={"CameraToggle","ESP"}
    local function refreshFields()
        for key,object in pairs(fields) do object.Text=type(settings[key])=="boolean" and (settings[key] and "ON" or "OFF") or tostring(settings[key]) end
    end
    local function saveSelectedConfig()
        local name=configName.Text;local path=configPath(name)
        assert(type(writefile)=="function","File saving is unavailable")
        local states={}
        for _,toggleName in ipairs(safeToggleNames) do local b=ButtonList:FindFirstChild(toggleName);states[toggleName]=b and b.Text:find(": ON",1,true)~=nil or false end
        local bindData={};for id,key in pairs(binds) do bindData[id]=key.Name end
        local data={version=1,settings=settings,toggles=states,binds=bindData,theme={name=Theme.Name,accent={math.floor(Theme.Accent.R*255+0.5),math.floor(Theme.Accent.G*255+0.5),math.floor(Theme.Accent.B*255+0.5)}}}
        writefile(path,Http:JSONEncode(data));selectedConfig=name;selectedLabel.Text="Selected: "..name;refreshConfigList();Status.Text="Saved config: "..name
    end
    saveButton.Activated:Connect(function() local ok,err=pcall(saveSelectedConfig);if not ok then Status.Text="Save failed: "..tostring(err) end end)
    loadButton.Activated:Connect(function()
        local ok,err=pcall(function()
            local name=selectedConfig or configName.Text;local path=configPath(name);assert(type(readfile)=="function","File loading is unavailable")
            local data=Http:JSONDecode(readfile(path));assert(type(data)=="table" and data.version==1 and type(data.settings)=="table","Invalid config")
            local limits={FOV={20,600},Smooth={0.01,1},Prediction={0,0.5},FlySpeed={5,120},JumpVelocity={20,80},PanicMin={1,250},PanicMax={1,300},PanicInterval={0.1,3},SoundVolume={0,3},SoundDelay={0.03,1}}
            for key,value in pairs(data.settings) do if type(value)==type(defaults[key]) then if limits[key] and value==value then settings[key]=math.clamp(value,limits[key][1],limits[key][2]) elseif type(value)=="boolean" then settings[key]=value elseif type(value)=="string" then settings[key]=value:sub(1,40) end end end
            settings.PanicMax=math.max(settings.PanicMin,settings.PanicMax);refreshFields()
            if type(data.binds)=="table" then table.clear(binds);for id,keyName in pairs(data.binds) do if validBind[id] and type(keyName)=="string" then local good,key=pcall(function() return Enum.KeyCode[keyName] end);if good and key and key~=Enum.KeyCode.H then binds[id]=key end end end;refreshBinds() end
            if type(data.theme)=="table" and type(data.theme.accent)=="table" then local a=data.theme.accent;if type(a[1])=="number" and type(a[2])=="number" and type(a[3])=="number" then applyCustom(Color3.fromRGB(math.clamp(a[1],0,255),math.clamp(a[2],0,255),math.clamp(a[3],0,255))) end elseif type(data.theme)=="string" then applyPreset(data.theme) end
            for _,toggleName in ipairs(safeToggleNames) do local b=ButtonList:FindFirstChild(toggleName);local wanted=type(data.toggles)=="table" and data.toggles[toggleName];if b and type(wanted)=="boolean" and wanted~=(b.Text:find(": ON",1,true)~=nil) then b.ApplyToggle:Fire() end end
            selectedConfig=name;configName.Text=name;selectedLabel.Text="Selected: "..name;refreshConfigList();Status.Text="Loaded config: "..name
        end)
        if not ok then Status.Text="Load failed: "..tostring(err) end
    end)
    deleteButton.Activated:Connect(function()
        local ok,err=pcall(function()
            local name=selectedConfig or configName.Text;local path=configPath(name);assert(type(isfile)=="function" and type(delfile)=="function","Config deletion is unavailable")
            assert(isfile(path),"Config does not exist: "..name)
            -- Two-click confirmation avoids accidental removal.
            if deleteButton:GetAttribute("ConfirmName")~=name then deleteButton:SetAttribute("ConfirmName",name);deleteButton.Text="Confirm delete?";Status.Text="Click DELETE again to remove "..name;return end
            delfile(path);selectedConfig=nil;deleteButton:SetAttribute("ConfirmName",nil);deleteButton.Text="DELETE";selectedLabel.Text="Selected: none";configName.Text="default";refreshConfigList();Status.Text="Deleted config: "..name
        end)
        if not ok then deleteButton.Text="DELETE";deleteButton:SetAttribute("ConfirmName",nil);Status.Text="Delete failed: "..tostring(err) end
    end)
    refreshConfigList()
    action("Configs","RESET SETTINGS",function()
        for key,value in pairs(defaults) do settings[key]=value end
        table.clear(binds);refreshBinds();applyPreset("Pink")
        refreshFields();Status.Text="Settings, keybinds and theme reset"
    end)
    option("Configs","Hide watermark","HideWatermark")
    -- invisible spacer so the panic button starts on its own row below Hide watermark
    local spacer=Instance.new("Frame");spacer.BackgroundTransparency=1;spacer.BorderSizePixel=0
    spacer:SetAttribute("Section","Configs");spacer.Parent=ButtonList;table.insert(rows,spacer)
    -- Panic mode: destroying the GUI fires every feature's cleanup (fly, ESP, aim, noclip, tornado, etc.)
    local panic=action("Configs","PANIC MODE - CLOSE SCRIPT",function() Gui:Destroy() end)
    panic.TextColor3=Theme.Accent;panic.Font=Enum.Font.GothamBold
    -- Shared builders for the Keybinds and Themes tabs --------------------------------
    local function fullRow(section,height,transparent)
        local frame=Instance.new("Frame")
        frame.BackgroundColor3=Color3.fromRGB(21,21,27);frame.BorderSizePixel=0
        if transparent then frame.BackgroundTransparency=1 end
        frame:SetAttribute("Section",section);frame:SetAttribute("Full",true);frame:SetAttribute("H",height)
        frame.Parent=ButtonList;table.insert(rows,frame)
        if not transparent then local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,5);c.Parent=frame end
        return frame
    end
    local function makeLabel(parent,text,x,y,w,h,size,color,font,align)
        local l=Instance.new("TextLabel")
        l.BackgroundTransparency=1;l.Position=UDim2.fromOffset(x,y);l.Size=UDim2.fromOffset(w,h)
        l.Text=text;l.TextSize=size;l.TextColor3=color;l.Font=font
        l.TextXAlignment=align or Enum.TextXAlignment.Left;l.Parent=parent
        return l
    end
    local function round(object,radius)
        local c=Instance.new("UICorner");c.CornerRadius=radius;c.Parent=object
    end
    local function addStroke(object,color,thickness)
        local st=Instance.new("UIStroke");st.Color=color;st.Thickness=thickness;st.Parent=object
        return st
    end
    local GRAY=Color3.fromRGB(150,150,165)

    -- THEMES tab: presets + your own color --------------------------------------------
    local presets={
        {"Pink",Color3.fromRGB(255,79,109),Color3.fromRGB(255,125,150),Color3.fromRGB(110,40,62)},
        {"Blue",Color3.fromRGB(80,140,255)},{"Purple",Color3.fromRGB(165,105,255)},
        {"Green",Color3.fromRGB(70,210,130)},{"Orange",Color3.fromRGB(255,150,60)},
    }
    local function hex(color)
        return string.format("#%02X%02X%02X",math.floor(color.R*255+0.5),math.floor(color.G*255+0.5),math.floor(color.B*255+0.5))
    end
    local function near(a,b) return math.abs(a.R-b.R)<0.012 and math.abs(a.G-b.G)<0.012 and math.abs(a.B-b.B)<0.012 end

    local presetRow=fullRow("Themes",84)
    makeLabel(presetRow,"PRESETS",12,8,120,14,10,Theme.Accent,Enum.Font.GothamBold)
    local swatches={}
    for i,preset in ipairs(presets) do
        local cell=Instance.new("Frame")
        cell.BackgroundTransparency=1;cell.Position=UDim2.new((i-1)*0.2,0,0,26);cell.Size=UDim2.new(0.2,0,0,54);cell.Parent=presetRow
        local dot=Instance.new("TextButton")
        dot.Text="";dot.AutoButtonColor=false;dot.BorderSizePixel=0;dot.BackgroundColor3=preset[2]
        dot.AnchorPoint=Vector2.new(0.5,0);dot.Position=UDim2.new(0.5,0,0,0);dot.Size=UDim2.fromOffset(30,30)
        dot:SetAttribute("NoTheme",true);dot.Parent=cell
        round(dot,UDim.new(1,0))
        local ring=addStroke(dot,Color3.new(1,1,1),2);ring.Transparency=1
        local name=makeLabel(cell,preset[1],0,34,0,14,9,GRAY,Enum.Font.GothamMedium,Enum.TextXAlignment.Center)
        name.Size=UDim2.new(1,0,0,14)
        swatches[i]={ring=ring}
        dot.Activated:Connect(function() applyPreset(preset[1]) end)
    end

    local customRow=fullRow("Themes",124)
    makeLabel(customRow,"CUSTOM COLOR",12,8,140,14,10,Theme.Accent,Enum.Font.GothamBold)
    local preview=Instance.new("Frame")
    preview.AnchorPoint=Vector2.new(1,0);preview.Position=UDim2.new(1,-98,0,6);preview.Size=UDim2.fromOffset(22,22)
    preview.BorderSizePixel=0;preview.BackgroundColor3=Theme.Accent;preview:SetAttribute("NoTheme",true);preview.Parent=customRow
    round(preview,UDim.new(0,5))
    local hexBox=Instance.new("TextBox")
    hexBox.AnchorPoint=Vector2.new(1,0);hexBox.Position=UDim2.new(1,-12,0,6);hexBox.Size=UDim2.fromOffset(78,22)
    hexBox.BackgroundColor3=Color3.fromRGB(33,33,41);hexBox.BorderSizePixel=0;hexBox.TextColor3=Color3.new(1,1,1)
    hexBox.TextSize=11;hexBox.Font=Enum.Font.GothamMedium;hexBox.ClearTextOnFocus=false;hexBox.Text=hex(Theme.Accent)
    hexBox.PlaceholderText="#RRGGBB";hexBox.Parent=customRow
    round(hexBox,UDim.new(0,5))
    local rgb={255,79,109}
    local sliderParts={}
    local dragging=nil
    local keepRaw=false
    local channelColors={Color3.fromRGB(235,80,80),Color3.fromRGB(80,205,115),Color3.fromRGB(85,145,255)}
    local function readSlider(index,x)
        local part=sliderParts[index]
        local alpha=math.clamp((x-part.hit.AbsolutePosition.X)/math.max(part.hit.AbsoluteSize.X,1),0,1)
        rgb[index]=math.floor(alpha*255+0.5)
        keepRaw=true
        local ok,err=pcall(applyCustom,Color3.fromRGB(rgb[1],rgb[2],rgb[3]))
        keepRaw=false
        if not ok then Status.Text="Theme error: "..tostring(err) end
    end
    for i,letter in ipairs({"R","G","B"}) do
        local y=38+(i-1)*26
        makeLabel(customRow,letter,12,y,14,18,11,Color3.fromRGB(190,190,205),Enum.Font.GothamBold)
        local hit=Instance.new("TextButton")
        hit.Text="";hit.AutoButtonColor=false;hit.BorderSizePixel=0;hit.BackgroundTransparency=1;hit.Active=true
        hit.Position=UDim2.new(0,34,0,y);hit.Size=UDim2.new(1,-92,0,18);hit.Parent=customRow
        local track=Instance.new("Frame")
        track.BackgroundColor3=Color3.fromRGB(40,40,50);track.BorderSizePixel=0
        track.Position=UDim2.new(0,0,0.5,-3);track.Size=UDim2.new(1,0,0,6);track.Parent=hit
        round(track,UDim.new(1,0))
        local fill=Instance.new("Frame")
        fill.BackgroundColor3=channelColors[i];fill.BorderSizePixel=0;fill.Size=UDim2.fromScale(0,1)
        fill:SetAttribute("NoTheme",true);fill.Parent=track
        round(fill,UDim.new(1,0))
        local knob=Instance.new("Frame")
        knob.AnchorPoint=Vector2.new(0.5,0.5);knob.Position=UDim2.new(0,0,0.5,0);knob.Size=UDim2.fromOffset(12,12)
        knob.BackgroundColor3=Color3.new(1,1,1);knob.BorderSizePixel=0;knob.ZIndex=2;knob.Parent=track
        round(knob,UDim.new(1,0))
        local value=makeLabel(customRow,"0",0,y,36,18,10,GRAY,Enum.Font.GothamMedium,Enum.TextXAlignment.Right)
        value.Position=UDim2.new(1,-48,0,y)
        sliderParts[i]={hit=hit,fill=fill,knob=knob,value=value}
        hit.MouseButton1Down:Connect(function(x)
            dragging=i
            ButtonList.ScrollingEnabled=false
            readSlider(i,x)
        end)
    end
    local dragMove=Input.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
            readSlider(dragging,input.Position.X)
        end
    end)
    local dragEnd=Input.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=nil;ButtonList.ScrollingEnabled=true end
    end)
    Gui.Destroying:Connect(function() dragMove:Disconnect();dragEnd:Disconnect() end)
    hexBox.FocusLost:Connect(function()
        local code=(hexBox.Text:gsub("#",""))
        if #code==6 and code:match("^%x+$") then
            applyCustom(Color3.fromRGB(tonumber(code:sub(1,2),16),tonumber(code:sub(3,4),16),tonumber(code:sub(5,6),16)))
        else
            syncThemeUI()
        end
    end)
    local noteRow=fullRow("Themes",30,true)
    local note2=makeLabel(noteRow,"Very dark or washed-out colors are nudged so the menu stays readable.",4,0,400,30,10,Color3.fromRGB(120,120,135),Enum.Font.Gotham)
    note2.Size=UDim2.new(1,-8,1,0);note2.TextWrapped=true

    syncThemeUI=function()
        local c=Theme.Accent
        if not keepRaw then rgb[1],rgb[2],rgb[3]=math.floor(c.R*255+0.5),math.floor(c.G*255+0.5),math.floor(c.B*255+0.5) end
        preview.BackgroundColor3=c
        hexBox.Text=hex(c)
        for i,part in ipairs(sliderParts) do
            local alpha=rgb[i]/255
            part.fill.Size=UDim2.fromScale(alpha,1)
            part.knob.Position=UDim2.new(alpha,0,0.5,0)
            part.value.Text=tostring(rgb[i])
        end
        for i,preset in ipairs(presets) do swatches[i].ring.Transparency=near(c,preset[2]) and 0 or 1 end
    end
    setAccent=function(accent,light,divider,name)
        light=light or accent:Lerp(Color3.new(1,1,1),0.3)
        divider=divider or accent:Lerp(Color3.fromRGB(16,16,20),0.57)
        local swaps={{Theme.Accent,accent},{Theme.Light,light},{Theme.Divider,divider}}
        local oldHex,newHex=hex(Theme.Accent),hex(accent)
        local function paint(object,property)
            for _,swap in ipairs(swaps) do
                if near(object[property],swap[1]) then object[property]=swap[2];return end
            end
        end
        for _,object in ipairs(Gui:GetDescendants()) do
            if not object:GetAttribute("NoTheme") then
                if object:IsA("GuiObject") then paint(object,"BackgroundColor3") end
                if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                    paint(object,"TextColor3")
                    if object.RichText and oldHex~=newHex then object.Text=object.Text:gsub(oldHex,newHex) end
                end
                if object:IsA("ScrollingFrame") then paint(object,"ScrollBarImageColor3") end
                if object:IsA("UIStroke") then paint(object,"Color") end
                if object:IsA("ImageLabel") or object:IsA("ImageButton") then paint(object,"ImageColor3") end
            end
        end
        Theme.Name,Theme.Accent,Theme.Light,Theme.Divider=name or "Custom",accent,light,divider
        refreshBinds();syncThemeUI()
    end
    applyPreset=function(name)
        for _,preset in ipairs(presets) do
            if preset[1]==name then setAccent(preset[2],preset[3],preset[4],preset[1]);return end
        end
    end
    applyCustom=function(color)
        local h,sat,val=color:ToHSV()
        setAccent(Color3.fromHSV(h,math.clamp(sat,0.3,1),math.clamp(val,0.5,1)))
    end
    syncThemeUI()

    -- KEYBINDS tab ---------------------------------------------------------------------
    local keyNames={LeftControl="LCtrl",RightControl="RCtrl",LeftShift="LShift",RightShift="RShift",LeftAlt="LAlt",RightAlt="RAlt",Return="Enter",Zero="0",One="1",Two="2",Three="3",Four="4",Five="5",Six="6",Seven="7",Eight="8",Nine="9"}
    local groupOf={HoverToggle="RAGEBOT",PanicTP="RAGEBOT",Wallbang="RAGEBOT",Void="TELEPORTS",Orbital="TELEPORTS"}
    local bindWidgets={}
    refreshBinds=function()
        for id,w in pairs(bindWidgets) do
            local key=binds[id]
            if listening==id then
                w.cap.Text="Press key";w.cap.TextColor3=Theme.Accent;w.ring.Color=Theme.Accent
            elseif key then
                w.cap.Text=keyNames[key.Name] or key.Name;w.cap.TextColor3=Color3.new(1,1,1);w.ring.Color=Theme.Accent
            else
                w.cap.Text="None";w.cap.TextColor3=Color3.fromRGB(125,125,140);w.ring.Color=Color3.fromRGB(58,58,70)
            end
            w.clear.Visible=key~=nil and listening~=id
        end
    end
    local infoRow=fullRow("Keybinds",30,true)
    local info=makeLabel(infoRow,"Click a key box, then press a key. Esc or Backspace clears it. H is reserved for the menu.",4,0,400,30,10,Color3.fromRGB(120,120,135),Enum.Font.Gotham)
    info.Size=UDim2.new(1,-8,1,0);info.TextWrapped=true
    local lastGroup
    for _,def in ipairs(bindDefs) do
        local id=def[2]
        if groupOf[id]~=lastGroup then
            lastGroup=groupOf[id]
            local header=fullRow("Keybinds",18,true)
            makeLabel(header,lastGroup,4,2,200,14,10,Theme.Accent,Enum.Font.GothamBold)
        end
        local frame=fullRow("Keybinds",30)
        makeLabel(frame,def[1],12,0,200,30,11,Color3.fromRGB(225,225,232),Enum.Font.GothamMedium)
        local cap=Instance.new("TextButton")
        cap.AnchorPoint=Vector2.new(1,0.5);cap.Position=UDim2.new(1,-38,0.5,0);cap.Size=UDim2.fromOffset(80,22)
        cap.BackgroundColor3=Color3.fromRGB(33,33,41);cap.BorderSizePixel=0;cap.AutoButtonColor=false
        cap.TextSize=11;cap.Font=Enum.Font.GothamBold;cap.Text="None";cap.Parent=frame
        round(cap,UDim.new(0,5))
        local ring=addStroke(cap,Color3.fromRGB(58,58,70),1.2)
        local clear=Instance.new("TextButton")
        clear.AnchorPoint=Vector2.new(1,0.5);clear.Position=UDim2.new(1,-10,0.5,0);clear.Size=UDim2.fromOffset(22,22)
        clear.BackgroundColor3=Color3.fromRGB(33,33,41);clear.BorderSizePixel=0;clear.AutoButtonColor=false
        clear.TextSize=15;clear.Font=Enum.Font.GothamBold;clear.Text="×";clear.TextColor3=Color3.fromRGB(170,170,185);clear.Visible=false;clear.Parent=frame
        round(clear,UDim.new(0,5))
        bindWidgets[id]={cap=cap,ring=ring,clear=clear}
        cap.Activated:Connect(function()
            listening=listening~=id and id or nil
            if listening then Status.Text="Press a key for "..def[1].." (Esc clears)" end
            refreshBinds()
        end)
        clear.Activated:Connect(function() binds[id]=nil;refreshBinds() end)
    end
    refreshBinds()
    local function fireBind(id)
        local button=ButtonList:FindFirstChild(id)
        local signal=button and button:FindFirstChild("ApplyToggle")
        if signal then signal:Fire() end
    end
    local bindInput=Input.InputBegan:Connect(function(input,processed)
        if input.UserInputType~=Enum.UserInputType.Keyboard then return end
        if listening then
            local id=listening;listening=nil
            if input.KeyCode==Enum.KeyCode.Escape or input.KeyCode==Enum.KeyCode.Backspace then
                binds[id]=nil
            elseif input.KeyCode==Enum.KeyCode.H then
                Status.Text="H opens the menu - pick another key"
            else
                for other,key in pairs(binds) do if key==input.KeyCode then binds[other]=nil end end
                binds[id]=input.KeyCode
            end
            refreshBinds()
            return
        end
        if processed or Input:GetFocusedTextBox() then return end
        for id,key in pairs(binds) do
            if key==input.KeyCode then fireBind(id) end
        end
    end)
    Gui.Destroying:Connect(function() bindInput:Disconnect() end)
    -- Watermark: dark pill with an accent dot, the void.cc logo, your name and a live FPS counter.
    local watermark=Instance.new("Frame")
    watermark.Name="Watermark"
    watermark.Position=UDim2.fromOffset(12,8)
    watermark.Size=UDim2.fromOffset(0,34)
    watermark.AutomaticSize=Enum.AutomaticSize.X
    watermark.BackgroundColor3=Color3.fromRGB(16,16,20)
    watermark.BackgroundTransparency=0.06
    watermark.BorderSizePixel=0
    watermark.Parent=Gui
    local wmCorner=Instance.new("UICorner");wmCorner.CornerRadius=UDim.new(0,9);wmCorner.Parent=watermark
    local stroke=Instance.new("UIStroke");stroke.Color=Theme.Accent;stroke.Thickness=1.2;stroke.Transparency=0.3;stroke.Parent=watermark
    local wmPadding=Instance.new("UIPadding");wmPadding.PaddingLeft=UDim.new(0,13);wmPadding.PaddingRight=UDim.new(0,15);wmPadding.Parent=watermark
    local wmLayout=Instance.new("UIListLayout")
    wmLayout.FillDirection=Enum.FillDirection.Horizontal;wmLayout.VerticalAlignment=Enum.VerticalAlignment.Center
    wmLayout.SortOrder=Enum.SortOrder.LayoutOrder;wmLayout.Padding=UDim.new(0,10);wmLayout.Parent=watermark
    local function wmLabel(order,text,size,font)
        local label=Instance.new("TextLabel")
        label.LayoutOrder=order;label.Size=UDim2.new(0,0,1,0);label.AutomaticSize=Enum.AutomaticSize.X
        label.BackgroundTransparency=1;label.RichText=true;label.Text=text
        label.TextColor3=Color3.fromRGB(255,255,255);label.TextSize=size;label.Font=font;label.Parent=watermark
        return label
    end
    local function wmDivider(order)
        local line=Instance.new("Frame")
        line.LayoutOrder=order;line.Size=UDim2.fromOffset(1,16);line.BackgroundColor3=Theme.Divider
        line.BorderSizePixel=0;line.Parent=watermark
    end
    local wmDot=Instance.new("Frame")
    wmDot.LayoutOrder=1;wmDot.Size=UDim2.fromOffset(8,8);wmDot.BackgroundColor3=Theme.Accent;wmDot.BorderSizePixel=0;wmDot.Parent=watermark
    local wmDotCorner=Instance.new("UICorner");wmDotCorner.CornerRadius=UDim.new(1,0);wmDotCorner.Parent=wmDot
    wmLabel(2,'<font color="#FF4F6D">void</font><font color="#FFFFFF">.cc</font>',16,Enum.Font.GothamBold)
    wmDivider(3)
    wmLabel(4,'<font color="#FFFFFF">'..LocalPlayer.Name..'</font>',12,Enum.Font.GothamMedium)
    wmDivider(5)
    local fpsLabel=wmLabel(6,'<font color="#FFFFFF">--</font> <font color="#9A8FA8">FPS</font>',12,Enum.Font.GothamMedium)
    wmDivider(7)
    local executorName="Unknown"
    do
        local getName=identifyexecutor or getexecutorname
        if type(getName)=="function" then
            local ok,name=pcall(getName)
            if ok and type(name)=="string" and #name>0 then executorName=name end
        end
        executorName=executorName:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")
    end
    wmLabel(8,'<font color="#9A8FA8">'..executorName..'</font>',12,Enum.Font.GothamMedium)
    local frames,seconds=0,0
    local fps=RunService.RenderStepped:Connect(function(dt)
        watermark.Visible=not settings.HideWatermark
        frames+=1;seconds+=dt
        if seconds>=0.5 then
            fpsLabel.Text=string.format('<font color="#FFFFFF">%d</font> <font color="#9A8FA8">FPS</font>',math.floor(frames/seconds+0.5))
            frames=0;seconds=0
        end
    end)
    local minimize=Instance.new("TextButton");minimize.Text="—";minimize.Size=UDim2.fromOffset(30,30)
    minimize.Position=UDim2.new(1,-38,0,6);style(minimize);minimize.Parent=Header
    minimize.Activated:Connect(function() Main.Visible=false end)
    watermark.Active=true
    local show=watermark.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then Main.Visible=not Main.Visible end end)
    local keyboard=Input.InputBegan:Connect(function(input,processed) if not processed and input.KeyCode==Enum.KeyCode.H and not Input:GetFocusedTextBox() then Main.Visible=not Main.Visible end end)
    Gui.Destroying:Connect(function()
        fps:Disconnect();show:Disconnect();keyboard:Disconnect()
    end)
    Title.TextColor3=Color3.fromRGB(255,255,255)
    Title.Position=UDim2.fromOffset(12,0)
    Title.Size=UDim2.fromOffset(100,43)
    Title.TextSize=21
    local premium=Instance.new("TextLabel")
    premium.Name="PremiumTag";premium.BackgroundTransparency=1
    premium.Text="- Premium Version";premium.TextColor3=Theme.Accent
    premium.TextSize=11;premium.Font=Enum.Font.GothamBold;premium.TextXAlignment=Enum.TextXAlignment.Left
    local logoW=math.max(Title.TextBounds.X,70)
    local tagW=math.max(premium.TextBounds.X,90)
    premium.Position=UDim2.fromOffset(12+logoW+2,0);premium.Size=UDim2.fromOffset(tagW+2,43)
    premium.Parent=Header
    Subtitle.Position=UDim2.fromOffset(12+logoW+2+tagW+12,8)
    local sideCorner=Instance.new("UICorner");sideCorner.CornerRadius=UDim.new(0,9);sideCorner.Parent=Sidebar
    local sideTop=Instance.new("Frame");sideTop.BorderSizePixel=0;sideTop.Size=UDim2.new(1,0,0,12);sideTop.ZIndex=0;sideTop.Parent=Sidebar
    local sideRight=Instance.new("Frame");sideRight.BorderSizePixel=0;sideRight.Size=UDim2.new(0,12,1,0);sideRight.Position=UDim2.new(1,-12,0,0);sideRight.ZIndex=0;sideRight.Parent=Sidebar
    local function syncSide() sideTop.BackgroundColor3=Sidebar.BackgroundColor3;sideRight.BackgroundColor3=Sidebar.BackgroundColor3 end
    syncSide();Sidebar:GetPropertyChangedSignal("BackgroundColor3"):Connect(syncSide)
    -- square off the header's bottom corners so it joins the body cleanly
    local headerFill=Instance.new("Frame")
    headerFill.BorderSizePixel=0;headerFill.Size=UDim2.new(1,0,0,10);headerFill.Position=UDim2.new(0,0,1,-10)
    headerFill.BackgroundColor3=Header.BackgroundColor3;headerFill.ZIndex=0;headerFill.Parent=Header
    Header:GetPropertyChangedSignal("BackgroundColor3"):Connect(function() headerFill.BackgroundColor3=Header.BackgroundColor3 end)
    Main.BackgroundColor3=Color3.fromRGB(25,25,32)
    Header.BackgroundColor3=Color3.fromRGB(23,23,29)
    Sidebar.BackgroundColor3=Color3.fromRGB(21,21,27)
    local tabSlots={}
    for _,info in ipairs({{"Aim","Aimbot"},{"Ragebot","Ragebot"},{"Visuals","ESP"},{"Sound","Sound"},{"KillText","Kill Text"},{"Configs","Config"},{"Keybinds","Keybinds"},{"Themes","Themes"}}) do
        local groupName=navOf[info[1]]
        tabSlots[groupName]=(tabSlots[groupName] or 0)+1
        local button=Instance.new("TextButton")
        button.Size=UDim2.fromOffset(96,27);button.Position=UDim2.fromOffset(61+(tabSlots[groupName]-1)*98,52)
        button.BackgroundColor3=Color3.fromRGB(29,29,37);button.BorderSizePixel=0
        button.Text=info[2];button.TextSize=10;button.Font=Enum.Font.Gotham;button.Parent=Main
        combatTabs[info[1]]=button
        button.Activated:Connect(function() current=info[1];layout() end)
    end
    -- VOID PROFILE CARD ---------------------------------------------------------
    local profileStartedAt = os.clock()
    local profilePlayer = Players.LocalPlayer
    local profileCard = fullRow("Profile", 146, false)
    profileCard.BackgroundColor3 = Color3.fromRGB(18,18,25)
    -- Draw the border as a dedicated inset overlay. UIStroke on the card itself
    -- can be clipped/offset by the scrolling row container on some screen sizes.
    local cardOutline = Instance.new("Frame")
    cardOutline.Name = "ProfileCardOutline"
    cardOutline.BackgroundTransparency = 1
    cardOutline.BorderSizePixel = 0
    cardOutline.Position = UDim2.fromOffset(1, 1)
    cardOutline.Size = UDim2.new(1, -2, 1, -2)
    cardOutline.ZIndex = 20
    cardOutline.Active = false
    cardOutline.Parent = profileCard
    local outlineCorner = Instance.new("UICorner")
    outlineCorner.CornerRadius = UDim.new(0, 5)
    outlineCorner.Parent = cardOutline
    local cardStroke = Instance.new("UIStroke")
    cardStroke.Name = "ProfileCardStroke"
    cardStroke.Color = Theme.Accent
    cardStroke.Thickness = 1
    cardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cardStroke.Parent = cardOutline
    local avatar = Instance.new("ImageLabel")
    avatar.Name = "ProfileAvatar"
    avatar.Position = UDim2.fromOffset(12,12)
    avatar.Size = UDim2.fromOffset(64,64)
    avatar.BackgroundColor3 = Color3.fromRGB(35,35,44)
    avatar.BorderSizePixel = 0
    avatar.Image = ""
    avatar.Parent = profileCard
    round(avatar, UDim.new(1,0))
    task.spawn(function()
        local ok, imageUrl = pcall(function()
            return Players:GetUserThumbnailAsync(profilePlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
        end)
        if ok and avatar.Parent then avatar.Image = imageUrl end
    end)
    makeLabel(profileCard, "VOID PROFILE", 88, 10, 250, 18, 9, Theme.Accent, Enum.Font.GothamBold)
    makeLabel(profileCard, profilePlayer.DisplayName, 88, 28, 260, 24, 17, Color3.fromRGB(245,245,250), Enum.Font.GothamBold)
    makeLabel(profileCard, "@" .. profilePlayer.Name, 88, 52, 250, 18, 11, Color3.fromRGB(155,155,170), Enum.Font.Gotham)
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "ProfileTitleLabel"
    titleLabel.Position = UDim2.fromOffset(12,88)
    titleLabel.Size = UDim2.new(1,-24,0,25)
    titleLabel.BackgroundColor3 = Color3.fromRGB(30,30,39)
    titleLabel.BorderSizePixel = 0
    titleLabel.Text = profilePlayer.Name == "pawdiedforyou" and "Void Owner" or "Void Member"
    titleLabel.TextColor3 = Color3.fromRGB(235,235,242)
    titleLabel.TextSize = 10
    titleLabel.Font = Enum.Font.Gotham
    titleLabel.Active = false
    titleLabel.Parent = profileCard
    round(titleLabel, UDim.new(0,5))

    local statsRow = fullRow("Profile", 48, false)
    local sessionStat = makeLabel(statsRow, "SESSION", 10, 5, 90, 13, 8, Color3.fromRGB(145,145,160), Enum.Font.GothamBold)
    local sessionValue = makeLabel(statsRow, "00:00", 10, 19, 100, 22, 15, Color3.fromRGB(245,245,250), Enum.Font.GothamBold)
    makeLabel(statsRow, "ACCOUNT AGE", 130, 5, 110, 13, 8, Color3.fromRGB(145,145,160), Enum.Font.GothamBold)
    makeLabel(statsRow, tostring(profilePlayer.AccountAge) .. " days", 130, 19, 130, 22, 14, Color3.fromRGB(245,245,250), Enum.Font.GothamBold)
    makeLabel(statsRow, "ACHIEVEMENTS", 275, 5, 120, 13, 8, Color3.fromRGB(145,145,160), Enum.Font.GothamBold)
    makeLabel(statsRow, "First Session  •  Active", 275, 19, 180, 22, 10, Theme.Accent, Enum.Font.GothamBold)
    task.spawn(function()
        while Gui.Parent and sessionValue.Parent do
            local elapsed = math.max(0, math.floor(os.clock() - profileStartedAt))
            sessionValue.Text = string.format("%02d:%02d", math.floor(elapsed/60), elapsed%60)
            cardStroke.Color = Theme.Accent
            task.wait(1)
        end
    end)

    -- Keep the live session timer accurate while this tab is open.
    nav.Profile.Activated:Connect(function()
        current = "Profile"
        layout()
    end)
    ------------------------------------------------------------------------------

    for _,rowObject in ipairs(rows) do
        rowObject.BackgroundColor3=Color3.fromRGB(29,29,37)
        if rowObject:IsA("TextButton") and rowObject:FindFirstChild("ApplyToggle") then
            local originalLabel=rowObject.Text:match("^(.-):") or rowObject.Text
            local caption=Instance.new("TextLabel")
            caption.BackgroundTransparency=1;caption.Position=UDim2.fromOffset(8,0);caption.Size=UDim2.new(1,-68,1,0)
            caption.Text=originalLabel;caption.TextSize=10;caption.Font=Enum.Font.Gotham;caption.TextColor3=Color3.fromRGB(220,220,230)
            caption.TextXAlignment=Enum.TextXAlignment.Left;caption.Parent=rowObject
            rowObject.TextTransparency=1
            local indicator=Instance.new("TextLabel")
            indicator.Size=UDim2.fromOffset(40,17);indicator.Position=UDim2.new(1,-47,0.5,-8)
            indicator.Font=Enum.Font.Gotham;indicator.TextSize=9;indicator.Parent=rowObject
            local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(1,0);corner.Parent=indicator
            local function update()
                local on=rowObject.Text:find(": ON",1,true)~=nil
                indicator.Text=on and "ON" or "OFF"
                indicator.TextColor3=Color3.new(1,1,1)
                indicator.BackgroundColor3=on and Theme.Accent or Color3.fromRGB(65,65,78)
                rowObject.BackgroundColor3=Color3.fromRGB(29,29,37)
            end
            rowObject:GetPropertyChangedSignal("Text"):Connect(update);update()
        end
    end
    layout()
end)()
