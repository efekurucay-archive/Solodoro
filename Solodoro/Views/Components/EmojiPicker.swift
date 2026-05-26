import SwiftUI

struct EmojiPicker: View {
    let onSelect: (EnergyLevel) -> Void

    var body: some View {
        EnergyFeedback(onSelect: onSelect)
    }
}
