import Foundation
import SafariServices

final class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {

    func beginRequest(with context: NSExtensionContext) {
        guard let item = context.inputItems.first as? NSExtensionItem,
              let rawMessage = item.userInfo?[SFExtensionMessageKey] as? [String: Any] else {
            context.completeRequest(returningItems: nil)
            return
        }

        let action = rawMessage["action"] as? String ?? ""

        switch action {
        case "addDownload":
            if let url = rawMessage["url"] as? String {
                handleAddDownload(url: url)
            }

        default:
            break
        }

        let response = NSExtensionItem()
        response.userInfo = [SFExtensionMessageKey: ["status": "received"]]
        context.completeRequest(returningItems: [response])
    }

    private func handleAddDownload(url: String) {
        // Write to App Group shared container for the main app to pick up
        guard let sharedDefaults = UserDefaults(suiteName: "group.com.stuwang.Torrential") else {
            return
        }

        var pendingDownloads = sharedDefaults.stringArray(forKey: "PendingDownloads") ?? []
        pendingDownloads.append(url)
        sharedDefaults.set(pendingDownloads, forKey: "PendingDownloads")
        sharedDefaults.synchronize()
    }
}
