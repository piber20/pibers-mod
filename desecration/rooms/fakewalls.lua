local mod = Desecration

function mod.ReplaceFakeWallSheet(sprite, filename)
	if filename then
		for i=1,12 do
			sprite:ReplaceSpritesheet(i, "gfx/backdrop/" .. filename, false)
		end
		for i=16,19 do
			sprite:ReplaceSpritesheet(i, "gfx/backdrop/" .. filename, false)
		end
		sprite:LoadGraphics()
	end
	return sprite
end

function mod.ReplaceShadingSheet(sprite, filename)
	if filename then
		sprite:ReplaceSpritesheet(0, "gfx/backdrop/shading/" .. filename, false)
		for i=13,15 do
			sprite:ReplaceSpritesheet(i, "gfx/backdrop/shading/" .. filename, false)
		end
		sprite:LoadGraphics()
	end
	return sprite
end

function mod.CreateShadingSprite(filename)
	filename = filename or "shading.png"
	local sprite = Sprite("gfx/backdrop/shading/shading.anm2", true)
	sprite:Play("Shading")
	mod.ReplaceShadingSheet(sprite, filename)
	return sprite
end

function mod.CreateFakeWallSprites(name, renderpos, shadingname, shadingaligns, forceanim, cover)
	if shadingaligns == nil then
		shadingaligns = true
	end
	local group = {}
	group.Floor = Sprite("gfx/backdrop/shading/shading.anm2", true)
	group.Floor:Play(name .. "Floors")
	group.Wall = Sprite("gfx/backdrop/shading/shading.anm2", true)
	group.Wall:Play(name .. "Walls")
	if shadingname and not forceanim then
		group.Shading = mod.CreateShadingSprite(shadingname)
	else
		group.Shading = Sprite("gfx/backdrop/shading/shading.anm2", true)
		group.Shading:Play(name .. "Shading")
		if shadingname then
			mod.ReplaceShadingSheet(group.Shading, shadingname)
		end
	end
	if renderpos then
		group.RenderPos = renderpos
		if shadingaligns then
			group.ShadingPos = renderpos
		end
	end
	if cover then
		group.CoverPos = cover
	end
	return group
end

mod.FakeWallBg = {}
for enum, value in pairs(RoomShape) do
	if value == RoomShape.ROOMSHAPE_1x1 then
		mod.FakeWallBg[value] = {}
		mod.FakeWallBg[value].Shading = mod.CreateShadingSprite()
	elseif value < RoomShape.NUM_ROOMSHAPES then
		mod.FakeWallBg[value] = {}
		mod.FakeWallBg[value].Shading = mod.CreateShadingSprite(string.gsub(enum,"ROOMSHAPE_","shading_") .. ".png")
	end
end

mod.FakeWallBg[RoomShape.ROOMSHAPE_IH].AltWalls = {
	[1] = {
		["TinySquareL"] = {
			49,50,51,52,53,54,55,56,57,58,
			64,65,66,67,68,69,70,71,72,73,
			79,80,81,82,83,84,85,86,87,88
		},
		["TinySquareR"] = {
			46,47,48,49,50,51,52,53,54,55,
			61,62,63,64,65,66,67,68,69,70,
			76,77,78,79,80,81,82,83,84,85
		}
	},
	[2] = {
		["TinySquareL_TinySquareR"] = {
			49,50,51,52,53,54,55,
			64,65,66,67,68,69,70,
			79,80,81,82,83,84,85
		}
	},
	[3] = {
		["TinyClosetL"] = {
			51,52,53,54,55,56,57,58,
			66,67,68,69,70,71,72,73,
			81,82,83,84,85,86,87,88
		},
		["TinyClosetR"] = {
			46,47,48,49,50,51,52,53,
			61,62,63,64,65,66,67,68,
			76,77,78,79,80,81,82,83
		}
	},
	[4] = {
		["TinyClosetL_TinySquareR"] = {
			51,52,53,54,55,
			66,67,68,69,70,
			81,82,83,84,85
		},
		["TinySquareL_TinyClosetR"] = {
			49,50,51,52,53,
			64,65,66,67,68,
			79,80,81,82,83
		}
	},
	[5] = {
		["ClosetL"] = {
			53,54,55,56,57,58,
			68,69,70,71,72,73,
			83,84,85,86,87,88
		},
		["ClosetR"] = {
			46,47,48,49,50,51,
			61,62,63,64,65,66,
			76,77,78,79,80,81
		}
	}
}

