import Cadova
import Woodwork

extension Geometry3D {
    /// `recordingCut` that tolerates a nil registry.
    ///
    /// The same geometry feeds both the 3MF and the STL model, and Cadova builds
    /// each one separately. Recording into a live registry from both would count
    /// every part twice, so the STL pass is handed nil.
    func recordingCut(
        into registry: CutRegistry?,
        name: String,
        qty: Int = 1,
        notes: String = ""
    ) -> any Geometry3D {
        guard let registry else { return self }
        return recordingCut(in: registry, name: name, qty: qty, notes: notes)
    }
}
