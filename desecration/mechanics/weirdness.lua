local mod = Desecration

mod.WeirdItems = {}
mod.WeirdItems[CollectibleType.COLLECTIBLE_SHOOP_DA_WHOOP] = 1
mod.WeirdItems[CollectibleType.COLLECTIBLE_STEVEN] = 3
mod.WeirdItems[CollectibleType.COLLECTIBLE_LITTLE_STEVEN] = 2
mod.WeirdItems[CollectibleType.COLLECTIBLE_NOTCHED_AXE] = 1
mod.WeirdItems[CollectibleType.COLLECTIBLE_DADS_KEY] = 1
mod.WeirdItems[CollectibleType.COLLECTIBLE_MISSING_NO] = 5
mod.WeirdItems[CollectibleType.COLLECTIBLE_UNDEFINED] = 5
mod.WeirdItems[CollectibleType.COLLECTIBLE_GB_BUG] = 5
mod.WeirdItems[CollectibleType.COLLECTIBLE_VOID] = 2
mod.WeirdItems[CollectibleType.COLLECTIBLE_DATAMINER] = 5
mod.WeirdItems[CollectibleType.COLLECTIBLE_WAIT_WHAT] = 1
mod.WeirdItems[CollectibleType.COLLECTIBLE_D_INFINITY] = 2
mod.WeirdItems[CollectibleType.COLLECTIBLE_DELIRIOUS] = 3
mod.WeirdItems[CollectibleType.COLLECTIBLE_BROKEN_MODEM] = 2
mod.WeirdItems[CollectibleType.COLLECTIBLE_LIL_DELIRIUM] = 2
mod.WeirdItems[CollectibleType.COLLECTIBLE_MR_ME] = 1
mod.WeirdItems[CollectibleType.COLLECTIBLE_DADS_RING] = 1
mod.WeirdItems[CollectibleType.COLLECTIBLE_LIL_PORTAL] = 2
mod.WeirdItems[CollectibleType.COLLECTIBLE_ABYSS] = 2
mod.WeirdTrinkets = {}
mod.WeirdTrinkets[TrinketType.TRINKET_PULSE_WORM] = 1
mod.WeirdTrinkets[TrinketType.TRINKET_WIGGLE_WORM] = 1
mod.WeirdTrinkets[TrinketType.TRINKET_RING_WORM] = 1
mod.WeirdTrinkets[TrinketType.TRINKET_FLAT_WORM] = 1
mod.WeirdTrinkets[TrinketType.TRINKET_HOOK_WORM] = 1
mod.WeirdTrinkets[TrinketType.TRINKET_WHIP_WORM] = 1
mod.WeirdTrinkets[TrinketType.TRINKET_RAINBOW_WORM] = 1
mod.WeirdTrinkets[TrinketType.TRINKET_TAPE_WORM] = 1
mod.WeirdTrinkets[TrinketType.TRINKET_LAZY_WORM] = 2
mod.WeirdTrinkets[TrinketType.TRINKET_ERROR] = 3
mod.WeirdTrinkets[TrinketType.TRINKET_NO] = 2
mod.WeirdTrinkets[TrinketType.TRINKET_OUROBOROS_WORM] = 2
mod.WeirdTrinkets[TrinketType.TRINKET_M] = 5
mod.WeirdTrinkets[TrinketType.TRINKET_NUH_UH] = 2
mod.WeirdTrinkets[TrinketType.TRINKET_PAY_TO_WIN] = 1
mod.StartingWeirdness = 2
function mod.OnEvaluateWeirdness(player, tag, value)
	value = value + mod.StartingWeirdness
	for itemid, amount in pairs(mod.WeirdItems) do
		value = value + (player:GetCollectibleNum(itemid)*amount)
	end
	for trinketid, amount in pairs(mod.WeirdTrinkets) do
		value = value + (player:GetTrinketMultiplier(trinketid)*amount)
	end

	local runSave = mod.SaveManager.GetRunSave()
	if runSave.EncounteredSteven then
		value = value + 1
	end

	return value
end
mod.AddCallback(ModCallbacks.MC_EVALUATE_CUSTOM_CACHE, mod.OnEvaluateWeirdness, "weirdness")