mod.FakeWallBg[RoomShape.ROOMSHAPE_IV].AltWalls = {
	[1] = {
		["TinySquareU"] = {
			20,			24,
			35,			39,
			50,			54,
			65,66,67,68,69,
			80,81,82,83,84,
			95,96,97,98,99,
			110,111,112,113,114
		},
		["TinySquareD"] = {
			20,21,22,23,24,
			35,36,37,38,39,
			50,51,52,53,54,
			65,66,67,68,69,
			80,			84,
			95,			99,
			110,		114
		}
	},
	[2] = {
		["TinyTallClosetU"] = {
			20,			24,
			35,			39,
			50,			54,
			65,			69,
			80,			84,
			95,96,97,98,99,
			110,111,112,113,114
		},
		["TinyTallClosetD"] = {
			20,21,22,23,24,
			35,36,37,38,39,
			50,			54,
			65,			69,
			80,			84,
			95,			99,
			110,		114
		}
	},
	[3] = {
		["SkinnyHallway"] = {
			20,			24,
			35,			39,
			50,			54,
			65,			69,
			80,			84,
			95,			99,
			110,		114
		}
	},
	[4] = {
		["TinyClosetU"] = {
			65,66,67,68,69,
			80,81,82,83,84,
			95,96,97,98,99,
			110,111,112,113,114
		},
		["TinyClosetD"] = {
			20,21,22,23,24,
			35,36,37,38,39,
			50,51,52,53,54,
			65,66,67,68,69
		}
	},
	[5] = {
		["SquareU"] = {
			95,96,97,98,99,
			110,111,112,113,114
		},
		["SquareD"] = {
			20,21,22,23,24,
			35,36,37,38,39,
		}
	}
}

