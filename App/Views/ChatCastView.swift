import SwiftUI
import FadenCore

struct ChatCastView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let storyID: UUID
    @State private var member: String?
    @State private var showAdd = false
    @State private var search = ""
    @State private var pendingMembers = Set<String>()

    var body: some View {
        NavigationStack {
            if let story = store.story(storyID) {
                Form {
                    Section("Deine Rolle") {
                        Text(story.persona?.name ?? store.archive.preferences.userName)
                        RoleIdentityFields(identity: Binding(
                            get: { store.story(storyID)?.userIdentityOverride },
                            set: { value in store.mutate(storyID) { $0.userIdentityOverride = value } }
                        ))
                    }
                    Section("Besetzung · \(story.participantIDs.count) / \(Story.maximumParticipants)") {
                        Picker("Figur bearbeiten", selection: $member) {
                            ForEach(story.participantIDs, id: \.self) { id in
                                Text(store.character(id)?.name ?? "Figur").tag(Optional(id))
                            }
                        }
                        if let member, let card = store.character(member) {
                            if let identity = card.roleIdentity {
                                LabeledContent("Kartenvorgabe", value: identity.promptDescription)
                            }
                            RoleIdentityFields(identity: Binding(
                                get: { store.story(storyID)?.identityOverrides?[member] },
                                set: { value in
                                    store.mutate(storyID) {
                                        var roles = $0.identityOverrides ?? [:]
                                        roles[member] = value
                                        $0.identityOverrides = roles
                                    }
                                }
                            ))
                        }
                        Button("Figuren hinzufügen", systemImage: "person.badge.plus") {
                            search = ""; pendingMembers.removeAll(); showAdd = true
                        }.disabled(story.participantIDs.count >= Story.maximumParticipants)
                    }
                }
                .navigationTitle("Rollen im Gespräch")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fertig") { dismiss() } } }
                .onAppear { if member == nil { member = story.characterID } }
                .sheet(isPresented: $showAdd) { memberPicker(story) }
            }
        }
    }

    private func memberPicker(_ story: Story) -> some View {
        let options = store.libraryCharacters.filter { card in
            card.hasDefinition && !story.participantIDs.contains(card.id) && card.matchesDiscoveryQuery(search)
        }
        let availableSlots = Story.maximumParticipants - story.participantIDs.count
        return NavigationStack {
            List(options) { card in
                Button {
                    if pendingMembers.contains(card.id) { pendingMembers.remove(card.id) }
                    else if pendingMembers.count < availableSlots { pendingMembers.insert(card.id) }
                } label: {
                    HStack {
                        Text(card.name)
                        Spacer()
                        if pendingMembers.contains(card.id) { Image(systemName: "checkmark.circle.fill") }
                    }
                }
            }
            .searchable(text: $search, prompt: "Figuren aus deiner Bibliothek")
            .navigationTitle("Figuren hinzufügen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Abbrechen") { showAdd = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Hinzufügen") {
                        let cards = store.libraryCharacters.filter { pendingMembers.contains($0.id) && $0.hasDefinition }
                        store.mutate(storyID) { updated in
                            let ids = Set(updated.participantIDs)
                            let additions = cards.filter { !ids.contains($0.id) }
                                .prefix(max(0, Story.maximumParticipants - ids.count))
                            updated.additionalCharacterIDs = (updated.additionalCharacterIDs ?? []) + additions.map(\.id)
                        }
                        showAdd = false
                    }.disabled(pendingMembers.isEmpty)
                }
            }
        }
    }
}
