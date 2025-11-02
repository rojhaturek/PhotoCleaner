import Photos

/// Represents the coarse-grained photo library authorization state used by the UI.
enum PhotoAuthorizationState: Equatable {
    case idle
    case requesting
    case authorized
    case limited
    case denied
    case restricted
    case error(String)

    init(status: PHAuthorizationStatus) {
        switch status {
        case .authorized:
            self = .authorized
        case .limited:
            self = .limited
        case .denied:
            self = .denied
        case .restricted:
            self = .restricted
        case .notDetermined:
            self = .idle
        @unknown default:
            self = .error("Bilinmeyen yetki durumu")
        }
    }
}
