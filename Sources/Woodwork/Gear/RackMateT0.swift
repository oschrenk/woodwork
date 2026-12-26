import Cadova

/// DeskPi RackMate T0 (DP-0047) — the 10-inch 4U rack that deskpi.com sells
/// under the `rackmate-t1` URL. Aluminium corner posts and rails, two tinted
/// acrylic side panels, open at the front and the back.
///
/// Published figures, from the PRODUCT SIZE drawing: 281 mm wide, 200 mm deep,
/// 241 mm to the top plate and 274 mm over the two bolt-on handles. 4U of
/// mounting height at the 44.45 mm EIA-310 pitch, 212 mm clear between the
/// rails. Post, panel and handle plan sizes are read off the photos and are
/// approximate; the three envelope figures are not.
///
/// ponytail: the 4U rail hole pattern, the 1U tray and the blank panel are left
/// out. Add them when something has to bolt to the rails.
public struct RackMateT0: Geometry3D {
    public let width = 281.0
    public let depth = 200.0

    /// Top of the top plate. The height to use when the handles come off.
    public let bodyHeight = 241.0
    /// How far the handles stand above the top plate.
    public let handleHeight = 33.0

    public let postSize = 15.0
    public let plateThickness = 6.0
    public let panelThickness = 4.0
    public let handleLength = 110.0
    public let handleThickness = 15.0
    public let handleBarHeight = 12.0

    public init() {}

    public var height: Double { bodyHeight + handleHeight }

    public var body: any Geometry3D {
        let aluminium = (color: Color(hex: "B8BCC0"), metallic: 0.8, rough: 0.35)

        let plate = Box([width, depth, plateThickness])
            .withMaterial(color: Color(hex: "2A2A2A"), metallicness: 0.1, roughness: 0.4)
        let post = Box([postSize, postSize, bodyHeight - 2 * plateThickness])
            .withMaterial(color: aluminium.color, metallicness: aluminium.metallic, roughness: aluminium.rough)
        let panel = Box([panelThickness, depth, bodyHeight])
            .withMaterial(color: Color(hex: "3A3A42"), metallicness: 0, roughness: 0.1)
            .colored(Color(hex: "3A3A42"), alpha: 0.45)

        let footHeight = handleHeight - handleBarHeight
        let handle = Union {
            Box([handleThickness, handleThickness, footHeight])
            Box([handleThickness, handleThickness, footHeight])
                .translated(y: handleLength - handleThickness)
            Box([handleThickness, handleLength, handleBarHeight])
                .translated(z: footHeight)
        }
        .withMaterial(color: aluminium.color, metallicness: aluminium.metallic, roughness: aluminium.rough)

        Union {
            plate
            plate.translated(z: bodyHeight - plateThickness)
            panel
            panel.translated(x: width - panelThickness)

            for x in [panelThickness, width - panelThickness - postSize] {
                for y in [0.0, depth - postSize] {
                    post.translated(x: x, y: y, z: plateThickness)
                }
            }

            for x in [panelThickness, width - panelThickness - handleThickness] {
                handle.translated(x: x, y: (depth - handleLength) / 2, z: bodyHeight)
            }
        }
    }
}
