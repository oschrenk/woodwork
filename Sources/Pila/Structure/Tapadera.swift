import Cadova

/// The wooden lid: a slatted deck on three tapered cleats.
///
/// The cleats do two jobs. They hold the deck off the wet rim so the underside
/// can dry, and their taper tilts the whole deck toward the free corner, so
/// runoff never travels toward the building walls the pila sits against.
///
/// Origin is the low-x, low-y corner of the tank opening, at rim height.
/// The **high corner is at x = 0, y = 0** — put that against the building.
struct Tapadera: Geometry3D {
    let dims: PilaDimensions

    var body: any Geometry3D {
        Deck(dims: dims)
            .adding {
                // Cleats span the block only — they have to bear on it. The
                // deck oversails them at the front and the right.
                for x in dims.cleatPositions {
                    TaperedCleat(
                        width: dims.cleatWidth,
                        length: dims.outerDepth,
                        heightStart: dims.cleatHeight(x: x, y: 0),
                        heightEnd: dims.cleatHeight(x: x, y: dims.outerDepth)
                    )
                    .translated(x: x)
                }
            }
            .subtracting {
                // Only cut if the deck actually fouls the spout. With no y-fall
                // the deck stays low enough at the back to slide underneath, so
                // this normally contributes nothing.
                if dims.needsSpoutNotch {
                    Box([
                        dims.spoutNotchWidth,
                        dims.spoutNotchDepth,
                        dims.cleatHeight(x: 0, y: dims.lidDepth) + dims.deckThickness * 3,
                    ])
                    .translated(
                        x: dims.spoutLocalX - dims.spoutNotchWidth / 2,
                        y: dims.lidDepth - dims.spoutNotchDepth
                    )
                }
            }
    }
}

/// The deck, tilted onto the cleat plane: either one solid panel or slats laid
/// across the depth.
///
/// The client asked for a single 1020 × 780 panel, so `solidDeck` is on. That
/// changes three things beyond the shape. Rain no longer falls through into the
/// basins, so the whole surface sheds to the two low edges and the drip grooves
/// below earn their keep. The spout basin can no longer be filled with the lid
/// on. And a panel this wide moves as one piece, so how it is fixed to the
/// cleats matters — see `Docs/Pila/TODO.md`.
struct Deck: Geometry3D {
    let dims: PilaDimensions

    var body: any Geometry3D {
        let panel = Box([dims.lidWidth, dims.lidDepth, dims.deckThickness])
        let slats = Union {
            for i in 0..<dims.slatCount {
                Box([dims.lidWidth, dims.slatWidth, dims.deckThickness])
                    .translated(y: dims.slatPitch * Double(i))
            }
        }
        let deck = dims.solidDeck ? drippingEdges(panel) : slats

        // Drip grooves belong to the solid deck only — see `drippingEdges`.
        // On a *slatted* deck they earn almost nothing: water travels at most
        // 35 mm before reaching a gap and dropping into the basin, so only the
        // front slat ever sheds along an edge, roughly 9% of the rain.
        //
        // The cleats keep their bevel either way. That answers a different and
        // real path: water running down a cleat's side, curling under a square
        // bottom edge, into the one interface that must stay dry.

        // Shifted so the deck oversails the left and front edges of the block,
        // then tilted onto the same plane the cleats define: falling toward +x
        // and toward -y, so the low corner is x = max, y = min.
        deck
            .translated(x: -dims.lidLeftOverhang, y: -dims.lidFrontOverhang)
            .rotated(x: dims.lidSlopeY, y: dims.lidSlopeX)
            .translated(z: dims.cleatHeight(x: 0, y: 0))
    }

    /// Two drip grooves in the underside, along the edges water actually
    /// leaves by: the right edge (x max) and the front edge (y min), which are
    /// the low sides of the diagonal fall. Without them a sheet of water curls
    /// around the arris and tracks back inboard along the underside, which is
    /// the face that has to stay dry.
    ///
    /// The left edge is the high side and the back is higher still, so neither
    /// sheds enough to be worth cutting cross-grain for.
    ///
    /// Cut before the deck is tilted, so the groove is square to the board.
    private func drippingEdges(_ panel: any Geometry3D) -> any Geometry3D {
        let inset = dims.dripGrooveInset
        let w = dims.dripGrooveWidth
        let d = dims.dripGrooveDepth

        return panel.subtracting {
            // Right edge, running the depth of the lid.
            Box([w, dims.lidDepth, d])
                .translated(x: dims.lidWidth - inset - w)
            // Front edge, running the width.
            Box([dims.lidWidth, w, d])
                .translated(y: inset)
        }
    }
}

/// A cleat that tapers along its length, from `heightStart` at y = 0 down to
/// `heightEnd` at y = length. Cut as the waste below a tilted plane, so the two
/// cleats share one taper angle and differ only in starting stock thickness.
struct TaperedCleat: Geometry3D {
    let width: Double
    let length: Double
    let heightStart: Double
    let heightEnd: Double

    var body: any Geometry3D {
        // Signed, so the cleat may rise or fall along its length.
        let theta = atan2(heightStart - heightEnd, length)
        let tallest = max(heightStart, heightEnd)

        Box([width, length, tallest])
            .subtracting {
                Box([width, length * 2, tallest * 2])
                    .rotated(x: -theta)
                    .translated(z: heightStart)
            }
    }
}
