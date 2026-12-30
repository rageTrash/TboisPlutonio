local Mod = CAT_ASTROPHE
local Enemies = {
    ENT_TYPE = Isaac.GetEntityTypeByName("Moron 1"),
    M_ISAAC = Isaac.GetEntityVariantByName("Moron 1"),
    M_TROLL = Isaac.GetEntityVariantByName("Moron 2"),
    M_CHAIN_RIGHT = Isaac.GetEntityVariantByName("Moron 3 (1)"),
    M_CHAIN_LEFT = Isaac.GetEntityVariantByName("Moron 3 (2)"),
    M_CHAIN_PIECE = Isaac.GetEntityVariantByName("Moron 3 (3)"),
    M_SPIT = Isaac.GetEntityVariantByName("Moron 4"),
    M_SPEED = Isaac.GetEntityVariantByName("Moron 5"),
    M_SCREAM = Isaac.GetEntityVariantByName("Moron 6"),
    M_GUSHING = Isaac.GetEntityVariantByName("Moron 7"),
    M_BAD_LOOK = Isaac.GetEntityVariantByName("Moron 8"),
    M_VOMIT = Isaac.GetEntityVariantByName("Moron 9"),
}
Mod.Character.LUCKY.Enemies = Enemies

local FORCE_ENTFLAGS = EntityFlag.FLAG_NO_STATUS_EFFECTS | EntityFlag.FLAG_NO_TARGET | EntityFlag.FLAG_NO_KNOCKBACK | EntityFlag.FLAG_NO_PHYSICS_KNOCKBACK | EntityFlag.FLAG_NO_QUERY | EntityFlag.FLAG_NO_PLAYER_CONTROL | EntityFlag.FLAG_NO_SPIKE_DAMAGE
local Morons = {
    [Enemies.M_ISAAC] = true,
    [Enemies.M_TROLL] = true,
    [Enemies.M_CHAIN_RIGHT] = true,
    [Enemies.M_CHAIN_LEFT] = true,
    [Enemies.M_CHAIN_PIECE] = true,
    [Enemies.M_SPIT] = true,
    [Enemies.M_SPEED] = true,
    [Enemies.M_SCREAM] = true,
    [Enemies.M_GUSHING] = true,
    [Enemies.M_BAD_LOOK] = true,
    [Enemies.M_VOMIT] = true,
}
local ATTACKCOLOR = Color(1, 0.8, 0.8, 1, 0.24, 0,0)
local VULNERABLECOLOR = Color(0.5, 0.5, 1, 1, 0,0, 0.3)

local BulletParam = ProjectileParams()
BulletParam.BulletFlags = ProjectileFlags.NO_WALL_COLLIDE
BulletParam.Variant = ProjectileVariant.PROJECTILE_NORMAL
BulletParam.GridCollision = false
BulletParam.FallingSpeedModifier = -4
BulletParam.FallingAccelModifier = 0.23

local ENEMIESCONST = {
    SHOOT_SPEED = Vector(12,0),
    MOVE_SPEED = Vector(14,0),

    TROLL_TIME = 90,
    TROLL_COOL = 0,

    SPITTER_COOL = 105,
}

function Enemies:IsMoron(npcVar) return Morons[npcVar] == true end


Mod:AddCallback(ModCallbacks.MC_POST_NPC_INIT, function(_, npc)
    local var = npc.Variant
    local sprite = npc:GetSprite()

    if Enemies:IsMoron(var) then
        npc:AddEntityFlags(FORCE_ENTFLAGS)
    end

    if var == Enemies.M_ISAAC then

    elseif var == Enemies.M_TROLL then
        sprite:Play("TeleportIn", true)
        npc.State = NpcState.STATE_APPEAR
        npc.EntityCollisionClass = EntityCollisionClass.ENTCOLL_NONE
        npc.ProjectileCooldown = ENEMIESCONST.TROLL_TIME

    elseif var == Enemies.M_CHAIN_RIGHT then
    elseif var == Enemies.M_CHAIN_LEFT then
    elseif var == Enemies.M_CHAIN_PIECE then
    elseif var == Enemies.M_SPIT then
        sprite:SetOverlayRenderPriority(false)
        sprite:PlayOverlay("Idle")
        npc.ProjectileCooldown = ENEMIESCONST.SPITTER_COOL
        npc.State = NpcState.STATE_MOVE

        local angle = (game:GetRoom():GetCenterPos() - npc.Position):GetAngleDegrees()
        npc.Velocity = ENEMIESCONST.MOVE_SPEED:Rotated(angle + Mod:RandomFloat(-20, 20))

    elseif var == Enemies.M_SPEED then
    elseif var == Enemies.M_SCREAM then
    elseif var == Enemies.M_GUSHING then
    elseif var == Enemies.M_BAD_LOOK then
    elseif var == Enemies.M_VOMIT then
    end

end, Enemies.ENT_TYPE)

