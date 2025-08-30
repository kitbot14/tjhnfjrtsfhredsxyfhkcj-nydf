local Players = game:GetService("Players")
local player = Players.LocalPlayer
local RunService = game:GetService("RunService")

print("[BanHammer] Script démarré pour", player.Name)

local function createBanHammer()
    print("[BanHammer] Création du BanHammer...")

    if player.Backpack:FindFirstChild("BanHammer") or (player.Character and player.Character:FindFirstChild("BanHammer")) then
        print("[BanHammer] Le joueur a déjà le BanHammer.")
        return
    end

    local tool = Instance.new("Tool")
    tool.Name = "BanHammer"
    tool.RequiresHandle = true
    tool.CanBeDropped = false
    tool.ToolTip = "Le marteau du Ban"

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(1.5,5,1.5)
    handle.BrickColor = BrickColor.new("Really red")
    handle.Material = Enum.Material.Metal
    handle.Reflectance = 0.3
    handle.Parent = tool

    -- Ajout de détails (ex: un petit cylindre comme tête du marteau)
    local head = Instance.new("Part")
    head.Name = "Head"
    head.Size = Vector3.new(3,1.5,1.5)
    head.BrickColor = BrickColor.new("Bright yellow")
    head.Material = Enum.Material.Neon
    head.Parent = tool
    head.CFrame = handle.CFrame * CFrame.new(0, 3, 0)

    -- Weld le head au handle pour qu'ils bougent ensemble
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = handle
    weld.Part1 = head
    weld.Parent = handle

    tool.Parent = player.Backpack
    print("[BanHammer] BanHammer donné au joueur", player.Name)

    -- Fonction pour jouer une animation simple quand on tue un joueur
    local function playKillAnimation(position)
        -- Effet de particules à la position de la kill
        local particle = Instance.new("ParticleEmitter")
        particle.Color = ColorSequence.new{
            ColorSequenceKeypoint.new(0, Color3.new(1,0,0)),
            ColorSequenceKeypoint.new(1, Color3.new(1,1,0))
        }
        particle.LightEmission = 0.7
        particle.Size = NumberSequence.new(2)
        particle.Texture = "rbxassetid://243660364" -- effet feu
        particle.Lifetime = NumberRange.new(1)
        particle.Rate = 100
        particle.Speed = NumberRange.new(5)
        particle.Parent = workspace.Terrain
        particle.EmissionDirection = Enum.NormalId.Top

        local part = Instance.new("Part")
        part.Anchored = true
        part.CanCollide = false
        part.Size = Vector3.new(1,1,1)
        part.Transparency = 1
        part.CFrame = CFrame.new(position)
        part.Parent = workspace

        particle.Parent = part

        -- On active les particules pendant 1 seconde puis on nettoie
        wait(1)
        part:Destroy()
    end

    -- Fonction qui change la couleur du marteau rapidement (flash)
    local function flashHandle()
        local originalColor = handle.BrickColor
        for i = 1, 3 do
            handle.BrickColor = BrickColor.new("Bright yellow")
            wait(0.15)
            handle.BrickColor = originalColor
            wait(0.15)
        end
    end

    tool.Handle.Touched:Connect(function(hit)
        local hitCharacter = hit.Parent
        if hitCharacter and hitCharacter ~= player.Character then
            local humanoid = hitCharacter:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then
                local victimPlayer = Players:GetPlayerFromCharacter(hitCharacter)
                if victimPlayer then
                    print("[BanHammer] Joueur touché :", victimPlayer.Name, "- Kill et Kick en cours")
                    humanoid.Health = 0
                    flashHandle()
                    playKillAnimation(hit.Position)
                    wait(0.1)
                    victimPlayer:Kick("Vous avez été banni pour avoir été frappé par le BanHammer.")
                end
            end
        end
    end)
end

player.CharacterAdded:Connect(function()
    wait(1)
    print("[BanHammer] Nouveau personnage chargé")
    createBanHammer()
end)

if player.Character then
    wait(1)
    print("[BanHammer] Personnage déjà présent au lancement")
    createBanHammer()
end
