local mod = Desecration

mod.TeleportingToMausAlt = false
function mod.OnNewRoomTeleDimension()

	local game = Game()
	local room = game:GetRoom()
	local level = game:GetLevel()
	local stage = level:GetStage()

	if mod.TeleportingToMausAlt then
		for i=0, room:GetGridSize() do
			local gridEntity = room:GetGridEntity(i)
			if gridEntity then
				if gridEntity:GetType() == GridEntityType.GRID_TELEPORTER then
					if gridEntity.State == mod.TeleportingToMausAlt then
						for playerIndex, player in ipairs(PlayerManager.GetPlayers()) do
							player.Position = gridEntity.Position
						end
						break
					end
				end
			end
		end
		mod.TeleportingToMausAlt = false
	end

	if stage == LevelStage.STAGE3_2 then
		local stageType = level:GetStageType()
		if stageType == StageType.STAGETYPE_REPENTANCE or stageType == StageType.STAGETYPE_REPENTANCE_B then
			local dimension = level:GetDimension()
			if dimension == Dimension.MIRROR then
				local backdropType = room:GetBackdropType()
				if backdropType == BackdropType.MAUSOLEUM or backdropType == BackdropType.MAUSOLEUM2 or backdropType == BackdropType.MAUSOLEUM4 then
					room:SetBackdropType(BackdropType.MAUSOLEUM3, 1)
				end
				for doorSlot=0, DoorSlot.NUM_DOOR_SLOTS-1 do
					local door = room:GetDoor(doorSlot)
					if door then
						local doorSprite = door:GetSprite()
						if string.lower(doorSprite:GetFilename()) == "gfx/grid/door_02_treasureroomdoor.anm2" then
							for layer=0,4 do
								doorSprite:ReplaceSpritesheet(layer, "gfx/grid/door_02_treasureroomdoor_mom.png")
							end
							doorSprite:LoadGraphics()
						end
					end
				end
			end
			if MinimapAPI then
				local rooms = level:GetRooms()
				for i=0, rooms.Size-1 do
					local roomDesc = rooms:Get(i)
					local floorSaveNoRevert = mod.SaveManager.GetFloorSave(nil, true)
					if roomDesc:GetDimension() == dimension then
						local minimapRoom = MinimapAPI:GetRoomByIdx(roomDesc.GridIndex)
						if minimapRoom then
							if stageType == StageType.STAGETYPE_REPENTANCE_B and (roomDesc.Data.Type == RoomType.ROOM_TELEPORTER or roomDesc.Data.Type == RoomType.ROOM_TELEPORTER_EXIT) then
								minimapRoom.PermanentIcons = {"TeleporterRoomRed"}
							end
							if dimension == Dimension.NORMAL then
								if floorSaveNoRevert["TeleDimensionEntrance"] and roomDesc.GridIndex == floorSaveNoRevert["TeleDimensionEntrance"] then
									if stageType == StageType.STAGETYPE_REPENTANCE_B then
										minimapRoom.PermanentIcons = {"TeleporterRoom1Red"}
									else
										minimapRoom.PermanentIcons = {"TeleporterRoom1"}
									end
								end
							elseif dimension == Dimension.MIRROR then
								if floorSaveNoRevert["TeleDimension1Start"] and roomDesc.GridIndex == floorSaveNoRevert["TeleDimension1Start"] then
									if stageType == StageType.STAGETYPE_REPENTANCE_B then
										minimapRoom.PermanentIcons = {"TeleporterRoom1Red"}
									else
										minimapRoom.PermanentIcons = {"TeleporterRoom1"}
									end
								end
								if (floorSaveNoRevert["TeleDimension1End"] and roomDesc.GridIndex == floorSaveNoRevert["TeleDimension1End"])
								or (floorSaveNoRevert["TeleDimension2Start"] and roomDesc.GridIndex == floorSaveNoRevert["TeleDimension2Start"]) then
									if stageType == StageType.STAGETYPE_REPENTANCE_B then
										minimapRoom.PermanentIcons = {"TeleporterRoom2Red"}
									else
										minimapRoom.PermanentIcons = {"TeleporterRoom2"}
									end
								end
								if (floorSaveNoRevert["TeleDimension2End"] and roomDesc.GridIndex == floorSaveNoRevert["TeleDimension2End"])
								or (floorSaveNoRevert["TeleDimension3Start"] and roomDesc.GridIndex == floorSaveNoRevert["TeleDimension3Start"]) then
									if stageType == StageType.STAGETYPE_REPENTANCE_B then
										minimapRoom.PermanentIcons = {"TeleporterRoom3Red"}
									else
										minimapRoom.PermanentIcons = {"TeleporterRoom3"}
									end
								end
								if floorSaveNoRevert["TeleDimension3End"] and roomDesc.GridIndex == floorSaveNoRevert["TeleDimension3End"] then
									minimapRoom.NoUpdate = true
									minimapRoom.PermanentIcons = {"MomTreasureRoom"}
									if roomDesc.VisitedCount > 0 then
										minimapRoom.Visited = true
									else
										minimapRoom.Visited = false
									end
									if roomDesc.ClearCount > 0 or roomDesc.Clear then
										minimapRoom.Clear = true
									else
										minimapRoom.Clear = false
									end
								end
							end
						end
					end
				end
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_POST_NEW_ROOM, mod.OnNewRoomTeleDimension)

