//
//  TestResultView.swift
//  BulbApp
//

import SwiftUI

/// Результат теста по макету «Result»: название, дата, вывод по главной шкале,
/// столбики по всем шкалам и подробный разбор (листается, если разборов несколько).
struct TestResultView: View {
    let result: TestResult
    let onExit: () -> Void
    let onRestart: () -> Void

    @State private var analysisPage: String?

    /// Отступы из макета (iPhone 15 Pro: безопасная зона сверху — 59, снизу — 34).
    private enum Layout {
        static let horizontalPadding: CGFloat = 30
        static let headerTop: CGFloat = -1          // «Exit» на 58
        static let headerToTitle: CGFloat = 18      // заголовок на 95
        static let titleWidth: CGFloat = 343
        static let titleToDate: CGFloat = 24
        static let dateToResult: CGFloat = 18
        static let resultToVerdict: CGFloat = 6
        static let verdictToSection: CGFloat = 34
        static let sectionToCard: CGFloat = 14
        static let cardToSection: CGFloat = 30
        static let buttonHeight: CGFloat = 52
        static let fadeHeight: CGFloat = 162
    }

    /// Шкалы с разбором — от самой высокой к самой низкой.
    private var analyses: [TestScore] {
        result.scores
            .filter { !($0.description ?? "").isEmpty }
            .sorted { $0.normalizedScore > $1.normalizedScore }
    }

    private var verdict: String {
        guard let top = result.topScore else { return "" }
        if let verdict = top.verdict, !verdict.isEmpty { return verdict }
        return top.title
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HStack {
                    TestExitButton(action: onExit)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, Layout.headerTop)

                Text(result.testTitle)
                    .figmaSFPro(size: 28, weight: .bold)
                    .foregroundStyle(Color.text)
                    .multilineTextAlignment(.center)
                    .frame(width: Layout.titleWidth)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Layout.headerToTitle)

                Text(Self.dateText(result.completedAt))
                    .figmaSFPro(size: 14, weight: .medium)
                    .foregroundStyle(Color.text.opacity(0.75))
                    .padding(.top, Layout.titleToDate)

                sectionTitle("Result")
                    .padding(.top, Layout.dateToResult)

                Text(verdict)
                    .font(.resultVerdict(size: 32))
                    .foregroundStyle(Color.startAccent)
                    .shadow(color: .black, radius: 0, x: 1, y: 0)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .lineLimit(2)
                    .padding(.horizontal, Layout.horizontalPadding)
                    .padding(.top, Layout.resultToVerdict)

                sectionTitle("Profile by scale")
                    .padding(.top, Layout.verdictToSection)

                TestScaleChart(scores: result.scores)
                    .padding(.horizontal, Layout.horizontalPadding)
                    .padding(.top, Layout.sectionToCard)

                if !analyses.isEmpty {
                    sectionTitle("Detailed analysis")
                        .padding(.top, Layout.cardToSection)

                    analysisPager
                        .padding(.top, Layout.sectionToCard)
                }
            }
            // Место под кнопку и дымку, чтобы конец разбора можно было дочитать.
            .padding(.bottom, Layout.fadeHeight)
        }
        .scrollIndicators(.hidden)
        .background(Color.backMain.ignoresSafeArea())
        .overlay(alignment: .bottom) { bottomBar }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .figmaSFPro(size: 16, weight: .semibold)
            .foregroundStyle(Color.text)
    }

    // MARK: - Analysis

    private var analysisPager: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: Layout.horizontalPadding) {
                ForEach(analyses) { score in
                    TestAnalysisCard(text: score.description ?? "")
                        // Ширина уже за вычетом contentMargins.
                        .containerRelativeFrame(.horizontal)
                        .id(score.key)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, Layout.horizontalPadding, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $analysisPage)
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }

    // MARK: - Bottom

    private var bottomBar: some View {
        VStack(spacing: 11) {
            if analyses.count > 1 {
                TestPageDots(
                    count: analyses.count,
                    current: analyses.firstIndex { $0.key == analysisPage } ?? 0
                )
            }

            Button(action: onRestart) {
                Text("start again")
                    .font(.custom("Arial", size: 19).weight(.bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: Layout.buttonHeight)
                    .background {
                        Capsule()
                            .fill(Color.startAccent)
                            .shadow(color: .black.opacity(0.15), radius: 7.5, x: 0, y: 4)
                            .glossyInnerShadows(Capsule(), depth: 4)
                    }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Layout.horizontalPadding)
            .padding(.bottom, 4)
        }
        .frame(maxWidth: .infinity)
        .background(alignment: .bottom) {
            LinearGradient(
                stops: [
                    .init(color: Color.backMain.opacity(0), location: 0),
                    .init(color: Color.backMain.opacity(0.9), location: 0.38),
                    .init(color: Color.backMain, location: 0.93)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: Layout.fadeHeight)
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)
        }
    }

    /// «8 dec»: день и месяц коротко, строчными.
    static func dateText(_ date: Date) -> String {
        dateFormatter.string(from: date).lowercased()
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "d MMM"
        return formatter
    }()
}

