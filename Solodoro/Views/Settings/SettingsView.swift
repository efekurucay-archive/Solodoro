import SwiftUI
import SwiftData
import UIKit

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var sessions: [FocusSession]
    @AppStorage("sessionEndNotification") private var sessionEndNotification = true
    @AppStorage("breakEndNotification") private var breakEndNotification = true
    @AppStorage("recommendationMode") private var recommendationMode = "auto"
    @AppStorage("startSound") private var startSound = "soft"
    @AppStorage("endSound") private var endSound = "soft"
    @AppStorage("appTheme") private var appTheme = "system"
    @State private var showResetAlert = false
    @State private var showDeleteAlert = false

    var body: some View {
        List {
            notificationsSection
            algorithmSection
            soundsSection
            appearanceSection
            dataSection
            aboutSection
        }
        .navigationTitle(String(localized: "settings_title"))
    }

    @ViewBuilder
    private var notificationsSection: some View {
        Section(String(localized: "settings_notifications")) {
            Toggle(String(localized: "settings_session_end_notification"), isOn: $sessionEndNotification)
            Toggle(String(localized: "settings_break_end_notification"), isOn: $breakEndNotification)
        }
    }

    @ViewBuilder
    private var algorithmSection: some View {
        Section(String(localized: "settings_algorithm")) {
            Picker(String(localized: "settings_recommendation_mode"), selection: $recommendationMode) {
                Text(String(localized: "settings_mode_auto")).tag("auto")
                Text(String(localized: "settings_mode_manual")).tag("manual")
            }

            Button(String(localized: "settings_reset_algorithm"), role: .destructive) {
                showResetAlert = true
            }
            .alert(String(localized: "settings_reset_algorithm"), isPresented: $showResetAlert) {
                Button(String(localized: "settings_reset_algorithm"), role: .destructive) {
                    resetAlgorithm()
                }
                Button(String(localized: "settings_cancel"), role: .cancel) {}
            } message: {
                Text(String(localized: "settings_reset_confirm"))
            }
        }
    }

    @ViewBuilder
    private var soundsSection: some View {
        Section(String(localized: "settings_sounds")) {
            Picker(String(localized: "settings_start_sound"), selection: $startSound) {
                Text(String(localized: "settings_sound_none")).tag("none")
                Text(String(localized: "settings_sound_soft")).tag("soft")
                Text(String(localized: "settings_sound_chime")).tag("chime")
            }

            Picker(String(localized: "settings_end_sound"), selection: $endSound) {
                Text(String(localized: "settings_sound_none")).tag("none")
                Text(String(localized: "settings_sound_soft")).tag("soft")
                Text(String(localized: "settings_sound_chime")).tag("chime")
            }
        }
    }

    @ViewBuilder
    private var appearanceSection: some View {
        Section(String(localized: "settings_appearance")) {
            Picker(String(localized: "settings_theme"), selection: $appTheme) {
                Text(String(localized: "settings_theme_system")).tag("system")
                Text(String(localized: "settings_theme_light")).tag("light")
                Text(String(localized: "settings_theme_dark")).tag("dark")
            }
        }
    }

    @ViewBuilder
    private var dataSection: some View {
        Section(String(localized: "settings_data")) {
            Button(String(localized: "settings_delete_all"), role: .destructive) {
                showDeleteAlert = true
            }
            .alert(String(localized: "settings_delete_all"), isPresented: $showDeleteAlert) {
                Button(String(localized: "settings_delete_confirm"), role: .destructive) {
                    deleteAllData()
                }
                Button(String(localized: "settings_cancel"), role: .cancel) {}
            } message: {
                Text(String(localized: "settings_delete_warning"))
            }

            Button(String(localized: "settings_export_csv")) {
                exportCSV()
            }
        }
    }

    @ViewBuilder
    private var aboutSection: some View {
        Section(String(localized: "settings_about")) {
            NavigationLink(String(localized: "insights_how_it_works")) {
                AlgorithmExplanationView()
            }

            NavigationLink(String(localized: "settings_about")) {
                AboutView()
            }
        }
    }

    private func resetAlgorithm() {
        for session in sessions {
            modelContext.delete(session)
        }
    }

    private func deleteAllData() {
        for session in sessions {
            modelContext.delete(session)
        }
    }

    private func exportCSV() {
        var csv = "id,startedAt,plannedDuration,actualDuration,completed,energyReport,interruptions,reward\n"
        for session in sessions {
            csv += "\(session.id),\(session.startedAt),\(session.plannedDuration),\(session.actualDuration),\(session.completed),\(session.energyReport ?? -1),\(session.interruptions),\(session.reward)\n"
        }

        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("solodoro_export.csv")
        try? csv.write(to: tempURL, atomically: true, encoding: .utf8)

        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = scene.windows.first {
            let ac = UIActivityViewController(activityItems: [tempURL], applicationActivities: nil)
            window.rootViewController?.present(ac, animated: true)
        }
    }
}
