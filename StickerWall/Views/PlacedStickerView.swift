import SwiftUI

struct PlacedStickerView: View {
    var sticker: PlacedSticker
    @Environment(FridgeViewModel.self) var viewModel

    @State var dragTrigger = false
    @State var glareTrigger = false
    @State var offset: CGSize = .zero
    @State var initialLocation: CGPoint = .zero
    @State var previousOffset: CGSize = .zero
    @State var currentMagnification: CGFloat = 1
    @GestureState var pinchMagnification: CGFloat = 1
    @State var currentRotation = Angle.zero
    @GestureState var twistAngle = Angle.zero
    @State var previousRotation: Angle = .degrees(0)

    @ObservedObject var motionManager = MotionManager.shared

    // Convenience
    var template: StickerTemplate { sticker.template }
    var isActive: Bool { viewModel.activeStickerID == sticker.id }

    // Uniform constants (same across all stickers)
    let outlineW: CGFloat = 120
    let outlineH: CGFloat = 120
    let stickerW: CGFloat = 110
    let stickerH: CGFloat = 110
    let holoW: CGFloat = 130
    let holoH: CGFloat = 130
    let noiseW: CGFloat = 130
    let noiseH: CGFloat = 130
    let glareW: CGFloat = 120
    let glareH: CGFloat = 120
    let sparkleOpacityBase: Double = 0.15

