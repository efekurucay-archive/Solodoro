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
        .navigationTitle(String(localized: "settings_notifications").replacingOccurrences(of: "Bildirimler", with: "Ayarlar"))
    }

    // MARK: - Sections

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
                Text("Otomatik").tag("auto")
                Text("Manuel").tag("manual")
            }

            Button(String(localized: "settings_reset_algorithm"), role: .destructive) {
                showResetAlert = true
            }
            .alert(String(localized: "settings_reset_algorithm"), isPresented: $showResetAlert) {
                Button(String(localized: "settings_reset_algorithm"), role: .destructive) {
                    resetAlgorithm()
                }
                Button("İptal", role: .cancel) {}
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
        Section("Görünüm") {
            Picker("Tema", selection: $appTheme) {
                Text("Sistem").tag("system")
                Text("Açık").tag("light")
                Text("Koyu").tag("dark")
            }
        }
    }

    @ViewBuilder
    private var dataSection: some View {
        Section("Veri") {
            Button("Tüm verileri sil", role: .destructive) {
                showDeleteAlert = true
            }
            .alert("Tüm verileri sil", isPresented: $showDeleteAlert) {
                Button("Sil", role: .destructive) {
                    deleteAllData()
                }
                Button("İptal", role: .cancel) {}
            } message: {
                Text("Bu işlem geri alınamaz.")
            }

            Button("CSV olarak dışa aktar") {
                exportCSV()
            }
        }
    }

    @ViewBuilder
    private var aboutSection: some View {
        Section("Hakkında") {
            NavigationLink(String(localized: "insights_how_it_works")) {
                AlgorithmExplanationView()
            }

            NavigationLink("Hakkında") {
                AboutView()
            }
        }
    }

    // MARK: - Actions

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
