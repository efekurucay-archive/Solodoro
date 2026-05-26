import SwiftUI

struct HistoryList: View {
    let sessions: [FocusSession]

    var body: some View {
        ForEach(sessions, id: \.id) { session in
            HistoryRow(session: session)
        }
    }
}
