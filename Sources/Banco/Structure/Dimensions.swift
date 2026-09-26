import Cadova

/// A surface appearance. Rendering only — carries no meaning for the build.
struct Finish {
    let name: String
    let color: Color
    let metallicness: Double
    let roughness: Double
}

extension Geometry3D {
    func finished(_ f: Finish) -> any Geometry3D {
        withMaterial(
            color: f.color, metallicness: f.metallicness, roughness: f.roughness, name: f.name
        )
    }
}

enum BancoFinishes {
    /// Birch ply, for the 19 mm carcass boards.
    static let birch = Finish(
        name: "Birch ply", color: Color(hex: "E3C89A"), metallicness: 0, roughness: 0.75
    )

    /// The divider, a shade down so it reads apart from the carcass boards.
    static let divider = Finish(
        name: "Divider", color: Color(hex: "C9A97A"), metallicness: 0, roughness: 0.75
    )

}

/// Dimensions for the banco — a rolling plywood seat box, in millimeters.
///
/// A 560 × 560 × 340 carcass in 19 mm ply on casters, sized so each bay takes a
/// 375 × 245 × 140 mm box lying long-axis front to back, two of them stacked.
/// The width is set by that fit: two 251.5 mm bays, two walls and the divider.
/// **The front is fully open** — no panel and no rail. The two side walls and
/// the back wall run full height; with `backWall` off the back is open too,
/// leaving a tunnel the full depth. The lid and the wall tops are half-lapped, so the joint reads flush
/// outside with nothing protruding into the opening: a box slides in from the
/// front and runs the full depth.
///
/// The top is **glued down**, not loose, so it works as a structural diaphragm
/// tying the two side walls together at the rim. No fasteners anywhere: every
/// joint is a true half-lap or a housing, and glue carries everything.
///
/// The bottom board mirrors the top — the same 9.5 mm half-lap, so each wall is
/// trapped laterally at both ends. The divider is housed at both ends too, in a
/// groove in the bottom board and another in the top's underside.
///
/// The divider runs **front to back** down the middle. That orientation is
/// structural, not cosmetic: it carries the lid on three lines about 250 mm
/// apart across the full depth, right out to the open back edge. Turned the
/// other way the back half of the lid would span the full 522 mm between the
/// side walls with a free edge behind it.
///
/// Its thickness is a sourcing choice, not a strength one. Buckling governs,
/// and at 12 mm the margin over a 100 kg sitter is already about 120×; 19 mm
/// only matches the carcass so the whole box comes off one sheet.
///
/// Load path is lid → side walls and divider → bottom → casters, all in
/// bearing, onto four braked 3.5 inch casters at the corners. At 113 mm plate
/// top to floor they put the seat at 453 mm — chosen to clear an edge in the
/// office, and still inside the 420–460 mm norm.
/// Casters sit under the two side walls *and* under the divider, six in all,
/// so the bottom panel never spans more than 350 mm.
struct BancoDimensions {
    // Inputs
    // ---------------
    let t1: Double // carcass plywood thickness
    let t2: Double // divider plywood thickness; same as t1 by default, so the
    // whole box comes off one sheet
    let outerWidth: Double // x
    let outerDepth: Double // y
    let overallHeight: Double // z, excluding casters — lid top above the bottom's underside
    let frontPanelThickness: Double? // inset panel closing the front opening,
    // its outer face flush with the wall front edges. nil leaves the front open
    let frontPanelGap: Double // clearance around the front panel, all four sides
    let backWall: Bool // whether the back panel is fitted. It stays on: with
    // the shoerack's back cut as two halves, the whole box and one shoerack
    // carcass still nest on a single sheet. Turning it off omits the panel
    // ONLY — every other board is still cut and housed as if it were there,
    // so fitting it later needs no recutting
    let rebateDepth: Double // corner rebate cut into the side walls' inner faces
    let dadoDepth: Double // housing for the divider in bottom, front wall and rails
    let lapDepth: Double // depth of the lap between the lid and the wall tops
    let lapShoulder: Double // width of the raised outer tongue on the wall top
    let casterInset: Double // swivel axis in from the footprint edge; far
    // enough that the caster's swing circle stays inside the footprint
    let casterHeight: Double // plate top → wheel bottom; sets the seat height
    let casterPlateSize: Double // square mounting plate
    let casterBoltPitch: Double // bolt centres, square pattern
    let casterBoltDiameter: Double

