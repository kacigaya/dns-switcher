import SwiftUI

/// One profile in the settings list, showing its name, servers, and whether it
/// is the profile currently applied to the system.
struct ProfileRow: View {
    static let height: CGFloat = 52

    let profile: DnsProfile
    let isActive: Bool
    let isSelected: Bool
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "checkmark")
                    .fontWeight(.semibold)
                    .foregroundStyle(.green)
                    .opacity(isActive ? 1 : 0)

                VStack(alignment: .leading, spacing: 2) {
                    Text(profile.name)
                        .lineLimit(1)

                    Text(profile.servers.joined(separator: ", "))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(profile.name)
            .accessibilityValue(
                isActive
                    ? "Active. Servers: \(profile.servers.joined(separator: ", "))"
                    : "Servers: \(profile.servers.joined(separator: ", "))"
            )
            .accessibilityAddTraits(isSelected ? .isSelected : [])

            Menu("Actions for \(profile.name)", systemImage: "ellipsis") {
                Button("Edit", action: onEdit)
                Button("Delete", role: .destructive, action: onDelete)
            }
            .labelStyle(.iconOnly)
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
        }
        .frame(height: Self.height)
    }
}
