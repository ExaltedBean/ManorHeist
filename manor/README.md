# Manor Heist: tileset and levels (Godot 4.3+)

Open this folder in Godot and press Play to see Floor 1.

## Files
- `art/manor_tiles.png`: 8 tiles, 32 px each
- `art/manor_tileset.tres`: the TileSet, with collision, navigation, light occlusion and a "kind" tag set up
- `levels/floor_1.tscn`, `levels/floor_2.tscn`: each is a Node2D with a TileMapLayer called "Map"
- `levels/floor_1.txt`, `levels/floor_2.txt`: the text maps the scenes are built from
- `tools/`: scripts that rebuild the TileSet and the levels

## Tiles
| Char | Atlas | kind        | Collision | Navigation | Blocks light |
|------|-------|-------------|-----------|------------|--------------|
| `.`  | 0,0   | floor       |           | yes        |              |
| `#`  | 1,0   | wall        | yes       |            | yes          |
| `-`  | 2,0   | door        |           | yes        |              |
| `\|` | 3,0   | door        |           | yes        |              |
| `U`  | 0,1   | stairs_up   |           | yes        |              |
| `D`  | 1,1   | stairs_down |           | yes        |              |
| `$`  | 2,1   | safe        | yes       |            |              |
| `E`  | 3,1   | entrance    |           | yes        |              |

`-` is a door you walk through going up or down (it sits in a horizontal wall).
`|` is a door you walk through going left or right (it sits in a vertical wall).

## Hooks for later
- **Collision:** physics layer 1 is walls and the safe. Give the player and the guards a mask of 1.
  Guard line-of-sight raycasts against the same layer.
- **Flashlights:** wall tiles have light occluders. A PointLight2D with shadows on and a cone-shaped
  texture, attached to each guard, gives you a visible vision cone that stops at walls.
  Add a dark CanvasModulate to each level for the power-cut look.
- **Guard patrols:** each walkable tile has navigation, so a NavigationAgent2D works on the map
  without baking anything.
- **Triggers:** `map.get_cell_tile_data(cell).get_custom_data("kind")` tells you whether the player
  is standing on `stairs_up`, `stairs_down` or `entrance`, or is next to the `safe`.

## Editing the levels
Edit `levels/*.txt`, then run these from this folder:

    godot --headless --script res://tools/build_tileset.gd   # only if you changed the tile art
    godot --headless --script res://tools/build_levels.gd

You can also paint directly in the TileMapLayer in the editor. If you do, don't rerun the level
builder, because it would overwrite your painted changes.
