import Cadova
import Woodwork

/// The plywood box: bottom, two side walls, a full-height back wall, and the
/// front-to-back divider. The front is fully open — no panel, no rail. Each board is its own part in the 3MF so the pieces
/// read apart on screen.
///
/// Origin is the front-left corner of the bottom board's underside, so the
/// model stands the way the box does. Casters hang below z = 0.
///
/// Joinery, all cut on the CNC in one setup:
///
/// - The side walls run the full depth and are rebated `rebateDepth` deep on
///   their inner faces at the back to receive the back wall.
/// - The tops of the side walls and the back wall are half-lapped with the lid:
///   the inner half
///   stops at the lid underside and carries the load, the outer half stands
///   `lapDepth` proud and fills the lid's matching rebate. The joint reads
///   flush outside and leaves the front opening completely clear.
/// - The bottom board mirrors the top: the same half-lap, so each wall is
///   trapped laterally at both ends. The walls still sit **on** the bottom board
///   rather than beside it, so a person's weight reaches the casters in bearing
///   rather than through a glue line.
/// - The divider is housed on three edges: a groove in the bottom board, a dado
///   in the back wall, and a groove in the top's underside. Only its front end
///   is free, flush with the open front.
///
/// The divider's height still decides whether the top is carried at mid-width.
/// Its top must reach the groove floor in the underside of the top; short of
/// that and the span reverts to the full 522 mm, taking sag from under 1 mm to
/// around 6 mm. The groove makes this far more forgiving than the butt joint it
/// replaces — glue in a housing carries compression across a few tenths of a
/// millimetre, where a butt joint leaves air — but cut it to length carefully
/// and dry-fit before glue.
struct Carcass: Geometry3D {
    let dims: BancoDimensions
    let cutReg: CutRegistry?

    init(dims: BancoDimensions, cutReg: CutRegistry?) {
        self.dims = dims
        self.cutReg = cutReg
    }

    var body: any Geometry3D {
        let t = dims.t1
        let w = dims.outerWidth
        let d = dims.outerDepth

        // Bottom board — full footprint, dadoed for the divider, rebated for
        // the three walls. The casters bolt through it, one at each corner.
        Box([w, d, t])
            .subtracting {
                // Divider groove, run out at the front rather than stopped.
                Box([dims.t2, dims.dividerLength, dims.dadoDepth])
                    .translated(x: dims.dividerX, z: t - dims.dadoDepth)
                // Perimeter rebates, mirroring the top: each wall's outer tongue
                // drops in, so the wall is trapped laterally at both ends.
                for x in [0.0, w - dims.lapShoulder] {
                    Box([dims.lapShoulder, d, dims.lapDepth])
                        .translated(x: x, z: dims.wallZ)
                }
                Box([w - 2 * dims.lapShoulder, dims.lapShoulder, dims.lapDepth])
                    .translated(x: dims.lapShoulder, y: d - dims.lapShoulder, z: dims.wallZ)
                // Caster bolts: countersunk from inside so the floor stays flat
                // and nothing catches a box sliding in.
                for b in dims.casterBoltPoints {
                    Cylinder(diameter: dims.casterBoltDiameter + 0.5, height: t + 2)
                        .translated(x: b.x, y: b.y, z: -1)
                    Cylinder(
                        bottomDiameter: dims.casterBoltDiameter + 0.5,
                        topDiameter: 2 * dims.casterBoltDiameter + 1,
                        height: dims.casterBoltDiameter / 2 + 0.5
                    )
                    .translated(x: b.x, y: b.y, z: t - (dims.casterBoltDiameter / 2 + 0.5))
                }
            }
            .recordingCut(into: cutReg, name: "Bottom", notes: "Divider groove; wall rebates; 16 csk M6 caster holes")
            .finished(BancoFinishes.birch)
            .inPart(Part("Bottom"))

        // Side walls — full depth, rebated at both ends for the cross pieces.
        sideWall(atX: 0).inPart(Part("Side wall (L)"))
        sideWall(atX: w - t).inPart(Part("Side wall (R)"))

        // Back wall — full height, the only closed end when it is fitted. It is
        // the box's shear panel across the width, so without it the laps at the
        // wall tops and bottoms carry the racking alone. Everything else is cut
        // as if it were there: its rebates, its dado, and the divider's length.
        if dims.backWall {
            crossPiece(y: d - t)
                .recordingCut(into: cutReg, name: "Back wall", notes: "Dado for divider; lapped both ends")
                .finished(BancoFinishes.birch)
                .inPart(Part("Back wall"))
        }

        // Divider — front to back, carrying the lid at mid-width. Its front end
        // stops `dividerY` short so the inset front panel closes flush, and that
        // edge is what the panel lands on.
        Box([dims.t2, dims.dividerBoardLength, dims.dividerHeight])
            .translated(x: dims.dividerX, y: dims.dividerY, z: t - dims.dadoDepth)
            .recordingCut(
                into: cutReg, name: "Divider",
                notes: dims.frontPanelThickness == nil
                    ? "Housed top, bottom and back"
                    : "Housed top, bottom and back; front end set back \(fmt(dims.dividerY)) for the panel"
            )
            .finished(BancoFinishes.divider)
            .inPart(Part("Divider"))
    }

