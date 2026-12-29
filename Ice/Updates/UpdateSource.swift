//
//  UpdateSource.swift
//  Ice
//

import Foundation

enum UpdateSource {
    static func feed(in info: [String: Any]?) -> String? {
        #if DEBUG
        return nil
        #else
        guard
            let info,
            let url = info["SUFeedURL"] as? String,
            url == "https://github.com/dplei/Ice/releases/latest/download/appcast.xml",
            info["SURequireSignedFeed"] as? Bool == true,
            info["SUVerifyUpdateBeforeExtraction"] as? Bool == true,
            let key = info["SUPublicEDKey"] as? String,
            // Reject the upstream key even if inherited through a build setting.
            key != "5giXQMfuJxsXCpuCn1XxL2IFkBoSiNMiP4rNwAanT7A=",
            let bytes = Data(base64Encoded: key),
            bytes.count == 32,
            bytes.base64EncodedString() == key
        else {
            return nil
        }
        return url
        #endif
    }
}
