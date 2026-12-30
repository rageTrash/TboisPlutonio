local Mod = CAT_ASTROPHE
Mod.Item.REPRESSOR = {
    Name = {
        ["en_us"] = "Repressor",
        
    },
    ID = Isaac.GetItemIdByName("Repressor"),
    Unlock = function() return Mod:IsUnlock("Repressor") end
}
Mod.Item.REPRESSOR.NullItem = Isaac.GetNullItemIdByName("Repessor Bleedout")

local game = Mod.Game

Mod:AddCallback(ModCallbacks.MC_USE_ITEM, function(_, itemId, rng, player, flags, slot, varData)
    if slot == ActiveSlot.SLOT_POCKET and player:GetPlayerType() == Mod.Character.LUCKY.ID then
        local activeDesc = player:GetActiveItemDesc(ActiveSlot.SLOT_POCKET)
        if activeDesc.VarData > 0 then return { Discharge = false } end
        if player:GetHearts()-2 + player:GetSoulHearts() > 0 then
            if effects:HasNullEffect(Mod.Item.REPRESSOR.NullItem) then
                if not effects:HasCollectibleEffect(Mod.Item.REPRESSOR.ID) then
                    effects:RemoveNullEffect(Mod.Item.REPRESSOR.NullItem, -1)
                end
                return
            end
            activeDesc.VarData = 1
            player:SetActiveCharge(ActiveSlot.SLOT_POCKET, 99)
            return { Discharge = false }
        end
        activeDesc.VarData = 0

        local effects = player:GetEffects()
        if not effects:HasCollectibleEffect(Mod.Item.REPRESSOR.ID) then
            if effects:HasNullEffect(Mod.Item.REPRESSOR.NullItem) then
                effects:RemoveNullEffect(Mod.Item.REPRESSOR.NullItem, -1)
            else
                effects:AddNullEffect(Mod.Item.REPRESSOR.NullItem, false, 1)
            end
        end

    end
end, Mod.Item.REPRESSOR.ID)

Mod:AddCallback(ModCallbacks.MC_POST_PEFFECT_UPDATE, function(_, player)
    if player:GetPlayerType() == Mod.Character.LUCKY.ID then
        local activeDesc = player:GetActiveItemDesc(ActiveSlot.SLOT_POCKET)
        if activeDesc.Item == Mod.Item.REPRESSOR.ID then

        end
    end
end)

Mod:AddPriorityCallback(ModCallbacks.MC_PLAYER_GET_ACTIVE_MAX_CHARGE, -(2^32), function(_, itemId, player, varData)
    if varData > 0 then
        return 60
    end
end, Mod.Item.REPRESSOR.ID)

Mod:AddPriorityCallback(ModCallbacks.MC_PRE_PLAYERHUD_RENDER_ACTIVE_ITEM, (2^32), function(_, player, slot, offset, alpha, scale)
    if player:GetActiveItem(slot) == Mod.Item.REPRESSOR.ID then

        return {
            CropOffset=Vector(64 + 32* Mod:RandomInt(0, 6), 0)
        }
    end
end)


Mod:AddPriorityCallback(ModCallbacks.MC_PRE_PLAYERHUD_RENDER_HEARTS, -1000, function(_, offset, heartSprite, position, scale, player)
    local effects = player:GetEffects()
    print("Heart: offset - (",offset, ")| position - (", position,")")
    if not effects:HasNullEffect(Mod.Item.REPRESSOR.NullItem) then return end
    local ogAlpha = heartSprite.Color.A
    local ogScale = heartSprite.Scale

    local fuck = 0.3 * math.sin((360/30) * game:GetFrameCount()/10) +0.5
    heartSprite.Color.A = (effects:HasNullEffect(NullItemID.ID_LOST_CURSE) and 0.3 or 0.7) *fuck
    heartSprite.Scale = Vector.One *scale
    
    heartSprite:Render(position+offset)

    heartSprite.Scale = ogScale
    heartSprite.Color.A = ogAlpha

    Isaac.RunCallback(ModCallbacks.MC_POST_PLAYERHUD_RENDER_HEARTS, offset, heartSprite, position, scale, player)
    return true
end)