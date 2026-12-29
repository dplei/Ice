//
//  DockBadge.swift
//  Ice
//

import Cocoa

enum DockBadge: Equatable, Sendable {
    case dot
    case count(String)

    init?(label: String) {
        let label = label.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !label.isEmpty else {
            return nil
        }
        let digits = label.filter { !",.\u{202F}\u{00A0}".contains($0) }
        let number = digits.hasSuffix("+") ? digits.dropLast() : digits[...]
        guard !number.isEmpty, number.allSatisfy(\.isWholeNumber) else {
            // Apps can use a bullet or another custom marker instead of a count.
            self = .dot
            return
        }
        let significant = number.drop { $0.wholeNumberValue == 0 }
        guard !significant.isEmpty else {
            return nil
        }
        self = .count(significant.count > 2 ? "99+" : String(significant) + (digits.hasSuffix("+") ? "+" : ""))
    }
}

/// Keep synchronous Dock accessibility calls off the main actor.
actor DockBadgeReader {
    func read() -> [String: DockBadge] {
        guard
            AXIsProcessTrusted(),
            let dock = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first
        else {
            return [:]
        }
        let app = AXUIElementCreateApplication(dock.processIdentifier)
        guard
            let children: [AXUIElement] = attribute(kAXChildrenAttribute, of: app),
            let list = children.first(where: { attribute(kAXRoleAttribute, of: $0) == kAXListRole }),
            let items: [AXUIElement] = attribute(kAXChildrenAttribute, of: list)
        else {
            return [:]
        }

        var badges = [String: DockBadge]()
        for item in items {
            guard !Task.isCancelled else {
                return [:]
            }
            guard
                let label: String = attribute("AXStatusLabel", of: item),
                let badge = DockBadge(label: label),
                attribute(kAXSubroleAttribute, of: item) == kAXApplicationDockItemSubrole,
                let url: URL = attribute(kAXURLAttribute, of: item),
                url.isFileURL,
                let bundleID = Bundle(url: url)?.bundleIdentifier
            else {
                continue
            }
            badges[bundleID] = badge
        }
        return badges
    }

    private func attribute<T>(_ name: String, of element: AXUIElement) -> T? {
        AXUIElementSetMessagingTimeout(element, 0.25)
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success else {
            return nil
        }
        return value as? T
    }
}
