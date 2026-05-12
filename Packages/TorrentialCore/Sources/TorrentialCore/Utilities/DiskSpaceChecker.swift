import Foundation

public struct DiskSpaceChecker: Sendable {

    public static func freeSpace(at path: String) -> Int64? {
        do {
            let attrs = try FileManager.default.attributesOfFileSystem(forPath: path)
            return (attrs[.systemFreeSize] as? NSNumber)?.int64Value
        } catch {
            return nil
        }
    }

    public static func hasEnoughSpace(for bytes: Int64, at path: String) -> Bool {
        guard let free = freeSpace(at: path) else { return true }
        return free > bytes + 100_000_000 // 100MB buffer
    }

    public static func formattedFreeSpace(at path: String) -> String {
        guard let free = freeSpace(at: path) else { return "Unknown" }
        return ByteCountFormatter.string(fromByteCount: free, countStyle: .file)
    }
}