mod.AddedFakeKnifePiece = false
function mod.OnNewLevelTeleDimension()
	local floorSaveNoRevert = mod.SaveManager.GetFloorSave(nil, true)
	if not floorSaveNoRevert.DidFloorGen then
		local game = Game()
		local isGreed = game:IsGreedMode()
		if not isGreed then
			if mod.AddedFakeKnifePiece then
				for playerIndex, player in ipairs(PlayerManager.GetPlayers()) do
					player:RemoveCollectible(CollectibleType.COLLECTIBLE_KNIFE_PIECE_1)
				end
				mod.AddedFakeKnifePiece = false
			end
			local level = game:GetLevel()
			local stage = level:GetAbsoluteStage()
			if stage == LevelStage.STAGE3_2 then
				local stageType = level:GetStageType()
				local isAscent = level:IsAscent()
				if (stageType == StageType.STAGETYPE_REPENTANCE or stageType == StageType.STAGETYPE_REPENTANCE_B) and not isAscent then
					local teleRNG = RNG(level:GetDungeonPlacementSeed())
					local teleporterRoomDesc = mod.TryForcePlaceRandomRoom(RoomType.ROOM_TELEPORTER, -1, -1, Dimension.NORMAL, teleRNG)
					if teleporterRoomDesc then
						local teleporterRoomGrid = teleporterRoomDesc.GridIndex
						floorSaveNoRevert["TeleDimensionEntrance"] = teleporterRoomGrid
						local stbType = Isaac.GetCurrentStageConfigId()
						if MinimapAPI then
							MinimapAPI:LoadDefaultMap()
							MinimapAPI:updatePlayerPos()
							MinimapAPI:UpdateExternalMap()
							local minimapRoom = MinimapAPI:GetRoomByIdx(teleporterRoomGrid)
							if minimapRoom then
								if stageType == StageType.STAGETYPE_REPENTANCE_B then
									minimapRoom.PermanentIcons = {"TeleporterRoom1Red"}
								else
									minimapRoom.PermanentIcons = {"TeleporterRoom1"}
								end
							end
						end

						local teleporterRoomDescExit = mod.TryForcePlaceRandomRoom(RoomType.ROOM_TELEPORTER_EXIT, RoomShape.ROOMSHAPE_1x1, -1, Dimension.MIRROR, teleRNG, -2)
						if teleporterRoomDescExit then
							local teleporterRoomGridExit = teleporterRoomDescExit.GridIndex
							floorSaveNoRevert["TeleDimension1Start"] = teleporterRoomGridExit
							local placedTeles = {teleporterRoomGridExit}
							local extrateleAttempts = 0
							while extrateleAttempts < 20 and #placedTeles < 3 do
								local extrateleRoomDesc = mod.TryForcePlaceRandomRoom(RoomType.ROOM_TELEPORTER_EXIT, RoomShape.ROOMSHAPE_1x1, -1, Dimension.MIRROR, teleRNG, -2, -1, -1, false, placedTeles, 5, 3)
								if extrateleRoomDesc then
									placedTeles[#placedTeles+1] = extrateleRoomDesc.GridIndex
									floorSaveNoRevert["TeleDimension" .. #placedTeles .. "Start"] = extrateleRoomDesc.GridIndex
								end
							end
							for numTele, homeTele in ipairs(placedTeles) do
								local avoidTeles = {}
								for _, otherTele in ipairs(placedTeles) do
									if homeTele ~= otherTele then
										avoidTeles[#avoidTeles+1] = otherTele
									end
								end
								local numRooms = teleRNG:RandomInt(1, 3)
								for i=0, numRooms do
									mod.TryForcePlaceRandomRoom(-1, RoomShape.ROOMSHAPE_1x1, -1, Dimension.MIRROR, teleRNG, nil, 10, 15, true, avoidTeles, 5, 3)
								end

								if numTele == #placedTeles then
									local momroomDesc = mod.TryForcePlaceRandomRoom(RoomType.ROOM_TREASURE, RoomShape.ROOMSHAPE_1x1, 330, Dimension.MIRROR, teleRNG, nil, -1, -1, false, avoidTeles, 5, 3)
									if momroomDesc then
										floorSaveNoRevert["TeleDimension" .. numTele .. "End"] = momroomDesc.GridIndex
									end
								else
									local newTeleDesc = mod.TryForcePlaceRandomRoom(RoomType.ROOM_TELEPORTER_EXIT, RoomShape.ROOMSHAPE_1x1, -1, Dimension.MIRROR, teleRNG, nil, -1, -1, false, avoidTeles, 5, 3)
									if newTeleDesc then
										floorSaveNoRevert["TeleDimension" .. numTele .. "End"] = newTeleDesc.GridIndex
									end
								end
							end

							if teleRNG:RandomFloat() < (level:GetPlanetariumChance()*2) then
								mod.TryForcePlaceRandomRoom(RoomType.ROOM_PLANETARIUM, RoomShape.ROOMSHAPE_1x1, -1, Dimension.MIRROR, teleRNG, nil, -1, -1, false, nil, 5, 3)
							end

							local doRare = teleRNG:RandomInt(1, 20)
							if doRare == 1 then
								local specialRoomRare = teleRNG:RandomInt(1, 4)
								if specialRoomRare == 1 then
									specialRoomRare = RoomType.ROOM_ISAACS
								elseif specialRoomRare == 2 then
									specialRoomRare = RoomType.ROOM_BARREN
								elseif specialRoomRare == 3 then
									specialRoomRare = RoomType.ROOM_CHEST
								elseif specialRoomRare == 4 then
									specialRoomRare = RoomType.ROOM_DICE
								end
								mod.TryForcePlaceRandomRoom(specialRoomRare, RoomShape.ROOMSHAPE_1x1, -1, Dimension.MIRROR, teleRNG, nil, -1, -1, false, nil, 5, 3)
							end

							local specialRoom = teleRNG:RandomInt(1, 4)
							if specialRoom == 1 then
								specialRoom = RoomType.ROOM_SHOP
							elseif specialRoom == 2 then
								specialRoom = RoomType.ROOM_ARCADE
							elseif specialRoom == 3 then
								specialRoom = RoomType.ROOM_CURSE
							elseif specialRoom == 4 then
								specialRoom = RoomType.ROOM_LIBRARY
							end
							mod.TryForcePlaceRandomRoom(specialRoom, RoomShape.ROOMSHAPE_1x1, -1, Dimension.MIRROR, teleRNG, nil, -1, -1, false, nil, 5, 3)

							--place secret room
							local stbType = Isaac.GetCurrentStageConfigId()
							local numSecrets = 1
							if PlayerManager.AnyoneHasTrinket(TrinketType.TRINKET_FRAGMENTED_CARD) then
								numSecrets = numSecrets+1
							end
							for i=1, numSecrets do
								local secretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, stbType, RoomType.ROOM_SECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 10, 15)
								if not secretConfig then
									secretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, stbType, RoomType.ROOM_SECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 0, 15)
									if not secretConfig then
										secretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, StbType.SPECIAL_ROOMS, RoomType.ROOM_SECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 10, 15)
										if not secretConfig then
											secretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, StbType.SPECIAL_ROOMS, RoomType.ROOM_SECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 0, 15)
										end
									end
								end

								local validSecretGrids = level:FindValidRoomPlacementLocations(secretConfig, Dimension.MIRROR, true, true)
								local validSecretGrids1 = {}
								local validSecretGrids2 = {}
								local validSecretGrids3 = {}
								local validSecretGrids4 = {}
								for _,placementindex in ipairs(validSecretGrids) do
									local neighbors = level:GetNeighboringRooms(placementindex, secretConfig.Shape, Dimension.MIRROR)
									local numNeighbors = 0
									for doorslot,neighborDesc in pairs(neighbors) do
										local roomType = neighborDesc.Data.Type
										if roomType == RoomType.ROOM_SECRET or roomType == RoomType.ROOM_TREASURE then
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
									level:TryPlaceRoom(secretConfig, secretGrid, Dimension.MIRROR, rng:Next(), true, true, false)
								end
							end

							--place super secret room
							local supersecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, stbType, RoomType.ROOM_SUPERSECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 10, 15)
							if not supersecretConfig then
								supersecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, stbType, RoomType.ROOM_SUPERSECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 0, 15)
								if not supersecretConfig then
									supersecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, StbType.SPECIAL_ROOMS, RoomType.ROOM_SUPERSECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 10, 15)
									if not supersecretConfig then
										supersecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, StbType.SPECIAL_ROOMS, RoomType.ROOM_SUPERSECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 0, 15)
									end
								end
							end
							local validSuperSecretGrids = level:FindValidRoomPlacementLocations(supersecretConfig, Dimension.MIRROR, false, false)
							local validSuperSecretGrids1 = {}
							local validSuperSecretGrids2 = {}
							local validSuperSecretGrids3 = {}
							local validSuperSecretGrids4 = {}
							for _,placementindex in ipairs(validSuperSecretGrids) do
								local neighbors = level:GetNeighboringRooms(placementindex, supersecretConfig.Shape, Dimension.MIRROR)
								local distFromBoss = 99
								for doorslot,neighborDesc in pairs(neighbors) do
									local neighbors1 = level:GetNeighboringRooms(neighborDesc.GridIndex, neighborDesc.Data.Shape, Dimension.MIRROR)
									for doorslot1,neighborDesc1 in pairs(neighbors1) do
										local roomType1 = neighborDesc1.Data.Type
										if roomType1 == RoomType.ROOM_TREASURE then
											distFromBoss = math.min(distFromBoss,1)
											break
										elseif neighborDesc1.GridIndex ~= neighborDesc.GridIndex and neighborDesc1.GridIndex ~= placementindex then
											local neighbors2 = level:GetNeighboringRooms(neighborDesc1.GridIndex, neighborDesc1.Data.Shape, Dimension.MIRROR)
											for doorslot2,neighborDesc2 in pairs(neighbors2) do
												local roomType2 = neighborDesc2.Data.Type
												if roomType2 == RoomType.ROOM_TREASURE then
													distFromBoss = math.min(distFromBoss,2)
													break
												elseif neighborDesc2.GridIndex ~= neighborDesc1.GridIndex and neighborDesc2.GridIndex ~= neighborDesc.GridIndex and neighborDesc2.GridIndex ~= placementindex then
													local neighbors3 = level:GetNeighboringRooms(neighborDesc2.GridIndex, neighborDesc2.Data.Shape, Dimension.MIRROR)
													for doorslot3,neighborDesc3 in pairs(neighbors3) do
														local roomType3 = neighborDesc3.Data.Type
														if roomType3 == RoomType.ROOM_TREASURE then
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
								level:TryPlaceRoom(supersecretConfig, supersecretGrid, Dimension.MIRROR, rng:Next(), true, true, false)
							end

							--place ultra secret room
							local ultrasecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, stbType, RoomType.ROOM_ULTRASECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 10, 15)
							if not ultrasecretConfig then
								ultrasecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, stbType, RoomType.ROOM_ULTRASECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 0, 15)
								if not ultrasecretConfig then
									ultrasecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, StbType.SPECIAL_ROOMS, RoomType.ROOM_ULTRASECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 10, 15)
									if not ultrasecretConfig then
										ultrasecretConfig = RoomConfig.GetRandomRoom(rng:Next(), false, StbType.SPECIAL_ROOMS, RoomType.ROOM_ULTRASECRET, RoomShape.NUM_ROOMSHAPES, 0, -1, 0, 15)
									end
								end
							end
							local validUltraSecretGrids = level:FindValidRoomPlacementLocations(ultrasecretConfig, Dimension.MIRROR, true, false)
							local validUltraSecretGrids1 = {}
							local validUltraSecretGrids2 = {}
							local validUltraSecretGrids3 = {}
							local validUltraSecretGrids4 = {}
							for i=0, GridRooms.ROOM_LAST_IDX do
								local bridges = 0
								if not level:GetRoomByIdx(i, Dimension.MIRROR).Data
								and not level:GetRoomByIdx(i-GridRooms.WIDTH, Dimension.MIRROR).Data
								and not level:GetRoomByIdx(i-1, Dimension.MIRROR).Data
								and not level:GetRoomByIdx(i+1, Dimension.MIRROR).Data
								and not level:GetRoomByIdx(i+GridRooms.WIDTH, Dimension.MIRROR).Data then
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
								local placedRoom = level:TryPlaceRoom(ultrasecretConfig, ultrasecretGrid, Dimension.MIRROR, rng:Next(), true, true, true)
								if placedRoom then
									placedRoom:SetGroup(1)
									placedRoom.DisplayFlags = RoomDescriptor.DISPLAY_NONE
								end
							end
						end

						floorSaveNoRevert.DidFloorGen = true
					end
				end
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, mod.OnNewLevelTeleDimension)

