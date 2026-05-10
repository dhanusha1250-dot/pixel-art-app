import Foundation

enum LineDrawing {
    static func bresenham(
        from a: (x: Int, y: Int),
        to b: (x: Int, y: Int),
        plot: (Int, Int) -> Void
    ) {
        var x0 = a.x
        var y0 = a.y
        let x1 = b.x
        let y1 = b.y
        let dx = abs(x1 - x0)
        let dy = -abs(y1 - y0)
        let sx = x0 < x1 ? 1 : -1
        let sy = y0 < y1 ? 1 : -1
        var err = dx + dy

        while true {
            plot(x0, y0)
            if x0 == x1 && y0 == y1 { break }
            let e2 = 2 * err
            if e2 >= dy {
                err += dy
                x0 += sx
            }
            if e2 <= dx {
                err += dx
                y0 += sy
            }
        }
    }
}