function mod.OnModsLoadedWeirdness()
	local itemConfig = Isaac.GetItemConfig()
	for itemid, amount in pairs(mod.WeirdItems) do
		itemConfig:GetCollectible(itemid):AddCustomCacheTag("weirdness")
	end
	for trinketid, amount in pairs(mod.WeirdTrinkets) do
		itemConfig:GetTrinket(trinketid):AddCustomCacheTag("weirdness")
	end
end
mod.AddCallback(ModCallbacks.MC_POST_MODS_LOADED, mod.OnModsLoadedWeirdness)

function mod.GetWeirdness()
	local mostweird = 0
	for _, player in ipairs(PlayerManager.GetPlayers()) do
		mostweird = math.max(mostweird, player:GetCustomCacheValue("weirdness"))
	end
	return mostweird
end

function mod.onGeminiWeirdnessUpdate(npc)
	if (npc.Variant == GeminiVariant.STEVEN and bossColor ~= BossColors.GEMINI_STEVEN) or (npc.Variant == GeminiVariant.STEVEN_BABY and bossColor ~= BossColors.GEMINI_STEVEN_BABY) then
		local runSave = mod.SaveManager.GetRunSave()
		if not runSave.EncounteredSteven then
			runSave.EncounteredSteven = true
			player:AddCustomCacheTag("weirdness", true)
		end
	end
end
mod.AddCallback(ModCallbacks.MC_NPC_UPDATE, mod.onGeminiWeirdnessUpdate, EntityType.ENTITY_GEMINI)

mod.DontReplaceBosses = {}
mod.DontReplaceBosses[BossType.FAMINE] = true
mod.DontReplaceBosses[BossType.PESTILENCE] = true
mod.DontReplaceBosses[BossType.WAR] = true
mod.DontReplaceBosses[BossType.DEATH] = true
mod.DontReplaceBosses[BossType.STEVEN] = true
mod.DontReplaceBosses[BossType.HEADLESS_HORSEMAN] = true
mod.DontReplaceBosses[BossType.THE_FALLEN] = true
mod.DontReplaceBosses[BossType.CONQUEST] = true
mod.DontReplaceBosses[BossType.ULTRA_GREED] = true
function mod.preBossSelect(bossType, bossPool, stage, stagetype)
	if not mod.DontReplaceBosses[bossType] and stage < LevelStage.STAGE3_2 then
		local runSave = mod.SaveManager.GetRunSave()
		if not runSave.EncounteredSteven then
			local bossRNG = bossPool:GetRNG()
			if bossRNG:RandomFloat()*100 <= mod.GetWeirdness() then
				return BossType.STEVEN
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_PRE_BOSS_SELECT, mod.preBossSelect)

function mod.OnNewLevelWeirdness()
	local floorSaveNoRevert = mod.SaveManager.GetFloorSave(nil, true)
	if not floorSaveNoRevert.DidWeirdnessGen then
		if mod.GetWeirdness() > 0 then
			local stbType = Isaac.GetCurrentStageConfigId()
			if stbType <= StbType.CHEST or (stbType >= StbType.DOWNPOUR and stbType <= StbType.CORPSE) then
				local game = Game()
				local level = game:GetLevel()
				local rooms = level:GetRooms()
				local maxdiff = 16
				if game:IsHardMode() then
					maxdiff = 17
				end
				local rng = RNG(level:GetDungeonPlacementSeed())
				for i=1, rooms.Size do
					local room = rooms:Get(i)
					if room and room.GridIndex ~= GridRooms.ROOM_STARTING_IDX then
						if rng:RandomFloat()*100 <= mod.GetWeirdness() then
							local data = room.Data
							local newdata = RoomConfig.GetRandomRoom(rng:Next(), true, stbType, data.Type, data.Shape, nil, nil, 16, maxdiff, data.Doors, data.Subtype, data.Mode)
							if not newdata and data.Type > RoomType.ROOM_DEFAULT then
								newdata = RoomConfig.GetRandomRoom(rng:Next(), true, StbType.SPECIAL_ROOMS, data.Type, data.Shape, nil, nil, 16, maxdiff, data.Doors, data.Subtype, data.Mode)
							end
							if newdata then
								room.Data = newdata
								print("weird room:", room.GridIndex)
							end
						end
					end
				end
			end
		end
		floorSaveNoRevert.DidWeirdnessGen = true
	end
end
mod.AddPriorityCallback(ModCallbacks.MC_POST_NEW_LEVEL, CallbackPriority.LATE, mod.OnNewLevelWeirdness)