function mod.PreTeleporterUpdate(grident)
	local level = game:GetLevel()
	local stage = level:GetStage()
	if stage == LevelStage.STAGE3_2 then
		local stageType = level:GetStageType()
		if stageType == StageType.STAGETYPE_REPENTANCE or stageType == StageType.STAGETYPE_REPENTANCE_B then
			local game = Game()
			local room = game:GetRoom()
			local roomType = room:GetType()
			if roomType == RoomType.ROOM_TELEPORTER or roomType == RoomType.ROOM_TELEPORTER_EXIT then
				local player = game:GetNearestPlayer(grident.Position)
				local doTele = false
				if room:GetGridIndex(player.Position) == grident:GetGridIndex() then
					doTele = true
				end
				local floorSaveNoRevert = mod.SaveManager.GetFloorSave(nil, true)
				local dimension = level:GetDimension()

				local ourRoom = false
				local doTeleDimension = Dimension.MIRROR
				local currentDesc = level:GetCurrentRoomDesc()
				if dimension == Dimension.NORMAL then
					if floorSaveNoRevert["TeleDimensionEntrance"] and floorSaveNoRevert["TeleDimension1Start"] and currentDesc.GridIndex == floorSaveNoRevert["TeleDimensionEntrance"] then
						ourRoom = currentDesc.GridIndex
						if doTele and grident.State == 0 then
							doTele = floorSaveNoRevert["TeleDimension1Start"]
							mod.TeleportingToMausAlt = 2
						end
					end
				elseif dimension == Dimension.MIRROR then
					if floorSaveNoRevert["TeleDimension1Start"] and floorSaveNoRevert["TeleDimensionEntrance"] and currentDesc.GridIndex == floorSaveNoRevert["TeleDimension1Start"] then
						ourRoom = currentDesc.GridIndex
						if doTele and grident.State == 0 then
							doTele = floorSaveNoRevert["TeleDimensionEntrance"]
							doTeleDimension = Dimension.NORMAL
							mod.TeleportingToMausAlt = 2
						end
					elseif floorSaveNoRevert["TeleDimension1End"] and floorSaveNoRevert["TeleDimension2Start"] and currentDesc.GridIndex == floorSaveNoRevert["TeleDimension1End"] then
						ourRoom = currentDesc.GridIndex
						if doTele and grident.State == 2 then
							doTele = floorSaveNoRevert["TeleDimension2Start"]
							mod.TeleportingToMausAlt = 2
						end
					elseif floorSaveNoRevert["TeleDimension2Start"] and floorSaveNoRevert["TeleDimension1End"] and currentDesc.GridIndex == floorSaveNoRevert["TeleDimension2Start"] then
						ourRoom = currentDesc.GridIndex
						if doTele and grident.State == 0 then
							doTele = floorSaveNoRevert["TeleDimension1End"]
							mod.TeleportingToMausAlt = 0
						end
					elseif floorSaveNoRevert["TeleDimension2End"] and floorSaveNoRevert["TeleDimension3Start"] and currentDesc.GridIndex == floorSaveNoRevert["TeleDimension2End"] then
						ourRoom = currentDesc.GridIndex
						if doTele and grident.State == 2 then
							doTele = floorSaveNoRevert["TeleDimension3Start"]
							mod.TeleportingToMausAlt = 2
						end
					elseif floorSaveNoRevert["TeleDimension3Start"] and floorSaveNoRevert["TeleDimension2End"] and currentDesc.GridIndex == floorSaveNoRevert["TeleDimension3Start"] then
						ourRoom = currentDesc.GridIndex
						if doTele and grident.State == 0 then
							doTele = floorSaveNoRevert["TeleDimension2End"]
							mod.TeleportingToMausAlt = 0
						end
					end
				end
				if ourRoom then
					local sprite = grident:GetSprite()
					sprite:Update()
					if type(doTele) == "number" then
						game:StartRoomTransition(doTele, Direction.NO_DIRECTION, RoomTransitionAnim.TELEPORT, player, doTeleDimension)
					end
					return false
				end
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_PRE_GRID_ENTITY_TELEPORTER_UPDATE, mod.PreTeleporterUpdate)