    var body: some View {
        // GESTURES
        let magnificationGesture = MagnificationGesture()
            .updating($pinchMagnification) { value, state, _ in state = value }
            .onChanged { _ in
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8, blendDuration: 0)) {
                    dragTrigger = true
                    viewModel.zIndexMap[sticker.id] = viewModel.nextZIndex
                    viewModel.nextZIndex += 1
                }
                withAnimation(.spring(response: 0.9, dampingFraction: 0.9, blendDuration: 0)) {
                    glareTrigger = true
                }
            }
            .onEnded { value in
                currentMagnification = min(max(currentMagnification * value, 0.5), 3.0)
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8, blendDuration: 0)) {
                    dragTrigger = false
                }
                withAnimation(.spring(response: 0.9, dampingFraction: 0.9, blendDuration: 0).delay(0.1)) {
                    glareTrigger = false
                }
            }

        let dragGesture = DragGesture(minimumDistance: 10)
            .onChanged { value in
                if initialLocation == .zero { initialLocation = value.startLocation }
                let xOffset = value.translation.width
                let yOffset = value.translation.height
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6, blendDuration: 0)) {
                    offset.width = previousOffset.width + xOffset
                    offset.height = previousOffset.height + yOffset
                }
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8, blendDuration: 0)) {
                    dragTrigger = true
                    viewModel.zIndexMap[sticker.id] = viewModel.nextZIndex
                    viewModel.nextZIndex += 1
                }
                withAnimation(.spring(response: 0.9, dampingFraction: 0.9, blendDuration: 0)) {
                    glareTrigger = true
                }
            }
            .onEnded { _ in
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6, blendDuration: 0)) {
                    previousOffset = offset
                }
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8, blendDuration: 0)) {
                    dragTrigger = false
                }
                withAnimation(.spring(response: 0.9, dampingFraction: 0.9, blendDuration: 0).delay(0.1)) {
                    glareTrigger.toggle()
                }
            }

        let rotationGesture = RotationGesture()
            .updating($twistAngle) { value, state, _ in state = value }
            .onChanged { _ in
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8, blendDuration: 0)) {
                    dragTrigger = true
                    viewModel.zIndexMap[sticker.id] = viewModel.nextZIndex
                    viewModel.nextZIndex += 1
                }
                withAnimation(.spring(response: 0.9, dampingFraction: 0.9, blendDuration: 0)) {
                    glareTrigger = true
                }
            }
            .onEnded { value in
                currentRotation += value
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8, blendDuration: 0)) {
                    dragTrigger = false
                }
                withAnimation(.spring(response: 0.9, dampingFraction: 0.9, blendDuration: 0).delay(0.1)) {
                    glareTrigger = false
                }
            }

        let doubleTap3D = TapGesture(count: 2)
            .onEnded { _ in
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8, blendDuration: 0)) {
                    if isActive {
                        viewModel.activeStickerID = nil
                    } else {
                        viewModel.activeStickerID = sticker.id
                    }
                }
            }

        let combinedGestures = magnificationGesture
            .simultaneously(with: dragGesture)
            .simultaneously(with: rotationGesture)
            .simultaneously(with: doubleTap3D)

        // === 7-LAYER ZSTACK ===
        ZStack {
            // LAYER 1: Shadow outline
            Image(template.stickerImage)
                .resizable()
                .scaledToFill()
                .frame(width: outlineW, height: outlineH, alignment: .center)
                .offset(x: template.maskOffsetX, y: template.maskOffsetY)
                .foregroundColor(isActive ? .white.opacity(0.4) : .white)
                .aspectRatio(contentMode: .fill)
                .rotation3DEffect(isActive ? .degrees(sticker.zAxisSliderValue) : .zero, axis: (x: 0, y: 0, z: 1))
                .rotation3DEffect(isActive ? .degrees(sticker.xAxisSliderValue) : .zero, axis: (x: 1, y: 0, z: 0))
                .shadow(color: Color.black.opacity(dragTrigger ? 0.35 : 0.25), radius: dragTrigger ? 25 : 4, x: 0, y: dragTrigger ? 55 : 2)

            // LAYER 2: Sticker artwork
            Image(template.stickerImage)
                .resizable()
                .scaledToFill()
                .frame(width: stickerW, height: stickerH)
                .aspectRatio(contentMode: .fill)
                .shadow(color: Color.black.opacity(0.4), radius: 1, x: 0, y: 0)
                .rotation3DEffect(isActive ? .degrees(sticker.zAxisSliderValue) : .zero, axis: (x: 0, y: 0, z: 1))
                .rotation3DEffect(isActive ? .degrees(sticker.xAxisSliderValue) : .zero, axis: (x: 1, y: 0, z: 0))
                .offset(x: 0, y: isActive ? -1 * sticker.offsetSliderValue : 0)

            // LAYER 3: Dark outline overlay
            Image(template.stickerImage)
                .resizable()
                .scaledToFill()
                .frame(width: outlineW, height: outlineH, alignment: .center)
                .offset(x: template.maskOffsetX, y: template.maskOffsetY)
                .foregroundColor(.black.opacity(0.15))
                .aspectRatio(contentMode: .fill)
                .rotation3DEffect(isActive ? .degrees(sticker.zAxisSliderValue) : .zero, axis: (x: 0, y: 0, z: 1))
                .rotation3DEffect(isActive ? .degrees(sticker.xAxisSliderValue) : .zero, axis: (x: 1, y: 0, z: 0))
                .offset(x: 0, y: isActive ? -2 * sticker.offsetSliderValue : 0)

            // LAYER 4: Holographic gradient + sparkle
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            Gradient.Stop(color: Color(hex: "#FE7F7F").opacity(0.9), location: 0),
                            Gradient.Stop(color: Color(hex: "#FE91E4").opacity(0.9), location: 0.1),
                            Gradient.Stop(color: Color(hex: "#FFE6AA").opacity(0.95), location: 0.25),
                            Gradient.Stop(color: Color(hex: "#FFFFF2").opacity(1), location: 0.5),
                            Gradient.Stop(color: Color(hex: "#A5D2FF").opacity(0.95), location: 0.75),
                            Gradient.Stop(color: Color(hex: "#7E70FF").opacity(0.9), location: 0.9),
                            Gradient.Stop(color: Color(hex: "#C033FF").opacity(0.9), location: 1)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .opacity(sticker.hasSettled ? 1 : 0)
                .blur(radius: 20.0)
                .frame(width: holoW, height: holoH)
                .offset(x: 0, y: CGFloat(MotionManager.shared.relativePitch * 400) + (isActive && template.zeroPitchWhenActive ? 0 : template.pitchOffsetConstant))
                .rotationEffect(.degrees(MotionManager.shared.relativeRoll * 60))
                .overlay {
                    WhiteNoiseView()
                        .opacity(sparkleOpacityBase - abs(MotionManager.shared.relativePitch * 1))
                        .blendMode(.plusLighter)
                }
                .mask {
                    Image(template.stickerImage)
                        .resizable()
                        .scaledToFill()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: outlineW, height: outlineH, alignment: .center)
                        .offset(x: template.maskOffsetX, y: template.maskOffsetY)
                }
                .rotation3DEffect(isActive ? .degrees(sticker.zAxisSliderValue) : .zero, axis: (x: 0, y: 0, z: 1))
                .rotation3DEffect(isActive ? .degrees(sticker.xAxisSliderValue) : .zero, axis: (x: 1, y: 0, z: 0))
                .offset(x: 0, y: isActive ? -3 * sticker.offsetSliderValue : 0)

            // LAYER 5: Sticker artwork again (ghost, 25% opacity)
            Image(template.stickerImage)
                .resizable()
                .scaledToFill()
                .frame(width: stickerW, height: stickerH)
                .aspectRatio(contentMode: .fill)
                .opacity(0.25)
                .rotation3DEffect(isActive ? .degrees(sticker.zAxisSliderValue) : .zero, axis: (x: 0, y: 0, z: 1))
                .rotation3DEffect(isActive ? .degrees(sticker.xAxisSliderValue) : .zero, axis: (x: 1, y: 0, z: 0))
                .offset(x: 0, y: isActive ? -4 * sticker.offsetSliderValue : 0)

            // LAYER 6: Film grain noise
            NoiseView()
                .frame(width: noiseW, height: noiseH, alignment: .center)
                .offset(x: 10, y: -2)
                .opacity(isActive ? template.activeNoiseOpacity : 0.05)
                .aspectRatio(contentMode: .fill)
                .mask {
                    Image(template.stickerImage)
                        .resizable()
                        .scaledToFill()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: outlineW, height: outlineH, alignment: .center)
                        .offset(x: template.maskOffsetX, y: template.maskOffsetY)
                }
                .rotation3DEffect(isActive ? .degrees(sticker.zAxisSliderValue) : .zero, axis: (x: 0, y: 0, z: 1))
                .rotation3DEffect(isActive ? .degrees(sticker.xAxisSliderValue) : .zero, axis: (x: 1, y: 0, z: 0))
                .offset(x: 0, y: isActive ? -5 * sticker.offsetSliderValue : 0)

            // LAYER 7: Glare strip
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            Gradient.Stop(color: Color(hex: "#000000").opacity(0.0), location: 0),
                            Gradient.Stop(color: Color(hex: "#000000").opacity(0.0), location: 0.2),
                            Gradient.Stop(color: Color(hex: "#000000").opacity(0.1), location: 0.3),
                            Gradient.Stop(color: Color(hex: "#000000").opacity(template.glareCenterOpacity), location: 0.5),
                            Gradient.Stop(color: Color(hex: "#000000").opacity(0.1), location: 0.7),
                            Gradient.Stop(color: Color(hex: "#000000").opacity(0.0), location: 0.8),
                            Gradient.Stop(color: Color(hex: "#000000").opacity(0.0), location: 1)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: glareW, height: glareH)
                .blur(radius: 10.0)
                .offset(x: 0, y: glareTrigger ? template.glareTravel : -template.glareTravel)
                .opacity(isActive ? 0 : 1)
                .mask {
                    Image(template.stickerImage)
                        .resizable()
                        .scaledToFill()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: outlineW, height: outlineH, alignment: .center)
                        .offset(x: template.maskOffsetX, y: template.maskOffsetY)
                }
                .allowsHitTesting(false)
        }
        .frame(width: outlineW, height: outlineH)
        .contentShape(Rectangle())
        .scaleEffect(min(max(currentMagnification * pinchMagnification, 0.4), 3.5) * (dragTrigger ? 1.2 : 1.0))
        .animation(.spring(), value: MotionManager.shared.relativePitch)
        .rotationEffect(currentRotation + twistAngle + sticker.initialRotation, anchor: .center)
        .offset(y: sticker.settleSlideOffset)
        .rotationEffect(sticker.settleWobble)
        .offset(offset)
        .gesture(combinedGestures)
        .sensoryFeedback(.impact, trigger: dragTrigger)
        .onChange(of: viewModel.resetStickerOffset) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7, blendDuration: 0)) {
                if viewModel.resetStickerOffset {
                    offset = .zero
                    initialLocation = .zero
                    previousOffset = .zero
                    currentMagnification = 1
                    currentRotation = Angle.zero
                }
            }
        }
        .onChange(of: viewModel.activeStickerID) {
            withAnimation(.spring(response: 0.36, dampingFraction: 0.86, blendDuration: 0)) {
                if isActive {
                    previousRotation = currentRotation + twistAngle
                    currentRotation = .zero
                } else {
                    currentRotation = previousRotation
                }
            }
        }
    }
}