mod.FakeWallBg[RoomShape.ROOMSHAPE_1x1].AltWalls = {
	[1] = {
		["TinyTallClosetL"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
					 34,35,36,37,38,39,40,41,42,43,
					 49,50,51,52,53,54,55,56,57,58,
					 64,65,66,67,68,69,70,71,72,73,
					 79,80,81,82,83,84,85,86,87,88,
					 94,95,96,97,98,99,100,101,102,103,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		},
		["TinyTallClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
			31,32,33,34,35,36,37,38,39,40,
			46,47,48,49,50,51,52,53,54,55,
			61,62,63,64,65,66,67,68,69,70,
			76,77,78,79,80,81,82,83,84,85,
			91,92,93,94,95,96,97,98,99,100,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		}
	},
	[2] = {
		["TinyTallClosetL_TinySquareR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
					 34,35,36,37,38,39,40,41,42,43,
					 49,50,51,52,53,54,55,
					 64,65,66,67,68,69,70,
					 79,80,81,82,83,84,85,
					 94,95,96,97,98,99,100,101,102,103,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		},
		["TinySquareL_TinyTallClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
			31,32,33,34,35,36,37,38,39,40,
					 49,50,51,52,53,54,55,
					 64,65,66,67,68,69,70,
					 79,80,81,82,83,84,85,
			91,92,93,94,95,96,97,98,99,100,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		}
	},
	[3] = {
		["TinyTallClosetL_TinyClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
					 34,35,36,37,38,39,40,41,42,43,
					 49,50,51,52,53,
					 64,65,66,67,68,
					 79,80,81,82,83,
					 94,95,96,97,98,99,100,101,102,103,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		},
		["TinyClosetL_TinyTallClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
			31,32,33,34,35,36,37,38,39,40,
						   51,52,53,54,55,
						   66,67,68,69,70,
						   81,82,83,84,85,
			91,92,93,94,95,96,97,98,99,100,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		}
	},
	[4] = {
		["TinyTallClosetL_TinyTallClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
					 34,35,36,37,38,39,40,
					 49,50,51,52,53,54,55,
					 64,65,66,67,68,69,70,
					 79,80,81,82,83,84,85,
					 94,95,96,97,98,99,100,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		}
	},
	[5] = {
		["SquareL"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
						   36,37,38,39,40,41,42,43,
						   51,52,53,54,55,56,57,58,
						   66,67,68,69,70,71,72,73,
						   81,82,83,84,85,86,87,88,
						   96,97,98,99,100,101,102,103,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		},
		["SquareR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
			31,32,33,34,35,36,37,38,
			46,47,48,49,50,51,52,53,
			61,62,63,64,65,66,67,68,
			76,77,78,79,80,81,82,83,
			91,92,93,94,95,96,97,98,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		}
	},
	[6] = {
		["SquareL_TinySquareR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
						   36,37,38,39,40,41,42,43,
						   51,52,53,54,55,
						   66,67,68,69,70,
						   81,82,83,84,85,
						   96,97,98,99,100,101,102,103,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		},
		["TinySquareL_SquareR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
			31,32,33,34,35,36,37,38,
					 49,50,51,52,53,
					 64,65,66,67,68,
					 79,80,81,82,83,
			91,92,93,94,95,96,97,98,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		}
	},
	[7] = {
		["SquareL_TinyTallClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
						   36,37,38,39,40,
						   51,52,53,54,55,
						   66,67,68,69,70,
						   81,82,83,84,85,
						   96,97,98,99,100,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		},
		["TinyTallClosetL_SquareR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
					 34,35,36,37,38,
					 49,50,51,52,53,
					 64,65,66,67,68,
					 79,80,81,82,83,
					 94,95,96,97,98,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		}
	},
	[8] = {
		["WideClosetL"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
								 38,39,40,41,42,43,
								 53,54,55,56,57,58,
								 68,69,70,71,72,73,
								 83,84,85,86,87,88,
								 98,99,100,101,102,103,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		},
		["WideClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
			31,32,33,34,35,36,
			46,47,48,49,50,51,
			61,62,63,64,65,66,
			76,77,78,79,80,81,
			91,92,93,94,95,96,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		}
	},
	[9] = {
		["BigClosetL"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
									   40,41,42,43,
									   55,56,57,58,
									   70,71,72,73,
									   85,86,87,88,
									   100,101,102,103,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		},
		["BigClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
			31,32,33,34,
			46,47,48,49,
			61,62,63,64,
			76,77,78,79,
			91,92,93,94,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		}
	},
	[10] = {
		["TallClosetL"] = {
			19,20,21,22,23,24,25,26,27,28,
			34,35,36,37,38,39,40,41,42,43,
			49,50,51,52,53,54,55,56,57,58,
			64,65,66,67,68,69,70,71,72,73,
			79,80,81,82,83,84,85,86,87,88,
			94,95,96,97,98,99,100,101,102,103,
			109,110,111,112,113,114,115,116,117,118
		},
		["TallClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,
			31,32,33,34,35,36,37,38,39,40,
			46,47,48,49,50,51,52,53,54,55,
			61,62,63,64,65,66,67,68,69,70,
			76,77,78,79,80,81,82,83,84,85,
			91,92,93,94,95,96,97,98,99,100,
			106,107,108,109,110,111,112,113,114,115
		}
	},
	[11] = {
		["TallClosetL_TinySquareR"] = {
			19,20,21,22,23,24,25,26,27,28,
			34,35,36,37,38,39,40,41,42,43,
			49,50,51,52,53,54,55,
			64,65,66,67,68,69,70,
			79,80,81,82,83,84,85,
			94,95,96,97,98,99,100,101,102,103,
			109,110,111,112,113,114,115,116,117,118
		},
		["TinySquareL_TallClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,
			31,32,33,34,35,36,37,38,39,40,
					 49,50,51,52,53,54,55,
					 64,65,66,67,68,69,70,
					 79,80,81,82,83,84,85,
			91,92,93,94,95,96,97,98,99,100,
			106,107,108,109,110,111,112,113,114,115
		}
	},
	[12] = {
		["TallClosetL_TinyClosetR"] = {
			19,20,21,22,23,24,25,26,27,28,
			34,35,36,37,38,39,40,41,42,43,
			49,50,51,52,53,
			64,65,66,67,68,
			79,80,81,82,83,
			94,95,96,97,98,99,100,101,102,103,
			109,110,111,112,113,114,115,116,117,118
		},
		["TinyClosetL_TallClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,
			31,32,33,34,35,36,37,38,39,40,
						   51,52,53,54,55,
						   66,67,68,69,70,
						   81,82,83,84,85,
			91,92,93,94,95,96,97,98,99,100,
			106,107,108,109,110,111,112,113,114,115
		}
	},
	[13] = {
		["TallClosetL_TinyTallClosetR"] = {
			19,20,21,22,23,24,25,26,27,28,
			34,35,36,37,38,39,40,
			49,50,51,52,53,54,55,
			64,65,66,67,68,69,70,
			79,80,81,82,83,84,85,
			94,95,96,97,98,99,100,
			109,110,111,112,113,114,115,116,117,118
		},
		["TinyTallClosetL_TallClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,
					 34,35,36,37,38,39,40,
					 49,50,51,52,53,54,55,
					 64,65,66,67,68,69,70,
					 79,80,81,82,83,84,85,
					 94,95,96,97,98,99,100,
			106,107,108,109,110,111,112,113,114,115
		}
	},
	[14] = {
		["TallClosetL_SquareR"] = {
			19,20,21,22,23,24,25,26,27,28,
			34,35,36,37,38,
			49,50,51,52,53,
			64,65,66,67,68,
			79,80,81,82,83,
			94,95,96,97,98,
			109,110,111,112,113,114,115,116,117,118
		},
		["SquareL_TallClosetR"] = {
			16,17,18,19,20,21,22,23,24,25,
						   36,37,38,39,40,
						   51,52,53,54,55,
						   66,67,68,69,70,
						   81,82,83,84,85,
						   96,97,98,99,100,
			106,107,108,109,110,111,112,113,114,115
		}
	},
	[15] = {
		["TallClosetL_TallClosetR"] = {
			19,20,21,22,23,24,25,
			34,35,36,37,38,39,40,
			49,50,51,52,53,54,55,
			64,65,66,67,68,69,70,
			79,80,81,82,83,84,85,
			94,95,96,97,98,99,100,
			109,110,111,112,113,114,115
		}
	},
	[16] = {
		["WideTallClosetL"] = {
			21,22,23,24,25,26,27,28,
			36,37,38,39,40,41,42,43,
			51,52,53,54,55,56,57,58,
			66,67,68,69,70,71,72,73,
			81,82,83,84,85,86,87,88,
			96,97,98,99,100,101,102,103,
			111,112,113,114,115,116,117,118
		},
		["WideTallClosetR"] = {
			16,17,18,19,20,21,22,23,
			31,32,33,34,35,36,37,38,
			46,47,48,49,50,51,52,53,
			61,62,63,64,65,66,67,68,
			76,77,78,79,80,81,82,83,
			91,92,93,94,95,96,97,98,
			106,107,108,109,110,111,112,113
		}
	},
	[17] = {
		["WideTallClosetL_TinySquareR"] = {
			21,22,23,24,25,26,27,28,
			36,37,38,39,40,41,42,43,
			51,52,53,54,55,
			66,67,68,69,70,
			81,82,83,84,85,
			96,97,98,99,100,101,102,103,
			111,112,113,114,115,116,117,118
		},
		["TinySquareL_WideTallClosetR"] = {
			16,17,18,19,20,21,22,23,
			31,32,33,34,35,36,37,38,
					 49,50,51,52,53,
					 64,65,66,67,68,
					 79,80,81,82,83,
			91,92,93,94,95,96,97,98,
			106,107,108,109,110,111,112,113
		}
	},
	[18] = {
		["WideTallClosetL_TinyClosetR"] = {
			21,22,23,24,25,26,27,28,
			36,37,38,39,40,
			51,52,53,54,55,
			66,67,68,69,70,
			81,82,83,84,85,
			96,97,98,99,100,
			111,112,113,114,115,116,117,118
		},
		["TinyClosetL_WideTallClosetR"] = {
			16,17,18,19,20,21,22,23,
					 34,35,36,37,38,
					 49,50,51,52,53,
					 64,65,66,67,68,
					 79,80,81,82,83,
					 94,95,96,97,98,
			106,107,108,109,110,111,112,113
		}
	},
	[19] = {
		["WideTallClosetL_TinyTallClosetR"] = {
			21,22,23,24,25,
			36,37,38,39,40,
			51,52,53,54,55,
			66,67,68,69,70,
			81,82,83,84,85,
			96,97,98,99,100,
			111,112,113,114,115
		},
		["TinyTallClosetL_WideTallClosetR"] = {
			19,20,21,22,23,
			34,35,36,37,38,
			49,50,51,52,53,
			64,65,66,67,68,
			79,80,81,82,83,
			94,95,96,97,98,
			109,110,111,112,113
		}
	},
	[20] = {
		["ClosetU"] = {
			16,17,18,					  26,27,28,
			31,32,33,					  41,42,43,
			46,47,48,					  56,57,58,
			61,62,63,64,65,66,67,68,69,70,71,72,73,
			76,77,78,79,80,81,82,83,84,85,86,87,88,
			91,92,93,94,95,96,97,98,99,100,101,102,103,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		},
		["ClosetD"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
			31,32,33,34,35,36,37,38,39,40,41,42,43,
			46,47,48,49,50,51,52,53,54,55,56,57,58,
			61,62,63,64,65,66,67,68,69,70,71,72,73,
			76,77,78,					  86,87,88,
			91,92,93,					  101,102,103,
			106,107,108,				  116,117,118
		}
	},
	[21] = {
		["WideClosetU"] = {
			16,17,18,					  26,27,28,
			31,32,33,					  41,42,43,
			46,47,48,					  56,57,58,
			61,62,63,					  71,72,73,
			76,77,78,					  86,87,88,
			91,92,93,94,95,96,97,98,99,100,101,102,103,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		},
		["WideClosetD"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
			31,32,33,34,35,36,37,38,39,40,41,42,43,
			46,47,48,					  56,57,58,
			61,62,63,					  71,72,73,
			76,77,78,					  86,87,88,
			91,92,93,					  101,102,103,
			106,107,108,				  116,117,118
		}
	},
	[22] = {
		["BigClosetU"] = {
			16,17,							 27,28,
			31,32,							 42,43,
			46,47,							 57,58,
			61,62,							 72,73,
			76,77,							 87,88,
			91,92,93,94,95,96,97,98,99,100,101,102,103,
			106,107,108,109,110,111,112,113,114,115,116,117,118
		},
		["BigClosetD"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,
			31,32,33,34,35,36,37,38,39,40,41,42,43,
			46,47,							 57,58,
			61,62,							 72,73,
			76,77,							 87,88,
			91,92,							 102,103,
			106,107,						 117,118
		}
	},
	[23] = {
		["BigSquareL"] = {
			23,24,25,26,27,28,
			38,39,40,41,42,43,
			53,54,55,56,57,58,
			68,69,70,71,72,73,
			83,84,85,86,87,88,
			98,99,100,101,102,103,
			113,114,115,116,117,118
		},
		["BigSquareR"] = {
			16,17,18,19,20,21,
			31,32,33,34,35,36,
			46,47,48,49,50,51,
			61,62,63,64,65,66,
			76,77,78,79,80,81,
			91,92,93,94,95,96,
			106,107,108,109,110,111,
		},
		["BigSquare"] = {
			16,17,18,					  26,27,28,
			31,32,33,					  41,42,43,
			46,47,48,					  56,57,58,
			61,62,63,					  71,72,73,
			76,77,78,					  86,87,88,
			91,92,93,					  101,102,103,
			106,107,108,				  116,117,118
		}
	},
	[24] = {
		["WideHallway"] = {
			16,17,18,19,20,21,22,23,24,25,26,27,28,





			106,107,108,109,110,111,112,113,114,115,116,117,118
		}
	}
}

