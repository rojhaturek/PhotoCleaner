import Foundation
import Photos
import CoreGraphics
import UIKit

@MainActor
final class PhotoLibraryService {
    private let imageManager = PHCachingImageManager()

    func currentAuthorizationState() -> PhotoAuthorizationState {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        return PhotoAuthorizationState(status: status)
    }

    func requestAuthorization() async -> PhotoAuthorizationState {
        await withCheckedContinuation { continuation in
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
                DispatchQueue.main.async {
                    continuation.resume(returning: PhotoAuthorizationState(status: status))
                }
            }
        }
    }

    func fetchAssets(limit: Int? = nil) async -> [PhotoAsset] {
        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [
            NSSortDescriptor(key: "creationDate", ascending: false)
        ]
        if let limit {
            fetchOptions.fetchLimit = limit
        }

        let fetchResult = PHAsset.fetchAssets(with: .image, options: fetchOptions)
        var assets: [PhotoAsset] = []
        assets.reserveCapacity(fetchResult.count)

        fetchResult.enumerateObjects { asset, _, _ in
            assets.append(PhotoAsset(asset: asset))
        }

        return assets
    }

    func delete(asset: PhotoAsset) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.deleteAssets([asset.asset] as NSArray)
            }, completionHandler: { success, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if success {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: PhotoLibraryServiceError.unknownDeleteFailure)
                }
            })
        }
    }

    func requestImage(
        for asset: PhotoAsset,
        targetSize: CGSize,
        contentMode: PHImageContentMode = .aspectFill,
        options: PHImageRequestOptions? = nil
    ) async -> UIImage? {
        await withCheckedContinuation { continuation in
            var didFinish = false
            imageManager.requestImage(
                for: asset.asset,
                targetSize: targetSize,
                contentMode: contentMode,
                options: options
            ) { image, info in
                if let isDegraded = info?[PHImageResultIsDegradedKey] as? Bool, isDegraded {
                    return
                }
                guard !didFinish else { return }
                didFinish = true
                continuation.resume(returning: image)
            }
        }
    }
}

enum PhotoLibraryServiceError: Error {
    case unknownDeleteFailure
}