function mod.PreTeleporterRender(grident)
	local game = Game()
	local level = game:GetLevel()
	local stage = level:GetStage()
	if stage == LevelStage.STAGE3_2 then
		local stageType = level:GetStageType()
		if stageType == StageType.STAGETYPE_REPENTANCE or stageType == StageType.STAGETYPE_REPENTANCE_B then
			local room = game:GetRoom()
			local roomType = room:GetType()
			if roomType == RoomType.ROOM_TELEPORTER or roomType == RoomType.ROOM_TELEPORTER_EXIT then
				local floorSaveNoRevert = mod.SaveManager.GetFloorSave(nil, true)
				local dimension = level:GetDimension()

				local ourRoom = false
				local teleIsOn = false
				local currentDesc = level:GetCurrentRoomDesc()
				if dimension == Dimension.NORMAL then
					if floorSaveNoRevert["TeleDimensionEntrance"] and floorSaveNoRevert["TeleDimension1Start"] and currentDesc.GridIndex == floorSaveNoRevert["TeleDimensionEntrance"] then
						ourRoom = currentDesc.GridIndex
						if grident.State == 0 then
							teleIsOn = true
						end
					end
				elseif dimension == Dimension.MIRROR then
					if floorSaveNoRevert["TeleDimension1Start"] and floorSaveNoRevert["TeleDimensionEntrance"] and currentDesc.GridIndex == floorSaveNoRevert["TeleDimension1Start"] then
						ourRoom = currentDesc.GridIndex
						if grident.State == 0 then
							teleIsOn = true
						end
					elseif floorSaveNoRevert["TeleDimension1End"] and floorSaveNoRevert["TeleDimension2Start"] and currentDesc.GridIndex == floorSaveNoRevert["TeleDimension1End"] then
						ourRoom = currentDesc.GridIndex
						if grident.State == 2 then
							teleIsOn = true
						end
					elseif floorSaveNoRevert["TeleDimension2Start"] and floorSaveNoRevert["TeleDimension1End"] and currentDesc.GridIndex == floorSaveNoRevert["TeleDimension2Start"] then
						ourRoom = currentDesc.GridIndex
						if grident.State == 0 then
							teleIsOn = true
						end
					elseif floorSaveNoRevert["TeleDimension2End"] and floorSaveNoRevert["TeleDimension3Start"] and currentDesc.GridIndex == floorSaveNoRevert["TeleDimension2End"] then
						ourRoom = currentDesc.GridIndex
						if grident.State == 2 then
							teleIsOn = true
						end
					elseif floorSaveNoRevert["TeleDimension3Start"] and floorSaveNoRevert["TeleDimension2End"] and currentDesc.GridIndex == floorSaveNoRevert["TeleDimension3Start"] then
						ourRoom = currentDesc.GridIndex
						if grident.State == 0 then
							teleIsOn = true
						end
					end
				end
				if type(ourRoom) == "number" then
					local sprite = grident:GetSprite()
					local desiredAnimNum = nil
					if teleIsOn then
						if ourRoom == floorSaveNoRevert["TeleDimensionEntrance"] then
							desiredAnimNum = 2
						elseif ourRoom == floorSaveNoRevert["TeleDimension1Start"] then
							desiredAnimNum = 3
						elseif ourRoom == floorSaveNoRevert["TeleDimension1End"] then
							desiredAnimNum = 7
						elseif ourRoom == floorSaveNoRevert["TeleDimension2Start"] then
							desiredAnimNum = 2
						elseif ourRoom == floorSaveNoRevert["TeleDimension2End"] then
							desiredAnimNum = 4
						elseif ourRoom == floorSaveNoRevert["TeleDimension3Start"] then
							desiredAnimNum = 7
						end
					else
						if ourRoom == floorSaveNoRevert["TeleDimensionEntrance"] then
							desiredAnimNum = 3
						elseif ourRoom == floorSaveNoRevert["TeleDimension1Start"] then
							desiredAnimNum = 2
						elseif ourRoom == floorSaveNoRevert["TeleDimension1End"] then
							desiredAnimNum = 2
						elseif ourRoom == floorSaveNoRevert["TeleDimension2Start"] then
							desiredAnimNum = 7
						elseif ourRoom == floorSaveNoRevert["TeleDimension2End"] then
							desiredAnimNum = 7
						elseif ourRoom == floorSaveNoRevert["TeleDimension3Start"] then
							desiredAnimNum = 4
						end
					end
					if desiredAnimNum then
						local desiredAnim = ""
						if stageType == StageType.STAGETYPE_REPENTANCE_B then
							desiredAnim = "gfx/grid/grid_teleporter" .. desiredAnimNum .. "_gehenna.anm2"
						else
							desiredAnim = "gfx/grid/grid_teleporter" .. desiredAnimNum .. ".anm2"
						end
						if string.lower(sprite:GetFilename()) ~= desiredAnim then
							sprite:Load(desiredAnim, true)
						end
					end
					if teleIsOn then
						if not sprite:IsPlaying("IdleOn") then
							sprite:Play("IdleOn", true)
						end
					else
						if not sprite:IsPlaying("IdleOff") then
							sprite:Play("IdleOff", true)
						end
					end
				end
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_PRE_GRID_ENTITY_TELEPORTER_RENDER, mod.PreTeleporterRender)

