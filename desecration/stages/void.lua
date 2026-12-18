local mod = Desecration

mod.NumVoidRooms = 12
mod.NumHardVoidRooms = 4
mod.NumWeirdVoidRooms = 2
mod.NumHardmodeHardVoidRooms = 8
mod.NumHardmodeWeirdVoidRooms = 0
function mod.OnNewLevelVoid()
	local floorSaveNoRevert = mod.SaveManager.GetFloorSave(nil, true)
	if not floorSaveNoRevert.DidFloorGen then
		local game = Game()
		if not game:IsGreedMode() then
			local level = game:GetLevel()
			local stage = level:GetAbsoluteStage()
			if stage == LevelStage.STAGE7 then
				local rng = RNG(level:GetDungeonPlacementSeed())

				--save some of the already made rooms for our new floor
				local rooms = level:GetRooms()
				local dif15rooms = {}
				local dif20rooms = {}
				local startingroom = nil
				local bossroom = nil
				local secretConfig = nil
				local secretConfig2 = nil
				local supersecretConfig = nil
				local ultrasecretConfig = nil
				for i=0, rooms.Size-1 do
					local roomDesc = rooms:Get(i)
					local roomData = roomDesc.Data
					if roomDesc.GridIndex == GridRooms.ROOM_STARTING_IDX then
						startingroom = roomData
					elseif roomData.Type == RoomType.ROOM_BOSS then
						if roomData.Subtype == BossType.DELIRIUM then
							bossroom = roomData
						end
					elseif roomData.Type == RoomType.ROOM_SECRET then
						if not secretConfig then
							secretConfig = roomData
						else
							secretConfig2 = roomData
						end
					elseif roomData.Type == RoomType.ROOM_SUPERSECRET then
						supersecretConfig = roomData
					elseif roomData.Type == RoomType.ROOM_ULTRASECRET then
						ultrasecretConfig = roomData
					elseif roomData.Type == RoomType.ROOM_DEFAULT then
						if roomData.Difficulty >= 20 then
							dif20rooms[#dif20rooms+1] = roomData
						elseif roomData.Difficulty >= 15 then --intentially making this >= 15 and not == 15, for void exclusive easier rooms at 19 or less
							dif15rooms[#dif15rooms+1] = roomData
						end
					end
				end

				--get num rooms
				local numHardRooms = mod.NumHardVoidRooms
				local numWeirdRooms = mod.NumWeirdVoidRooms
				if game:IsHardMode() then
					numHardRooms = mod.NumHardmodeHardVoidRooms
				end
				local numEasyRooms = mod.NumVoidRooms - (numHardRooms+numWeirdRooms)

				--place the starting room
				level:TryPlaceRoom(startingroom, GridRooms.ROOM_STARTING_IDX, Dimension.MIRROR, rng:Next(), true, true, true)

				--place some random rooms
				local easyPlaced = 0
				local hardPlaced = 0
				local weirdPlaced = 0
				for i=0, numEasyRooms+numHardRooms+numWeirdRooms do
					local requiredoors = 1
					if i ~= numEasyRooms and i ~= numHardRooms and i ~= numWeirdRooms then
						requiredoors = rng:RandomInt(3, 4)
					end

					local minDiff = 16
					local maxDiff = 20

					if hardPlaced >= numHardRooms then
						maxDiff = 19
					end
					if weirdPlaced >= numWeirdRooms then
						minDiff = 19
					end
					if easyPlaced >= numEasyRooms then
						if hardPlaced < numHardRooms then
							minDiff = 20
							maxDiff = 20
						elseif weirdPlaced < numWeirdRooms then
							minDiff = 16
							maxDiff = 17
						end
					end

					local placedRoom = mod.TryPlaceRandomRoom(nil, Dimension.MIRROR, rng, true, true, false, nil, minDiff, maxDiff, nil, requiredoors)
					if not placedRoom and (easyPlaced < numEasyRooms or weirdPlaced < numWeirdRooms) then
						minDiff = 15
						placedRoom = mod.TryPlaceRandomRoom(nil, Dimension.MIRROR, rng, true, true, false, nil, minDiff, maxDiff, nil, requiredoors)
					end
					if not placedRoom and minDiff == 16 then
						minDiff = 15
						placedRoom = mod.TryPlaceRandomRoom(nil, Dimension.MIRROR, rng, true, true, false, nil, minDiff, maxDiff, nil, requiredoors)
					end
					if placedRoom and placedRoom.Data and placedRoom.Data.Difficulty then
						if placedRoom.Data.Difficulty >= 20 then
							hardPlaced = hardPlaced+1
						elseif placedRoom.Data.Difficulty == 16 or placedRoom.Data.Difficulty == 17 then
							weirdPlaced = weirdPlaced+1
						else
							easyPlaced = easyPlaced+1
						end
					end
				end

				--place the deli boss room somewhere else
				local validBossGrids = level:FindValidRoomPlacementLocations(bossroom, Dimension.MIRROR, false, false)
				if #validBossGrids > 0 then
					local useGrid = validBossGrids[rng:RandomInt(1, #validBossGrids)]
					level:TryPlaceRoom(bossroom, useGrid, Dimension.MIRROR, rng:Next(), false, false, false)
				end

				--place secret rooms
				local numSecrets = 1
				if PlayerManager.AnyoneHasTrinket(TrinketType.TRINKET_FRAGMENTED_CARD) then
					numSecrets = numSecrets+1
				end
				for i=1, numSecrets do
					local useConfig = secretConfig
					if i == 2 then
						useConfig = secretConfig2
					end
					local validSecretGrids = level:FindValidRoomPlacementLocations(useConfig, Dimension.MIRROR, true, true)
					local validSecretGrids1 = {}
					local validSecretGrids2 = {}
					local validSecretGrids3 = {}
					local validSecretGrids4 = {}
					for _,placementindex in ipairs(validSecretGrids) do
						local neighbors = level:GetNeighboringRooms(placementindex, useConfig.Shape, Dimension.MIRROR)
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
						level:TryPlaceRoom(useConfig, secretGrid, Dimension.MIRROR, rng:Next(), true, true, false)
					end
				end

				--place super secret room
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
							if roomType1 == RoomType.ROOM_BOSS then
								distFromBoss = math.min(distFromBoss,1)
								break
							elseif neighborDesc1.GridIndex ~= neighborDesc.GridIndex and neighborDesc1.GridIndex ~= placementindex then
								local neighbors2 = level:GetNeighboringRooms(neighborDesc1.GridIndex, neighborDesc1.Data.Shape, Dimension.MIRROR)
								for doorslot2,neighborDesc2 in pairs(neighbors2) do
									local roomType2 = neighborDesc2.Data.Type
									if roomType2 == RoomType.ROOM_BOSS then
										distFromBoss = math.min(distFromBoss,2)
										break
									elseif neighborDesc2.GridIndex ~= neighborDesc1.GridIndex and neighborDesc2.GridIndex ~= neighborDesc.GridIndex and neighborDesc2.GridIndex ~= placementindex then
										local neighbors3 = level:GetNeighboringRooms(neighborDesc2.GridIndex, neighborDesc2.Data.Shape, Dimension.MIRROR)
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
					level:TryPlaceRoom(supersecretConfig, supersecretGrid, Dimension.MIRROR, rng:Next(), true, true, false)
				end

				--place ultra secret room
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

				floorSaveNoRevert.DidFloorGen = true

				--update minimapapi
				if MinimapAPI then
					MinimapAPI:LoadDefaultMap()
					MinimapAPI:updatePlayerPos()
					MinimapAPI:UpdateExternalMap()
				end

				game:StartRoomTransition(GridRooms.ROOM_STARTING_IDX, Direction.NO_DIRECTION, RoomTransitionAnim.MAZE, Isaac.GetPlayer(), Dimension.MIRROR)
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_POST_NEW_LEVEL, mod.OnNewLevelVoid)

mod.RedMistColor = Color(2,0,0,1)
function mod.OnMistUpdateVoid(effect)
	local game = Game()
	local level = game:GetLevel()
	local stage = level:GetStage()
	if stage == LevelStage.STAGE7 then
		local dimension = level:GetDimension()
		if dimension == Dimension.MIRROR then
			effect.Color = mod.RedMistColor
		end
	end
end
mod.AddCallback(ModCallbacks.MC_POST_EFFECT_UPDATE, mod.OnMistUpdateVoid, EffectVariant.MIST)

function mod.PreChangeRoomVoid(roomidx, dimension)
	local game = Game()
	local level = game:GetLevel()
	local stage = level:GetStage()
	if stage == LevelStage.STAGE7 then
		if dimension == Dimension.NORMAL then
			if roomidx >= 0 then
				local desiredroom = level:GetRoomByIdx(roomidx, Dimension.MIRROR)
				if desiredroom.Data then
					return {roomidx, Dimension.MIRROR}
				else
					return {GridRooms.ROOM_STARTING_IDX, Dimension.MIRROR}
				end
			end
		elseif dimension == Dimension.MIRROR then
			if roomidx < 0 then
				local desiredroom = level:GetRoomByIdx(roomidx, Dimension.MIRROR)
				if not desiredroom.Data then
					return {roomidx, Dimension.NORMAL}
				end
			end
		end
	end
end
mod.AddCallback(ModCallbacks.MC_PRE_CHANGE_ROOM, mod.PreChangeRoomVoid)
