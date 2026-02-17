import SwiftUI
import CoreMotion

struct ContentView: View {
    @State var viewModel = FridgeViewModel()

    var body: some View {
        GeometryReader { geo in
            let backgroundTap = TapGesture(count: 1)
                .onEnded { _ in
                    viewModel.resetAll()
                }
            let backgroundDoubleTap = TapGesture(count: 2)
                .onEnded { _ in
                    viewModel.clearActiveSticker()
                }
            let combinedBgGestures = backgroundDoubleTap
                .simultaneously(with: backgroundTap)

            ZStack {
                Color.white.ignoresSafeArea()

                Image("fridge")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .gesture(combinedBgGestures)

                // Drag ghost (follows finger during tray drag)
                if viewModel.dragPeeled, let template = viewModel.dragTemplate {
                    DragGhostView(stickerImage: template.stickerImage, position: viewModel.dragPosition)
                        .zIndex(100)
                }

                // Placed stickers
                ForEach(viewModel.placedStickers) { sticker in
                    PlacedStickerView(sticker: sticker)
                        .position(sticker.dropPosition)
                        .zIndex(Double(viewModel.zIndexMap[sticker.id] ?? 0))
                }

                // Slider overlay (3D inspection)
                SliderOverlayView()
                    .zIndex(20)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .padding(.bottom, 160)
                    .padding(.horizontal, 16)
                    .opacity(viewModel.activeStickerID != nil ? 1 : 0)

                VStack {
                    Spacer()
                    StickerTrayView { template, dropPosition in
                        let sticker = viewModel.placeSticker(template: template, at: dropPosition)
                        SoundManager.shared.play("magnetSnap")
                        runSettleAnimation(for: sticker)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 64)
                .zIndex(10)
            }
            .coordinateSpace(name: "fridge")
        }
        .environment(viewModel)
    }

    func runSettleAnimation(for sticker: PlacedSticker) {
        // Phase 1: slide down 5pts
        withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
            sticker.settleSlideOffset = 5
        }
        // Phase 2: wobble +3°
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
            withAnimation(.spring(response: 0.15, dampingFraction: 0.3)) {
                sticker.settleWobble = .degrees(3)
            }
        }
        // Phase 3: slide back
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                sticker.settleSlideOffset = 0
            }
        }
        // Phase 4: wobble -3°
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.spring(response: 0.15, dampingFraction: 0.3)) {
                sticker.settleWobble = .degrees(-3)
            }
        }
        // Phase 5: settle to zero, activate holo
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.40) {
            withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                sticker.settleWobble = .zero
                sticker.hasSettled = true
            }
        }
    }
}

// MARK: - MotionManager

class MotionManager: ObservableObject {
    static let shared = MotionManager()

    @Published var pitch: Double = 0.0
    @Published var roll: Double = 0.0
    @Published var yaw: Double = 0.0

    var motionManager = CMMotionManager()
    var initialPitch: Double = 0.0
    var initialRoll: Double = 0.0
    var relativePitch: Double = 0.0
    var relativeRoll: Double = 0.0
    var pitchChangeSnapshot: Double = 0.0
    var rollChangeSnapshot: Double = 0.0
    var shouldUpdatePitch: Bool = true
    var shouldUpdateRoll: Bool = true
    var timer: Timer?

    private init() {
        startMotionUpdates()
        startTimer()
    }

    private func startMotionUpdates() {
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motionData, error in
            if let motionData = motionData {
                self?.pitch = motionData.attitude.pitch
                self?.roll = motionData.attitude.roll
                self?.yaw = motionData.attitude.yaw

                if self?.initialPitch == 0.0 {
                    self?.initialPitch = motionData.attitude.pitch
                }
                if self?.initialRoll == 0.0 {
                    self?.initialRoll = motionData.attitude.roll
                }
                if let initialPitch = self?.initialPitch, let initialRoll = self?.initialRoll {
                    self?.relativePitch = (initialPitch - motionData.attitude.pitch) * -1 + 0.05
                    self?.relativeRoll = (initialRoll - motionData.attitude.roll) * -1
                }
            }
        }
    }

    private func startTimer() {
        var lastUpdate = Date()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
            guard let self = self else { return }
            let now = Date()
            let timeSinceLastUpdate = now.timeIntervalSince(lastUpdate)
            if timeSinceLastUpdate >= 2.0 {
                if self.shouldUpdatePitch {
                    if abs(self.pitchChangeSnapshot - self.relativePitch) < 0.02 {
                        self.initialPitch = self.pitch
                    }
                    self.pitchChangeSnapshot = self.relativePitch
                    self.shouldUpdatePitch = false
                }
                if self.shouldUpdateRoll {
                    if abs(self.rollChangeSnapshot - self.relativeRoll) < 0.02 {
                        self.initialRoll = self.roll
                    }
                    self.rollChangeSnapshot = self.relativeRoll
                    self.shouldUpdateRoll = false
                }
                self.shouldUpdatePitch = true
                self.shouldUpdateRoll = true
                lastUpdate = now
            }
        }
    }
}

// MARK: - StickerViewType

enum StickerViewType: Hashable {
    case sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9
}

// MARK: - WhiteNoiseView

struct WhiteNoiseView: View {
    var body: some View {
        Canvas { context, size in
            for _ in 0..<300 {
                let x = CGFloat.random(in: 0...size.width)
                let y = CGFloat.random(in: 0...size.height)
                let radius = CGFloat.random(in: 0.5...2.0)
                let opacity = Double.random(in: 0.3...1.0)
                context.fill(
                    Path(ellipseIn: CGRect(x: x, y: y, width: radius * 2, height: radius * 2)),
                    with: .color(.white.opacity(opacity))
                )
            }
        }
    }
}

// MARK: - NoiseView

struct NoiseView: View {
    var body: some View {
        Canvas { context, size in
            for _ in 0..<500 {
                let x = CGFloat.random(in: 0...size.width)
                let y = CGFloat.random(in: 0...size.height)
                let gray = Double.random(in: 0...1)
                context.fill(
                    Path(ellipseIn: CGRect(x: x, y: y, width: 1, height: 1)),
                    with: .color(Color(white: gray).opacity(0.3))
                )
            }
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let rgbValue = UInt32(hex, radix: 16)
        let r = Double((rgbValue! & 0xFF0000) >> 16) / 255
        let g = Double((rgbValue! & 0x00FF00) >> 8) / 255
        let b = Double(rgbValue! & 0x0000FF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

#Preview("Sticker Wall") {
    ContentView()
}
#Preview {
    // The view to preview.
}