function mod.IsMausTreasureRoom()
	local game = Game()
	local level = game:GetLevel()
	local stage = level:GetStage()
	if stage == LevelStage.STAGE3_2 then
		local stageType = level:GetStageType()
		if stageType == StageType.STAGETYPE_REPENTANCE or stageType == StageType.STAGETYPE_REPENTANCE_B then
			if level:GetDimension() == Dimension.MIRROR then
				local room = game:GetRoom()
				local roomType = room:GetType()
				if roomType == RoomType.ROOM_TREASURE then
					return true
				end
			end
		end
	end
end

function mod.PreLevelSelect(stage, stageType)
	local game = Game()
	local isGreed = game:IsGreedMode()
	if not isGreed then
		if stage == LevelStage.STAGE2_2 and (stageType == StageType.STAGETYPE_REPENTANCE or stageType == StageType.STAGETYPE_REPENTANCE_B) and not PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_KNIFE_PIECE_1) then
			for playerIndex, player in ipairs(PlayerManager.GetPlayers()) do
				player:AddCollectible(CollectibleType.COLLECTIBLE_KNIFE_PIECE_1)
			end
			mod.AddedFakeKnifePiece = true
		end
	end
end
mod.AddCallback(ModCallbacks.MC_PRE_LEVEL_SELECT, mod.PreLevelSelect)

