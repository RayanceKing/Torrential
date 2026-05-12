import Foundation
import SwiftData

@Model
public final class TaskFile {
    public var index: Int = 0
    public var path: String = ""
    public var length: Int64 = 0
    public var completedLength: Int64 = 0
    public var selected: Bool = true
    public var parent: DownloadTask?

    public init(index: Int, path: String, length: Int64, completedLength: Int64 = 0, selected: Bool = true) {
        self.index = index
        self.path = path
        self.length = length
        self.completedLength = completedLength
        self.selected = selected
    }

    public var progress: Double {
        guard length > 0 else { return 0 }
        return Double(completedLength) / Double(length)
    }

    public var formattedLength: String {
        ByteCountFormatter.string(fromByteCount: length, countStyle: .file)
    }

    public var fileName: String {
        URL(fileURLWithPath: path).lastPathComponent
    }
}
