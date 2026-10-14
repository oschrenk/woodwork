import Cadova
import Woodwork

let dims = BancoDimensions()
let cutReg = CutRegistry()

// How many boxes the cutlist and the nesting cover. Two complete bancos fit on
// one 2440 x 1220 sheet at about 88% — bottoms and dividers included — so the
// generated sheet describes the job you actually take to the saw.
let boxes = 2

let frontNote = dims.frontPanelThickness.map {
    String(format: "inset panel %.0f × %.0f × %g mm, %g mm gap all round",
           dims.frontPanelWidth, dims.frontPanelHeight, $0, dims.frontPanelGap)
} ?? "fully open, no panel and no rail"
let backNote = dims.backWall ? "full panel, the shear panel across the width" : "open, no panel"


print(
    String(
        format: """
            Banco: %.0f × %.0f × %.0f mm in %.0f mm ply, seat %.0f mm with casters
              lid span (wall → divider): %.0f mm
              divider: %.0f mm ply, %.0f mm tall, housed 6 mm top and bottom
              front: %@
              back: %@
              casters: 4 x braked 3.5 inch, >=150 kg each
              top: glued down, no fasteners; half-lap %.0f mm deep
            """,
        dims.outerWidth,
        dims.outerDepth,
        dims.overallHeight,
        dims.t1,
        dims.seatHeight,
        dims.lidSpan,
        dims.t2,
        dims.dividerHeight,
        frontNote,
        backNote,
        dims.lapDepth
    )
)

/// The whole box, standing on the floor. Origin is the front-left corner of the
/// bottom board's underside; casters hang below z = 0.
@GeometryBuilder3D
func banco(hardware: Bool, cutReg: CutRegistry?) -> any Geometry3D {
    Carcass(dims: dims, cutReg: cutReg)
    Lid(dims: dims, cutReg: cutReg)
    if dims.frontPanelThickness != nil {
        FrontPanel(dims: dims, cutReg: cutReg)
    }
    if hardware {
        // Four braked 75 mm casters, one per corner. See Docs/Banco/README.md
        // for the load case — a person perching on a front corner puts 64% of
        // their weight on the nearest wheel, not 25%.
        seatCasters(dims.casterPoints, dims: dims)
            .withMaterial(color: Color(hex: "3A3D42"), metallicness: 0.3, roughness: 0.5)
            .inPart(Part("Casters"))
    }
}

await Project(root: "Build/Banco") {

    await Model("banco") {
        banco(hardware: true, cutReg: cutReg)
    }

    // Bare plywood, merged into one mesh for viewers without 3MF.
    await Model("banco", options: .format3D(.stl)) {
        banco(hardware: false, cutReg: nil)
    }

} // end Project

// Cutlist, derived from the bounding boxes measured during the build.
try writeCutlist(cutReg.all, copies: boxes, to: "Docs/Banco/Cutlist.md")

// Sheet nesting, one SVG per sheet, one packing job per thickness.
for group in BancoNesting.byThickness(dims, copies: boxes) {
    let tag = "\(BancoNesting.fmt(group.thickness))mm"
    let sheets = packSheets(group.pieces)
    let groups = Array(Set(group.pieces.map(\.group))).sorted()
    for (i, sheet) in sheets.enumerated() {
        try writeSheetSVG(
            sheet, index: i + 1, of: sheets.count, groups: groups,
            title: "Banco ×\(boxes) · \(tag) film ply",
            to: "Build/Banco/Nesting-\(tag)-\(i + 1).svg"
        )
    }
    print(
        String(
            format: "  nesting %@ ×%d: %d sheet(s), %@ used",
            tag, boxes, sheets.count,
            sheets.map { String(format: "%.0f%%", $0.utilisation * 100) }.joined(separator: ", ")
        )
    )
}
