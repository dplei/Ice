// Run from the repository root with swift script/tests/ax-row-filter.swift.
// Exercise the production row filter and click bridge without touching the desktop.
import Foundation

let bar = try String(contentsOfFile: "Ice/UI/IceBar/IceBar.swift", encoding: .utf8)
let concealer = try String(contentsOfFile: "Ice/MenuBar/Concealment/MenuBarConcealer.swift", encoding: .utf8)
func extract(_ source: String, _ start: String, _ end: String) -> String {
    guard let a = source.range(of: start), let b = source.range(of: end, range: a.upperBound..<source.endIndex) else {
        fatalError("Missing production block: \(start)")
    }
    return String(source[a.lowerBound..<b.lowerBound])
}
let filter = extract(bar, "        for entry in entries where", "            // Same icon selection")
let mouseHandling = extract(bar, "    override func acceptsFirstMouse", "\n}")
let memory = try String(contentsOfFile: "Ice/UI/IceBar/IceBarItemMemory.swift", encoding: .utf8)
let discovery = try String(contentsOfFile: "Ice/MenuBar/MenuBarItems/MenuBarItemAXDiscovery.swift", encoding: .utf8)
let memoryMethods = extract(memory, "    private static let defaultsKey", "    /// Whether a frame")
    .replacingOccurrences(of: "UserDefaults.standard", with: "Store.shared") +
    extract(memory, "    static func learn(", "    /// The live item matching")
let classification = extract(discovery, "    static func classify(", "    /// Returns true when the app")
let bridge = extract(concealer, "    private func bridge(", "\n    }\n") + "\n    }"
let policy = extract(concealer, "    private var itemsIgnoringPress", "    /// The system item whose panel")
// Compile the actual tap selection and activation with a dummy tap and both OS branches.
let tapSelection = extract(concealer, "    private var itemShowingPanel:", "    /// Never hold")
    .replacingOccurrences(of: "#available(macOS 27.3.1, *)", with: "native")
let tapDeclaration = extract(concealer, "    private lazy var ", "    private func observeClick(")
    .components(separatedBy: " = EventTap(")[0]
let activation = extract(concealer, "            live = (token, concealed, allowed)", "            Logger.concealer.info(\"Hiding")
    .components(separatedBy: "\n").dropFirst().joined(separator: "\n")
let fixture = #"""
import Cocoa
enum Section { case hidden, alwaysHidden }
struct Entry {
    let bundleID: String
    let sectionName: Section
    var key: String { bundleID }
}
struct Item { let axFrame: Bool }
enum IceBarItemMemory {
    static let entries = (1...9).map { Entry(bundleID: String($0), sectionName: $0 == 9 ? .alwaysHidden : .hidden) }
    static func isDrawnInMenuBar(_ frame: Bool) -> Bool { frame }
}
func rows(fromReveal: Bool, restored: Bool, showsAlwaysHidden: Bool = true, exited: Set<String> = []) -> Int {
    let entries = IceBarItemMemory.entries
    let running = Set(entries.map(\.bundleID)).subtracting(exited)
    let live = Dictionary(uniqueKeysWithValues: running.map { ($0, Item(axFrame: true)) })
    let concealed: Set<String> = restored ? running : []
    var count = 0
    // FILTER
            count += 1
        }
    return count
}

enum MenuBarItemAXDiscovery {
    struct AXMenuBarItem {
        let bundleID: String?
        let identifier: String?
        let title: String? = nil
        let axFrame: CGRect?
    }
    enum SectionKind { case visible, hidden, alwaysHidden }
    // CLASSIFY
}
enum MenuBarConcealer {
    static func menuBarDisplay(containing frame: CGRect) -> CGDirectDisplayID? {
        frame.minY == 0 ? 1 : 2
    }
}
final class Store {
    static let shared = Store()
    var data: Data?
    func data(forKey: String) -> Data? { data }
    func set(_ value: Data, forKey: String) { data = value }
}
enum Memory {
    struct Entry: Codable {
        let key: String
        let bundleID: String
        let identifier: String?
        let title: String?
        let section: Int
        let order: Double
    }
    // LEARN
}
func scan(_ positions: [String: Int], previous: Set<String> = [], y: Int = 0) -> (entries: [Memory.Entry], missing: Set<String>) {
    let items = positions.map { name, x in
        MenuBarItemAXDiscovery.AXMenuBarItem(bundleID: "app", identifier: name,
            axFrame: CGRect(x: x, y: y, width: 10, height: 22))
    }
    return Memory.learn(from: items, hiddenDividerX: 800, alwaysHiddenDividerX: 500, display: 1, previouslyMissing: previous)
}

