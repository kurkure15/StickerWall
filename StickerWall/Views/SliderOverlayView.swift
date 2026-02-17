import SwiftUI

struct SliderOverlayView: View {
    @Environment(FridgeViewModel.self) var viewModel

    var body: some View {
        if let sticker = viewModel.activePlacedSticker {
            @Bindable var sticker = sticker
            VStack {
                HStack(spacing: 0) {
                    // X-axis slider card
                    sliderCard(
                        label: "X-axis",
                        value: sticker.xAxisSliderValue,
                        binding: $sticker.xAxisSliderValue,
                        range: 0...180
                    )

                    Spacer().frame(width: 8)

                    // Z-axis slider card
                    sliderCard(
                        label: "Z-axis",
                        value: sticker.zAxisSliderValue,
                        binding: $sticker.zAxisSliderValue,
                        range: -180...180
                    )
                }

                // Offset slider card (full width)
                sliderCard(
                    label: "Offset difference",
                    value: sticker.offsetSliderValue,
                    binding: $sticker.offsetSliderValue,
                    range: 0...100
                )
                .onChange(of: sticker.offsetSliderValue) {
                    let feedbackGenerator = UISelectionFeedbackGenerator()
                    feedbackGenerator.selectionChanged()
                }
            }
        }
    }

    @ViewBuilder
    func sliderCard(label: String, value: Double, binding: Binding<Double>, range: ClosedRange<Double>) -> some View {
        ZStack {
            Rectangle()
                .frame(height: 84)
                .foregroundColor(.black.opacity(0.5))
                .blendMode(.overlay)
                .background(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.black.opacity(0.10), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            VStack(spacing: 8) {
                HStack {
                    Text(label)
                        .font(.system(size: 15, weight: .medium))
                        .opacity(0.4)
                    Spacer()
                    Text("\(value, specifier: "%.0f")")
                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                        .opacity(0.4)
                }
                Slider(value: binding, in: range, step: 1)
            }
            .padding(.horizontal, 14)
        }
        .frame(height: 84)
    }
}
