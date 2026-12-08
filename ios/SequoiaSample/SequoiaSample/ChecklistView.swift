import SwiftUI

struct CheckItem: Codable, Identifiable, Equatable {
    var id: String
    var title: String
    var done: Bool
}

enum CheckStore {
    static let storageKey = "checkItems.v1"
    static let focusID = "focus"

    static let defaults: [CheckItem] = [
        CheckItem(id: "open", title: "从 TestFlight 打开这个 App", done: false),
        CheckItem(id: focusID, title: "完成一次专注计时", done: false),
        CheckItem(id: "done", title: "把这张清单勾完", done: false),
    ]

    static func load(_ raw: String) -> [CheckItem] {
        guard
            let data = raw.data(using: .utf8),
            let items = try? JSONDecoder().decode([CheckItem].self, from: data),
            !items.isEmpty
        else {
            return defaults
        }
        return items
    }

    static func save(_ items: [CheckItem]) -> String {
        guard
            let data = try? JSONEncoder().encode(items),
            let raw = String(data: data, encoding: .utf8)
        else {
            return ""
        }
        return raw
    }
}

struct ChecklistView: View {
    @Environment(\.colorScheme) private var scheme
    @AppStorage(CheckStore.storageKey) private var raw = ""
    @AppStorage("finishedSessions") private var finishedSessions = 0

    private var items: [CheckItem] { CheckStore.load(raw) }
    private var finishedCount: Int { items.filter(\.done).count }

    var body: some View {
        ZStack {
            Grove.paper(scheme).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("三件小事")
                        .font(.largeTitle.weight(.semibold))
                        .foregroundStyle(Grove.label(scheme))
                    Text(finishedCount == items.count ? "都做完了。" : "还剩 \(items.count - finishedCount) 件。")
                        .font(.subheadline)
                        .foregroundStyle(Grove.label(scheme).opacity(0.62))
                }

                VStack(spacing: 0) {
                    ForEach(items) { item in
                        Button {
                            toggle(item)
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(item.done ? Grove.leaf : Grove.label(scheme).opacity(0.35))
                                Text(item.title)
                                    .font(.body)
                                    .foregroundStyle(Grove.label(scheme).opacity(item.done ? 0.45 : 1))
                                    .strikethrough(item.done)
                                Spacer()
                            }
                            .padding(.vertical, 16)
                            .padding(.horizontal, 18)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if item.id != items.last?.id {
                            Divider().padding(.leading, 52)
                        }
                    }
                }
                .background(Grove.card(scheme), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .sensoryFeedback(.selection, trigger: finishedCount)

                Button("恢复示例清单", action: restore)
                    .font(.footnote)
                    .foregroundStyle(Grove.label(scheme).opacity(0.5))

                Spacer()
            }
            .padding(24)
        }
        .onAppear(perform: markFocusIfNeeded)
        .onChange(of: finishedSessions) { _, _ in
            markFocusIfNeeded()
        }
    }

    private func toggle(_ item: CheckItem) {
        var next = items
        guard let index = next.firstIndex(where: { $0.id == item.id }) else { return }
        next[index].done.toggle()
        raw = CheckStore.save(next)
    }

    private func restore() {
        raw = CheckStore.save(CheckStore.defaults)
    }

    private func markFocusIfNeeded() {
        guard finishedSessions > 0 else { return }
        var next = items
        guard let index = next.firstIndex(where: { $0.id == CheckStore.focusID }), !next[index].done else { return }
        next[index].done = true
        raw = CheckStore.save(next)
    }
}

#Preview {
    ChecklistView()
}
