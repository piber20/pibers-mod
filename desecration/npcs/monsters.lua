local mod = Desecration

function mod.onCustomDeathsHeadUpdate(npc)
	if npc.Variant == 1 then
		if npc.SubType == EntitySubType.BLEEDING_DEATHS_HEAD or npc.SubType == EntitySubType.SCARRED_DEATHS_HEAD then
			npc.SplatColor = Color.Default
		end
		if npc.SubType == EntitySubType.BLEEDING_DEATHS_HEAD then
			if npc.State == NpcState.STATE_MOVE and npc.FrameCount % 5 == 1 then
				Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.CREEP_RED, 0, npc.Position+npc.Velocity, Vector.Zero, npc)
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_NPC_UPDATE, mod.onCustomDeathsHeadUpdate, EntityType.ENTITY_DEATHS_HEAD)

function mod.SpawnBleedingHeadFromNpc(npc)
	local game = Game()
	local bleeder = game:Spawn(EntityType.ENTITY_DEATHS_HEAD, 1, npc.Position, npc.Velocity, npc, EntitySubType.BLEEDING_DEATHS_HEAD, npc.InitSeed)
	bleeder:ClearEntityFlags(EntityFlag.FLAG_APPEAR)

	local champ = npc:GetChampionColorIdx()
	if champ >= 0 then
		bleeder:MakeChampion(npc.InitSeed, champ, true)
	end
end

function mod.onCustomDeathsHeadDeath(npc)
	if npc.Variant == 1 and npc.SubType == EntitySubType.SCARRED_DEATHS_HEAD then
		mod.SpawnBleedingHeadFromNpc(npc)
	end
end
mod.AddCallback(ModCallbacks.MC_POST_NPC_DEATH, mod.onCustomDeathsHeadDeath, EntityType.ENTITY_DEATHS_HEAD)
function mod.onCustomSkinnyDeath(npc)
	if npc.Variant == 0 and npc.SubType == EntitySubType.WALKING_DEATH then
		mod.SpawnBleedingHeadFromNpc(npc)
	end
end
mod.AddCallback(ModCallbacks.MC_POST_NPC_DEATH, mod.onCustomSkinnyDeath, EntityType.ENTITY_SKINNY)
