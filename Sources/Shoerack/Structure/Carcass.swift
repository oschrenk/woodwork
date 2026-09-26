import Cadova
import Woodwork

/// One closed plywood box, built as five separate boards rather than one solid:
/// top, bottom, two sides, and a set-in back. Each board is its own part in the
/// 3MF, tinted slightly differently so the pieces read apart on screen.
///
/// Top and bottom run the full carcass width and cap the sides, which sit
/// between them. Screws are driven vertically — down through the top, up
/// through the bottom — so no fixing shows on the visible side faces. Butt
/// joints throughout; mitres were tried and dropped, since a 45° cut in
/// plywood exposes the plies along its whole length.
///
/// Every box carries its own top *and* bottom rather than sharing a panel with
/// its neighbour, so they can be built, carried, and restacked separately. That
/// also lets a row hold two narrow boxes instead of one wide one — see
/// `width`, which defaults to the full carcass but can be halved.
///
/// The tip-out fitting's two side plates are mounted inside, one against each
/// side panel — unless `hinged` is off, which is how the narrow boxes stay
/// plain. No fronts or pivot bores yet — those land once the fitting is
/// measured in hand rather than off a spec sheet.
struct Carcass: Geometry3D {
    let dims: ShoerackDimensions
    let name: String // labels this box's parts, e.g. "Carcass 2a"
    let row: Int // 1-based position in the stack, picks the tint
    let width: Double
    let hinged: Bool // whether this box gets the tip-out fitting
    let cutReg: CutRegistry? // collects board sizes for the cutlist and nesting

    init(
        dims: ShoerackDimensions,
        name: String,
        row: Int,
        width: Double? = nil,
        hinged: Bool = true,
        cutReg: CutRegistry? = nil
    ) {
        self.dims = dims
        self.name = name
        self.row = row
        self.width = width ?? dims.carcassWidth
        self.hinged = hinged
        self.cutReg = cutReg
    }

    /// Cut names carry the box width, since a 900 box and a 567 box share part
    /// names but not sizes. Sides are the exception — they are the same board
    /// whatever the box is wide — so they stay untagged and merge across racks.
    private var boxTag: String { "(\(fmt(width)) box)" }

    /// The tray boards: uprights across the width, screwed into the channels in
    /// the two hinge plates, so they swing out with the front and carry the
    /// shoes. Their thickness is set by the channel.
    ///
    /// **Cut to the full clear width, side panel to side panel.** The plates
    /// each stand 24.5 mm proud of their panel, so the space between them is
    /// only `innerWidth - 49`, and a board cut to that is right only if the
    /// channels sit exactly where the model guesses. Cutting to the full width
    /// leaves 24.5 mm a side to trim off once the fitting is in hand. Long can
    /// be shortened; short is firewood.
    ///
    /// Their depths are **provisional** for the same reason — the channels
    /// decide where each board lands. Heights and depths are both plain inputs,
    /// so correcting them is four numbers in `main.swift`.
    ///
    /// Drawn standing on the carcass floor, which is where they sit with the
    /// front closed. Tipped out they rotate with the plate about its pivot.
    @GeometryBuilder3D
    private var trayBoards: any Geometry3D {
        for (index, height) in dims.trayBoardHeights.enumerated()
            where index < dims.trayBoardDepths.count
        {
            Box([innerWidth, dims.trayBoardThickness, height])
                .translated(
                    x: dims.t1,
                    y: dims.trayBoardDepths[index],
                    z: dims.t1
                )
                .recordingCut(
                    into: cutReg,
                    name: "Tray board \(fmt(height)) \(boxTag)",
                    notes: "Full clear width — trim to the hinge channels on fitting"
                )
                .inPart(part("Tray board \(index + 1)", tint: 6))
        }
    }

    private func fmt(_ v: Double) -> String {
        v.rounded() == v ? String(Int(v)) : String(format: "%g", v)
    }

    /// Clear width inside this box. Both sides are housed between the caps, so
    /// each eats one thickness.
    var innerWidth: Double { width - 2 * dims.t1 }

