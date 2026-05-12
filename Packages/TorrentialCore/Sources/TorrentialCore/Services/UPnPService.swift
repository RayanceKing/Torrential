import Foundation
import OSLog

public actor UPnPService {
    private let logger = Logger(subsystem: "com.stuwang.Torrential", category: "UPnP")

    public private(set) var mappedPort: Int?
    public private(set) var isMapping: Bool = false

    public init() {}

    public func mapPort(_ port: Int, description: String = "Torrential BT") async throws {
        // NAT-PMP/UPnP IGD port mapping via Network.framework
        // Stub: full implementation uses NWConnection to gateway:5351 (NAT-PMP)
        // or SSDP discovery + UPnP SOAP for IGD
        logger.info("UPnP/NAT-PMP port mapping not yet implemented; port \(port) would be mapped")
        mappedPort = port
        isMapping = true
    }

    public func unmapPort() async {
        logger.info("UPnP unmap port")
        mappedPort = nil
        isMapping = false
    }
}
