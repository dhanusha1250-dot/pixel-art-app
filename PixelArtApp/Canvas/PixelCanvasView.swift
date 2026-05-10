import UIKit

final class PixelCanvasView: UIView {
    private var grid: PixelGrid
    private var lastPixel: (x: Int, y: Int)?
    private let drawColor: UInt32 = 0x000000FF

    init(width: Int, height: Int) {
        self.grid = PixelGrid(width: width, height: height)
        super.init(frame: .zero)
        backgroundColor = .white
        contentMode = .redraw
        isMultipleTouchEnabled = false
        isOpaque = true
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not supported") }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        ctx.interpolationQuality = .none
        ctx.setShouldAntialias(false)

        let bytesPerPixel = 4
        let bytesPerRow = grid.width * bytesPerPixel
        var bytes = [UInt8](repeating: 0, count: grid.height * bytesPerRow)
        for i in 0..<grid.pixels.count {
            let px = grid.pixels[i]
            bytes[i * 4 + 0] = UInt8((px >> 24) & 0xFF)
            bytes[i * 4 + 1] = UInt8((px >> 16) & 0xFF)
            bytes[i * 4 + 2] = UInt8((px >>  8) & 0xFF)
            bytes[i * 4 + 3] = UInt8( px        & 0xFF)
        }

        guard let provider = CGDataProvider(data: Data(bytes) as CFData) else { return }
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        guard let cgImage = CGImage(
            width: grid.width,
            height: grid.height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: bitmapInfo,
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        ) else { return }

        UIImage(cgImage: cgImage).draw(in: bounds)
    }

    private func pixelCoord(for point: CGPoint) -> (x: Int, y: Int) {
        let scaleX = CGFloat(grid.width) / bounds.width
        let scaleY = CGFloat(grid.height) / bounds.height
        let x = Int(floor(point.x * scaleX))
        let y = Int(floor(point.y * scaleY))
        return (x, y)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        lastPixel = nil
        stroke(touch: touch, event: event)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        stroke(touch: touch, event: event)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        lastPixel = nil
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        lastPixel = nil
    }

    private func stroke(touch: UITouch, event: UIEvent?) {
        let samples = event?.coalescedTouches(for: touch) ?? [touch]
        for sample in samples {
            plot(at: pixelCoord(for: sample.location(in: self)))
        }
        setNeedsDisplay()
    }

    private func plot(at p: (x: Int, y: Int)) {
        if let last = lastPixel, last != p {
            LineDrawing.bresenham(from: last, to: p) { x, y in
                grid.setPixel(x: x, y: y, color: drawColor)
            }
        } else {
            grid.setPixel(x: p.x, y: p.y, color: drawColor)
        }
        lastPixel = p
    }
}
