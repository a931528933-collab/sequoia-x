import SwiftUI

struct TodayView: View {
    @Environment(\.colorScheme) private var scheme
    @AppStorage("finishedSessions") private var finishedSessions = 0

    @State private var minutes = 25
    @State private var remaining = 25 * 60
    @State private var running = false
    @State private var endDate: Date?
    @State private var didCount = false

    private let choices = [5, 15, 25]

    var body: some View {
        ZStack {
            Grove.paper(scheme).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 28) {
                header
                timerCard
                Spacer(minLength: 0)
            }
            .padding(24)
        }
        .task(id: running) {
            guard running else { return }
            while !Task.isCancelled {
                tick(Date())
                try? await Task.sleep(for: .milliseconds(200))
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(greeting)
                .font(.largeTitle.weight(.semibold))
                .foregroundStyle(Grove.label(scheme))
            Text(Date.now, format: .dateTime.month().day().weekday(.wide))
                .font(.subheadline)
                .foregroundStyle(Grove.label(scheme).opacity(0.62))
            Text(dailyLine)
                .font(.body)
                .foregroundStyle(Grove.label(scheme).opacity(0.82))
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var timerCard: some View {
        VStack(spacing: 22) {
            ring
            durationPicker
            controls
            if finishedSessions > 0 {
                Text("这台手机上已完成 \(finishedSessions) 次")
                    .font(.footnote)
                    .foregroundStyle(Grove.label(scheme).opacity(0.55))
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Grove.card(scheme), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var ring: some View {
        ZStack {
            Circle()
                .stroke(Grove.label(scheme).opacity(0.10), lineWidth: 14)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Grove.leaf, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 4) {
                Text(timeText)
                    .font(.system(size: 52, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Grove.label(scheme))
                Text(status)
                    .font(.subheadline)
                    .foregroundStyle(Grove.label(scheme).opacity(0.62))
            }
        }
        .frame(width: 230, height: 230)
        .animation(.easeInOut(duration: 0.25), value: progress)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(status)，剩余 \(timeText)")
    }

    private var durationPicker: some View {
        HStack(spacing: 8) {
            ForEach(choices, id: \.self) { value in
                Button {
                    select(minutes: value)
                } label: {
                    Text("\(value) 分钟")
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .foregroundStyle(minutes == value ? Grove.cream : Grove.label(scheme))
                        .background(minutes == value ? Grove.deep : Grove.label(scheme).opacity(0.06), in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(running)
                .opacity(running ? 0.4 : 1)
            }
        }
    }

    private var controls: some View {
        HStack(spacing: 16) {
            Button(action: toggleRunning) {
                Text(primaryTitle)
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(Grove.cream)
                    .background(Grove.deep, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)

            Button("重置", action: reset)
                .font(.body.weight(.medium))
                .foregroundStyle(Grove.label(scheme).opacity(0.7))
                .disabled(running == false && remaining == minutes * 60)
        }
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5 ..< 11: "早上好"
        case 11 ..< 14: "中午好"
        case 14 ..< 18: "下午好"
        default: "晚上好"
        }
    }

    private var dailyLine: String {
        let lines = [
            "先做完眼前这一件。",
            "把手机扣过去，再开始。",
            "短一点也算数。",
            "做完一次，就去清单上勾掉。",
        ]
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return lines[(day - 1) % lines.count]
    }

    private var progress: Double {
        let total = Double(minutes * 60)
        guard total > 0 else { return 0 }
        return 1 - Double(remaining) / total
    }

    private var timeText: String {
        String(format: "%02d:%02d", remaining / 60, remaining % 60)
    }

    private var status: String {
        if running { return "专注中" }
        if remaining == 0 { return "这一次做完了" }
        if remaining < minutes * 60 { return "已暂停" }
        return "准备好了"
    }

    private var primaryTitle: String {
        if running { return "暂停" }
        if remaining == 0 { return "再来一次" }
        if remaining < minutes * 60 { return "继续" }
        return "开始"
    }

    private func select(minutes newValue: Int) {
        guard !running else { return }
        minutes = newValue
        remaining = newValue * 60
        endDate = nil
        didCount = false
    }

    private func toggleRunning() {
        if running {
            running = false
            endDate = nil
            return
        }
        if remaining == 0 {
            remaining = minutes * 60
            didCount = false
        }
        endDate = Date().addingTimeInterval(TimeInterval(remaining))
        running = true
    }

    private func reset() {
        running = false
        endDate = nil
        remaining = minutes * 60
        didCount = false
    }

    private func tick(_ now: Date) {
        guard running, let endDate else { return }
        let left = Int(ceil(endDate.timeIntervalSince(now)))
        if left <= 0 {
            remaining = 0
            running = false
            self.endDate = nil
            if !didCount {
                didCount = true
                finishedSessions += 1
            }
        } else {
            remaining = min(left, minutes * 60)
        }
    }
}

#Preview {
    TodayView()
}