mod.FakeWallBg.ClosetL			= mod.CreateFakeWallSprites("Closet",		  nil,				"shading_closet_l.png")
mod.FakeWallBg.ClosetR			= mod.CreateFakeWallSprites("Closet",		  Vector(300,140),	"shading_closet_r.png", false)
mod.FakeWallBg.ClosetU			= mod.CreateFakeWallSprites("Closet",		  Vector(180,60),	"shading_closet_l.png", true, true)
mod.FakeWallBg.ClosetD			= mod.CreateFakeWallSprites("Closet",		  Vector(180,216),	"shading_closet_l.png", true, true)
mod.FakeWallBg.TallClosetL		= mod.CreateFakeWallSprites("SkinnyHallway",  Vector(60,60),	"shading_iv.png",		true, true)
mod.FakeWallBg.TallClosetR		= mod.CreateFakeWallSprites("SkinnyHallway",  Vector(458,60),	"shading_iv.png",		true, true)
mod.FakeWallBg.TallClosetU		= mod.CreateFakeWallSprites("SkinnyHallway",  Vector(260,60),	"shading_iv.png",		true, true)
mod.FakeWallBg.TallClosetD		= mod.CreateFakeWallSprites("SkinnyHallway",  Vector(260,140),	"shading_iv.png",		true, true)
mod.FakeWallBg.WideClosetL		= mod.CreateFakeWallSprites("WideCloset",	  Vector(60,98),	"shading.png",			true, true)
mod.FakeWallBg.WideClosetR		= mod.CreateFakeWallSprites("WideCloset",	  Vector(300,98),	"shading.png",			true, true)
mod.FakeWallBg.WideClosetU		= mod.CreateFakeWallSprites("WideCloset",	  Vector(180,60),	"shading.png",			true, true)
mod.FakeWallBg.WideClosetD		= mod.CreateFakeWallSprites("WideCloset",	  Vector(180,140),	"shading.png",			true, true)
mod.FakeWallBg.WideTallClosetL	= mod.CreateFakeWallSprites("WideTallCloset", Vector(60,60),	"shading_iv.png",		true, true, Vector(380,60))
mod.FakeWallBg.WideTallClosetR	= mod.CreateFakeWallSprites("WideTallCloset", Vector(380,60),	"shading_iv.png",		true, true, Vector(-60,60))
mod.FakeWallBg.BigClosetL		= mod.CreateFakeWallSprites("BigCloset",	  Vector(60,98),	"shading.png",			true, true)
mod.FakeWallBg.BigClosetR		= mod.CreateFakeWallSprites("BigCloset",	  Vector(220,98),	"shading.png",			true, true)
mod.FakeWallBg.BigClosetU		= mod.CreateFakeWallSprites("BigCloset",	  Vector(140,60),	"shading.png",			true, true)
mod.FakeWallBg.BigClosetD		= mod.CreateFakeWallSprites("BigCloset",	  Vector(140,140),	"shading.png",			true, true)
mod.FakeWallBg.TinyClosetL		= mod.CreateFakeWallSprites("TinyCloset",	  nil,				"shading_closet_l.png", true, true, Vector(380,60))
mod.FakeWallBg.TinyClosetR		= mod.CreateFakeWallSprites("TinyCloset",	  Vector(380,140),	"shading_closet_l.png", true, true, Vector(-60,60))
mod.FakeWallBg.TinyClosetU		= mod.CreateFakeWallSprites("TinyCloset",	  Vector(220,60),	"shading_closet_l.png", true, true)
mod.FakeWallBg.TinyClosetD		= mod.CreateFakeWallSprites("TinyCloset",	  Vector(220,216),	"shading_closet_l.png", true, true)
mod.FakeWallBg.TinyTallClosetL	= mod.CreateFakeWallSprites("TinyTallCloset", Vector(60,98),	"shading_iv.png",		true, true, Vector(380,60))
mod.FakeWallBg.TinyTallClosetR	= mod.CreateFakeWallSprites("TinyTallCloset", Vector(458,98),	"shading_iv.png",		true, true, Vector(-60,60))
mod.FakeWallBg.TinyTallClosetU	= mod.CreateFakeWallSprites("TinyTallCloset", Vector(260,60),	"shading_iv.png",		true, true)
mod.FakeWallBg.TinyTallClosetD	= mod.CreateFakeWallSprites("TinyTallCloset", Vector(260,140),	"shading_iv.png",		true, true)
mod.FakeWallBg.TinySquareL		= mod.CreateFakeWallSprites("TinySquare",	  nil,				"shading_closet_l.png", true, true, Vector(380,60))
mod.FakeWallBg.TinySquareR		= mod.CreateFakeWallSprites("TinySquare",	  Vector(458,140),	"shading_closet_l.png", true, true, Vector(-60,60))
mod.FakeWallBg.TinySquareU		= mod.CreateFakeWallSprites("TinySquare",	  Vector(260,60),	"shading_closet_l.png", true, true)
mod.FakeWallBg.TinySquareD		= mod.CreateFakeWallSprites("TinySquare",	  Vector(260,216),	"shading_closet_l.png", true, true)
mod.FakeWallBg.SquareL			= mod.CreateFakeWallSprites("Square",		  Vector(60,98),	"shading_iv.png",		true, true, Vector(380,60))
mod.FakeWallBg.SquareR			= mod.CreateFakeWallSprites("Square",		  Vector(380,98),	"shading_iv.png",		true, true, Vector(-60,60))
mod.FakeWallBg.SquareU			= mod.CreateFakeWallSprites("Square",		  Vector(220,60),	"shading_iv.png",		true, true)
mod.FakeWallBg.SquareD			= mod.CreateFakeWallSprites("Square",		  Vector(220,140),	"shading_iv.png",		true, true)
mod.FakeWallBg.BigSquare		= mod.CreateFakeWallSprites("BigSquare",	  Vector(180,60),	"shading.png",			true, true)
mod.FakeWallBg.BigSquareL		= mod.CreateFakeWallSprites("BigSquare",	  Vector(60,60),	"shading.png",			true, true)
mod.FakeWallBg.BigSquareR		= mod.CreateFakeWallSprites("BigSquare",	  Vector(300,60),	"shading.png",			true, true)
mod.FakeWallBg.SkinnyHallway	= mod.CreateFakeWallSprites("SkinnyHallway",  Vector(260,60),	"shading_iv.png",		true, true)
mod.FakeWallBg.WideHallway		= mod.CreateFakeWallSprites("WideHallway",	  Vector(60,98),	"shading.png",			true, true)

