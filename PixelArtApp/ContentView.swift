import SwiftUI

struct ContentView: View {
    var body: some View {
        GeometryReader { geo in
            let side = floor(min(geo.size.width, geo.size.height))
            ZStack {
                Color(white: 0.18).ignoresSafeArea()
                CanvasRepresentable(canvasWidth: 32, canvasHeight: 32)
                    .frame(width: side, height: side)
                    .background(Color.white)
                    .border(Color.black.opacity(0.35), width: 1)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}