function mod.PreUseCardMausTeleporterStart(cardID, player, useFlags)
	local game = Game()
	local level = game:GetLevel()
	local stage = level:GetStage()
	if stage == LevelStage.STAGE3_2 then
		local stageType = level:GetStageType()
		if stageType == StageType.STAGETYPE_REPENTANCE or stageType == StageType.STAGETYPE_REPENTANCE_B then
			local dimension = level:GetDimension()
			if dimension == Dimension.MIRROR then
				local floorSaveNoRevert = mod.SaveManager.GetFloorSave(nil, true)
				if floorSaveNoRevert["TeleDimension1Start"] then
					game:StartRoomTransition(floorSaveNoRevert["TeleDimension1Start"], Direction.NO_DIRECTION, RoomTransitionAnim.TELEPORT, player, Dimension.MIRROR)
					return true
				end
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_PRE_USE_CARD, mod.PreUseCardMausTeleporterStart, Card.CARD_FOOL)

function mod.PreUseCardMausTeleporterEnd(cardID, player, useFlags)
	local game = Game()
	local level = game:GetLevel()
	local stage = level:GetStage()
	if stage == LevelStage.STAGE3_2 then
		local stageType = level:GetStageType()
		if stageType == StageType.STAGETYPE_REPENTANCE or stageType == StageType.STAGETYPE_REPENTANCE_B then
			local dimension = level:GetDimension()
			if dimension == Dimension.MIRROR then
				local floorSaveNoRevert = mod.SaveManager.GetFloorSave(nil, true)
				if floorSaveNoRevert["TeleDimension3End"] then
					game:StartRoomTransition(floorSaveNoRevert["TeleDimension3End"], Direction.NO_DIRECTION, RoomTransitionAnim.TELEPORT, player, Dimension.MIRROR)
					return true
				end
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_PRE_USE_CARD, mod.PreUseCardMausTeleporterEnd, Card.CARD_EMPEROR)
mod.AddCallback(ModCallbacks.MC_PRE_USE_CARD, mod.PreUseCardMausTeleporterEnd, Card.CARD_REVERSE_MOON)