Mod:AddCallback(ModCallbacks.MC_NPC_UPDATE, function(_, npc)
    local var = npc.Variant
    local sprite = npc:GetSprite()
    local state = npc.State

    if Enemies:IsMoron(var) then
        npc:AddEntityFlags(FORCE_ENTFLAGS)
        
        if state == NpcState.STATE_IDLE or var == Enemies.M_CHAIN_RIGHT or var == Enemies.M_CHAIN_LEFT then
            npc.Color = VULNERABLECOLOR
        else
            npc.Color = ATTACKCOLOR
        end
    end

    if var == Enemies.M_ISAAC then
    elseif var == Enemies.M_TROLL then
        npc.Velocity = Vector.Zero

        if sprite:IsFinished("TeleportIn") then
            npc.EntityCollisionClass = EntityCollisionClass.ENTCOLL_PLAYERONLY
            npc.State = state == NpcState.STATE_IDLE and NpcState.STATE_IDLE or NpcState.STATE_MOVE

            sprite:Play("Body")
            sprite:PlayOverlay("Idle")
            sprite:SetOverlayRenderPriority(false)
        elseif sprite:IsPlaying("TeleportOut") or sprite:IsPlaying("Laugh") then
            npc.EntityCollisionClass = EntityCollisionClass.ENTCOLL_NONE

        elseif sprite:IsFinished("TeleportOut") or sprite:IsFinished("Laugh") then
            npc:Remove()
        elseif npc.ProjectileCooldown <= 0 then
            sprite:Play("TeleportOut", true)
            sprite:RemoveOverlay()
            npc.EntityCollisionClass = EntityCollisionClass.ENTCOLL_NONE
            npc:Die()

        elseif state == NpcState.STATE_IDLE or state == NpcState.STATE_MOVE then
            sprite:Play("Body")
            sprite:PlayOverlay("Idle")
            sprite:SetOverlayRenderPriority(false)

            npc.ProjectileCooldown = npc.ProjectileCooldown -1
        end
    elseif var == Enemies.M_CHAIN_RIGHT then
    elseif var == Enemies.M_CHAIN_LEFT then
    elseif var == Enemies.M_CHAIN_PIECE then
    elseif var == Enemies.M_SPIT then
        npc:AnimWalkFrame("Body", "Body", 1.0)
        sprite:SetOverlayRenderPriority(false)
        
        --if state == NpcState.STATE_IDLE then
        --    sprite:PlayOverlay("Idle")
        --    return
        --end

        if npc.ProjectileCooldown > 0 and state == NpcState.STATE_MOVE then
            npc.ProjectileCooldown = npc.ProjectileCooldown -1
            sprite:PlayOverlay("Spit", true)
            npc.State = NpcState.STATE_ATTACK
        elseif state == NpcState.STATE_ATTACK or state == NpcState.STATE_ATTACK2 or state == NpcState.STATE_ATTACK3 then
            if sprite:WasOverlayEventTriggered("Shoot") then
                if npc.ProjectileDelay > 0 then
                    npc.ProjectileDelay = npc.ProjectileDelay -1
                    goto continue
                end
                
                local target = npc.Target
                if target == nil or not target:Exists() or target:IsDead() then
                    target = npc:GetPlayerTarget()
                    npc.Target = target
                end
                
                local angle = (target.Position -npc.Position):GetAngleDegrees()
                npc:FireProjectiles(npc.Position, ENEMIESCONST.SHOOT_SPEED:Rotated(angle), 0, BulletParam)

                npc.ProjectileDelay = 2
                if state == NpcState.STATE_ATTACK2 or state == NpcState.STATE_ATTACK3 then
                    npc.State = state +1
                end

                ::continue::
            end
        elseif state == NpcState.STATE_ATTACK4 then
            npc.ProjectileDelay = 0
            npc.ProjectileCooldown = ENEMIESCONST.SPITTER_COOL
            npc.State = NpcState.STATE_MOVE
            sprite:PlayOverlay("Idle")
        else
            sprite:PlayOverlay("Idle")
        end

        local npcAngleFromCenter = (game:GetRoom():GetCenterPos() - npc.Position):GetAngleDegrees()
        local isPositive = npcAngleFromCenter - npc.Velocity:GetAngleDegrees() > 0
        npc.Velocity = ENEMIESCONST.MOVE_SPEED:Rotated( isPositive and 1 or -1 )
        if state == NpcState.STATE_IDLE then npc.Velocity = npc.Velocity * 0.8 end

    elseif var == Enemies.M_SPEED then
    elseif var == Enemies.M_SCREAM then
    elseif var == Enemies.M_GUSHING then
    elseif var == Enemies.M_BAD_LOOK then
    elseif var == Enemies.M_VOMIT then
    end

end, Enemies.ENT_TYPE)


