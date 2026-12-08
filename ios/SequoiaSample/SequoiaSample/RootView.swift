import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("今日", systemImage: "timer") }
            ChecklistView()
                .tabItem { Label("清单", systemImage: "checklist") }
            AboutView()
                .tabItem { Label("关于", systemImage: "leaf") }
        }
        .tint(Grove.deep)
        .environment(\.locale, Locale(identifier: "zh_Hans"))
    }
}

#Preview {
    RootView()
}