    /// One side wall, rebated on its inner face at the back for the back wall,
    /// and half-lapped along the top. The lid is glued and screwed to that top edge.
    private func fmt(_ v: Double) -> String {
        v.rounded() == v ? String(Int(v)) : String(format: "%g", v)
    }

    private func sideWall(atX x: Double) -> any Geometry3D {
        let t = dims.t1
        let r = dims.rebateDepth
        // The rebate is always cut from the face looking into the box.
        let rebateX = x == 0 ? t - r : x

        let innerX = x == 0 ? dims.lapShoulder : x

        return Box([t, dims.outerDepth, dims.wallBoardHeight])
            .translated(x: x, z: dims.wallZ)
            .subtracting {
                // Half-lap at each end: the inner half stops at the bearing
                // plane, the outer half stands proud as a tongue.
                for z in [dims.lidZ, dims.wallZ] {
                    Box([dims.lapBearing, dims.outerDepth, dims.lapDepth])
                        .translated(x: innerX, z: z)
                }
                // Back wall. The front is open, so nothing to rebate for there.
                // Cut whether or not the wall is fitted, so it can go in later.
                Box([r, t, dims.wallBoardHeight])
                    .translated(x: rebateX, y: dims.outerDepth - t, z: dims.wallZ)
            }
            .recordingCut(into: cutReg, name: "Side wall", qty: 1, notes: "Rebated at back; lapped both ends")
            .finished(BancoFinishes.birch)
    }

    /// A board spanning between the two side walls, housed
    /// `rebateDepth` into each, and dadoed for the divider.
    private func crossPiece(y: Double) -> any Geometry3D {
        let atFront = y < dims.outerDepth / 2
        return Box([dims.crossPieceLength, dims.t1, dims.wallBoardHeight])
            .translated(x: dims.t1 - dims.rebateDepth, y: y, z: dims.wallZ)
            .subtracting {
                // Half-lap at each end, same as the side walls.
                for lapZ in [dims.lidZ, dims.wallZ] {
                    Box([dims.crossPieceLength, dims.lapBearing, dims.lapDepth])
                        .translated(
                            x: dims.t1 - dims.rebateDepth,
                            y: atFront ? dims.lapShoulder : y,
                            z: lapZ
                        )
                }
                Box([dims.t2, dims.dadoDepth, dims.wallBoardHeight])
                    .translated(
                        x: dims.dividerX,
                        y: atFront ? dims.t1 - dims.dadoDepth : y,
                        z: dims.wallZ
                    )
            }
    }
}