mod.FakeWallBg.Cover = {}
mod.FakeWallBg.Cover.Wall = Sprite("gfx/backdrop/shading/shading.anm2", true)
mod.FakeWallBg.Cover.Wall:Play("Cover")

mod.FakeWallBg.DefaultRenderPos = Vector(60,140)
mod.FakeWallBg.Current = nil
mod.FakeWallBg.CurrentExtra = nil
mod.FakeWallBg.ShouldRender = false
mod.FakeWallBg.CurrentBackdrop = BackdropType.BASEMENT

function mod.BackdropHasWalls(backdrop)
	return backdrop ~= BackdropType.DARKROOM and backdrop ~= BackdropType.MEGA_SATAN and backdrop ~= BackdropType.ERROR_ROOM and backdrop ~= BackdropType.DUNGEON and backdrop ~= BackdropType.PLANETARIUM and backdrop ~= BackdropType.DOGMA and backdrop ~= BackdropType.DUNGEON_GIDEON and backdrop ~= BackdropType.DUNGEON_ROTGUT and backdrop ~= BackdropType.DUNGEON_BEAST
end

function mod.PreRenderWallsShading(color)
	local game = Game()
	local room = game:GetRoom()
	local backdrop = room:GetBackdropType()
	local roomShape = room:GetRoomShape()
	mod.FakeWallBg.ShouldRender = false

	local backdropData = room:GetBackdrop()
	local backdropSprite = nil
	if backdropData and backdropData:GetFloorANM2() and backdropData:GetFloorANM2() and backdropData:GetFloorANM2():GetLayer(0) then
		backdropSprite = backdropData:GetFloorANM2()
	end

	if mod.FakeWallBg[roomShape] then
		mod.FakeWallBg.ShouldRender = true
		mod.FakeWallBg.Current = roomShape
		mod.FakeWallBg.CurrentExtra = nil

		if not mod.BackdropHasWalls(backdrop) then
			mod.FakeWallBg.ShouldRender = false
		end

		if mod.FakeWallBg[mod.FakeWallBg.Current].AltWalls then
			for priority,gridmaps in ipairs(mod.FakeWallBg[mod.FakeWallBg.Current].AltWalls) do
				local shapegood = false
				for shape,gridmap in pairs(gridmaps) do
					shapegood = true
					for _,grid in ipairs(gridmap) do
						if room:GetGridCollision(grid) ~= GridCollisionClass.COLLISION_WALL then
							shapegood = false
							break
						end
					end
					if shapegood then
						if backdropSprite and backdropSprite:GetLayer(string.lower(shape)) then
							for layeridx, layer in ipairs(backdropSprite:GetAllLayers()) do
								layer:SetVisible(false)
							end
							backdropSprite:GetLayer(string.lower(shape)):SetVisible(true)
							break
						elseif mod.BackdropHasWalls(backdrop) then
							if mod.FakeWallBg[shape] then
								mod.FakeWallBg.Current = shape
								if mod.FakeWallBg[shape].CoverPos then
									mod.FakeWallBg.CurrentExtra = "Cover"
								end
								break
							else
								local underscoreStart, underscoreEnd = string.find(shape, "_")
								if underscoreStart and underscoreEnd then
									local shape1 = string.sub(shape, 1, underscoreStart-1)
									local shape2 = string.sub(shape, underscoreEnd+1)
									print(shape1, shape2)
									if mod.FakeWallBg[shape1] then
										mod.FakeWallBg.Current = shape1
										if mod.FakeWallBg[shape2] then
											mod.FakeWallBg.CurrentExtra = shape2
										end
										break
									elseif mod.FakeWallBg[shape2] then
										mod.FakeWallBg.Current = shape2
										break
									else
										shapegood = false
									end
								else
									shapegood = false
								end
							end
						end
					end
				end
				if shapegood then
					break
				end
			end
		end
	end

	if mod.FakeWallBg.ShouldRender then
		if mod.FakeWallBg.CurrentBackdrop ~= backdrop then
			mod.FakeWallBg.CurrentBackdrop = backdrop
			local backdropData = XMLData.GetEntryById(XMLNode.BACKDROP, backdrop)
			if backdropData.gfx then
				for _,data in pairs(mod.FakeWallBg) do
					if type(data) == "table" then
						if data.Wall then
							mod.ReplaceFakeWallSheet(data.Wall, backdropData.gfx)
						end
						if data.Floor then
							mod.ReplaceFakeWallSheet(data.Floor, backdropData.gfx)
						end
					end
				end
			end
		end
		if Isaac.CountEntities(nil, EntityType.ENTITY_EFFECT, EffectVariant.DESECRATION, mod.Effects.FAKE_WALL_HANDLER) == 0 then
			Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DESECRATION, mod.Effects.FAKE_WALL_HANDLER, Vector(0,-1500), Vector.Zero, nil).SortingLayer = SortingLayer.SORTING_DOOR
			Isaac.Spawn(EntityType.ENTITY_EFFECT, EffectVariant.DESECRATION, mod.Effects.FAKE_WALL_HANDLER, Vector(0,-1500), Vector.Zero, nil).SortingLayer = SortingLayer.SORTING_BACKGROUND
		end
	end
