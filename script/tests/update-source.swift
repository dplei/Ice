// Run from the repository root with swift script/tests/update-source.swift.
// Exercise the actual configuration gate without launching Ice or contacting GitHub.
import Foundation

let source = try String(contentsOfFile: "Ice/Updates/UpdateSource.swift", encoding: .utf8)
let checks = #"""
func check(_ name: String, _ ok: Bool) {
    print(ok ? "PASS" : "FAIL", name)
    if !ok { exit(1) }
}

let data = try Data(contentsOf: URL(fileURLWithPath: "Ice/Info.plist"))
var info = try PropertyListSerialization.propertyList(from: data, format: nil) as! [String: Any]
let feed = "https://github.com/dplei/Ice/releases/latest/download/appcast.xml"
check("only use the fork's appcast", info["SUFeedURL"] as? String == feed)
check("take the public key from build settings", info["SUPublicEDKey"] as? String == "$(SPARKLE_PUBLIC_ED_KEY)")
check("automatic checks default to on for configured releases", info["SUEnableAutomaticChecks"] as? Bool == true)
check("disable updates with an unexpanded build setting", UpdateSource.feed(in: info) == nil)

// Sample data with the expected public-key length. No private key is needed.
info["SUPublicEDKey"] = Data(0..<32).base64EncodedString()
#if DEBUG
check("never start Sparkle in Debug", UpdateSource.feed(in: info) == nil)
#else
check("accept a configured release", UpdateSource.feed(in: info) == feed)
for key in ["SUFeedURL", "SUPublicEDKey", "SURequireSignedFeed", "SUVerifyUpdateBeforeExtraction"] {
    var missing = info
    missing.removeValue(forKey: key)
    check("reject missing \(key)", UpdateSource.feed(in: missing) == nil)
}
for key in ["SURequireSignedFeed", "SUVerifyUpdateBeforeExtraction"] {
    var unsigned = info
    unsigned[key] = false
    check("require \(key)", UpdateSource.feed(in: unsigned) == nil)
}
for invalid in ["", "not-base64", "YQ==", "5giXQMfuJxsXCpuCn1XxL2IFkBoSiNMiP4rNwAanT7A="] {
    var badKey = info
    badKey["SUPublicEDKey"] = invalid
    check("reject empty, malformed, short or upstream key", UpdateSource.feed(in: badKey) == nil)
}
info["SUFeedURL"] = "https://cavaldos.github.io/macos-app-releases/ice/appcast.xml"
check("reject upstream feed even with a new key", UpdateSource.feed(in: info) == nil)
#endif
"""#

for flags in [[], ["-DDEBUG"]] {
    let runner = Process()
    runner.executableURL = URL(fileURLWithPath: "/usr/bin/swift")
    runner.arguments = flags + ["-"]
    let pipe = Pipe()
    runner.standardInput = pipe
    try runner.run()
    pipe.fileHandleForWriting.write(Data((source + "\n" + checks).utf8))
    try pipe.fileHandleForWriting.close()
    runner.waitUntilExit()
    if runner.terminationStatus != 0 { exit(runner.terminationStatus) }
}
