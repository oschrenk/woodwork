import Cadova
import Woodwork

/// The big rack: three rows, 900 wide.
let rack1Dims = ShoerackDimensions()

/// Board sizes for the small rack, measured during the build and packed onto
/// sheets afterwards. The big rack is not nested yet.
let rack2Cuts = CutRegistry()

/// The small rack: two rows, 567 wide, same depth, height and stock as the big
/// one. Both its boxes take the tip-out fitting. It stands flat on the floor,
/// with no plinth under it.
let rack2Dims = ShoerackDimensions(
    // width of cabinet is 573mm; built 6 mm under it, so 3 mm a side to
    // slide the rack in and lift it back out.
    carcassWidth: 567.0,
    modules: 2,
    plinthHeight: 0,
    // Four uprights across the width: a 200 mm lip at the front, then three
    // 300 mm boards. Depths are placeholders until the hinge channels are
    // measured; the plate is 198.5 mm deep, so they spread across that.
    trayBoardHeights: [200, 300, 300, 300],
    trayBoardDepths: [25, 85, 145, 205],
    frontPanelThickness: 9.5,
    backRailHeight: 150
)

/// Prints a millimetre figure without a trailing `.0`.
func mm(_ v: Double) -> String {
    v.rounded() == v ? String(Int(v)) : String(format: "%g", v)
}

/// Floor gap between the two racks, so the model reads as two cabinets rather
/// than one long run.
let rackGap = 100.0

/// Rows of boxes on a recessed plinth. Origin sits on the floor, so the model
/// stands the way the cabinet does.
///
/// `splitRows` names the rows that carry two narrow boxes side by side instead
/// of one wide one. On the 900 rack, row 2 splits: half of 900 is 450, which
/// matches the height and depth, so each of those two is a cube — and together
/// they occupy exactly the footprint a single full-width box would. A split row
/// stays plain, since the tip-out fitting wants one front across the opening.
@GeometryBuilder3D
func rack(
    _ dims: ShoerackDimensions,
    name: String,
    splitRows: Set<Int> = [],
    cutReg: CutRegistry? = nil
) -> any Geometry3D {
    // Plinth, inset all round so the stack appears to float. A rack with
    // `plinthHeight` at zero gets none and sits straight on the floor.
    if dims.plinthHeight > 0 {
        Box([dims.innerWidth, dims.outerDepth - 2 * dims.t1, dims.plinthHeight])
            .translated(x: dims.t1, y: dims.t1)
            .inPart(Part("\(name) · Plinth", color: Color(red: 0.32, green: 0.28, blue: 0.24)))
    }

    for index in 1 ... dims.modules {
        row(index, dims: dims) {
            if splitRows.contains(index) {
                Carcass(
                    dims: dims, name: "\(name) · Carcass \(index)a", row: index,
                    width: dims.carcassWidth / 2, hinged: false, cutReg: cutReg
                )
                Carcass(
                    dims: dims, name: "\(name) · Carcass \(index)b", row: index,
                    width: dims.carcassWidth / 2, hinged: false, cutReg: cutReg
                )
                .translated(x: dims.carcassWidth / 2)
            } else {
                Carcass(
                    dims: dims, name: "\(name) · Carcass \(index)", row: index,
                    cutReg: cutReg
                )
            }
        }
    }
}

/// Lifts a row of boxes to its place in the stack. Rows are 1-based, counting
/// up from the plinth.
func row(
    _ index: Int,
    dims: ShoerackDimensions,
    @GeometryBuilder3D _ boxes: () -> any Geometry3D
) -> any Geometry3D {
    boxes().translated(z: dims.plinthHeight + Double(index - 1) * dims.carcassHeight)
}

/// Both cabinets in one model, Rack 1 at the origin and Rack 2 to its right.
///
/// `cutReg` collects Rack 2's board sizes. Cadova builds the 3MF and the STL
/// separately, so only one of those passes may record or every board counts
/// twice.
@GeometryBuilder3D
func racks(cutReg: CutRegistry? = nil) -> any Geometry3D {
    rack(rack1Dims, name: "Rack 1", splitRows: [2])
    rack(rack2Dims, name: "Rack 2", cutReg: cutReg)
        .translated(x: rack1Dims.carcassWidth + rackGap)
}

await Project(root: "Build/Shoerack") {

    // The tip-out fronts, the woven-rattan panels, and the pivot bores wait on
    // the hinges arriving — the listed frame sizes are ambiguous (two numbers
    // per axis) and need measuring in hand.
    await Model("shoerack") {
        racks(cutReg: rack2Cuts)
    }

    // Merged single mesh, for scale mock-ups and for viewers without 3MF.
    await Model("shoerack", options: .format3D(.stl)) {
        racks()
    }

    // The tip-out fitting's steel side plate, recreated from the vendor STEP.
    // Two of these per front, mirrored. Its own model rather than part of the
    // rack, since where it lands depends on the pivot bores, which are open.
    await Model("hinge") {
        FlipDrawerHinge()
    }

    await Model("hinge", options: .format3D(.stl)) {
        FlipDrawerHinge()
    }

} // end Project

// Rack 2's sheet nesting. Every board is a plain rectangle, so the pieces come
// straight from the sizes measured during the build — no second list of
// dimensions to drift out of step with the model. One colour per part name, so
// the legend reads as a tally of what to cut.
// One packing job per thickness — parts of different stock cannot share a
// sheet, and the 9.5 mm fronts are not cut from the 19 mm carcass sheet.
for (thickness, parts) in Dictionary(grouping: rack2Cuts.all, by: \.thickness)
    .sorted(by: { $0.key > $1.key })
{
    let pieces = parts.flatMap { part in
        Array(
            repeating: SheetPiece(
                name: part.name, group: part.name, width: part.width, height: part.depth
            ),
            count: part.qty
        )
    }
    let sheets = packSheets(pieces)
    for (i, sheet) in sheets.enumerated() {
        try writeSheetSVG(
            sheet, index: i + 1, of: sheets.count, groups: parts.map(\.name),
            title: "Rack 2 · \(mm(rack2Dims.carcassWidth)) wide · \(mm(thickness)) mm plywood",
            to: "Build/Shoerack/Rack-2-\(mm(thickness))mm-Sheet-\(i + 1).svg"
        )
    }
    print(
        String(
            format: "Rack 2 nesting %@mm: %d piece(s) on %d sheet(s), %@ used",
            mm(thickness), pieces.count, sheets.count,
            sheets.map { String(format: "%.0f%%", $0.utilisation * 100) }.joined(separator: ", ")
        )
    )
}
