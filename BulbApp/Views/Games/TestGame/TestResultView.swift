import SwiftUI

struct TestResultView: View {
    let result: TestResult
    let analysis: TestGameViewModel.Analysis
    let onRetry: () -> Void
    let onExit: () -> Void
    let onRestart: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealed = false

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HStack {
                    TestExitButton(action: onExit)
                    Spacer()
                }
                .padding(.horizontal, 20)

                Text(result.testTitle)
                    .figmaSFPro(size: 28, weight: .bold)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.top, 16)

                Text(result.completedAt.formatted(.dateTime.day().month(.abbreviated)).lowercased())
                    .figmaSFPro(size: 14, weight: .medium)
                    .opacity(0.75)
                    .padding(.top, 24)

                VStack(spacing: 30) {
                    if let outcome = result.result {
                        headline(outcome)
                    }
                    if result.showScales != false && !result.scores.isEmpty {
                        TestScaleChart(scores: result.scores, revealed: revealed)
                    }
                    if analysis != .hidden {
                        VStack(spacing: 14) {
                            Text("AI-detailed analysis")
                                .figmaSFPro(size: 16, weight: .semibold)
                            analysisContent
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 22)
                                .padding(.vertical, 20)
                                .background(TestResultCardBackground(depth: 2))
                                .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: analysis)
                        }
                    }
                    ForEach(result.education ?? []) { note in
                        TestNoteCard(note: note, sources: result.sources ?? [])
                    }
                }
                .padding(.horizontal, 30)
                .padding(.top, 26)
            }
            .padding(.bottom, 122)
        }
        .foregroundStyle(Color.text)
        .scrollIndicators(.hidden)
        .background(Color.backMain.ignoresSafeArea())
        .overlay(alignment: .bottom) {
            TestActionButton(title: "retake", action: onRestart)
                .padding(.horizontal, 30)
                .padding(.bottom, 4)
                .background(alignment: .bottom) {
                    LinearGradient(colors: [.backMain.opacity(0), .backMain.opacity(0.96), .backMain],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: 124)
                        .ignoresSafeArea(edges: .bottom)
                        .allowsHitTesting(false)
                }
        }
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.8)) { revealed = true }
        }
    }

    private func headline(_ outcome: TestOutcome) -> some View {
        VStack(spacing: 10) {
            if let raw = outcome.imageUrl, let url = URL(string: raw) {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFit().frame(maxHeight: 190)
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                    }
                }
            }
            if outcome.type == "numeric", let score = outcome.score {
                TestGauge(score: score, revealed: revealed)
                Text(outcome.title).figmaSFPro(size: 13, weight: .medium)
            } else {
                Text(outcome.title)
                    .font(.resultVerdict(size: 34))
                    .foregroundStyle(Color.startAccent)
                    .minimumScaleFactor(0.65)
                    .padding(.vertical, 14)
            }
            if let description = outcome.description, !description.isEmpty {
                Text(description).font(.body).foregroundStyle(Color.text.opacity(0.75))
            }
        }
        .multilineTextAlignment(.center)
    }

    @ViewBuilder private var analysisContent: some View {
        switch analysis {
        case .hidden:
            EmptyView()
        case .loading:
            AnalysisWave()
        case .ready(let summary):
            Text(summary)
                .figmaSFPro(size: 16, weight: .medium)
                .foregroundStyle(Color.text.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
        case .failed(let message, let retry):
            VStack(alignment: .leading, spacing: 12) {
                Text(message).font(.subheadline)
                if retry {
                    Button("Try again", action: onRetry)
                        .foregroundStyle(Color.startAccent).bold()
                }
            }
        }
    }
}

struct AnalysisWave: View {
    var message = "Analyzing your answers…"
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 12) {
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { time in
                Canvas { context, size in
                    let t = reduceMotion ? 0 : time.date.timeIntervalSinceReferenceDate * 4
                    for i in 0..<19 {
                        let phase = Double(i) * 0.48 - t
                        let pulse = (cos(phase) + 1) / 2
                        let radius = 2 + pulse * 2
                        let x = size.width / 2 + CGFloat(i - 9) * 10
                        let y = size.height / 2 + sin(phase) * 9
                        let dot = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                        context.fill(Path(ellipseIn: dot), with: .color(.startAccent.opacity(0.32 + pulse * 0.68)))
                    }
                }
                .frame(height: 32)
            }.accessibilityHidden(true)
            Text(message)
                .figmaSFPro(size: 15, weight: .medium)
                .foregroundStyle(Color.text.opacity(0.65))
        }
        .frame(maxWidth: .infinity)
    }
}

private struct TestGauge: View {
    let score: Double
    let revealed: Bool