    init(
        t1: Double = 19.0,
        t2: Double = 19.0,
        outerWidth: Double = 560.0,
        outerDepth: Double = 560.0,
        overallHeight: Double = 340.0,
        frontPanelThickness: Double? = 9.5,
        frontPanelGap: Double = 1.5,
        backWall: Bool = true,
        rebateDepth: Double = 9.5,
        dadoDepth: Double = 6.0,
        lapDepth: Double = 3.0,
        lapShoulder: Double = 9.5,
        casterInset: Double = 70.0,
        casterHeight: Double = 113.0,
        casterPlateSize: Double = 65.0,
        casterBoltPitch: Double = 45.0,
        casterBoltDiameter: Double = 6.0
    ) {
        self.t1 = t1
        self.t2 = t2
        self.outerWidth = outerWidth
        self.outerDepth = outerDepth
        self.overallHeight = overallHeight
        self.frontPanelThickness = frontPanelThickness
        self.frontPanelGap = frontPanelGap
        self.backWall = backWall
        self.rebateDepth = rebateDepth
        self.dadoDepth = dadoDepth
        self.lapDepth = lapDepth
        self.lapShoulder = lapShoulder
        self.casterInset = casterInset
        self.casterHeight = casterHeight
        self.casterPlateSize = casterPlateSize
        self.casterBoltPitch = casterBoltPitch
        self.casterBoltDiameter = casterBoltDiameter
    }

    // Derived
    // ---------------

    /// Underside of the lid, and the height the wall tops bear at. The side
    /// walls, the front wall and the divider all finish exactly here — see
    /// `dividerHeight`.
    var lidZ: Double { overallHeight - t1 }

    /// Width of the wall top that is cut back to the lid underside and carries
    /// the load. With the default `lapShoulder` this is the other half of the
    /// board, making a true half-lap.
    var lapBearing: Double { t1 - lapShoulder }

    /// Clear wall height: the bottom board's top face up to the top's underside.
    /// This is the bearing height; each board is `2 * lapDepth` taller than this,
    /// carrying a tongue at each end.
    var wallHeight: Double { lidZ - t1 }

    /// Underside of the wall boards, sunk into the bottom board's rebate.
    var wallZ: Double { t1 - lapDepth }

    /// Overall height of a wall board, tongue to tongue.
    var wallBoardHeight: Double { wallHeight + 2 * lapDepth }

    /// Clear width between the side walls.
    var innerWidth: Double { outerWidth - 2 * t1 }

    /// Rail length. Both rails are housed `rebateDepth` into the inner face of
    /// each side wall, so they run past the clear width.
    var crossPieceLength: Double { outerWidth - 2 * (t1 - rebateDepth) }

    /// Left-hand face of the divider.
    var dividerX: Double { (outerWidth - t2) / 2 }

    /// Front end of the divider board. The front panel sits in the opening with
    /// its outer face flush, so the divider is pushed back by the panel's
    /// thickness and its front edge lands on the panel's inner face, carrying it
    /// at mid-width. With no panel the divider runs right out to the front.
    var dividerY: Double { frontPanelThickness ?? 0 }

    /// The divider board itself, shorter than its housing by the setback.
    var dividerBoardLength: Double { dividerLength - dividerY }

    /// Front panel, sized to leave `frontPanelGap` all round the clear opening.
    var frontPanelWidth: Double { innerWidth - 2 * frontPanelGap }

    var frontPanelHeight: Double { wallHeight - 2 * frontPanelGap }

    /// Length of the divider's housing, front edge to the back wall's dado. The
    /// grooves in the bottom board and the lid are cut this full length and run
    /// out at the front, which is far easier than stopping them — the front
    /// panel hides the last few millimetres. The board itself is
    /// `dividerBoardLength`. It keeps this length whether or not the back wall
    /// is fitted, so that panel can go in later without recutting anything.
    var dividerLength: Double { outerDepth - (t1 - dadoDepth) }

    /// Divider height, bottom dado floor up to the top's groove floor. Housed at
    /// both ends, so nothing relies on a butt joint landing exactly flush.
    var dividerHeight: Double { lidZ + dadoDepth - (t1 - dadoDepth) }

    /// Widest unsupported run of the top, side wall to divider.
    var lidSpan: Double { dividerX - t1 }

    /// Finished seat height above the floor.
    var seatHeight: Double { overallHeight + casterHeight }

    /// Four mount points, one per corner.
    ///
    /// Four rather than six: the side walls are glued along the bottom board's
    /// edges and act as 312 mm deep beams between the corners, so the bottom
    /// spans between stiff edges rather than sitting on bare points. Sag under
    /// the divider works out at 1.1 mm. Six would be an over-constrained
    /// support and would rock on an uneven floor.
    var casterPoints: [(x: Double, y: Double)] {
        [casterInset, outerDepth - casterInset].flatMap { y in
            [casterInset, outerWidth - casterInset].map { (x: $0, y: y) }
        }
    }

    /// Bolt hole centres through the bottom board, four per caster.
    var casterBoltPoints: [(x: Double, y: Double)] {
        casterPoints.flatMap { c in
            [-casterBoltPitch / 2, casterBoltPitch / 2].flatMap { dx in
                [-casterBoltPitch / 2, casterBoltPitch / 2].map {
                    (x: c.x + dx, y: c.y + $0)
                }
            }
        }
    }
}
