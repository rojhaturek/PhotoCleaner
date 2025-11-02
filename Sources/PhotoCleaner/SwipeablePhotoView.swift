import SwiftUI
import Photos

struct SwipeablePhotoView: View {
    let asset: PhotoAsset
    let photoLibrary: PhotoLibraryService
    let onKeep: () -> Void
    let onDelete: () -> Void

    @GestureState private var isDragging: Bool = false
    @State private var translation: CGSize = .zero
    @State private var resolvedAction: SwipeAction?

    private enum SwipeAction {
        case keep, delete
    }

    var body: some View {
        GeometryReader { proxy in
            let cardSize = CGSize(width: proxy.size.width * 0.9, height: proxy.size.height * 0.7)
            ZStack(alignment: .top) {
                PhotoAssetImageView(
                    asset: asset,
                    photoLibrary: photoLibrary,
                    targetSize: cardSize
                )
                .frame(width: cardSize.width, height: cardSize.height)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(.white.opacity(0.3), lineWidth: 1)
                )
                .shadow(
                    color: .black.opacity(0.25),
                    radius: 12,
                    x: 0,
                    y: 10
                )
                .overlay(alignment: .top) {
                    overlayBadge
                        .padding(.top, 24)
                }
                .offset(translation)
                .rotationEffect(.degrees(Double(translation.width / proxy.size.width) * 12))
                .gesture(
                    DragGesture()
                        .updating($isDragging) { _, state, _ in
                            state = true
                        }
                        .onChanged { value in
                            translation = value.translation
                            resolvedAction = inferredAction(for: value.translation.width, threshold: proxy.size.width * 0.25)
                        }
                        .onEnded { value in
                            performSwipe(with: value.translation, in: proxy.size)
                        }
                )
                .animation(.interactiveSpring(), value: translation)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var overlayBadge: some View {
        Group {
            switch resolvedAction {
            case .keep:
                badgeView(text: "Sakla", color: .green)
                    .transition(.scale.combined(with: .opacity))
            case .delete:
                badgeView(text: "Sil", color: .red)
                    .transition(.scale.combined(with: .opacity))
            case .none:
                EmptyView()
            }
        }
    }

    private func badgeView(text: String, color: Color) -> some View {
        Text(text.uppercased())
            .font(.headline.weight(.heavy))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .foregroundStyle(.white)
            .background(color.gradient, in: Capsule())
    }

    private func inferredAction(for horizontalTranslation: CGFloat, threshold: CGFloat) -> SwipeAction? {
        if horizontalTranslation > threshold {
            return .keep
        }
        if horizontalTranslation < -threshold {
            return .delete
        }
        return nil
    }

    private func performSwipe(with translation: CGSize, in containerSize: CGSize) {
        let threshold = containerSize.width * 0.25
        if translation.width > threshold {
            resolvedAction = .keep
            animateOut(to: CGSize(width: containerSize.width * 1.2, height: translation.height)) {
                onKeep()
            }
        } else if translation.width < -threshold {
            resolvedAction = .delete
            animateOut(to: CGSize(width: -containerSize.width * 1.2, height: translation.height)) {
                onDelete()
            }
        } else {
            resetPosition()
        }
    }

    private func animateOut(to target: CGSize, completion: @escaping () -> Void) {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8, blendDuration: 0.2)) {
            translation = target
        }

        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 180_000_000)
            translation = .zero
            resolvedAction = nil
            completion()
        }
    }

    private func resetPosition() {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8, blendDuration: 0.2)) {
            translation = .zero
            resolvedAction = nil
        }
    }
}
