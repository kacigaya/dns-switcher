import SwiftUI

/// The profile list, which scrolls once it holds more than five profiles.
struct ProfileList: View {
    @EnvironmentObject private var profileStore: ProfileStore
    @Binding var selection: UUID?
    let onAdd: () -> Void
    let onEdit: (UUID) -> Void
    let onDelete: (UUID) -> Void

    var body: some View {
        if profileStore.profiles.isEmpty {
            EmptyProfilesView(onAdd: onAdd)
                .frame(height: 210)
        } else {
            profileList
                .frame(height: ProfileRow.height * CGFloat(min(profileStore.profiles.count, 5)) + 20)
        }
    }

    private var profileList: some View {
        List(selection: $selection) {
            ForEach(profileStore.profiles) { profile in
                ProfileRow(
                    profile: profile,
                    isActive: profile.id == profileStore.activeProfileId,
                    isSelected: profile.id == selection,
                    onEdit: { onEdit(profile.id) },
                    onDelete: { onDelete(profile.id) }
                )
                .tag(profile.id)
                .listRowInsets(EdgeInsets())
            }
            .onMove(perform: moveProfiles)
        }
        .listStyle(.inset)
        .scrollContentBackground(.hidden)
        // Right-click menu, plus double-click or Return to edit a row.
        .contextMenu(forSelectionType: UUID.self) { ids in
            if let id = ids.first {
                Button("Edit") { onEdit(id) }
                Button("Delete", role: .destructive) { onDelete(id) }
            }
        } primaryAction: { ids in
            if let id = ids.first {
                onEdit(id)
            }
        }
        .onDeleteCommand(perform: deleteSelected)
    }

    private func moveProfiles(from source: IndexSet, to destination: Int) {
        profileStore.profiles.move(fromOffsets: source, toOffset: destination)
    }

    private func deleteSelected() {
        if let selection {
            onDelete(selection)
        }
    }
}
