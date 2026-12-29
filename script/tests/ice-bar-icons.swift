// Run from the repository root with swift script/tests/ice-bar-icons.swift.
// Test the production cropper without recording a screen or storing any images.
import Foundation

let source = try String(contentsOfFile: "Ice/UI/IceBar/IceBarIcon.swift", encoding: .utf8)
guard let start = source.range(of: "    static func crop(") else { fatalError("Missing cropper") }
let tests = #"""
func check(_ name: String, _ ok: Bool) {
    print(ok ? "PASS" : "FAIL", name)
    if !ok { exit(1) }
}

let bounds = CGRect(x: -800, y: 100, width: 80, height: 28)
let frame = CGRect(x: -760, y: 100, width: 40, height: 28)
for scale in [1, 2] {
    let ctx = CGContext(data: nil, width: 80 * scale, height: 28 * scale, bitsPerComponent: 8,
        bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.scaleBy(x: CGFloat(scale), y: CGFloat(scale))
    func paint(_ rect: CGRect, _ color: CGColor) {
        ctx.setFillColor(color)
        ctx.fill(rect)
    }
    func crop(_ item: CGRect = frame) -> NSImage? {
        IceBarIcon.crop(ctx.makeImage()!, bounds: bounds, frame: item)
    }
    let white = CGColor(gray: 1, alpha: 1)
    let glyph = CGRect(x: 52, y: 6, width: 16, height: 16)
    paint(CGRect(x: 6, y: 6, width: 18, height: 18), white)
    check("ignore neighboring item", crop() == nil)
    paint(glyph, white)
    let icon = crop()
    check("transparent host at \(scale)x", icon?.isTemplate == true && icon?.size.width == 16 + 2 / CGFloat(scale))
    check("reject off-display crop", crop(frame.offsetBy(dx: 1, dy: 0)) == nil)
    paint(CGRect(x: 0, y: 0, width: 80, height: 28), CGColor(red: 0.1, green: 0.1, blue: 0.3, alpha: 1))
    check("reject plain wallpaper", crop() == nil)
    paint(glyph, white)
    paint(CGRect(x: 72, y: 24, width: 1 / CGFloat(scale), height: 1 / CGFloat(scale)), white)
    check("ignore isolated speck on opaque strip", crop()?.size == icon?.size)
    paint(glyph, CGColor(red: 0, green: 0.9, blue: 0.3, alpha: 1))
    check("preserve color", crop()?.isTemplate == false)
    paint(CGRect(x: 64, y: 18, width: 6, height: 6), CGColor(red: 1, green: 0, blue: 0, alpha: 1))
    check("do not cache a red badge", crop() == nil)
    ctx.clear(CGRect(x: 0, y: 0, width: 80, height: 28))
    paint(CGRect(x: 36, y: 6, width: 16, height: 16), white)
    check("reject clipped glyph", crop() == nil)
}
"""#
let runner = Process()
runner.executableURL = URL(fileURLWithPath: "/usr/bin/swift")
runner.arguments = ["-"]
let pipe = Pipe()
runner.standardInput = pipe
try runner.run()
let program = "import Cocoa\nenum IceBarIcon {\n" + source[start.lowerBound...] + "\n" + tests
pipe.fileHandleForWriting.write(Data(program.utf8))
try pipe.fileHandleForWriting.close()
runner.waitUntilExit()
exit(runner.terminationStatus)
