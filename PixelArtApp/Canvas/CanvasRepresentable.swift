import SwiftUI

struct CanvasRepresentable: UIViewRepresentable {
    let canvasWidth: Int
    let canvasHeight: Int

    func makeUIView(context: Context) -> PixelCanvasView {
        PixelCanvasView(width: canvasWidth, height: canvasHeight)
    }

    func updateUIView(_ uiView: PixelCanvasView, context: Context) {}
}
