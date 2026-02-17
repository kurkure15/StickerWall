import SwiftUI

@Observable
class PlacedSticker: Identifiable {
    let id = UUID()
    let template: StickerTemplate

    // Slider values (3D inspection)
    var xAxisSliderValue: Double
    var zAxisSliderValue: Double
    var offsetSliderValue: Double

    // Settle animation state
    var settleSlideOffset: CGFloat = 0
    var settleWobble: Angle = .zero
    var hasSettled: Bool = false

    // Drop position (center of placed sticker, in fridge coordinate space)
    var dropPosition: CGPoint
    var initialRotation: Angle

    init(template: StickerTemplate, dropPosition: CGPoint, initialRotation: Angle = .zero) {
        self.template = template
        self.dropPosition = dropPosition
        self.initialRotation = initialRotation
        self.xAxisSliderValue = template.defaultXAxis
        self.zAxisSliderValue = template.defaultZAxis
        self.offsetSliderValue = template.defaultOffset
    }
}
