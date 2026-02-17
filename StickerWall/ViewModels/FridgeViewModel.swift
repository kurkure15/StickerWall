import SwiftUI

@Observable
class FridgeViewModel {
    // Placed stickers on fridge
    var placedStickers: [PlacedSticker] = []
    var zIndexMap: [UUID: Int] = [:]
    var nextZIndex: Int = 1
    var activeStickerID: UUID? = nil
    var resetStickerOffset: Bool = false

    // Door state
    var isDoorOpen: Bool = false

    // Drag-from-tray state
    var dragPeeled: Bool = false
    var dragTemplate: StickerTemplate? = nil
    var dragPosition: CGPoint = .zero

    // Convenience
    var activePlacedSticker: PlacedSticker? {
        guard let id = activeStickerID else { return nil }
        return placedStickers.first { $0.id == id }
    }

    func placeSticker(template: StickerTemplate, at position: CGPoint) -> PlacedSticker {
        let sticker = PlacedSticker(template: template, dropPosition: position)
        placedStickers.append(sticker)
        zIndexMap[sticker.id] = nextZIndex
        nextZIndex += 1
        return sticker
    }

    func bringToFront(_ id: UUID) {
        zIndexMap[id] = nextZIndex
        nextZIndex += 1
    }

    func toggleDoor() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            isDoorOpen.toggle()
        }
    }

    func resetAll() {
        resetStickerOffset.toggle()
        withAnimation(.spring(response: 0.36, dampingFraction: 0.86, blendDuration: 0)) {
            for sticker in placedStickers {
                sticker.xAxisSliderValue = sticker.template.defaultXAxis
                sticker.zAxisSliderValue = sticker.template.defaultZAxis
                sticker.offsetSliderValue = sticker.template.defaultOffset
            }
        }
    }

    func clearActiveSticker() {
        activeStickerID = nil
    }
}
