# Shopping list

Everything needed to build one banco. Quantities are for a single box, with
one exception: the plywood sheet makes two.

## Plywood

- **Plywood Fenólico Film Amarillo, 3/4"** — 1.22 × 2.44 m sheet, ×1 — yields **two** complete boxes, every part including the divider, 88% used
- The 9.5 mm front panels are the only parts not on that sheet. Two of them take 10% of a sheet, so cut them from an offcut
- One thickness for the whole carcass. One router bit serves every housing, and there is no second sheet to buy for a single piece
- Formwork board, not furniture board. Void-free core matters more here, not less — every joint is a housing or a lap cut into an edge, and a void under a tongue is a weak spot you cannot see
- Film blocks PVA. Sand it off the divider faces and the back wall faces where they sit in their housings
- Nominal 3/4" is usually 17.5 or 18 mm. Confirm the real number before cutting, then re-run `task build:banco`

Supplier, prices and the full question list are in `Sourcing.md`.

## Casters

| Item | Spec | Qty |
|---|---|---|
| Swivel caster, braked | 75 mm wheel, ~100 mm overall height, **≥100 kg each** (125 kg preferred) | 4 |

- **Total-lock brake**, locking wheel *and* swivel. Wheel-only brakes let the box shuffle as you sit
- Grey non-marking TPR tread, soft, for hard floors
- Plate mount, 65 × 65 mm plate, 45 × 45 mm bolt pattern. If yours differ, change `casterPlateSize` and `casterBoltPitch` in `BancoDimensions` and the holes move with them
- Ball-race swivel

## Fixings

| Item | Spec | Qty |
|---|---|---|
| Machine screw, countersunk | M6 × 30 mm | 16 |
| Nyloc nut | M6 | 16 |
| Washer | M6 | 16 |

Bolt through, never wood screws — screws into 19 mm plywood tear out under a seat. Heads countersink from inside so the floor stays flat.

## Glue

| Item | Spec | Qty |
|---|---|---|
| PVA wood glue, D3 | 500 ml | 1 |

Glue area across the three walls and the divider is about 54,000 mm². There are no fasteners in the carcass, so this is the whole structure. D3 for water resistance; open time matters more than strength here, so avoid fast-set.

## Clamping

| Item | Spec | Qty |
|---|---|---|
| Caul — stiff batten, e.g. 45 × 70 hardwood or steel box section | ~900 mm long | 3 |
| F-clamp or sash clamp | 300 mm+ reach | 6 |

The cauls lay across the width and clamp at their ends. They are what presses the divider line at mid-width, where no clamp reaches. Have them cut before you open the glue.

## Finish

Open — oil, hardwax oil, or clear lacquer. A seat gets handled, so something repairable is easier to live with than a film finish.
