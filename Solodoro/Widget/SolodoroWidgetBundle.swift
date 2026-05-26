import WidgetKit
import SwiftUI

struct SolodoroWidgetBundle: WidgetBundle {
    var body: some Widget {
        SolodoroWidget()
        SolodoroLiveActivity()
    }
}
