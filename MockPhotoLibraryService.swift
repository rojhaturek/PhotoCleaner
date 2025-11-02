// Tests/PhotoCleanerTests/MockPhotoLibraryService.swift
import Foundation
import UIKit
import Photos
@testable import PhotoCleaner

@MainActor
final class MockPhotoLibraryService: PhotoLibraryService {
    var stubAuthorizationState: PhotoAuthorizationState = .idle
    var requestedAuthorizationStates: [PhotoAuthorizationState] = []

    var fetchAssetsReturn: [PhotoAsset] = []
    var deleteShouldThrow: Error?

    override func currentAuthorizationState() -> PhotoAuthorizationState {
        stubAuthorizationState
    }

    override func requestAuthorization() async -> PhotoAuthorizationState {
        requestedAuthorizationStates.append(stubAuthorizationState)
        return stubAuthorizationState
    }

    override func fetchAssets(limit: Int? = nil) async -> [PhotoAsset] {
        // Not: PHAsset üretimi yapmıyoruz; bu yüzden şimdilik boş dizi ile akış testleri yapılır.
        fetchAssetsReturn
    }

    override func delete(asset: PhotoAsset) async throws {
        if let deleteShouldThrow {
            throw deleteShouldThrow
        }
    }

    override func requestImage(
        for asset: PhotoAsset,
        targetSize: CGSize,
        contentMode: PHImageContentMode = .aspectFill,
        options: PHImageRequestOptions? = nil
    ) async -> UIImage? {
        nil
    }
}