    var body: any Geometry3D {
        let t = dims.t1
        let h = dims.carcassHeight
        let depth = dims.outerDepth

        // Full-width lid and floor. These take the screws, and they are the
        // same cut, so both record under one name.
        let cap = Box([width, depth, t])
        cap.recordingCut(into: cutReg, name: "Top / bottom \(boxTag)")
            .inPart(part("Bottom", tint: 0))
        cap.translated(z: h - t)
            .recordingCut(into: cutReg, name: "Top / bottom \(boxTag)")
            .inPart(part("Top", tint: 1))

        // Sides, housed between the caps.
        let side = Box([t, depth, dims.innerHeight])
        side.translated(z: t)
            .recordingCut(into: cutReg, name: "Side")
            .inPart(part("Left side", tint: 2))
        side.translated(x: width - t, z: t)
            .recordingCut(into: cutReg, name: "Side")
            .inPart(part("Right side", tint: 3))

        // Back panel, set in one thickness so the interior reads flush. With
        // `backRailHeight` it becomes two rails instead, one on the floor and
        // one under the lid, with an open gap between them: the back is never
        // seen, shoes want the airflow, the shorter pieces nest better, and
        // each rail is glued to both side panels so each is its own shear panel.
        if let rail = dims.backRailHeight {
            for (index, z) in [t, t + dims.innerHeight - rail].enumerated() {
                Box([innerWidth, t, rail])
                    .translated(x: t, y: dims.innerDepth, z: z)
                    .recordingCut(into: cutReg, name: "Back rail \(boxTag)")
                    .inPart(part("Back rail \(index == 0 ? "lower" : "upper")", tint: 4))
            }
        } else {
            Box([innerWidth, t, dims.innerHeight])
                .translated(x: t, y: dims.innerDepth, z: t)
                .recordingCut(into: cutReg, name: "Back \(boxTag)")
                .inPart(part("Back", tint: 4))
        }

        // Front panel, set into the opening with its face flush with the
        // carcass front edges, floating on `frontPanelGap` all round. Plain
        // ply for now; the woven rattan in the README can replace it later.
        if let front = dims.frontPanelThickness {
            let gap = dims.frontPanelGap
            Box([innerWidth - 2 * gap, front, dims.innerHeight - 2 * gap])
                .translated(x: t + gap, y: 0, z: t + gap)
                .recordingCut(
                    into: cutReg, name: "Front panel \(boxTag)",
                    notes: "Inset, \(fmt(gap)) mm clearance all round"
                )
                .inPart(part("Front", tint: 5))
        }

        if hinged {
            hinges
            trayBoards
        }
    }

    /// The tip-out fitting: one steel side plate against each side panel, the
    /// pair mirrored. The plate stands with its **long axis vertical** — 296.07
    /// tall by 198.51 deep — sitting on the carcass floor with its straight
    /// mounting edge set back one thickness from the carcass front, leaving
    /// room for the tip-out front to close flush.
    ///
    /// Which face beds against the panel is settled by the fixings: the three
    /// bolt holes run z 0 → 8.5 in the plate's own frame, through the flange,
    /// while the brackets at z 24.5 are solid steel with no bore. So the flat
    /// face lies on the panel, the screws drive out through it, and the
    /// brackets stand proud into the compartment.
    ///
    /// The plate is modelled lying flat about its pivot, so one turn about y
    /// stands it up: local +z becomes cabinet width, +y becomes depth, and +x
    /// runs downward, which puts the tip end at the bottom and the pivot
    /// `frontReach` above the floor.
    private var hinges: any Geometry3D {
        let hinge = FlipDrawerHinge()

        // Set back by the front's thickness so the front closes flush with the
        // carcass face. With no front panel specified, one carcass thickness is
        // the stand-in.
        let setback = dims.frontPanelThickness ?? dims.t1
        let plate = hinge
            .rotated(y: 90°)
            .translated(y: setback - hinge.mountEdgeY, z: dims.t1 + hinge.frontReach)

        return Union {
            plate.translated(x: dims.t1) // left side, growing inwards
            plate.flipped(along: .x).translated(x: width - dims.t1) // right side, mirrored
        }
        .inPart(Part("\(name) · Hinges", color: Color(red: 0.30, green: 0.31, blue: 0.33)))
    }

    private func part(_ label: String, tint: Int) -> Part {
        Part("\(name) · \(label)", color: Self.tone(row: row, board: tint))
    }

    /// A plywood tan, stepped down slightly per row and per board so no two
    /// touching pieces share a shade.
    private static func tone(row: Int, board: Int) -> Color {
        let shade = 1.0 - Double(row - 1) * 0.06 - Double(board) * 0.035
        return Color(red: 0.85 * shade, green: 0.70 * shade, blue: 0.48 * shade)
    }
}
