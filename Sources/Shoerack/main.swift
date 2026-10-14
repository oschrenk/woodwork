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
    // Three uprights across the width: a 200 mm lip at the front, then two
    // 300 mm boards. Depths are placeholders until the hinge channels are
    // measured; the plate is 198.5 mm deep, so they spread across that.
    //
    // Two 300 mm boards per box, not three, is a sheet decision rather than a
    // shoe one: at three the shared 9.5 mm sheet runs to 90.7% and one of the
    // two front panels has to come off it. Dropping one board per box brings it
    // to 80% and both fronts fit. Dropping only one board across both boxes
    // does not — that still lands at 85.4% and spills onto a second sheet.
    trayBoardHeights: [200, 300, 300],
    trayBoardDepths: [25, 105, 185],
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

// Rack 2's cutlist, derived from the bounding boxes measured during the build.
try writeCutlist(rack2Cuts.all, to: "Docs/Shoerack/Cutlist.md")

/// Carcass stock. Only this thickness gets a sheet of its own; everything
/// thinner goes on the shared sheet below.
let carcassThickness = rack2Dims.t1

// Rack 2's carcass nesting. Every board is a plain rectangle, so the pieces come
// straight from the sizes measured during the build — no second list of
// dimensions to drift out of step with the model. One colour per part name, so
// the legend reads as a tally of what to cut.
let carcassParts = rack2Cuts.all.filter { $0.thickness == carcassThickness }
let carcassPieces = carcassParts.flatMap { part in
    Array(
        repeating: SheetPiece(
            name: part.name, group: part.name, width: part.width, height: part.depth
        ),
        count: part.qty
    )
}
let carcassSheets = packSheets(carcassPieces)
for (i, sheet) in carcassSheets.enumerated() {
    try writeSheetSVG(
        sheet, index: i + 1, of: carcassSheets.count, groups: carcassParts.map(\.name),
        title: "Rack 2 · \(mm(rack2Dims.carcassWidth)) wide · \(mm(carcassThickness)) mm plywood",
        to: "Build/Shoerack/Rack-2-\(mm(carcassThickness))mm-Sheet-\(i + 1).svg"
    )
}
print(
    String(
        format: "Rack 2 nesting %@mm: %d piece(s) on %d sheet(s), %@ used",
        mm(carcassThickness), carcassPieces.count, carcassSheets.count,
        carcassSheets.map { String(format: "%.0f%%", $0.utilisation * 100) }.joined(separator: ", ")
    )
)

// MARK: - The shared thin sheet
//
// Three projects cut thin ply and between them very nearly fill one sheet, so
// they are nested together rather than each buying their own: the pila's deck,
// rack 2's fronts and tray boards, and the banco's two front panels.
//
// Everything fits, but only just, and only because each box carries two 300 mm
// tray boards rather than three — see `rack2Dims`. Every piece here is
// 519–1020 mm wide, so only two sit across the 1200 mm usable width and each row
// throws away about 142 mm. That is what makes this sheet tight rather than the
// part count.
//
// Pila and Banco are separate executable targets, so their dimension types are
// not visible from here and these two sizes are copied rather than derived.
// Keep them in step by hand:
//   Pila deck   — `PilaDimensions.lidWidth` × `lidDepth`
//   Banco front — `BancoDimensions.frontPanelWidth` × `frontPanelHeight`
let pilaDeckSize = (width: 1020.0, depth: 780.0)
let bancoFrontSize = (width: 519.0, depth: 299.0)
let bancoFrontCount = 2

/// Rack 2's own thin parts, straight from the model.
let rackThinParts = rack2Cuts.all.filter { $0.thickness != carcassThickness }

let sharedPieces =
    [SheetPiece(name: "Pila deck", group: "Pila", width: pilaDeckSize.width, height: pilaDeckSize.depth)]
    + rackThinParts.flatMap { part in
        Array(
            repeating: SheetPiece(
                name: part.name, group: "Shoe rack", width: part.width, height: part.depth
            ),
            count: part.qty
        )
    }
    + Array(
        repeating: SheetPiece(
            name: "Banco front panel", group: "Banco",
            width: bancoFrontSize.width, height: bancoFrontSize.depth
        ),
        count: bancoFrontCount
    )

let sharedThickness = rackThinParts.first?.thickness ?? rack2Dims.trayBoardThickness
let sharedGroups = ["Pila", "Shoe rack", "Banco"]
let sharedSheets = packSheets(sharedPieces)
for (i, sheet) in sharedSheets.enumerated() {
    try writeSheetSVG(
        sheet, index: i + 1, of: sharedSheets.count, groups: sharedGroups,
        title: "Shared \(mm(sharedThickness)) mm ply · pila deck, rack 2 fronts and trays, banco fronts",
        to: "Build/Shared/Nesting-\(mm(sharedThickness))mm-\(i + 1).svg"
    )
}

// One list for the shared sheet, so what comes off it is written down in one
// place rather than spread over three projects' docs.
let sharedCutParts: [CutPart] =
    [CutPart(
        name: "Pila deck", width: pilaDeckSize.width, depth: pilaDeckSize.depth,
        thickness: sharedThickness, qty: 1,
        notes: "Lid panel; oversails left, right and front"
    )]
    + rackThinParts.map { part in
        CutPart(
            name: "\(part.name) — rack 2", width: part.width, depth: part.depth,
            thickness: part.thickness, qty: part.qty, notes: part.notes
        )
    }
    + [CutPart(
        name: "Banco front panel", width: bancoFrontSize.width, depth: bancoFrontSize.depth,
        thickness: sharedThickness, qty: bancoFrontCount,
        notes: "Inset, 1.5 mm clearance all round"
    )]

try writeCutlist(
    sharedCutParts,
    note: """
        One sheet of 9.5 mm ply, shared between three projects. Nothing is left \
        off it. Layout in `Build/Shared/Nesting-9.5mm-1.svg`.
        """,
    to: "Docs/Shared/Cutlist.md"
)
print(
    String(
        format: "Shared nesting %@mm: %d piece(s) on %d sheet(s), %@ used",
        mm(sharedThickness), sharedPieces.count, sharedSheets.count,
        sharedSheets.map { String(format: "%.0f%%", $0.utilisation * 100) }.joined(separator: ", ")
    )
)
