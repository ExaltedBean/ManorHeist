# Builds res://art/manor_tileset.tres from res://art/manor_tiles.png.
# Run from the project folder:  godot --headless --script res://tools/build_tileset.gd
extends SceneTree

const TILE := 32
const H := TILE / 2.0

# atlas coords -> [kind, walkable, blocks_light]
const TILES := {
	Vector2i(0, 0): ["floor", true, false],
	Vector2i(1, 0): ["wall", false, true],
	Vector2i(2, 0): ["door", true, false],        # door in a horizontal wall (walk up/down)
	Vector2i(3, 0): ["door", true, false],        # door in a vertical wall (walk left/right)
	Vector2i(0, 1): ["stairs_up", true, false],
	Vector2i(1, 1): ["stairs_down", true, false],
	Vector2i(2, 1): ["safe", false, false],       # solid, but guards' light passes over it
	Vector2i(3, 1): ["entrance", true, false],
}

func _init() -> void:
	var square := PackedVector2Array([Vector2(-H, -H), Vector2(H, -H), Vector2(H, H), Vector2(-H, H)])

	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	ts.add_physics_layer()          # layer 0: walls + safe (use for player/guard bodies and vision raycasts)
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)
	ts.add_navigation_layer()       # layer 0: everything walkable (for NavigationAgent2D guards)
	ts.add_occlusion_layer()        # layer 0: walls block PointLight2D flashlights
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "kind")
	ts.set_custom_data_layer_type(0, TYPE_STRING)

	var src := TileSetAtlasSource.new()
	src.texture = load("res://art/manor_tiles.png")
	src.texture_region_size = Vector2i(TILE, TILE)
	ts.add_source(src, 0)

	for coords in TILES:
		var info: Array = TILES[coords]
		src.create_tile(coords)
		var td := src.get_tile_data(coords, 0)
		td.set_custom_data("kind", info[0])
		if info[1]:
			var nav := NavigationPolygon.new()
			nav.vertices = square
			nav.add_polygon(PackedInt32Array([0, 1, 2, 3]))
			td.set_navigation_polygon(0, nav)
		else:
			td.add_collision_polygon(0)
			td.set_collision_polygon_points(0, 0, square)
		if info[2]:
			var occ := OccluderPolygon2D.new()
			occ.polygon = square
			td.set_occluder(0, occ)

	var err := ResourceSaver.save(ts, "res://art/manor_tileset.tres")
	print("tileset saved: ", error_string(err))
	quit(err)