---- Player Take Damage
Mod:AddPriorityCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, -2000, function(_, ent, dmg, flags, src, cooldown)
    local player = ent:ToPlayer()
    if player == nil or player.Variant == 1 then return end
    local npc = src.Entity and src.Entity:ToNPC()
    if npc == nil or npc.Type ~= Enemies.ENT_TYPE then return end
    local var = npc.Variant
    if not Enemies:IsMoron(var) then return end

    local npc = ent:ToNPC()
    local state = npc.State
    
    if var == Enemies.M_CHAIN_RIGHT or var == Enemies.M_CHAIN_LEFT then
        return false
    end
    if state == NpcState.STATE_IDLE then
        return false
    end
end, 1)

Mod:AddCallback(ModCallbacks.MC_POST_ENTITY_TAKE_DMG, function(_, ent, dmg, flags, src, cooldown)
    local player = ent:ToPlayer()
    if player == nil or player.Variant == 1 then return end
    local npc = src.Entity and src.Entity:ToNPC()
    if npc == nil or npc.Type ~= Enemies.ENT_TYPE then return end
    local var = npc.Variant
    if not Enemies:IsMoron(var) then return end

    local npc = ent:ToNPC()
    local state = npc.State
    local sprite = npc:GetSprite()

    if var == Enemies.M_TROLL then
        sprite:Play("Laugh", true)
        sprite:RemoveOverlay()
        npc.EntityCollisionClass = EntityCollisionClass.ENTCOLL_NONE
        npc:Die()
    end
end, 1)


---- Morons Take Damage
Mod:AddPriorityCallback(ModCallbacks.MC_ENTITY_TAKE_DMG, -2000, function(_, ent)
    local var = ent.Variant
    if Enemies:IsMoron(var) then
        local npc = ent:ToNPC()
        local state = npc.State
        
        if var == Enemies.M_CHAIN_RIGHT or var == Enemies.M_CHAIN_LEFT then
            return false
        end
        if state == NpcState.STATE_IDLE then
            return {
                Damage = npc.HitPoints +10,
                DamageFlags = 0,
            }
        elseif var == Enemies.M_CHAIN_PIECE then
            return {
                DamageFlags = 0,
            }
        else
            return false
        end
    end 
end, Enemies.ENT_TYPE)



Mod:AddPriorityCallback(ModCallbacks.MC_PRE_NPC_COLLISION, -2000, function(_, npc, coll)
    if not Enemies:IsMoron(npc.Variant) then return end

    local player = coll:ToPlayer()

    if npc.State == NpcState.STATE_IDLE then
        if player then
            return false
        end
    elseif player ~= nil then
        return false
    end
end, Enemies.ENT_TYPE)

Mod:AddPriorityCallback(ModCallbacks.MC_PRE_APPLY_TEARFLAG_EFFECTS, -1000, function(_, npc)
    if Enemies:IsMoron(npc.Variant) then return false end
end)

Mod:AddPriorityCallback(ModCallbacks.MC_PRE_NPC_MORPH, -2000, function(_, npc)
    if npc.Type == Enemies.ENT_TYPE and Enemies:IsMoron(npc.Variant) then return false end
end)
Mod:AddPriorityCallback(ModCallbacks.MC_PRE_NPC_SPLIT, -2000, function(_, npc)
    if npc.Type == Enemies.ENT_TYPE and Enemies:IsMoron(npc.Variant) then return true end
end)


Mod:AddCallback(ModCallbacks.MC_POST_UPDATE, function()
    if not PlayerManager.AnyoneIsPlayerType(Mod.Character.LUCKY.Type) then return end


end)