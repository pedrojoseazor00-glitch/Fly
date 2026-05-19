local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

local flying = false
local noclip = false
local wings = nil

local flySpeed = 100
local moveVector = Vector3.new(0, 0, 0)

-- Crear GUI
local screenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
screenGui.Name = "FlyNoclipMenu"

local frame = Instance.new("Frame", screenGui)
frame.Size = UDim2.new(0, 200, 0, 180)
frame.Position = UDim2.new(0, 10, 0, 10)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true

-- Botón Fly
local flyButton = Instance.new("TextButton", frame)
flyButton.Size = UDim2.new(1, -20, 0, 50)
flyButton.Position = UDim2.new(0, 10, 0, 10)
flyButton.Text = "Activar Fly"
flyButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
flyButton.TextColor3 = Color3.new(1, 1, 1)
flyButton.Font = Enum.Font.SourceSansBold
flyButton.TextSize = 20

-- Botón Noclip
local noclipButton = Instance.new("TextButton", frame)
noclipButton.Size = UDim2.new(1, -20, 0, 50)
noclipButton.Position = UDim2.new(0, 10, 0, 70)
noclipButton.Text = "Activar Noclip"
noclipButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
noclipButton.TextColor3 = Color3.new(1, 1, 1)
noclipButton.Font = Enum.Font.SourceSansBold
noclipButton.TextSize = 20

-- Botón Alas
local wingsButton = Instance.new("TextButton", frame)
wingsButton.Size = UDim2.new(1, -20, 0, 50)
wingsButton.Position = UDim2.new(0, 10, 0, 130)
wingsButton.Text = "Poner Alas"
wingsButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
wingsButton.TextColor3 = Color3.new(1, 1, 1)
wingsButton.Font = Enum.Font.SourceSansBold
wingsButton.TextSize = 20

-- Funciones para Fly
local BodyVelocity, BodyGyro

local function toggleFly(state)
    flying = state
    if flying then
        BodyVelocity = Instance.new("BodyVelocity", rootPart)
        BodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        BodyVelocity.Velocity = Vector3.new(0, 0, 0)

        BodyGyro = Instance.new("BodyGyro", rootPart)
        BodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        BodyGyro.P = 1e4
        BodyGyro.CFrame = rootPart.CFrame
    else
        if BodyVelocity then BodyVelocity:Destroy() BodyVelocity = nil end
        if BodyGyro then BodyGyro:Destroy() BodyGyro = nil end
        humanoid.PlatformStand = false
    end
end

-- Funciones para Noclip
local function toggleNoclip(state)
    noclip = state
    if noclip then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    else
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
end

-- Funciones para Alas
local function createWings()
    if wings then return end
    wings = Instance.new("Part")
    wings.Name = "Wings"
    wings.Size = Vector3.new(6, 4, 1)
    wings.Anchored = false
    wings.CanCollide = false
    wings.Transparency = 0.5
    wings.BrickColor = BrickColor.new("Bright blue")
    wings.Material = Enum.Material.Neon
    wings.Parent = character

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = rootPart
    weld.Part1 = wings
    weld.Parent = wings

    wings.CFrame = rootPart.CFrame * CFrame.new(0, 0, 2)
end

local function removeWings()
    if wings then
        wings:Destroy()
        wings = nil
    end
end

-- Control de movimiento para fly
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if flying then
        if input.KeyCode == Enum.KeyCode.W then
            moveVector = moveVector + Vector3.new(0, 0, -1)
        elseif input.KeyCode == Enum.KeyCode.S then
            moveVector = moveVector + Vector3.new(0, 0, 1)
        elseif input.KeyCode == Enum.KeyCode.A then
            moveVector = moveVector + Vector3.new(-1, 0, 0)
        elseif input.KeyCode == Enum.KeyCode.D then
            moveVector = moveVector + Vector3.new(1, 0, 0)
        elseif input.KeyCode == Enum.KeyCode.Space then
            moveVector = moveVector + Vector3.new(0, 1, 0)
        elseif input.KeyCode == Enum.KeyCode.LeftControl then
            moveVector = moveVector + Vector3.new(0, -1, 0)
        end
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if flying then
        if input.KeyCode == Enum.KeyCode.W then
            moveVector = moveVector - Vector3.new(0, 0, -1)
        elseif input.KeyCode == Enum.KeyCode.S then
            moveVector = moveVector - Vector3.new(0, 0, 1)
        elseif input.KeyCode == Enum.KeyCode.A then
            moveVector = moveVector - Vector3.new(-1, 0, 0)
        elseif input.KeyCode == Enum.KeyCode.D then
            moveVector = moveVector - Vector3.new(1, 0, 0)
        elseif input.KeyCode == Enum.KeyCode.Space then
            moveVector = moveVector - Vector3.new(0, 1, 0)
        elseif input.KeyCode == Enum.KeyCode.LeftControl then
            moveVector = moveVector - Vector3.new(0, -1, 0)
        end
    end
end)

RunService.Heartbeat:Connect(function()
    if flying and BodyVelocity and BodyGyro then
        local cam = workspace.CurrentCamera
        local move = (cam.CFrame.RightVector * moveVector.X) + (cam.CFrame.LookVector * moveVector.Z) + Vector3.new(0, moveVector.Y, 0)
        BodyVelocity.Velocity = move * flySpeed
        BodyGyro.CFrame = cam.CFrame
        humanoid.PlatformStand = true
    end
end)

-- Botones del menú
flyButton.MouseButton1Click:Connect(function()
    toggleFly(not flying)
    flyButton.Text = flying and "Desactivar Fly" or "Activar Fly"
end)

noclipButton.MouseButton1Click:Connect(function()
    toggleNoclip(not noclip)
    noclipButton.Text = noclip and "Desactivar Noclip" or "Activar Noclip"
end)

wingsButton.MouseButton1Click:Connect(function()
    if wings then
        removeWings()
        wingsButton.Text = "Poner Alas"
    else
        createWings()
        wingsButton.Text = "Quitar Alas"
    end
end)
