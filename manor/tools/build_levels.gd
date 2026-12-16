# Paints res://levels/floor_1.tscn and floor_2.tscn from the text maps next to them.
# Edit levels/*.txt, then run:  godot --headless --script res://tools/build_levels.gd
#
# Legend:  #  wall      .  floor      -  door (walk up/down)   |  door (walk left/right)
#          U  stairs up D  stairs down $  safe                 E  entrance
extends SceneTree

const LEGEND := {
	".": Vector2i(0, 0), "#": Vector2i(1, 0), "-": Vector2i(2, 0), "|": Vector2i(3, 0),
	"U": Vector2i(0, 1), "D": Vector2i(1, 1), "$": Vector2i(2, 1), "E": Vector2i(3, 1),
}

func _init() -> void:
	var tileset: TileSet = load("res://art/manor_tileset.tres")
	var result := OK
	for level in ["floor_1", "floor_2"]:
		var rows := FileAccess.get_file_as_string("res://levels/%s.txt" % level).strip_edges().split("\n")
		var root := Node2D.new()
		root.name = level.capitalize().replace(" ", "")
		var map := TileMapLayer.new()
		map.name = "Map"
		map.tile_set = tileset
		root.add_child(map)
		map.owner = root
		for y in rows.size():
			var row: String = rows[y]
			for x in row.length():
				var ch := row[x]
				if LEGEND.has(ch):
					map.set_cell(Vector2i(x, y), 0, LEGEND[ch])
				elif ch != " ":
					push_error("%s: unknown map character '%s' at %d,%d" % [level, ch, x, y])
		var packed := PackedScene.new()
		packed.pack(root)
		var err := ResourceSaver.save(packed, "res://levels/%s.tscn" % level)
		print(level, " saved: ", error_string(err), " (", map.get_used_cells().size(), " tiles)")
		if err != OK:
			result = err
		root.free()
	quit(result)
