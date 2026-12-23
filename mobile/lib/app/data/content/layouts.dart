// Board shapes for levels 1–12. See GAME_LOGIC.md Part 6 and Part 8.
//
// Positions are in half-tile units: a tile is 2 wide and 2 tall, so
// offsetX: 1 puts a block half a tile to the right.
// The slot count of each layout is the number of pairs × 2.
//
// | Layout     | Pairs | Layers | Used by        |
// |------------|-------|--------|----------------|
// | grid-8     | 4     | 1      | Level 1        |
// | split-8    | 4     | 1      | Level 1        |
// | grid-10    | 5     | 1      | Level 2        |
// | pyramid-10 | 5     | 1      | Level 2        |
// | stack-12   | 6     | 2      | Levels 3–4     |
// | bridge-12  | 6     | 2      | Levels 3–4     |
// | stack-20   | 10    | 2      | Levels 5–7     |
// | wide-20    | 10    | 2      | Levels 5–7     |
// | pyramid-24 | 12    | 3      | Levels 8–9     |
// | wide-24    | 12    | 3      | Levels 8–9     |
// | tower-28   | 14    | 3      | Levels 10–11   |
// | wide-28    | 14    | 3      | Levels 10–11   |
// | wide-32    | 16    | 3      | Level 12       |
// | summit-32  | 16    | 4      | Level 12       |

import '../../game/board.dart';

Layout _layout(String id, List<Block> blocks) => Layout(id, buildSlots(blocks));

final List<Layout> allLayouts = [
  // 4 pairs, flat
  _layout('grid-8', const [Block(cols: 4, rows: 2, z: 0)]),
  _layout('split-8', const [
    Block(cols: 2, rows: 2, z: 0),
    Block(cols: 2, rows: 2, z: 0, offsetX: 6),
  ]),

  // 5 pairs, flat
  _layout('grid-10', const [Block(cols: 5, rows: 2, z: 0)]),
  _layout('pyramid-10', const [
    Block(cols: 3, rows: 1, z: 0, offsetX: 2),
    Block(cols: 5, rows: 1, z: 0, offsetY: 2),
    Block(cols: 2, rows: 1, z: 0, offsetX: 3, offsetY: 4),
  ]),

  // 6 pairs, 2 layers
  _layout('stack-12', const [
    Block(cols: 4, rows: 2, z: 0),
    Block(cols: 2, rows: 2, z: 1, offsetX: 2),
  ]),
  _layout('bridge-12', const [
    Block(cols: 5, rows: 2, z: 0),
    Block(cols: 2, rows: 1, z: 1, offsetX: 3, offsetY: 1),
  ]),

  // 10 pairs, 2 layers
  _layout('stack-20', const [
    Block(cols: 4, rows: 3, z: 0),
    Block(cols: 4, rows: 2, z: 1, offsetY: 1),
  ]),
  _layout('wide-20', const [
    Block(cols: 6, rows: 2, z: 0),
    Block(cols: 4, rows: 2, z: 1, offsetX: 2),
  ]),

  // 12 pairs, 3 layers
  _layout('pyramid-24', const [
    Block(cols: 5, rows: 3, z: 0),
    Block(cols: 3, rows: 2, z: 1, offsetX: 2, offsetY: 1),
    Block(cols: 3, rows: 1, z: 2, offsetX: 2, offsetY: 2),
  ]),
  _layout('wide-24', const [
    Block(cols: 6, rows: 2, z: 0),
    Block(cols: 4, rows: 2, z: 1, offsetX: 2),
    Block(cols: 2, rows: 2, z: 2, offsetX: 4),
  ]),

  // 14 pairs, 3 layers
  _layout('tower-28', const [
    Block(cols: 6, rows: 3, z: 0),
    Block(cols: 4, rows: 2, z: 1, offsetX: 2, offsetY: 1),
    Block(cols: 2, rows: 1, z: 2, offsetX: 4, offsetY: 2),
  ]),
  _layout('wide-28', const [
    Block(cols: 7, rows: 2, z: 0),
    Block(cols: 5, rows: 2, z: 1, offsetX: 2),
    Block(cols: 2, rows: 2, z: 2, offsetX: 5),
  ]),

  // 16 pairs, 3–4 layers
  _layout('wide-32', const [
    Block(cols: 8, rows: 2, z: 0),
    Block(cols: 6, rows: 2, z: 1, offsetX: 2),
    Block(cols: 2, rows: 2, z: 2, offsetX: 6),
  ]),
  _layout('summit-32', const [
    Block(cols: 6, rows: 3, z: 0),
    Block(cols: 4, rows: 2, z: 1, offsetX: 2, offsetY: 1),
    Block(cols: 2, rows: 2, z: 2, offsetX: 4, offsetY: 1),
    Block(cols: 2, rows: 1, z: 3, offsetX: 4, offsetY: 2),
  ]),
];

/// Layouts by id, for LevelConfig.layouts.
final Map<String, Layout> layoutsById = {
  for (final l in allLayouts) l.id: l,
};
