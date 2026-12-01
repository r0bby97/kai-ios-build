import SwiftUI
import FadenCore

struct RoleIdentityFields: View {
    @Binding var identity: RoleIdentity?

    var body: some View {
        Picker("Geschlecht", selection: Binding<RoleGender?>(
            get: { identity?.gender },
            set: { change in
                if let change {
                    identity = RoleIdentity(gender: change, pronouns: identity?.gender == change ? identity?.pronouns ?? "" : "")
                } else {
                    identity = nil
                }
            }
        )) {
            Text("Vorgabe übernehmen").tag(Optional<RoleGender>.none)
            ForEach(RoleGender.allCases, id: \.self) { gender in
                Text(gender.title).tag(Optional(gender))
            }
        }
        TextField("Pronomen (optional)", text: Binding(
            get: { identity?.pronouns ?? "" },
            set: { value in identity = RoleIdentity(gender: identity?.gender ?? .unspecified, pronouns: String(value.prefix(60))) }
        )).autocorrectionDisabled()
    }
}
