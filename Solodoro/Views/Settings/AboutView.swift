import SwiftUI

struct AboutView: View {
    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        List {
            Section {
                LabeledContent(String(localized: "Version"), value: appVersion)
            }

            Section {
                NavigationLink(String(localized: "insights_how_it_works")) {
                    AlgorithmExplanationView()
                }
            }
        }
        .navigationTitle("Solodoro")
    }
}
