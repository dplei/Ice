//
//  render-ice-bar.swift
//  Ice
//

// Run from the repository root. Only the app assets and fixed sample data are used.
import AppKit

guard isatty(STDOUT_FILENO) == 0 else {
    FileHandle.standardError.write(Data("Pipe the frames to FFmpeg as shown in script/README.md.\n".utf8))
    exit(1)
}

let width = 1200, height = 440, fps = 20
let appearance = NSAppearance(named: .aqua)!
let assets = "Ice/Assets.xcassets"
let logo = NSImage(contentsOfFile: "\(assets)/AppIcon.appiconset/icon_256x256.png")!
let cubes = ["Stroke", "Fill"].map {
    NSImage(contentsOfFile: "\(assets)/ControlItemImages/IceCube/IceCube\($0).imageset/IceCube\($0).png")!
}

func color(_ rgb: Int, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat(rgb >> 8 & 255) / 255,
            blue: CGFloat(rgb & 255) / 255, alpha: alpha)
}

func rounded(_ rect: CGRect, _ radius: CGFloat, _ fill: NSColor) {
    fill.setFill()
    NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
}

func text(_ string: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat,
          _ weight: NSFont.Weight, _ ink: NSColor = .white) {
    let attributes: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: ink,
    ]
    let bounds = string.size(withAttributes: attributes)
    string.draw(at: CGPoint(x: x - bounds.width / 2, y: y - bounds.height / 2), withAttributes: attributes)
}

func image(_ icon: NSImage, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat) {
    let scale = size / max(icon.size.width, icon.size.height)
    let w = icon.size.width * scale, h = icon.size.height * scale
    icon.draw(in: CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h),
              from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
}

func symbol(_ name: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat) {
    let icon = NSImage(systemSymbolName: name, accessibilityDescription: nil)!
    image(icon.withSymbolConfiguration(.init(pointSize: size, weight: .medium))!, x, y, size)
}

func wallpaper() {
    let canvas = CGRect(x: 0, y: 0, width: width, height: height)
    NSGradient(colors: [color(0x0b1440), color(0x234fb0), color(0x77e6ff)])!.draw(in: canvas, angle: 12)
    // Overlapping ice-blue ridges, with the high contrast edges away from the wordmark.
    func ridge(_ y: CGFloat, _ c1: CGPoint, _ c2: CGPoint, _ end: CGFloat, _ colors: [NSColor]) {
        let path = NSBezierPath()
        path.move(to: CGPoint(x: 0, y: y))
        path.curve(to: CGPoint(x: CGFloat(width), y: end), controlPoint1: c1, controlPoint2: c2)
        path.line(to: CGPoint(x: width, y: height))
        path.line(to: CGPoint(x: 0, y: height))
        path.close()
        NSGradient(colors: colors)!.draw(in: path, angle: 56)
    }
    ridge(64, .init(x: 580, y: 378), .init(x: 730, y: -145), -24,
          [color(0x142253, 0.25), color(0x293ebe, 0.78), color(0xb3b8ff)])
    ridge(360, .init(x: 532, y: 540), .init(x: 678, y: -40), 90,
          [color(0x182068), color(0x4074e8), color(0x90faff)])
    ridge(475, .init(x: 545, y: 281), .init(x: 700, y: 512), 12,
          [color(0x080f38), color(0x2247ae), color(0x52c7ff)])
    ridge(520, .init(x: 630, y: 292), .init(x: 805, y: 612), 178,
          [color(0x091545), color(0x10298b), color(0x437ef6)])
    image(logo, 210, 190, 152)
    text("Ice", 371, 186, 112, .semibold)
    text("Menu bar manager for macOS", 294, 299, 28, .medium, color(0xe2efff))
}

func shadow(_ blur: CGFloat, _ offset: CGFloat) {
    let shade = NSShadow()
    shade.shadowBlurRadius = blur
    shade.shadowOffset = CGSize(width: 0, height: -offset)
    shade.shadowColor = color(0x071546, 0.36)
    shade.set()
}

func menuBar(open: Bool) {
    NSGraphicsContext.saveGraphicsState()
    shadow(20, 7)
    rounded(CGRect(x: 604, y: 31, width: 531, height: 53), 26.5, color(0xf6faff, 0.91))
    NSGraphicsContext.restoreGraphicsState()
    if open {
        rounded(CGRect(x: 709, y: 36, width: 48, height: 43), 14, color(0x182d51, 0.14))
    }
    symbol("headphones", 642, 58, 25)
    symbol("play.circle.fill", 687, 58, 25)
    image(cubes[open ? 0 : 1], 733, 58, 26)
    symbol("moon.fill", 780, 58, 23)
    symbol("battery.75percent", 833, 58, 36)
    symbol("wifi", 888, 58, 29)
    symbol("magnifyingglass", 936, 58, 24)
    symbol("switch.2", 981, 58, 27)
    text("9:41 AM", 1065, 58, 23, .medium, .black)
}

