// Run from the repository root with swift script/tests/ice-bar-badges.swift.
// Give the production reader a synthetic Dock without requiring Accessibility.
import Foundation

let source = try String(contentsOfFile: "Ice/UI/IceBar/DockBadge.swift", encoding: .utf8)
let tests = #"""
final class AXUIElement: NSObject {
    var attributes: [String: Any]
    init(_ attributes: [String: Any]) { self.attributes = attributes }
}
struct NSRunningApplication {
    let processIdentifier = "dock"
    static func runningApplications(withBundleIdentifier id: String) -> [Self] {
        id == "com.apple.dock" ? [Self()] : []
    }
}
var trusted = true
let list = AXUIElement(["AXRole": "AXList"])
let dock = AXUIElement(["AXChildren": [AXUIElement([:]), list]])
func AXIsProcessTrusted() -> Bool { trusted }
func AXUIElementCreateApplication(_ pid: String) -> AXUIElement { dock }
func AXUIElementSetMessagingTimeout(_ element: AXUIElement, _ timeout: Float) {}
func AXUIElementCopyAttributeValue(_ element: AXUIElement, _ key: CFString, _ result: inout CFTypeRef?) -> AXError {
    guard let value = element.attributes[key as String] else { return .noValue }
    result = value as AnyObject
    return .success
}
func tile(_ name: String, _ label: String) -> AXUIElement {
    AXUIElement(["AXSubrole": "AXApplicationDockItem", "AXStatusLabel": label,
                 "AXURL": URL(fileURLWithPath: "/System/Library/CoreServices/\(name).app")])
}
let finder = tile("Finder", " 7 ")
let other = tile("Dock", "•")
let folder = tile("Finder", "42")
folder.attributes["AXSubrole"] = "AXFolderDockItem"
list.attributes["AXChildren"] = [finder, other, folder, AXUIElement(["AXStatusLabel": "4"])]
let reader = DockBadgeReader()
func check(_ message: String, _ expected: [String: DockBadge]) async {
    let badges = await reader.read()
    guard badges == expected else { print("FAIL: \(message), got \(badges)"); exit(1) }
    print("PASS: \(message)")
}
await check("match app tiles by bundle ID, ignore non-apps", ["com.apple.finder": .count("7"), "com.apple.dock": .dot])
other.attributes.removeValue(forKey: "AXStatusLabel")
for (raw, expected) in [("99", "99"), ("100", "99+"), ("99+", "99+"), ("1,234", "99+")] {
    finder.attributes["AXStatusLabel"] = raw
    await check(raw, ["com.apple.finder": .count(expected)])
}
for raw in ["0", "", "  "] {
    finder.attributes["AXStatusLabel"] = raw
    await check("clear zero or blank badges", [:])
}
finder.attributes["AXStatusLabel"] = "1"
trusted = false
await check("permission revoked", [:])
trusted = true
list.attributes["AXChildren"] = [other]
await check("app removed from Dock", [:])
"""#
let runner = Process()
runner.executableURL = URL(fileURLWithPath: "/usr/bin/swift")
runner.arguments = ["-"]
let pipe = Pipe()
runner.standardInput = pipe
try runner.run()
pipe.fileHandleForWriting.write(Data((source + "\n" + tests).utf8))
try pipe.fileHandleForWriting.close()
runner.waitUntilExit()
exit(runner.terminationStatus)