    var body: some View {
        let arc = Circle().trim(from: 0.5, to: 1)
        let style = StrokeStyle(lineWidth: 13, lineCap: .round)
        ZStack(alignment: .top) {
            arc.stroke(Color.text.opacity(0.1), style: style)
            Circle().trim(from: 0.5, to: 0.5 + (revealed ? min(100, max(0, score)) / 200 : 0))
                .stroke(Color.startAccent, style: style)
                .opacity(score > 0 ? 1 : 0)
        }
        .frame(width: 142, height: 142)
        .frame(height: 74, alignment: .top)
        .padding(7)
        .mask(LinearGradient(stops: [.init(color: .black, location: 0.68),
                                     .init(color: .clear, location: 1)],
                             startPoint: .top, endPoint: .bottom))
        .overlay(alignment: .bottom) {
            Text("\(Int(score.rounded()))")
                .font(.resultVerdict(size: 36))
                .foregroundStyle(Color.startAccent)
                .padding(.bottom, 4)
        }
    }
}

struct TestScaleChart: View {
    let scores: [TestScore]
    let revealed: Bool
    private static let palette = ["BDE0FE", "CDB4DB", "CCD5AE", "D4A373", "FFD670",
                                  "FFAFCC", "A2D2FF", "B5E48C", "F4A261", "90E0EF"].map { Color(hex: $0) }

    var body: some View {
        VStack(spacing: 14) {
            ForEach(Array(scores.enumerated()), id: \.element.id) { index, score in
                let value = min(100, max(0, score.normalizedScore))
                VStack(spacing: 6) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(score.title).fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        Text("\(Int(value.rounded()))").monospacedDigit()
                    }
                    .figmaSFPro(size: 13, weight: .medium)
                    GeometryReader { proxy in
                        Capsule().fill(Color.text.opacity(0.09))
                            .overlay(alignment: .leading) {
                                Capsule().fill(Self.palette[index % Self.palette.count])
                                    .frame(width: revealed ? proxy.size.width * value / 100 : 0)
                            }
                    }.frame(height: 12)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(20)
        .background(TestResultCardBackground())
    }
}

struct TestActionButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Arial", size: 19).weight(.bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background {
                    Capsule().fill(Color.startAccent)
                        .shadow(color: .black.opacity(0.15), radius: 7.5, y: 4)
                        .glossyInnerShadows(Capsule(), depth: 4)
                }
        }
        .buttonStyle(.plain)
    }
}

struct TestResultCardBackground: View {
    var depth: CGFloat = 3

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 32)
        shape
            .fill(Color(lightHex: "F7F7F7", darkHex: "2C2C2E"))
            .shadow(color: .black.opacity(0.1), radius: 4.05, x: 0, y: 2)
            .overlay {
                ZStack {
                    InnerShadowLayer(shape: shape, color: .white.opacity(0.4), y: depth, blur: 4)
                    InnerShadowLayer(shape: shape, color: .black.opacity(0.25), y: -depth, blur: 4)
                }
            }
    }
}

extension Font {
    /// Шрифт вывода в результате. В макете это Benzin-Medium — пока файла шрифта
    /// нет в проекте, подставляем широкий системный.
    static func resultVerdict(size: CGFloat) -> Font {
        UIFont(name: "Benzin-Medium", size: size) != nil
            ? .custom("Benzin-Medium", size: size)
            : .system(size: size, weight: .bold).width(.expanded)
    }
}

#if DEBUG
private func sampleResult(numeric: Bool) -> TestResult {
    let labels = ["Безопасность социальной среды", "Осознанность в безопасности",
                  "Ассертивность", "Вера в справедливый мир", "Склонность к виктимблеймингу"]
    let scores = zip(labels, [65.0, 72, 46, 68, 32]).map {
        TestScore(key: $0.0, title: $0.0, normalizedScore: $0.1)
    }
    let outcome = TestOutcome(
        type: numeric ? "numeric" : "verdict",
        title: numeric ? "восприятие безопасности" : "Pro-feminist",
        score: numeric ? 62 : nil, description: nil, imageUrl: nil
    )
    return TestResult(
        testVersion: 1, locale: "en", attemptId: 1, testId: 1,
        testTitle: numeric ? "The Victim Mindset" : "How supportive are you of feminist ideas?",
        completedAt: Date(), scores: scores, result: outcome
    )
}

#Preview("Numeric") {
    TestResultView(result: sampleResult(numeric: true), analysis: .loading,
                   onRetry: {}, onExit: {}, onRestart: {})
}

#Preview("Verdict") {
    TestResultView(result: sampleResult(numeric: false),
                   analysis: .ready("Your answers suggest you value equal access to education and work."),
                   onRetry: {}, onExit: {}, onRestart: {})
}
#endif
