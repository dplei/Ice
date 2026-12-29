//
//  IceBarIcon.swift
//  Ice
//

import Cocoa
import ScreenCaptureKit

/// Images are scoped to one Ice session. Never persist the user's menu bar.
enum IceBarIcon {
    /// Resource names from the installed apps. Do not load their executable code.
    static func bundled(for app: NSRunningApplication) -> NSImage? {
        let name: String
        switch app.bundleIdentifier {
        case "com.openai.sky.app": name = "DotOutline"
        case "com.openai.codex": name = "chatgptTemplate"
        default: return nil
        }
        return app.bundleURL.flatMap(Bundle.init(url:))?.image(forResource: name)
    }

    /// Only sample the strip while Ice has already revealed the sections for learning.
    static func capture(
        items: [MenuBarItemAXDiscovery.AXMenuBarItem],
        entries: [IceBarItemMemory.Entry],
        display: CGDirectDisplayID
    ) async -> [String: NSImage] {
        guard #available(macOS 15.2, *), !Task.isCancelled, ScreenCapture.cachedCheckPermissions() else {
            return [:]
        }
        let windows = WindowInfo.getAllWindows(excludeDesktopWindows: true)
        guard
            let bar = WindowInfo.getMenuBarWindow(from: windows, for: display)?.frame,
            bar.height > 0, bar.height < 100
        else {
            return [:]
        }
        let keys = Set(entries.map(\.key))
        let targets = IceBarItemMemory.keyedItems(items).filter { key, item in
            guard keys.contains(key), let frame = item.axFrame else {
                return false
            }
            return frame.width > 0 && frame.width <= 160 && bar.contains(frame)
        }
        guard !targets.isEmpty else {
            return [:]
        }

        // MenuBarAgent can be marked offscreen even when it is drawing visible items.
        // Prefer its transparent layer. On other systems read just the relevant strip.
        var icons = [String: NSImage]()
        func collect(_ image: CGImage, bounds: CGRect) {
            for (key, item) in targets where icons[key] == nil {
                guard !Task.isCancelled else {
                    return
                }
                AXUIElementSetMessagingTimeout(item.element, 0.15)
                guard
                    let frame = item.axFrame,
                    MenuBarItemAXDiscovery.frame(of: item.element) == frame,
                    let icon = crop(image, bounds: bounds, frame: frame)
                else {
                    continue
                }
                icons[key] = icon
            }
        }
        if let host = windows.first(where: {
            $0.frame == bar && $0.owningApplication?.bundleIdentifier == "com.apple.MenuBarAgent"
        }), let image = ScreenCapture.captureWindow(host.windowID, option: [.boundsIgnoreFraming, .bestResolution]) {
            collect(image, bounds: bar)
        }
        if !Task.isCancelled, icons.count < targets.count {
            let strip = targets.compactMap { $0.item.axFrame }.reduce(CGRect.null) { $0.union($1) }.integral.intersection(bar)
            if let image = try? await SCScreenshotManager.captureImage(in: strip) {
                collect(image, bounds: strip)
            }
        }
        return icons
    }

    /// AX frames are in global points. Use the captured image's own display scale.
    static func crop(_ image: CGImage, bounds: CGRect, frame: CGRect) -> NSImage? {
        guard !bounds.isEmpty, !frame.isEmpty, bounds.contains(frame) else {
            return nil
        }
        let scale = CGFloat(image.width) / bounds.width
        guard abs(CGFloat(image.height) - bounds.height * scale) <= 1 else {
            return nil
        }
        let rect = frame.offsetBy(dx: -bounds.minX, dy: -bounds.minY)
            .applying(CGAffineTransform(scaleX: scale, y: scale)).integral
        guard let tile = image.cropping(to: rect), tile.width >= 6, tile.height >= 6 else {
            return nil
        }
        return glyph(from: tile, scale: scale)
    }

    /// Copy the crop into its own buffer so cached images cannot retain the full strip.
    /// A composited strip has no alpha. Estimate its backdrop from the top and bottom
    /// margins and recover the foreground by contrast.
    private static func glyph(from tile: CGImage, scale: CGFloat) -> NSImage? {
        let w = tile.width
        let h = tile.height
        guard
            let context = CGContext(
                data: nil,
                width: w,
                height: h,
                bitsPerComponent: 8,
                bytesPerRow: w * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ),
            let pixels = context.data?.assumingMemoryBound(to: UInt8.self)
        else {
            return nil
        }
        context.draw(tile, in: CGRect(x: 0, y: 0, width: w, height: h))
        var columns = [Int](repeating: 0, count: w)
        var rows = [Int](repeating: 0, count: h)
        var colored = 0
        var solid = 0
        var redCorner = 0
        // Ignore the screen edge and the menu bar's bottom separator.
        let margin = min(Int(ceil(scale)), h / 4)
        let top = (margin * w + w / 2) * 4
        let bottom = ((h - 1 - margin) * w + w / 2) * 4
        let opaque = pixels[top + 3] > 240 && pixels[bottom + 3] > 240
        let background = (0..<3).map { (Int(pixels[top + $0]) + Int(pixels[bottom + $0])) / 2 }
        for x in 0..<w {
            for y in 0..<h {
                let i = (y * w + x) * 4
                let r = Int(pixels[i])
                let g = Int(pixels[i + 1])
                let b = Int(pixels[i + 2])
                if opaque {
                    let contrast = max(abs(r - background[0]), abs(g - background[1]), abs(b - background[2]))
                    let alpha = min(255, max(0, (contrast - 48) * 2))
                    pixels[i] = UInt8(r * alpha / 255)
                    pixels[i + 1] = UInt8(g * alpha / 255)
                    pixels[i + 2] = UInt8(b * alpha / 255)
                    pixels[i + 3] = UInt8(alpha)
                }
                guard y >= margin, y < h - margin, pixels[i + 3] > 100 else {
                    continue
                }
                columns[x] += 1
                rows[y] += 1
                solid += 1
                if max(r, g, b) - min(r, g, b) > 55 {
                    colored += 1
                }
                if x > w / 2, y < h / 2, r > 160, r - max(g, b) > 85 {
                    redCorner += 1
                }
            }
        }
        // Ignore isolated background specks. Reject empty, clipped or already-badged crops.
        guard
            solid >= 6, solid < w * h * 3 / 4, redCorner < 4 * Int(ceil(scale * scale)),
            let left = columns.firstIndex(where: { $0 >= 2 }), left > 0,
            let right = columns.lastIndex(where: { $0 >= 2 }), right < w - 1,
            let first = rows.firstIndex(where: { $0 >= 2 }),
            let last = rows.lastIndex(where: { $0 >= 2 })
        else {
            return nil
        }
        let rect = CGRect(x: left - 1, y: first - 1, width: right - left + 3, height: last - first + 3)
        guard let image = context.makeImage()?.cropping(to: rect) else {
            return nil
        }
        let size = CGSize(width: CGFloat(image.width) / scale, height: CGFloat(image.height) / scale)
        let icon = NSImage(cgImage: image, size: size)
        icon.isTemplate = colored * 5 < solid
        return icon
    }
}
