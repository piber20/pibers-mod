local mod = Desecration

mod.NumBlueWombRooms = 5
function mod.OnNewLevelBlueWomb()
	local floorSaveNoRevert = mod.SaveManager.GetFloorSave(nil, true)
	if not floorSaveNoRevert.DidFloorGen then
		local game = Game()
		if not game:IsGreedMode() then
			local level = game:GetLevel()
			local stage = level:GetAbsoluteStage()
			if stage == LevelStage.STAGE4_3 then
				local rng = RNG(level:GetDungeonPlacementSeed())
				local minDifficulty = 1
				local maxDifficulty = 10
				local isHard = game:IsHardMode()
				if isHard then
					maxDifficulty = 15
				end
				local stbType = Isaac.GetCurrentStageConfigId()

				--try to get the hush boss room
				local bossroomDesc = level:GetRoomByIdx(GridRooms.ROOM_BLUEWOMB_BOSS_DESC_IDX, Dimension.NORMAL)
				local bossroomConfig = nil
				if bossroomDesc then
					bossroomConfig = bossroomDesc.Data
				end

				--make a large regular room to replace the original hush boss room
				local useSize = rng:RandomInt(1, RoomShape.NUM_ROOMSHAPES)
				if useSize > RoomShape.ROOMSHAPE_LBR or useSize == RoomShape.ROOMSHAPE_LBL or useSize == RoomShape.ROOMSHAPE_IIH or useSize == RoomShape.ROOMSHAPE_2x1 or useSize == RoomShape.ROOMSHAPE_LTL then
					useSize = RoomShape.ROOMSHAPE_2x2
				elseif useSize == RoomShape.ROOMSHAPE_IV or useSize == RoomShape.ROOMSHAPE_IH or useSize == RoomShape.ROOMSHAPE_1x1 then
					useSize = RoomShape.ROOMSHAPE_1x2
				end
				if isHard and rng:Next() % 8 ~= 0 then
					minDifficulty = 5
				end
				local goodroom = false
				local replaceBossConfig = nil
				while not goodroom do
					replaceBossConfig = RoomConfig.GetRandomRoom(rng:Next(), true, stbType, RoomType.ROOM_DEFAULT, useSize, 2, -1, minDifficulty, maxDifficulty, 2)
					if not replaceBossConfig then
						useSize = RoomShape.ROOMSHAPE_1x2
						replaceBossConfig = RoomConfig.GetRandomRoom(rng:Next(), true, stbType, RoomType.ROOM_DEFAULT, useSize, 2, -1, minDifficulty, maxDifficulty, 2)
					end
					if replaceBossConfig and replaceBossConfig.Doors & (1 << DoorSlot.DOWN0) > 0 then
						goodroom = true
					end
				end
				bossroomDesc.Data = replaceBossConfig
				minDifficulty = 1

				--make a bunch of random regular rooms
				local maxIndex = 60
				local numRooms = rng:RandomInt(mod.NumBlueWombRooms-1, mod.NumBlueWombRooms+1)
				for i=0, numRooms do
					local requiredoors = 1
					if i < (numRooms-1) then
						requiredoors = rng:RandomInt(3, 4)
					end
					mod.TryPlaceRandomRoom(-maxIndex, Dimension.NORMAL, rng, true, true, false, 2, nil, nil, nil, requiredoors)
				end

				--replace the door to the boss room with a regular door
				local room = game:GetRoom()
				local bossDoor = room:GetDoor(DoorSlot.UP0)
				if bossDoor then
					bossDoor:SetRoomTypes(RoomType.ROOM_DEFAULT, RoomType.ROOM_DEFAULT)
					bossDoor:SetLocked(false)
				end

				--place the hush boss room somewhere else
				local validBossGrids = level:FindValidRoomPlacementLocations(bossroomConfig, Dimension.NORMAL, false, false)
				if #validBossGrids > 0 then
					local topmostRow = 13
					local topmostRowIndexes = {}
					for _,otherindex in ipairs(validBossGrids) do
						local row = math.floor(otherindex/GridRooms.WIDTH)
						if row < topmostRow then
							topmostRow = row
							topmostRowIndexes = {}
						end
						topmostRowIndexes[#topmostRowIndexes+1] = otherindex
					end
					if #topmostRowIndexes > 0 then
						local useGrid = topmostRowIndexes[rng:RandomInt(1, #topmostRowIndexes)]
						level:TryPlaceRoom(bossroomConfig, useGrid, Dimension.NORMAL, rng:Next(), false, false, false)
					else
						local useGrid = validBossGrids[rng:RandomInt(1, #validBossGrids)]
						level:TryPlaceRoom(bossroomConfig, useGrid, Dimension.NORMAL, rng:Next(), false, false, false)
					end
				end

				--place secret room
				local numSecrets = 1
				if PlayerManager.AnyoneHasTrinket(TrinketType.TRINKET_FRAGMENTED_CARD) then
					numSecrets = numSecrets+1
				end
				for i=1, numSecrets do
					if isHard and rng:Next() % 8 ~= 0 then
						minDifficulty = 5
					end
					local secretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, stbType, RoomType.ROOM_SECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, minDifficulty, maxDifficulty)
					if minDifficulty > 0 and not secretConfig then
						secretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, stbType, RoomType.ROOM_SECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 0, maxDifficulty)
					end
					if not secretConfig then
						secretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, StbType.SPECIAL_ROOMS, RoomType.ROOM_SECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, minDifficulty, maxDifficulty)
						if minDifficulty > 0 and not secretConfig then
							secretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, StbType.SPECIAL_ROOMS, RoomType.ROOM_SECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 0, maxDifficulty)
						end
					end
					minDifficulty = 1

					local validSecretGrids = level:FindValidRoomPlacementLocations(secretConfig, Dimension.NORMAL, true, true)
					local validSecretGrids1 = {}
					local validSecretGrids2 = {}
					local validSecretGrids3 = {}
					local validSecretGrids4 = {}
					for _,placementindex in ipairs(validSecretGrids) do
						if placementindex < maxIndex then
							local neighbors = level:GetNeighboringRooms(placementindex, secretConfig.Shape, Dimension.NORMAL)
							local numNeighbors = 0
							for doorslot,neighborDesc in pairs(neighbors) do
								local roomType = neighborDesc.Data.Type
								if roomType == RoomType.ROOM_SECRET or roomType == RoomType.ROOM_BOSS then
									numNeighbors = 0
									break
								end
								numNeighbors = numNeighbors+1
							end
							if numNeighbors >= 4 then
								validSecretGrids4[#validSecretGrids4+1] = placementindex
							elseif numNeighbors >= 3 then
								validSecretGrids3[#validSecretGrids3+1] = placementindex
							elseif numNeighbors >= 2 then
								validSecretGrids2[#validSecretGrids2+1] = placementindex
							elseif numNeighbors >= 1 then
								validSecretGrids1[#validSecretGrids1+1] = placementindex
							end
						end
					end

					local secretGrid = nil
					if #validSecretGrids4 > 0 then
						secretGrid = validSecretGrids4[rng:RandomInt(1, #validSecretGrids4)]
					elseif #validSecretGrids3 > 0 then
						secretGrid = validSecretGrids3[rng:RandomInt(1, #validSecretGrids3)]
					elseif #validSecretGrids2 > 0 then
						secretGrid = validSecretGrids2[rng:RandomInt(1, #validSecretGrids2)]
					elseif #validSecretGrids1 > 0 then
						secretGrid = validSecretGrids1[rng:RandomInt(1, #validSecretGrids1)]
					end
					if secretGrid then
						level:TryPlaceRoom(secretConfig, secretGrid, Dimension.NORMAL, rng:Next(), true, true, false)
					end
				end

				--place super secret room
				if isHard and rng:Next() % 8 ~= 0 then
					minDifficulty = 5
				end
				local supersecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, stbType, RoomType.ROOM_SUPERSECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, minDifficulty, maxDifficulty)
				if minDifficulty > 0 and not supersecretConfig then
					supersecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, stbType, RoomType.ROOM_SUPERSECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 0, maxDifficulty)
				end
				if not supersecretConfig then
					supersecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, StbType.SPECIAL_ROOMS, RoomType.ROOM_SUPERSECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, minDifficulty, maxDifficulty)
					if minDifficulty > 0 and not supersecretConfig then
						supersecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, StbType.SPECIAL_ROOMS, RoomType.ROOM_SUPERSECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 0, maxDifficulty)
					end
				end
				minDifficulty = 1
				local validSuperSecretGrids = level:FindValidRoomPlacementLocations(supersecretConfig, Dimension.NORMAL, false, false)
				local validSuperSecretGrids1 = {}
				local validSuperSecretGrids2 = {}
				local validSuperSecretGrids3 = {}
				local validSuperSecretGrids4 = {}
				for _,placementindex in ipairs(validSuperSecretGrids) do
					local neighbors = level:GetNeighboringRooms(placementindex, supersecretConfig.Shape, Dimension.NORMAL)
					local distFromBoss = 99
					for doorslot,neighborDesc in pairs(neighbors) do
						local neighbors1 = level:GetNeighboringRooms(neighborDesc.GridIndex, neighborDesc.Data.Shape, Dimension.NORMAL)
						for doorslot1,neighborDesc1 in pairs(neighbors1) do
							local roomType1 = neighborDesc1.Data.Type
							if roomType1 == RoomType.ROOM_BOSS then
								distFromBoss = math.min(distFromBoss,1)
								break
							elseif neighborDesc1.GridIndex ~= neighborDesc.GridIndex and neighborDesc1.GridIndex ~= placementindex then
								local neighbors2 = level:GetNeighboringRooms(neighborDesc1.GridIndex, neighborDesc1.Data.Shape, Dimension.NORMAL)
								for doorslot2,neighborDesc2 in pairs(neighbors2) do
									local roomType2 = neighborDesc2.Data.Type
									if roomType2 == RoomType.ROOM_BOSS then
										distFromBoss = math.min(distFromBoss,2)
										break
									elseif neighborDesc2.GridIndex ~= neighborDesc1.GridIndex and neighborDesc2.GridIndex ~= neighborDesc.GridIndex and neighborDesc2.GridIndex ~= placementindex then
										local neighbors3 = level:GetNeighboringRooms(neighborDesc2.GridIndex, neighborDesc2.Data.Shape, Dimension.NORMAL)
										for doorslot3,neighborDesc3 in pairs(neighbors3) do
											local roomType3 = neighborDesc3.Data.Type
											if roomType3 == RoomType.ROOM_BOSS then
												distFromBoss = math.min(distFromBoss,3)
											elseif neighborDesc3.GridIndex ~= neighborDesc2.GridIndex and neighborDesc3.GridIndex ~= neighborDesc1.GridIndex and neighborDesc3.GridIndex ~= neighborDesc.GridIndex and neighborDesc3.GridIndex ~= placementindex then
												distFromBoss = math.min(distFromBoss,4)
											end
										end
									end
								end
							end
						end
					end
					if distFromBoss >= 4 then
						validSuperSecretGrids4[#validSuperSecretGrids4+1] = placementindex
					elseif distFromBoss >= 3 then
						validSuperSecretGrids3[#validSuperSecretGrids3+1] = placementindex
					elseif distFromBoss >= 2 then
						validSuperSecretGrids2[#validSuperSecretGrids2+1] = placementindex
					elseif distFromBoss >= 1 then
						validSuperSecretGrids1[#validSuperSecretGrids1+1] = placementindex
					end
				end

				local supersecretGrid = nil
				if #validSuperSecretGrids1 > 0 then
					supersecretGrid = validSuperSecretGrids1[rng:RandomInt(1, #validSuperSecretGrids1)]
				elseif #validSuperSecretGrids2 > 0 then
					supersecretGrid = validSuperSecretGrids2[rng:RandomInt(1, #validSuperSecretGrids2)]
				elseif #validSuperSecretGrids3 > 0 then
					supersecretGrid = validSuperSecretGrids3[rng:RandomInt(1, #validSuperSecretGrids3)]
				elseif #validSuperSecretGrids4 > 0 then
					supersecretGrid = validSuperSecretGrids4[rng:RandomInt(1, #validSuperSecretGrids4)]
				end
				if supersecretGrid then
					level:TryPlaceRoom(supersecretConfig, supersecretGrid, Dimension.NORMAL, rng:Next(), true, true, false)
				end

				--place ultra secret room
				if isHard and rng:Next() % 8 ~= 0 then
					minDifficulty = 5
				end
				local ultrasecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, stbType, RoomType.ROOM_ULTRASECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, minDifficulty, maxDifficulty)
				if minDifficulty > 0 and not ultrasecretConfig then
					ultrasecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, stbType, RoomType.ROOM_ULTRASECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 0, maxDifficulty)
				end
				if not ultrasecretConfig then
					ultrasecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, StbType.SPECIAL_ROOMS, RoomType.ROOM_ULTRASECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, minDifficulty, maxDifficulty)
					if minDifficulty > 0 and not ultrasecretConfig then
						ultrasecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, StbType.SPECIAL_ROOMS, RoomType.ROOM_ULTRASECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 0, maxDifficulty)
					end
				end
				minDifficulty = 1
				local validUltraSecretGrids = level:FindValidRoomPlacementLocations(ultrasecretConfig, Dimension.NORMAL, true, false)
				local validUltraSecretGrids1 = {}
				local validUltraSecretGrids2 = {}
				local validUltraSecretGrids3 = {}
				local validUltraSecretGrids4 = {}
				for i=0, GridRooms.ROOM_LAST_IDX do
					local bridges = 0
					if not level:GetRoomByIdx(i, Dimension.NORMAL).Data
					and not level:GetRoomByIdx(i-GridRooms.WIDTH, Dimension.NORMAL).Data
					and not level:GetRoomByIdx(i-1, Dimension.NORMAL).Data
					and not level:GetRoomByIdx(i+1, Dimension.NORMAL).Data
					and not level:GetRoomByIdx(i+GridRooms.WIDTH, Dimension.NORMAL).Data then
						for _,placementindex in ipairs(validUltraSecretGrids) do
							if i-GridRooms.WIDTH == placementindex then
								bridges = bridges+1
							end
							if i-1 == placementindex then
								bridges = bridges+1
							end
							if i+1 == placementindex then
								bridges = bridges+1
							end
							if i+GridRooms.WIDTH == placementindex then
								bridges = bridges+1
							end
						end
					end
					if bridges >= 4 then
						validUltraSecretGrids4[#validUltraSecretGrids4+1] = i
					elseif bridges >= 3 then
						validUltraSecretGrids3[#validUltraSecretGrids3+1] = i
					elseif bridges >= 2 then
						validUltraSecretGrids2[#validUltraSecretGrids2+1] = i
					elseif bridges >= 1 then
						validUltraSecretGrids1[#validUltraSecretGrids1+1] = i
					end
				end

				local ultrasecretGrid = nil
				if #validUltraSecretGrids4 > 0 then
					ultrasecretGrid = validUltraSecretGrids4[rng:RandomInt(1, #validUltraSecretGrids4)]
				elseif #validUltraSecretGrids3 > 0 then
					ultrasecretGrid = validUltraSecretGrids3[rng:RandomInt(1, #validUltraSecretGrids3)]
				elseif #validUltraSecretGrids2 > 0 then
					ultrasecretGrid = validUltraSecretGrids2[rng:RandomInt(1, #validUltraSecretGrids2)]
				elseif #validUltraSecretGrids1 > 0 then
					ultrasecretGrid = validUltraSecretGrids1[rng:RandomInt(1, #validUltraSecretGrids1)]
				end
				if ultrasecretGrid then
					local placedRoom = level:TryPlaceRoom(ultrasecretConfig, ultrasecretGrid, Dimension.NORMAL, rng:Next(), true, true, true)
					if placedRoom then
						placedRoom:SetGroup(1)
						placedRoom.DisplayFlags = RoomDescriptor.DISPLAY_NONE
					end
				end

				floorSaveNoRevert.DidFloorGen = true

				--update minimapapi
				if MinimapAPI then
					MinimapAPI:LoadDefaultMap()
					MinimapAPI:updatePlayerPos()
					MinimapAPI:UpdateExternalMap()
				end
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, mod.OnNewLevelBlueWomb)
