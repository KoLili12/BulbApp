import SwiftUI

struct PsychologicalProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var model: PsychologicalProfileViewModel
    @State private var revealed = false

    init(service: PsychologicalProfileService) {
        _model = State(initialValue: PsychologicalProfileViewModel(service: service))
    }

    private var language: TestLanguage { TestLanguage(locale) }
    private var ru: Bool { language.locale == "ru" }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { dismiss() } label: {
                    Label(ru ? "Профиль" : "Profile", systemImage: "chevron.backward")
                        .font(.body)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                Spacer()
            }.padding(.horizontal, 20)

            ScrollView {
                VStack(spacing: 14) {
                    Text(ru ? "Психологический профиль" : "Psychological profile")
                        .figmaSFPro(size: 28, weight: .bold)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    if let profile = model.profile {
                        traits(profile)
                        description(profile)
                    } else if model.error == nil {
                        ProgressView().tint(.startAccent)
                    }
                    if let error = model.error {
                        Text(error).font(.subheadline).multilineTextAlignment(.center)
                        Button(ru ? "Обновить" : "Reload") { Task { await model.load(language) } }
                            .tint(.startAccent)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 6)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .refreshable { await model.load(language) }
        }
        .foregroundStyle(Color.text)
        .background(Color.backMain.ignoresSafeArea())
        .background { InteractiveBack() }
        .task(id: language) { await model.load(language) }
        .task(id: scenePhase == .active ? model.profile?.refreshStatus : nil) {
            while scenePhase == .active, let profile = model.profile, profile.updating {
                let scheduled = profile.refreshStatus == "scheduled"
                let delay = scheduled ? min(60, max(10, profile.refreshAt?.timeIntervalSinceNow ?? 30)) : 5
                do { try await Task.sleep(for: .seconds(delay)) } catch { return }
                await model.load(language)
                if model.error != nil { return }
            }
        }
    }

    private func traits(_ profile: PsychologicalProfile) -> some View {
        let count = profile.axes.filter(\.visible).count
        return VStack(spacing: 12) {
            if count < profile.axes.count {
                Text(ru ? "Открыто \(count) из \(profile.axes.count)" : "\(count) of \(profile.axes.count) traits revealed")
                    .font(.headline).foregroundStyle(Color.startAccent)
            }
            VStack(spacing: 14) {
                ForEach(profile.axes) { axis in
                    trait(axis)
                }
            }
            .padding(20)
            .background(TestResultCardBackground())
            .onAppear {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.65)) { revealed = true }
            }

            if count < profile.axes.count {
                Text(ru ? "Для каждой черты нужны ответы на четыре связанных с ней вопроса. Они могут встречаться в разных тестах." :
                        "Each trait appears after you answer four questions linked to it. They can come from different tests.")
                    .font(.subheadline).foregroundStyle(Color.text.opacity(0.65))
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func trait(_ axis: PsychologicalProfile.Axis) -> some View {
        let titles = ru
            ? ["E": "Общительность", "A": "Отзывчивость", "C": "Организованность", "N": "Эмоциональная чувствительность", "O": "Любознательность"]
            : ["E": "Sociability", "A": "Consideration", "C": "Organization", "N": "Emotional sensitivity", "O": "Curiosity"]
        let colors = ["E": "BDE0FE", "A": "CDB4DB", "C": "CCD5AE", "N": "D4A373", "O": "FFD670"]
        let levels = ru ? ["Очень низкая", "Низкая", "Средняя", "Высокая", "Очень высокая"]
                        : ["Very low", "Low", "Moderate", "High", "Very high"]
        let rank = axis.rank
        let filled = rank ?? min(axis.n, 4)
        return VStack(spacing: 7) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(titles[axis.axis] ?? axis.axis)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if let rank {
                    Text(levels[rank - 1])
                } else if !axis.visible {
                    Label("\(axis.n)/4", systemImage: "lock.fill")
                        .foregroundStyle(Color.text.opacity(0.6))
                        .accessibilityLabel(ru ? "Ответов \(axis.n) из 4" : "\(axis.n) of 4 answers")
                } else {
                    Text("—")
                }
            }
            .figmaSFPro(size: 14, weight: .medium)
            HStack(spacing: 4) {
                ForEach(0..<(axis.visible ? 5 : 4), id: \.self) { i in
                    Capsule()
                        .fill(revealed && i < filled && (!axis.visible || rank != nil)
                              ? Color(hex: colors[axis.axis] ?? "CDB4DB") : Color.text.opacity(0.09))
                }
            }
            .frame(height: 12)
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private func description(_ profile: PsychologicalProfile) -> some View {
        let text = profile.explanation?.body
        let busy = model.generating || profile.refreshStatus == "generating"
        return VStack(spacing: 14) {
            Text(ru ? "О вас" : "About you")
                .figmaSFPro(size: 18, weight: .semibold)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 16) {
                if let text {
                    Text(text).textSelection(.enabled)
                }
                if busy {
                    AnalysisWave(message: ru ? "Составляем описание…" : "Preparing your profile…")
                } else if profile.refreshStatus == "scheduled" {
                    Text(ru ? "Описание обновится автоматически." : "Your profile will update automatically.")
                } else if profile.refreshStatus == "monthly_limit" {
                    if let date = profile.freeMonthly?.resetsAt {
                        let day = date.formatted(date: .abbreviated, time: .omitted)
                        Text(ru ? "Новое описание будет доступно \(day)." : "Your next description will be available on \(day).")
                    } else {
                        Text(ru ? "Лимит описаний на этот месяц исчерпан." : "Monthly description limit reached.")
                    }
                } else if profile.refreshStatus == "ready" && !model.insufficientData {
                    if text == nil {
                        Text(ru ? "ИИ составит описание по вашим ответам и наблюдениям из тестов." :
                                "AI can summarize patterns in your answers and past test reviews.")
                    }
                    TestActionButton(title: text == nil ? (ru ? "Создать описание" : "Generate description")
                                     : (ru ? "Обновить описание" : "Update description")) {
                        Task { await model.generate(language) }
                    }.disabled(model.loading)
                } else if text == nil || model.insufficientData {
                    Text(ru ? "Пока мало данных. Пройдите ещё один тест, чтобы дополнить профиль." :
                            "There’s not enough data yet. Take another test to build your profile.")
                }
            }
            .figmaSFPro(size: 16, weight: .medium)
            .foregroundStyle(Color.text.opacity(0.76))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(TestResultCardBackground(depth: 2))
        }
    }
}

#Preview {
    PsychologicalProfileView(service: MockProfileService())
}