// MARK: - Components

/// Серая карточка с объёмом из макета (`TouchCard`): радиус 32, фон #F7F7F7.
private struct TestResultCardBackground: View {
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

/// Карточка подробного разбора: SF Pro Medium 16 с прозрачностью 0.7.
private struct TestAnalysisCard: View {
    let text: String

    var body: some View {
        Text(text)
            .figmaSFPro(size: 16, weight: .medium)
            .foregroundStyle(Color.text.opacity(0.7))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 20)
            .padding(.bottom, 20)
            .padding(.leading, 24)
            .padding(.trailing, 15)
            .background(TestResultCardBackground(depth: 2))
    }
}

/// Столбики по шкалам и легенда, как «Profile by scale» в макете.
struct TestScaleChart: View {
    let scores: [TestScore]

    /// Пастельная палитра из макета; если шкал больше пяти — продолжаем похожими цветами.
    static let palette: [Color] = [
        "CDB4DB", "BDE0FE", "CCD5AE", "D4A373", "FFD670",
        "FFAFCC", "A2D2FF", "B5E48C", "F4A261", "90E0EF",
        "E9C46A", "C8B6FF", "FFC8DD", "A7C957", "E5989B", "9AD1D4"
    ].map { Color(hex: $0) }

    /// Размеры из макета: карточка 333 × 256, столбик 24 × (5 + балл).
    private enum Layout {
        static let topPadding: CGFloat = 30
        static let sidePadding: CGFloat = 30
        static let barCenterInset: CGFloat = 42
        static let barWidth: CGFloat = 24
        static let maxBarHeight: CGFloat = 105
        static let minBarHeight: CGFloat = 5
        static let valueToBar: CGFloat = 4
        static let chartToLegend: CGFloat = 26
        static let bottomPadding: CGFloat = 30
        static let legendLeading: CGFloat = 31
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.chartToLegend) {
            bars
                .frame(height: 17 + Layout.valueToBar + Layout.maxBarHeight)

            TestLegendLayout(horizontalSpacing: 20, verticalSpacing: 12) {
                ForEach(Array(scores.enumerated()), id: \.element.id) { index, score in
                    HStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(color(at: index))
                            .frame(width: 12, height: 12)
                        Text(score.title)
                            .figmaSFPro(size: 13, weight: .medium)
                            .foregroundStyle(Color.text)
                            .lineLimit(1)
                    }
                }
            }
            .padding(.horizontal, Layout.legendLeading - Layout.sidePadding)
        }
        .padding(.top, Layout.topPadding)
        .padding(.bottom, Layout.bottomPadding)
        .padding(.horizontal, Layout.sidePadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TestResultCardBackground())
        .accessibilityElement(children: .combine)
    }

    private func color(at index: Int) -> Color {
        Self.palette[index % Self.palette.count]
    }

    private var bars: some View {
        GeometryReader { proxy in
            // Центры столбиков: первый — в 42 от края карточки, последний — в 42 от другого.
            let inset = Layout.barCenterInset - Layout.sidePadding
            let span = proxy.size.width - inset * 2
            let step = scores.count > 1 ? span / CGFloat(scores.count - 1) : 0
            let barWidth = min(Layout.barWidth, scores.count > 1 ? step * 0.8 : Layout.barWidth)

            ForEach(Array(scores.enumerated()), id: \.element.id) { index, score in
                let value = min(max(score.normalizedScore, 0), 100)
                let height = Layout.minBarHeight + (Layout.maxBarHeight - Layout.minBarHeight) * value / 100
                let centerX = scores.count > 1 ? inset + step * CGFloat(index) : proxy.size.width / 2

                VStack(spacing: Layout.valueToBar) {
                    Text("\(Int(value.rounded()))")
                        .figmaSFPro(size: 14, weight: .semibold)
                        .foregroundStyle(Color.text)
                        .fixedSize()
                    RoundedRectangle(cornerRadius: 6)
                        .fill(color(at: index))
                        .frame(width: barWidth, height: height)
                }
                .frame(width: max(barWidth, 30))
                .position(x: centerX, y: proxy.size.height - (height + Layout.valueToBar + 17) / 2)
            }
        }
    }
}

