; import paths
nm_importPaths()
{
	static path_names := Map(
		"gtb", ["blue", "mountain", "red"], ; go to (field) booster
		"gtc", ["clock", "antpass", "robopass", "honeydis", "treatdis", "blueberrydis", "strawberrydis", "coconutdis", "gluedis", "royaljellydis", "blender", "windshrine", ; go to collect (machine)
				"stockings", "wreath", "feast", "gingerbread", "snowmachine", "candles", "samovar", "lidart", "gummybeacon", "rbpdelevel", ; beesmas
				"honeylb", "honeystorm", "stickerstack", "stickerprinter", "normalmm", "megamm", "nightmm", "extrememm", "wintermm"], ; other
		"gtf", ["bamboo", "blueflower", "cactus", "clover", "coconut", "dandelion", "mountaintop", "mushroom", "pepper", "pinetree", "pineapple", "pumpkin",
				"rose", "spider", "strawberry", "stump", "sunflower"], ; go to field
		"gtp", ["bamboo", "blueflower", "cactus", "clover", "coconut", "dandelion", "mountaintop", "mushroom", "pepper", "pinetree", "pineapple", "pumpkin",
				"rose", "spider", "strawberry", "stump", "sunflower"], ; go to planter
		"gtq", ["black", "brown", "bucko", "honey", "polar", "riley"], ; go to questgiver
		"wf",  ["bamboo", "blueflower", "cactus", "clover", "coconut", "dandelion", "mountaintop", "mushroom", "pepper", "pinetree", "pineapple", "pumpkin",
				"rose", "spider", "strawberry", "stump", "sunflower"]  ; walk from (field to hive)
	)

	global paths := Map()
	paths.CaseSense := 0

	for k, list in path_names
	{
		(paths[k] := Map()).CaseSense := 0
		for v in list
		{
			try {
				file := FileOpen(A_WorkingDir "\paths\" k "-" v ".ahk", "r"), paths[k][v] := file.Read(), file.Close()
				if regexMatch(paths[k][v], "im)paths\[")
					MsgBox
					(
					"Path '" k '-' v "' seems to be deprecated!
					This means the macro will NOT work correctly!
					Check for an updated version of the path or
					restore the default path"
					), "Error", 0x40010 " T60"
			}
			catch
				MsgBox
				(
				"Could not find the '" k '-' v "' path!
				This means the macro will NOT work correctly!
				Make sure the path exists in the 'paths' folder and redownload if it doesn't!"
				), "Error", 0x40010 " T60"
		}
	}
}
