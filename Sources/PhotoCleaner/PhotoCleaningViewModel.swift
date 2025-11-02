import Foundation
import Photos
import SwiftUI

@MainActor
final class PhotoCleaningViewModel: ObservableObject {
    @Published var authorizationState: PhotoAuthorizationState = .idle
    @Published var currentAsset: PhotoAsset?
    @Published private(set) var totalAssets: Int = 0
    @Published private(set) var remainingAssets: Int = 0
    @Published var isWorking: Bool = false
    @Published var errorMessage: String?

    private var assetQueue: [PhotoAsset] = []
    let photoLibrary: PhotoLibraryService

    init() {
        self.photoLibrary = PhotoLibraryService()
        self.authorizationState = photoLibrary.currentAuthorizationState()
    }

    init(photoLibrary: PhotoLibraryService) {
        self.photoLibrary = photoLibrary
        self.authorizationState = photoLibrary.currentAuthorizationState()
    }

    func bootstrap() async {
        switch authorizationState {
        case .idle:
            authorizationState = .requesting
            let newStatus = await photoLibrary.requestAuthorization()
            authorizationState = newStatus
            if newStatus == .authorized || newStatus == .limited {
                await loadAssets()
            }
        case .authorized, .limited:
            await loadAssets()
        case .denied, .restricted, .error:
            break
        case .requesting:
            break
        }
    }

    func refreshAssets() async {
        guard authorizationState == .authorized || authorizationState == .limited else {
            return
        }
        await loadAssets()
    }

    func keepCurrentPhoto() {
        errorMessage = nil
        advanceQueue()
    }

    func deleteCurrentPhoto() async {
        guard let asset = currentAsset else { return }
        errorMessage = nil
        isWorking = true
        defer { isWorking = false }

        do {
            try await photoLibrary.delete(asset: asset)
            advanceQueue()
        } catch {
            errorMessage = NSLocalizedString("Bu fotoğraf silinemedi: \(error.localizedDescription)", comment: "")
        }
    }

    private func loadAssets() async {
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }

        let fetchedAssets = await photoLibrary.fetchAssets()
        assetQueue = fetchedAssets
        totalAssets = fetchedAssets.count
        remainingAssets = fetchedAssets.count
        currentAsset = assetQueue.first
    }

    private func advanceQueue() {
        guard !assetQueue.isEmpty else {
            currentAsset = nil
            remainingAssets = 0
            errorMessage = nil
            return
        }

        assetQueue.removeFirst()
        remainingAssets = assetQueue.count
        currentAsset = assetQueue.first
        errorMessage = nil
    }
}