/// Легенда в строку с переносом: элементы идут слева направо и переходят на новую строку.
private struct TestLegendLayout: Layout {
    var horizontalSpacing: CGFloat
    var verticalSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(width: proposal.width ?? .infinity, subviews: subviews)
        let height = rows.reduce(0) { $0 + $1.height } + verticalSpacing * CGFloat(max(rows.count - 1, 0))
        let width = rows.map(\.width).max() ?? 0
        return CGSize(width: proposal.width ?? width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(width: bounds.width, subviews: subviews) {
            var x = bounds.minX
            for index in row.indices {
                let size = subviews[index].sizeThatFits(.unspecified)
                subviews[index].place(at: CGPoint(x: x, y: y + (row.height - size.height) / 2), proposal: .unspecified)
                x += size.width + horizontalSpacing
            }
            y += row.height + verticalSpacing
        }
    }

    private struct Row {
        var indices: [Int] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrange(width: CGFloat, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var row = Row()
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            let needed = row.indices.isEmpty ? size.width : row.width + horizontalSpacing + size.width
            if needed > width, !row.indices.isEmpty {
                rows.append(row)
                row = Row()
            }
            row.width = row.indices.isEmpty ? size.width : row.width + horizontalSpacing + size.width
            row.height = max(row.height, size.height)
            row.indices.append(index)
        }
        if !row.indices.isEmpty { rows.append(row) }
        return rows
    }
}

/// Точки страниц разбора: текущая — вытянутая плашка 19 × 7, остальные — точки 7 pt.
private struct TestPageDots: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(Color.black.opacity(0.4))
                    .frame(width: index == current ? 19 : 7, height: 7)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: current)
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

#Preview {
    TestResultView(
        result: TestResult(
            attemptId: 1,
            testId: 1,
            testTitle: "How supportive are you of feminist ideas?",
            completedAt: Date(),
            scores: [
                TestScore(key: "conservatism", title: "conservatism", normalizedScore: 8, verdict: nil, description: "Conservatives, or non-feminists, generally uphold traditional gender roles."),
                TestScore(key: "left", title: "left", normalizedScore: 100, verdict: "Pro-feminist", description: "Left feminism links gender inequality to economic structures."),
                TestScore(key: "radical", title: "radical", normalizedScore: 0, verdict: nil, description: nil),
                TestScore(key: "cultural", title: "cultural", normalizedScore: 56, verdict: nil, description: nil),
                TestScore(key: "justice", title: "justice", normalizedScore: 25, verdict: nil, description: nil)
            ]
        ),
        onExit: {},
        onRestart: {}
    )
}
