import Foundation

struct DnsProfile: Codable, Identifiable, Equatable {
    var id: UUID
    var name: String
    var servers: [String]

    init(id: UUID = UUID(), name: String, servers: [String]) {
        self.id = id
        self.name = name
        self.servers = servers
    }

    static let defaults: [DnsProfile] = [
        DnsProfile(name: "Cloudflare", servers: ["1.1.1.1", "1.0.0.1"]),
        DnsProfile(name: "Quad9", servers: ["9.9.9.9", "149.112.112.112"]),
        DnsProfile(name: "AdGuard", servers: ["94.140.14.14", "94.140.15.15"]),
        DnsProfile(name: "Google", servers: ["8.8.8.8", "8.8.4.4"]),
        DnsProfile(name: "Cloudflare Family", servers: ["1.1.1.3", "1.0.0.3"]),
        DnsProfile(name: "Control D Ads", servers: ["76.76.2.2", "76.76.10.2"]),
        DnsProfile(name: "DNS4EU", servers: ["86.54.11.100", "86.54.11.200"]),
    ]
}
