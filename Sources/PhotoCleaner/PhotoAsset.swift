import Foundation
import Photos

/// Simple wrapper around `PHAsset` so the UI can conform to `Identifiable` and `Hashable`.
struct PhotoAsset: Identifiable, Hashable {
    let id: String
    let asset: PHAsset

    init(asset: PHAsset) {
        self.id = asset.localIdentifier
        self.asset = asset
    }

    static func == (lhs: PhotoAsset, rhs: PhotoAsset) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
