import SwiftUI
import Photos
import UIKit

public struct PhotoCleanerRootView: View {
    @StateObject private var viewModel: PhotoCleaningViewModel
    @State private var presentedError: IdentifiedMessage?

    public init() {
        _viewModel = StateObject(wrappedValue: PhotoCleaningViewModel())
    }

    public var body: some View {
        NavigationStack {
            content
                .padding()
                .navigationTitle("Fotoğraf Temizliği")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        if viewModel.authorizationState == .authorized || viewModel.authorizationState == .limited {
                            Button {
                                Task { await viewModel.refreshAssets() }
                            } label: {
                                Image(systemName: "arrow.clockwise")
                            }
                            .disabled(viewModel.isWorking)
                        }
                    }
                }
        }
        .task {
            await viewModel.bootstrap()
        }
        .onChange(of: viewModel.errorMessage) { newValue in
            guard let message = newValue else { return }
            presentedError = IdentifiedMessage(message: message)
        }
        .alert(item: $presentedError) { item in
            Alert(
                title: Text("Bir şeyler ters gitti"),
                message: Text(item.message),
                dismissButton: .default(Text("Tamam"), action: { viewModel.errorMessage = nil })
            )
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.authorizationState {
        case .idle:
            requestAccessView
        case .requesting:
            ProgressView("Fotoğraf izinleri isteniyor...")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .authorized, .limited:
            authorizedView
        case .denied:
            FeedbackMessageView(
                systemImage: "hand.raised.slash",
                title: "İzin verilmedi",
                message: "Fotoğrafları temizlemek için ayarlardan uygulamaya fotoğraf erişimi vermeniz gerekiyor."
            ) {
                openSettingsButton
            }
        case .restricted:
            FeedbackMessageView(
                systemImage: "exclamationmark.triangle",
                title: "Erişim kısıtlandı",
                message: "Cihaz politikaları fotoğraflara erişimi engelliyor. Bunun için yöneticiye başvurmanız gerekiyor."
            )
        case .error(let message):
            FeedbackMessageView(
                systemImage: "xmark.octagon",
                title: "Beklenmeyen hata",
                message: message
            ) {
                Button("Tekrar dene") {
                    Task { await viewModel.refreshAssets() }
                }
            }
        }
    }

    private var authorizedView: some View {
        VStack(spacing: 24) {
            if let asset = viewModel.currentAsset {
                SwipeablePhotoView(
                    asset: asset,
                    photoLibrary: viewModel.photoLibrary,
                    onKeep: viewModel.keepCurrentPhoto,
                    onDelete: {
                        Task {
                            await viewModel.deleteCurrentPhoto()
                        }
                    }
                )
                .frame(maxHeight: .infinity)
            } else {
                FeedbackMessageView(
                    systemImage: "checkmark.seal",
                    title: "Tebrikler!",
                    message: "Temizlenecek fotoğraf kalmadı. Yeniden taramak için yenile butonuna dokunabilirsiniz."
                )
            }

            statusFooter
        }
    }

    private var statusFooter: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                Label("\(viewModel.remainingAssets)", systemImage: "photo.stack")
                    .font(.headline)
                Divider()
                if viewModel.totalAssets > 0 {
                    Text("Toplam: \(viewModel.totalAssets)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(.systemGray6))
            )

            HStack(spacing: 20) {
                Button {
                    Task { await viewModel.deleteCurrentPhoto() }
                } label: {
                    Label("Sil", systemImage: "trash.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .disabled(viewModel.isWorking || viewModel.currentAsset == nil)

                Button {
                    viewModel.keepCurrentPhoto()
                } label: {
                    Label("Sakla", systemImage: "checkmark")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .disabled(viewModel.isWorking || viewModel.currentAsset == nil)
            }
        }
    }

    private var requestAccessView: some View {
        FeedbackMessageView(
            systemImage: "photo.on.rectangle",
            title: "Fotoğraflarınızı düzenleyelim",
            message: "Fotoğraflarınız sırayla gösterilecek. Sağa kaydırırsanız saklanacak, sola kaydırırsanız silinecek."
        ) {
            Button {
                Task { await viewModel.bootstrap() }
            } label: {
                Label("Fotoğraf erişimi iste", systemImage: "key")
                    .font(.headline)
                    .padding(.horizontal, 24)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var openSettingsButton: some View {
        Button {
            guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else { return }
            UIApplication.shared.open(settingsURL)
        } label: {
            Label("Ayarları Aç", systemImage: "gear")
                .font(.headline)
        }
        .buttonStyle(.borderedProminent)
    }
}

private struct IdentifiedMessage: Identifiable {
    let id = UUID()
    let message: String
}

private struct FeedbackMessageView<Content: View>: View {
    let systemImage: String
    let title: String
    let message: String
    let actions: Content

    init(systemImage: String, title: String, message: String, @ViewBuilder actions: () -> Content = { EmptyView() }) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.actions = actions()
    }

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 60, weight: .semibold))
                .foregroundStyle(Color.accentColor)

            Text(title)
                .font(.title2.weight(.semibold))

            Text(message)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            actions
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