func panel(count: Int, hover: Bool) {
    let body = NSBezierPath(roundedRect: CGRect(x: 0, y: 0, width: 340, height: 216), xRadius: 21, yRadius: 21)
    let arrow = NSBezierPath()
    arrow.move(to: .init(x: 79, y: 1))
    arrow.line(to: .init(x: 90, y: -10))
    arrow.line(to: .init(x: 101, y: 1))
    arrow.close()
    NSGraphicsContext.saveGraphicsState()
    shadow(28, 13)
    color(0xf2f6ff).setFill()
    body.fill()
    NSGraphicsContext.restoreGraphicsState()
    color(0xf2f6ff).setFill()
    arrow.fill()
    text("Ice Bar", 42, 23, 16, .semibold, .black)
    symbol("arrow.clockwise", 292, 23, 15)
    symbol("gearshape", 316, 23, 17)
    text("Hidden", 40, 55, 13, .semibold, .black)
    text("Always-Hidden", 64, 136, 13, .semibold, .black)
    for (row, icons) in [
        ["cloud.fill", "paperplane.fill", "waveform", "envelope.fill", "timer", "leaf.fill", "bolt.circle"],
        ["externaldrive.fill", "shield.lefthalf.filled", "keyboard", "scissors"],
    ].enumerated() {
        let y = CGFloat(96 + row * 81)
        rounded(CGRect(x: 16, y: y - 24, width: 308, height: 48), 12, color(0x1d3051, 0.06))
        for (column, name) in icons.enumerated() {
            let x = CGFloat(44 + column * 40)
            if row == 0 && column == 3 && hover {
                rounded(CGRect(x: x - 18, y: y - 14, width: 36, height: 28), 6, color(0, 0.12))
            }
            symbol(name, x, y, 21)
        }
    }
    rounded(CGRect(x: 93, y: 82, width: 8, height: 8), 4, color(0xff343a))
    rounded(CGRect(x: 169, y: 82, width: 13, height: 13), 6.5, color(0xff343a))
    text(String(count), 175.5, 88, 9, .bold)
}

func draw(at t: CGFloat) {
    func ease(_ start: CGFloat, _ duration: CGFloat) -> CGFloat {
        let x = min(1, max(0, (t - start) / duration))
        return x * x * (3 - 2 * x)
    }
    wallpaper()
    let open = 1 - ease(3.5, 0.25) + ease(4.65, 0.25)
    menuBar(open: open > 0.5)
    if open > 0 {
        NSGraphicsContext.saveGraphicsState()
        let ctx = NSGraphicsContext.current!.cgContext
        ctx.translateBy(x: 733, y: 102)
        ctx.scaleBy(x: 1.35 * open, y: 1.35 * open)
        ctx.translateBy(x: -90, y: 0)
        panel(count: t >= 1 && t < 4 ? 4 : 3, hover: t >= 2 && t < 2.75)
        NSGraphicsContext.restoreGraphicsState()
    }
    let overMail = ease(1.4, 0.65) - ease(2.65, 0.65)
    let overCube = ease(2.65, 0.65) - ease(4.95, 0.85)
    let x = 1080 - 244 * overMail - 344 * overCube
    let y = 346 - 105 * overMail - 284 * overCube
    for click in [3.5, 4.65] {
        let p = ease(click, 0.35)
        let radius = 8 + 23 * p
        let ring = NSBezierPath(ovalIn: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius))
        ring.lineWidth = 3
        color(0x216cff, p == 0 ? 0 : 1 - p).setStroke()
        ring.stroke()
    }
    NSGraphicsContext.saveGraphicsState()
    shadow(3, 2)
    let pointer = NSBezierPath()
    pointer.move(to: .init(x: x, y: y))
    for (dx, dy) in [(0, 27), (7, 20), (13, 32), (19, 29), (13, 18), (23, 18)] {
        pointer.line(to: .init(x: x + CGFloat(dx), y: y + CGFloat(dy)))
    }
    pointer.close()
    pointer.lineJoinStyle = .round
    pointer.lineWidth = 3.5
    NSColor.white.setStroke()
    pointer.stroke()
    NSColor.black.setFill()
    pointer.fill()
    NSGraphicsContext.restoreGraphicsState()
}

// Stream RGBA frames directly to FFmpeg. No windows, screen capture or temporary frames.
for frame in 0..<(6 * fps) {
    autoreleasepool {
        let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height,
                                      bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                      colorSpaceName: .deviceRGB, bytesPerRow: width * 4, bitsPerPixel: 32)!
        let context = NSGraphicsContext(bitmapImageRep: bitmap)!
        context.cgContext.translateBy(x: 0, y: CGFloat(height))
        context.cgContext.scaleBy(x: 1, y: -1)
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context.cgContext, flipped: true)
        appearance.performAsCurrentDrawingAppearance {
            draw(at: CGFloat(frame) / CGFloat(fps))
        }
        NSGraphicsContext.current = nil
        FileHandle.standardOutput.write(Data(bytes: bitmap.bitmapData!, count: width * height * 4))
    }
}
