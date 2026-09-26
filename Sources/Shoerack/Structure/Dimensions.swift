/// Primary and derived dimensions for one shoe rack in millimeters.
///
/// A rack is rows of closed boxes stacked on one plinth. Two racks are built
/// from this struct: the big one keeps the defaults, three rows of 900 × 450 ×
/// 450, and its middle row splits into two 450 mm cubes, which is what fixes
/// the width at 900. The small one overrides width and row count only, so both
/// share depth, height and stock. All three outer dimensions are chosen by hand
/// rather than dictated by the hardware — at 450 deep the box clears the 235 mm steel
/// tip-out frame with room to spare, so `hingeFrameDepth` only has to fit, not
/// drive. `hingeDepthSlack` reports how much is left over.
/// See `Docs/Shoerack/README.md`.
struct ShoerackDimensions {
    // Inputs
    // ---------------
    let t1: Double // plywood thickness (single thickness, both racks)
    let wiggleRoom: Double // slack around the hinge frame
    let hingeFrameDepth: Double // steel tip-out frame, front-to-back
    let hingeFrameHeight: Double // steel tip-out frame, floor-to-top when shut
    let carcassWidth: Double // one carcass, overall in x
    let carcassDepth: Double // one carcass, overall in y
    let carcassHeight: Double // one carcass, overall in z
    let modules: Int // stacked carcasses
    let plinthHeight: Double // recessed base under the whole stack; 0 means none
    let frontPanelThickness: Double? // inset front panel closing the opening,
    // its outer face flush with the carcass front edges. nil leaves it open —
    // the big rack's fronts are still an open question, see the README
    let frontPanelGap: Double // clearance around the front panel, all four sides
    // Tray boards — the uprights that hold the shoes, screwed into the
    // channels in the two hinge plates so they tip out with the front.
    let trayBoardHeights: [Double] // one entry per board, front to back
    let trayBoardDepths: [Double] // each board's face, from the carcass front
    let trayBoardThickness: Double // set by the channel, not by us
    let backRailHeight: Double? // two back rails of this height instead of one
    // full panel, leaving an open gap between them. The back is hidden and
    // shoes want airflow; each rail is still glued to both sides, so each works
    // as its own shear panel. nil closes the back with a single panel

    init(
        t1: Double = 19.0,
        wiggleRoom: Double = 15.0,
        hingeFrameDepth: Double = 235.0,
        hingeFrameHeight: Double = 260.0,
        carcassWidth: Double = 900.0,
        carcassDepth: Double = 450.0,
        carcassHeight: Double = 450.0,
        modules: Int = 3,
        plinthHeight: Double = 60.0,
        trayBoardHeights: [Double] = [],
        // PROVISIONAL. The channels in the hinge plate fix these, and the
        // fitting has not been measured — see Docs/Shoerack/README.md. Spread
        // evenly across the plate's 198.5 mm depth for now.
        trayBoardDepths: [Double] = [],
        trayBoardThickness: Double = 9.5,
        frontPanelThickness: Double? = nil,
        frontPanelGap: Double = 1.5,
        backRailHeight: Double? = nil
    ) {
        self.t1 = t1
        self.wiggleRoom = wiggleRoom
        self.hingeFrameDepth = hingeFrameDepth
        self.hingeFrameHeight = hingeFrameHeight
        self.carcassWidth = carcassWidth
        self.carcassDepth = carcassDepth
        self.carcassHeight = carcassHeight
        self.modules = modules
        self.plinthHeight = plinthHeight
        self.trayBoardHeights = trayBoardHeights
        self.trayBoardDepths = trayBoardDepths
        self.trayBoardThickness = trayBoardThickness
        self.frontPanelThickness = frontPanelThickness
        self.frontPanelGap = frontPanelGap
        self.backRailHeight = backRailHeight
    }

    // Derived
    // ---------------

    /// Clear space in front of the back panel, which is set in one thickness.
    var innerDepth: Double { carcassDepth - t1 }

    /// Kept as the name the rest of the model builds against.
    var outerDepth: Double { carcassDepth }

    /// Spare depth once the tip-out frame and its slack are accounted for.
    /// Must stay positive or the fronts will not close.
    var hingeDepthSlack: Double { innerDepth - hingeFrameDepth - wiggleRoom }

    var innerWidth: Double { carcassWidth - 2 * t1 }

    /// Clear opening height inside one carcass. Each carcass is its own closed
    /// box, so both its top and bottom eat a thickness.
    var innerHeight: Double { carcassHeight - 2 * t1 }

    /// Open height between the two back rails, where the back is left open for
    /// airflow. Zero-or-less would mean the rails meet or overlap.
    var backGap: Double? { backRailHeight.map { innerHeight - 2 * $0 } }

    /// What one tip-out opening needs. `innerHeight` must clear this — at the
    /// defaults there is ~145 mm spare, which is where a shoe tray lives.
    var tierHeight: Double { hingeFrameHeight + wiggleRoom }

    /// The stacked carcasses together, plinth excluded.
    var stackHeight: Double { Double(modules) * carcassHeight }

    var overallHeight: Double { stackHeight + plinthHeight }

    /// One tip-out front per carcass, set **into** the opening with its outer
    /// face flush with the carcass front edges, on a `frontPanelGap` clearance
    /// all round. These are for a full-width box; a half-width box works its
    /// own out from its own inner width.
    ///
    /// This replaces an earlier overlay front that covered the whole carcass
    /// face. Inset needs checking against the tip-out fitting once it is in
    /// hand: the front has to clear the carcass as it swings out.
    var frontPanelWidth: Double { innerWidth - 2 * frontPanelGap }

    var frontPanelHeight: Double { innerHeight - 2 * frontPanelGap }
}
