import SwiftUI

struct DragGhostView: View {
    let stickerImage: String
    let position: CGPoint

    var body: some View {
        Image(stickerImage)
            .resizable()
            .scaledToFit()
            .frame(width: 110, height: 110)
            .shadow(color: .black.opacity(0.4), radius: 20, x: 0, y: 20)
            .position(position)
            .allowsHitTesting(false)
    }
}