final class EventTap {
    var enabled = false
    func enable() { enabled = true }
}
final class TapOwner {
    var native = false
    // TAP_SELECTION
    // TAP_DECLARATION = EventTap()
    func activated(native: Bool) -> Bool {
        self.native = native
        // ACTIVATE
        return (clickTap as EventTap?)?.enabled == true
    }
}

final class Bridge {
    // POLICY
    var itemShowingPanel: String?
    var lifts = 0
    static var panel: Int?
    static var acceptsPress = true
    static func openPanelWindow() -> Int? { panel }
    static func postEscape() { panel = nil }
    static func windowNumbers() -> Set<Int> { [] }
    static func press(_ element: AXUIElement) async { if acceptsPress { panel = 1 } }
    static func waitForPanel(after: Set<Int>) async -> Bool { panel != nil }
    func replayWhileRevealed(at location: CGPoint, identifier: String) async {
        lifts += 1
        Self.panel = 1
        itemShowingPanel = identifier
    }
    enum Logger { static let concealer = LoggerStub() }
    struct LoggerStub { func info(_ text: String) {} }
    // BRIDGE
    func click(_ name: String, previous: Int? = Bridge.panel) async {
        await bridge(clickAt: .zero, on: (AXUIElementCreateSystemWide(), "com.apple.menuextra." + name), previousPanel: previous)
    }
}
var failures = 0
func check(_ name: String, _ ok: Bool) {
    print(ok ? "PASS" : "FAIL", name)
    if !ok { failures += 1 }
}
// Record the AppKit calls without activating a real window.
struct NSEvent {}
enum NSApp {
    static var actions = [String]()
    static func preventWindowOrdering() { actions.append("prevent ordering") }
}
class HostingView {
    func acceptsFirstMouse(for event: NSEvent?) -> Bool { false }
    func shouldDelayWindowOrdering(for event: NSEvent) -> Bool { false }
    func mouseDown(with event: NSEvent) { NSApp.actions.append("deliver click") }
}
final class IceBarHost: HostingView {
    // MOUSE_HANDLING
}
let iceBar = IceBarHost()
let click = NSEvent()
check("Ice Bar defers window ordering on mouse down", iceBar.shouldDelayWindowOrdering(for: click))
if iceBar.acceptsFirstMouse(for: click) { iceBar.mouseDown(with: click) }
check("Ice Bar prevents ordering before forwarding the first click once", NSApp.actions == ["prevent ordering", "deliver click"])
check("fresh rows before rehide", rows(fromReveal: true, restored: false) == 9)
check("fresh rows after rehide", rows(fromReveal: true, restored: true) == 9)
check("disabled section and exited app", rows(fromReveal: true, restored: false, showsAlwaysHidden: false, exited: ["1"]) == 7)
check("stable visible items excluded", rows(fromReveal: false, restored: false) == 0)
check("stale frames of concealed items", rows(fromReveal: false, restored: true) == 9)
Memory.entries = scan(["left": 400, "middle": 600, "right": 900]).entries
check("classify and order sections", Memory.entries.map(\.section) == [2, 1])
check("unreadable host retained", scan([:]).entries.count == 2)
check("other display cannot overwrite memory", scan(["middle": 900], y: 500).entries.count == 2)
check("item moved to visible", scan(["left": 400, "middle": 900]).entries.count == 1)
let partial = scan(["left": 400])
check("first partial scan keeps record", partial.entries.count == 2)
check("repeat confirms disappearance", scan(["left": 400], previous: partial.missing).entries.count == 1)
check("recovered item survives", scan(["left": 400, "middle": 600], previous: partial.missing).entries.count == 2)
check("uncommitted scan leaves memory unchanged", Memory.entries.count == 2)
let host = "com.apple.MenuBarAgent"
let overlay = "live-activity-pill-com.apple.accessibility.AXVisualSupportAgent"
let av = "av-module-pill-1F28549C-0526-4AB0-98FA-BEBD2DE9160C"
let controls = ["com.apple.menuextra.battery", "live-activity-pill-example"]
let extras = ([overlay, av] + controls).map {
    MenuBarItemAXDiscovery.AXMenuBarItem(bundleID: host, identifier: $0, axFrame: CGRect(x: 600, y: 0, width: 20, height: 22))
}
Memory.entries = ([overlay, av] + controls).map {
    Memory.Entry(key: "\(host)|\($0)#0", bundleID: host, identifier: $0, title: nil, section: 1, order: 600)
}
check("old cache drops only the two system indicators", Set(Memory.entries.compactMap(\.identifier)) == Set(controls))
let refreshed = Memory.learn(from: extras, hiddenDividerX: 800, alwaysHiddenDividerX: nil, display: 1, previouslyMissing: [])
check("refresh cannot reintroduce excluded indicators", Set(refreshed.entries.compactMap(\.identifier)) == Set(controls))
let rotated = MenuBarItemAXDiscovery.AXMenuBarItem(bundleID: host, identifier: "av-module-pill-\(UUID())", axFrame: nil)
check("AV session identifier may change", Memory.keyedItems([rotated]).isEmpty)
let other = MenuBarItemAXDiscovery.AXMenuBarItem(bundleID: "third.party", identifier: av, axFrame: nil)
check("unrelated apps with similar identifiers remain", Memory.keyedItems([other]).count == 1)
check("macOS 27.3.1+ leaves system clicks to macOS", !TapOwner().activated(native: true))
check("older assessment mode still enables the bridge", TapOwner().activated(native: false))
let bridge = Bridge()
for item in ["wifi", "battery", "controlcenter"] {
    Bridge.panel = nil
    let previous = bridge.lifts
    await bridge.click(item)
    check(item + " opens without revealing", Bridge.panel != nil && bridge.lifts == previous)
    await bridge.click(item)
    check(item + " toggles closed", Bridge.panel == nil)
}
Bridge.panel = 5
await bridge.click("wifi", previous: nil)
check("native opening does not double-toggle", Bridge.panel == 5)
Bridge.panel = nil
await bridge.click("wifi", previous: 5)
check("native closing does not reopen", Bridge.panel == nil)
Bridge.acceptsPress = false
await bridge.click("battery")
check("unresponsive item needs one replay", bridge.lifts == 1 && Bridge.panel != nil)
exit(failures == 0 ? 0 : 1)
"""#
let callback = extract(concealer, "    /// Never hold", "        clickTask = Task")
guard callback.contains("options: .listenOnly"), callback.contains("Self.replayMarker"),
      !callback.contains("systemItem(at:"), !callback.contains("AXUIElement"), !callback.contains("openPanelWindow("),
      concealer.contains("localEventsSuppressionInterval = 0") else {
    print("FAIL: synchronous input or suppression in system click path")
    exit(1)
}
print("PASS: passive tap, no synchronous AX work or mouse suppression")
let runner = Process()
runner.executableURL = URL(fileURLWithPath: "/usr/bin/swift")
runner.arguments = ["-"]
let pipe = Pipe()
runner.standardInput = pipe
try runner.run()
let program = fixture.replacingOccurrences(of: "// FILTER", with: filter)
    .replacingOccurrences(of: "// MOUSE_HANDLING", with: mouseHandling)
    .replacingOccurrences(of: "// LEARN", with: memoryMethods)
    .replacingOccurrences(of: "// CLASSIFY", with: classification)
    .replacingOccurrences(of: "// TAP_SELECTION", with: tapSelection)
    .replacingOccurrences(of: "// TAP_DECLARATION", with: tapDeclaration)
    .replacingOccurrences(of: "// ACTIVATE", with: activation)
    .replacingOccurrences(of: "// POLICY", with: policy)
    .replacingOccurrences(of: "// BRIDGE", with: bridge)
pipe.fileHandleForWriting.write(Data(program.utf8))
try pipe.fileHandleForWriting.close()
runner.waitUntilExit()
exit(runner.terminationStatus)