function mod.PreOpenMomsChest(pickup, player)
	if mod.IsMausTreasureRoom() then
		local pickupData = mod.GetData(pickup)
		pickupData.BecomeItem = true
		return false
	end
end
mod.AddCallback(ModCallbacks.MC_PRE_OPEN_CHEST, mod.PreOpenMomsChest, PickupVariant.PICKUP_MOMSCHEST)

function mod.OnUpdateMomsChest(pickup)
	if mod.IsMausTreasureRoom() then
		local pickupData = mod.GetData(pickup)
		if pickupData.BecomeItem then
			pickupData.BecomeItem = false
			local loot = pickup:GetLootList(shouldAdvance)
			local lootEntries = loot:GetEntries()
			for _, lootEntry in ipairs(lootEntries) do
				pickup:Morph(lootEntry:GetType(), lootEntry:GetVariant(), lootEntry:GetSubType(), true, true, true)
				pickup:SetAlternatePedestal(PedestalType.MOMS_CHEST)
				SFXManager():Play(SoundEffect.SOUND_CHEST_OPEN, Options.SFXVolume*2)
				break
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_POST_PICKUP_UPDATE, mod.OnUpdateMomsChest, PickupVariant.PICKUP_MOMSCHEST)

function mod.PreGetLootList(pickup, advance)
	if pickup.Variant == PickupVariant.PICKUP_MOMSCHEST and mod.IsMausTreasureRoom() then
		local itemID = CollectibleType.COLLECTIBLE_KNIFE_PIECE_1
		if PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_KNIFE_PIECE_1) and not PlayerManager.AnyoneHasCollectible(CollectibleType.COLLECTIBLE_KNIFE_PIECE_2) then
			itemID = CollectibleType.COLLECTIBLE_KNIFE_PIECE_2
		else
			itemID = game:GetItemPool():GetCollectible(ItemPoolType.POOL_MOMS_CHEST, true, pickup.DropSeed)
		end
		local loot = LootList()
		loot:PushEntry(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE, itemID, pickup.DropSeed)
		return loot
	end
