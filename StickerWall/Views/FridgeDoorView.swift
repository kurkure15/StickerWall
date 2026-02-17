import SwiftUI

struct FridgeDoorView: View {
    @Environment(FridgeViewModel.self) var viewModel

    var body: some View {
        Image("fridge")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
            .rotation3DEffect(
                .degrees(viewModel.isDoorOpen ? -90 : 0),
                axis: (x: 0, y: 1, z: 0),
                anchor: .leading,
                perspective: 0.3
            )
            .onTapGesture {
                viewModel.toggleDoor()
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    SoundManager.shared.play("fridgeOpen")
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                        viewModel.isDoorOpen = true
                    }
                }
            }
    }
}
