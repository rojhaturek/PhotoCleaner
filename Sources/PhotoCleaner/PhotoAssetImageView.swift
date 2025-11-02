import SwiftUI
import Photos
import UIKit

struct PhotoAssetImageView: View {
    let asset: PhotoAsset
    let photoLibrary: PhotoLibraryService
    let targetSize: CGSize

    @State private var image: UIImage?

    private var placeholder: some View {
        ZStack {
            Color.black.opacity(0.1)
            ProgressView()
                .progressViewStyle(.circular)
        }
    }

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .accessibilityLabel(Text("Fotoğraf"))
            } else {
                placeholder
            }
        }
        .task(id: asset.id) {
            await loadImage()
        }
        .animation(.default, value: image)
    }

    private func loadImage() async {
        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.resizeMode = .fast
        options.isSynchronous = false
        let fetchedImage = await photoLibrary.requestImage(
            for: asset,
            targetSize: targetSize,
            contentMode: .aspectFill,
            options: options
        )
        await MainActor.run {
            image = fetchedImage
        }
    }
}
