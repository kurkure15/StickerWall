import SwiftUI

struct StickerTemplate: Identifiable {
    let id: StickerViewType
    let stickerImage: String
    let pitchOffsetConstant: CGFloat
    let glareTravel: CGFloat
    let glareCenterOpacity: Double
    let maskOffsetX: CGFloat
    let maskOffsetY: CGFloat
    let zeroPitchWhenActive: Bool
    let activeNoiseOpacity: Double
    let defaultXAxis: Double
    let defaultZAxis: Double
    let defaultOffset: Double

    static let all: [StickerTemplate] = [
        StickerTemplate(
            id: .sticker1, stickerImage: "sticker1",
            pitchOffsetConstant: 160, glareTravel: 170, glareCenterOpacity: 0.3,
            maskOffsetX: 8, maskOffsetY: -1,
            zeroPitchWhenActive: true, activeNoiseOpacity: 0.1,
            defaultXAxis: 60, defaultZAxis: -45, defaultOffset: 40
        ),
        StickerTemplate(
            id: .sticker2, stickerImage: "sticker2",
            pitchOffsetConstant: 55, glareTravel: 80, glareCenterOpacity: 0.4,
            maskOffsetX: 0, maskOffsetY: 0,
            zeroPitchWhenActive: false, activeNoiseOpacity: 0.05,
            defaultXAxis: 60, defaultZAxis: -45, defaultOffset: 15
        ),
        StickerTemplate(
            id: .sticker3, stickerImage: "sticker3",
            pitchOffsetConstant: 70, glareTravel: 90, glareCenterOpacity: 0.4,
            maskOffsetX: 0, maskOffsetY: 0,
            zeroPitchWhenActive: false, activeNoiseOpacity: 0.05,
            defaultXAxis: 60, defaultZAxis: 0, defaultOffset: 18
        ),
        StickerTemplate(
            id: .sticker4, stickerImage: "sticker4",
            pitchOffsetConstant: 40, glareTravel: 90, glareCenterOpacity: 0.4,
            maskOffsetX: 0, maskOffsetY: 0,
            zeroPitchWhenActive: false, activeNoiseOpacity: 0.05,
            defaultXAxis: 60, defaultZAxis: -35, defaultOffset: 16
        ),
        StickerTemplate(
            id: .sticker5, stickerImage: "sticker5",
            pitchOffsetConstant: 60, glareTravel: 90, glareCenterOpacity: 0.4,
            maskOffsetX: 0, maskOffsetY: 0,
            zeroPitchWhenActive: false, activeNoiseOpacity: 0.05,
            defaultXAxis: 60, defaultZAxis: -45, defaultOffset: 15
        ),
        StickerTemplate(
            id: .sticker6, stickerImage: "sticker6",
            pitchOffsetConstant: 80, glareTravel: 90, glareCenterOpacity: 0.4,
            maskOffsetX: 0, maskOffsetY: 0,
            zeroPitchWhenActive: false, activeNoiseOpacity: 0.05,
            defaultXAxis: 60, defaultZAxis: -45, defaultOffset: 40
        ),
        StickerTemplate(
            id: .sticker7, stickerImage: "sticker7",
            pitchOffsetConstant: 60, glareTravel: 90, glareCenterOpacity: 0.4,
            maskOffsetX: 0, maskOffsetY: 0,
            zeroPitchWhenActive: false, activeNoiseOpacity: 0.05,
            defaultXAxis: 60, defaultZAxis: -45, defaultOffset: 15
        ),
        StickerTemplate(
            id: .sticker8, stickerImage: "sticker8",
            pitchOffsetConstant: 60, glareTravel: 90, glareCenterOpacity: 0.4,
            maskOffsetX: 0, maskOffsetY: 0,
            zeroPitchWhenActive: false, activeNoiseOpacity: 0.05,
            defaultXAxis: 60, defaultZAxis: -45, defaultOffset: 15
        ),
        StickerTemplate(
            id: .sticker9, stickerImage: "sticker9",
            pitchOffsetConstant: 60, glareTravel: 90, glareCenterOpacity: 0.4,
            maskOffsetX: 0, maskOffsetY: 0,
            zeroPitchWhenActive: false, activeNoiseOpacity: 0.05,
            defaultXAxis: 60, defaultZAxis: -45, defaultOffset: 15
        ),
    ]
}