end
mod.AddCallback(ModCallbacks.MC_PRE_PICKUP_GET_LOOT_LIST, mod.PreGetLootList)

function mod.OnMistUpdateTeleDimension(effect)
	local game = Game()
	local level = game:GetLevel()
	local stage = level:GetStage()
	if stage == LevelStage.STAGE3_2 then
		local stageType = level:GetStageType()
		if stageType == StageType.STAGETYPE_REPENTANCE or stageType == StageType.STAGETYPE_REPENTANCE_B then
			local dimension = level:GetDimension()
			if dimension == Dimension.MIRROR then
				effect:Remove()
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, mod.OnMistUpdateTeleDimension, EffectVariant.MIST)

function mod.PreChangeRoomTeleDimension(roomidx, dimension)
	local game = Game()
	local level = game:GetLevel()
	local stage = level:GetStage()
	if stage == LevelStage.STAGE3_2 then
		local stageType = level:GetStageType()
		if stageType == StageType.STAGETYPE_REPENTANCE or stageType == StageType.STAGETYPE_REPENTANCE_B then
			if dimension == Dimension.MIRROR and roomidx < 0 then
				local desiredroom = level:GetRoomByIdx(roomidx, Dimension.MIRROR)
				if not desiredroom.Data then
					return {roomidx, Dimension.NORMAL}
				end
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_PRE_CHANGE_ROOM, mod.PreChangeRoomTeleDimension)
