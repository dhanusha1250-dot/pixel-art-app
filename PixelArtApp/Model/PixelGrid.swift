import Foundation

struct PixelGrid {
    let width: Int
    let height: Int
    private(set) var pixels: [UInt32]

    init(width: Int, height: Int, fill: UInt32 = 0x00000000) {
        precondition(width > 0 && height > 0)
        self.width = width
        self.height = height
        self.pixels = Array(repeating: fill, count: width * height)
    }

    func contains(x: Int, y: Int) -> Bool {
        x >= 0 && x < width && y >= 0 && y < height
    }

    mutating func setPixel(x: Int, y: Int, color: UInt32) {
        guard contains(x: x, y: y) else { return }
        pixels[y * width + x] = color
    }

    func getPixel(x: Int, y: Int) -> UInt32 {
        guard contains(x: x, y: y) else { return 0 }
        return pixels[y * width + x]
    }
}
