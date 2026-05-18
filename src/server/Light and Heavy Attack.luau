
local Tool = game.StarterPack:FindFirstChild("ClassicSword") or game.Workspace:FindFirstChild("ClassicSword", true)
if not Tool then error("ClassicSword tool not found!") end

local Handle = Tool:WaitForChild("Handle")
local HeavyRemote = Tool:WaitForChild("HeavyAttack")

local Players = game:GetService("Players")
local Debris = game:GetService("Debris")


local DamageValues = {
    BaseDamage = 5,
    SlashDamage = 15, 
    LungeDamage = 35
}
local Damage = DamageValues.BaseDamage

local Grips = {
    Up = CFrame.new(0, 0, -1.7, 0, 0, 1, 1, 0, 0, 0, 1, 0),
    Out = CFrame.new(0, 0, -1.7, 0, 1, 0, 1, 0, 0, 0, 0, -1)
}

local Sounds = {
    Slash = Handle:WaitForChild("SwordSlash"),
    Lunge = Handle:WaitForChild("SwordLunge"),
    Unsheath = Handle:WaitForChild("Unsheath")
}

local ToolEquipped = false
local Character, Player, Humanoid, Torso

Tool.Grip = Grips.Up
Tool.Enabled = true

-- Humanoid Damage Tagging Functions
function TagHumanoid(humanoid, player)
    local Creator_Tag = Instance.new("ObjectValue")
    Creator_Tag.Name = "creator"
    Creator_Tag.Value = player
    Debris:AddItem(Creator_Tag, 2)
    Creator_Tag.Parent = humanoid
end

function UntagHumanoid(humanoid)
    for _, v in pairs(humanoid:GetChildren()) do
        if v:IsA("ObjectValue") and v.Name == "creator" then
            v:Destroy()
        end
    end
end

function CheckIfAlive()
    return (Player and Player.Parent and Character and Character.Parent and Humanoid and Humanoid.Parent and Humanoid.Health > 0 and Torso and Torso.Parent)
end

-- just Hit Detection
function Blow(Hit)
    if not Hit or not Hit.Parent or not CheckIfAlive() or not ToolEquipped then return end
    
    local character = Hit.Parent
    if character == Character then return end 
    
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health == 0 then return end
    
    if Damage == DamageValues.BaseDamage then return end
    
    local player = Players:GetPlayerFromCharacter(character)
    if player and (player == Player or player.Team == Player.Team) then return end
    
    UntagHumanoid(humanoid)
    TagHumanoid(humanoid, Player)
    humanoid:TakeDamage(Damage) 
end

-- Light attcak
function Activated()
    if not Tool.Enabled or not ToolEquipped or not CheckIfAlive() then return end
    Tool.Enabled = false
    
    Damage = DamageValues.SlashDamage
    Sounds.Slash:Play()
    
   --basic animation
    local Anim = Instance.new("StringValue")
    Anim.Name = "toolanim"
    Anim.Value = "Slash"
    Anim.Parent = Tool
    
    task.wait(0.4)
    Damage = DamageValues.BaseDamage
    Tool.Enabled = true
end

function Lunge()
    Damage = DamageValues.LungeDamage
    Sounds.Lunge:Play()
    
    local Anim = Instance.new("StringValue")
    Anim.Name = "toolanim"
    Anim.Value = "Lunge"
    Anim.Parent = Tool
    
    task.wait(0.2)
    Tool.Grip = Grips.Out
    task.wait(0.5)
    Tool.Grip = Grips.Up
    Damage = DamageValues.BaseDamage
end

-- Heavy Attack 
HeavyRemote.OnServerEvent:Connect(function(remotePlayer)
    if not Tool.Enabled or not ToolEquipped or not CheckIfAlive() or remotePlayer ~= Player then return end
    Tool.Enabled = false
    
    Lunge()
    
    task.wait(0.5)
    Tool.Enabled = true
end)

-- Equip and Unequip Management
function Equipped()
    Character = Tool.Parent
    Player = Players:GetPlayerFromCharacter(Character)
    Humanoid = Character:FindFirstChildOfClass("Humanoid")
    Torso = Character:FindFirstChild("Torso") or Character:FindFirstChild("HumanoidRootPart")
    
    if not CheckIfAlive() then return end
    ToolEquipped = true
    Sounds.Unsheath:Play()
end

function Unequipped()
    Tool.Grip = Grips.Up
    ToolEquipped = false
    Damage = DamageValues.BaseDamage
end

Tool.Activated:Connect(Activated)
Tool.Equipped:Connect(Equipped)
Tool.Unequipped:Connect(Unequipped)
Handle.Touched:Connect(Blow)