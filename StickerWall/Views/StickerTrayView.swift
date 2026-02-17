import SwiftUI

struct StickerTrayView: View {
    @Environment(FridgeViewModel.self) var viewModel
    let onPeel: (StickerTemplate, CGPoint) -> Void

    private var trayOrder: [StickerTemplate] {
        let orderedIDs: [StickerViewType] = [.sticker1, .sticker4, .sticker2, .sticker3, .sticker5, .sticker7, .sticker8, .sticker9]
        return orderedIDs.compactMap { id in
            StickerTemplate.all.first(where: { $0.id == id })
        }
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .center, spacing: 16) {
                ForEach(trayOrder) { template in
                    TrayThumbnail(template: template, onPeel: onPeel)
                }
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 1.5)
        }
        .frame(height: 59)
        .background(Color(red: 0.35, green: 0.6, blue: 0.6))
        .cornerRadius(16)
        .clipped()
    }
}

struct TrayThumbnail: View {
    let template: StickerTemplate
    let onPeel: (StickerTemplate, CGPoint) -> Void
    @Environment(FridgeViewModel.self) var viewModel

    var body: some View {
        ZStack {
            if template.id == .sticker1 {
                Image(template.stickerImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64.107, height: 64.107)
            } else {
                Image(template.stickerImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 56, height: 56)
            }
        }
        .frame(width: 56, height: 56)
        .clipped()
        .contentShape(Rectangle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 30, coordinateSpace: .named("fridge"))
                .onChanged { value in
                    if !viewModel.dragPeeled {
                        SoundManager.shared.play("peelSound")
                    }
                    viewModel.dragPeeled = true
                    viewModel.dragTemplate = template
                    viewModel.dragPosition = value.location
                }
                .onEnded { value in
                    onPeel(template, value.location)
                    viewModel.dragPeeled = false
                    viewModel.dragTemplate = nil
                }
        )
    }
}

#Preview("Sticker Tray") {
    StickerTrayView { _, _ in }
        .environment(FridgeViewModel())
        .padding()
}