end
mod.AddCallback(ModCallbacks.MC_PRE_BACKDROP_RENDER_WALLS, mod.PreRenderWallsShading)

mod.ModEffectRenderFuncs[mod.Effects.FAKE_WALL_HANDLER] = function(effect,sprite,data)
	if mod.FakeWallBg.ShouldRender and mod.FakeWallBg.Current and mod.FakeWallBg[mod.FakeWallBg.Current] then
		local rendermode = Game():GetRoom():GetRenderMode()
		if rendermode == RenderMode.RENDER_NORMAL or rendermode == RenderMode.RENDER_WATER_ABOVE then
			if effect.SortingLayer == SortingLayer.SORTING_DOOR then
				if mod.FakeWallBg[mod.FakeWallBg.Current].Wall then
					mod.FakeWallBg[mod.FakeWallBg.Current].Wall:Render(Isaac.WorldToScreen(mod.FakeWallBg[mod.FakeWallBg.Current].RenderPos or mod.FakeWallBg.DefaultRenderPos))
				end
				if mod.FakeWallBg[mod.FakeWallBg.Current].Shading then
					mod.FakeWallBg[mod.FakeWallBg.Current].Shading:Render(Isaac.WorldToScreen(mod.FakeWallBg[mod.FakeWallBg.Current].ShadingPos or mod.FakeWallBg.DefaultRenderPos))
				end
				if mod.FakeWallBg.CurrentExtra and mod.FakeWallBg[mod.FakeWallBg.CurrentExtra] then
					if mod.FakeWallBg.CurrentExtra == "Cover" then
						mod.FakeWallBg.Cover.Wall:Render(Isaac.WorldToScreen(mod.FakeWallBg[mod.FakeWallBg.Current].CoverPos or mod.FakeWallBg.DefaultRenderPos))
					else
						if mod.FakeWallBg[mod.FakeWallBg.CurrentExtra].Wall then
							mod.FakeWallBg[mod.FakeWallBg.CurrentExtra].Wall:Render(Isaac.WorldToScreen(mod.FakeWallBg[mod.FakeWallBg.CurrentExtra].RenderPos or mod.FakeWallBg.DefaultRenderPos))
						end
						if mod.FakeWallBg[mod.FakeWallBg.CurrentExtra].Shading then
							mod.FakeWallBg[mod.FakeWallBg.CurrentExtra].Shading:Render(Isaac.WorldToScreen(mod.FakeWallBg[mod.FakeWallBg.CurrentExtra].ShadingPos or mod.FakeWallBg.DefaultRenderPos))
						end
					end
				end
			end
			if effect.SortingLayer == SortingLayer.SORTING_BACKGROUND then
				if mod.FakeWallBg[mod.FakeWallBg.Current].Floor then
					mod.FakeWallBg[mod.FakeWallBg.Current].Floor:Render(Isaac.WorldToScreen(mod.FakeWallBg[mod.FakeWallBg.Current].RenderPos or mod.FakeWallBg.DefaultRenderPos))
				end
				if mod.FakeWallBg.CurrentExtra and mod.FakeWallBg[mod.FakeWallBg.CurrentExtra] and mod.FakeWallBg[mod.FakeWallBg.CurrentExtra].Floor then
					mod.FakeWallBg[mod.FakeWallBg.CurrentExtra].Floor:Render(Isaac.WorldToScreen(mod.FakeWallBg[mod.FakeWallBg.CurrentExtra].RenderPos or mod.FakeWallBg.DefaultRenderPos))
				end
			end
		end
	end
end
