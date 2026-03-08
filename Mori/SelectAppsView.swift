import SwiftUI
import FamilyControls
import ManagedSettings
import DeviceActivity

let paid_user = true
struct SelectAppsView: View {
    @State private var isPickerPresented = false
    @State private var selection = FamilyActivitySelection()
    let store = ManagedSettingsStore()

    var body: some View {
        VStack(spacing: 20) {
            Button("Select Apps to Track") {
                isPickerPresented = true
            }
            .buttonStyle(.borderedProminent)
            .familyActivityPicker(isPresented: $isPickerPresented, selection: $selection)
            
            if selection.applicationTokens.isEmpty {
                Text("No apps selected")
                    .foregroundStyle(.secondary)
            } else {
                Text("\(selection.applicationTokens.count) apps being tracked")
                    .foregroundStyle(.green)
            }
        }
        .onChange(of: selection) {
//            store.shield.applications = selection.applicationTokens
            // Start tracking whenever selection changes
            ScreenTimeManager.shared.startTracking(apps: selection.applicationTokens)
            store.shield.applications = selection.applicationTokens
//            if !selection.applicationTokens.isEmpty && selection.applicationTokens.count > 3 && !paid_user {
//                ScreenTimeManager.shared.startTracking(apps: selection.applicationTokens)
//                
//                // Optional: Apply shield to make it harder to use these apps
//                // Uncomment the line below if you want apps to be blocked/shielded
//                // store.shield.applications = selection.applicationTokens
//            } else {
//                ScreenTimeManager.shared.stopTracking()
//                store.shield.applications = nil
//            }
        }
    }
}

