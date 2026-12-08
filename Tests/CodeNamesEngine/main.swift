// Тесты движка CodeNames без тестового таргета Xcode:
//   swiftc BulbApp/Models/CodeNames/*.swift BulbApp/Models/CardType.swift Tests/CodeNamesEngine/main.swift -o /tmp/cn && /tmp/cn
import Foundation

struct SplitMix64: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

var failures = 0
var checks = 0
func expect(_ condition: @autoclosure () -> Bool, _ message: String, line: Int = #line) {
    checks += 1
    if !condition() { failures += 1; print("FAIL line \(line): \(message)") }
}

let words = (1...24).map { "w\($0)" }
func makeGame(seed: UInt64 = 42, start: CodeNamesTeam = .green) -> CodeNamesGame {
    var rng = SplitMix64(state: seed)
    return CodeNamesGame(words: words, startingTeam: start, using: &rng)
}
func ids(_ g: CodeNamesGame, _ role: CodeNamesRole) -> [Int] {
    g.cards.filter { $0.role == role }.map(\.id)
}

// Раскладка
do {
    let g = makeGame()
    expect(g.cards.count == 24, "24 cards")
    expect(g.cards.map(\.word) == words, "words keep their order")
    expect(ids(g, .team(.purple)).count == 8, "8 purple")
    expect(ids(g, .team(.green)).count == 8, "8 green")
    expect(ids(g, .neutral).count == 7, "7 neutral")
    expect(ids(g, .assassin).count == 1, "1 assassin")
    expect(g.currentTeam == .green && !g.isOver && g.revealedThisTurn == 0, "initial state")
    expect(makeGame(seed: 7).cards.map(\.role) == makeGame(seed: 7).cards.map(\.role), "same seed — same key")
    expect(makeGame(seed: 7).cards.map(\.role) != makeGame(seed: 8).cards.map(\.role), "different seeds — different keys")
}

// Своё слово: ход продолжается
do {
    var g = makeGame()
    let own = ids(g, .team(.green))[0]
    expect(g.reveal(cardID: own) == .ownWord, "own word result")
    expect(g.currentTeam == .green && g.revealedThisTurn == 1, "turn continues, counter grows")
    expect(g.found(by: .green) == 1, "green found 1")
    expect(g.reveal(cardID: own) == nil, "same card twice is ignored")
    expect(g.reveal(cardID: 999) == nil, "unknown card is ignored")
}

// Нейтральное слово: ход переходит, счётчик сбрасывается
do {
    var g = makeGame()
    g.reveal(cardID: ids(g, .team(.green))[0])
    expect(g.reveal(cardID: ids(g, .neutral)[0]) == .neutral, "neutral result")
    expect(g.currentTeam == .purple && g.revealedThisTurn == 0, "turn passes to purple")
}

// Слово соперников: засчитывается им, ход переходит
do {
    var g = makeGame()
    expect(g.reveal(cardID: ids(g, .team(.purple))[0]) == .opponentWord, "opponent word result")
    expect(g.found(by: .purple) == 1 && g.found(by: .green) == 0, "point goes to purple")
    expect(g.currentTeam == .purple, "turn passes to purple")
}

// «Убийца»: команда проигрывает, дальше ходить нельзя
do {
    var g = makeGame()
    expect(g.reveal(cardID: ids(g, .assassin)[0]) == .assassin, "assassin result")
    expect(g.outcome == CodeNamesOutcome(winner: .purple, reason: .assassinRevealed), "green loses on assassin")
    expect(g.reveal(cardID: ids(g, .neutral)[0]) == nil, "no moves after game over")
    g.endTurn()
    expect(g.currentTeam == .green, "endTurn does nothing after game over")
}

// Все свои слова: победа
do {
    var g = makeGame()
    for id in ids(g, .team(.green)) { g.reveal(cardID: id) }
    expect(g.outcome == CodeNamesOutcome(winner: .green, reason: .allWordsFound), "green wins with 8 words")
}

// Соперник открыл последнее слово чужой команды — побеждает её хозяин
do {
    var g = makeGame()
    let purple = ids(g, .team(.purple))
    // Зелёные ходят и открывают фиолетовые слова: каждое передаёт ход, поэтому пропускаем ход фиолетовых.
    for id in purple {
        expect(g.currentTeam == .green, "green is guessing")
        g.reveal(cardID: id)
        if !g.isOver { g.endTurn() }
    }
    expect(g.outcome == CodeNamesOutcome(winner: .purple, reason: .allWordsFound), "purple wins by opponent's mistake")
}

// Пропуск хода
do {
    var g = makeGame(start: .purple)
    g.reveal(cardID: ids(g, .team(.purple))[0])
    g.endTurn()
    expect(g.currentTeam == .green && g.revealedThisTurn == 0, "skip turn passes and resets counter")
}

// Словари
do {
    for (name, list) in [("en", CodeNamesWords.english), ("ru", CodeNamesWords.russian)] {
        expect(Set(list).count == list.count, "\(name): no duplicate words")
        expect(list.count >= 100, "\(name): enough words for many games")
        expect(list.allSatisfy { !$0.isEmpty && $0 == $0.lowercased() }, "\(name): lowercase, non-empty")
    }
    var rng = SplitMix64(state: 1)
    let picked = CodeNamesWords.pick(language: .ru, using: &rng)
    expect(picked.count == 24 && Set(picked).count == 24, "pick gives 24 distinct words")
    _ = CodeNamesGame(words: picked, startingTeam: .purple, using: &rng)
}

print(failures == 0 ? "OK: \(checks) checks passed" : "FAILED: \(failures) of \(checks)")
exit(failures == 0 ? 0 : 1)
