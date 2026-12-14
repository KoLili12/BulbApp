//
//  CodeNamesWords.swift
//  BulbApp
//

import Foundation

/// Локальные наборы слов для игры на ассоциации. Пока сервера для этой игры нет,
/// слова лежат в приложении; язык выбирается по языку устройства (ru, иначе en).
/// Слова — простые существительные, у которых много ассоциаций.
enum CodeNamesWords {
    enum Language {
        case en, ru

        static var current: Language {
            CardLocale.current == .ru ? .ru : .en
        }
    }

    static func words(for language: Language) -> [String] {
        switch language {
        case .en: english
        case .ru: russian
        }
    }

    /// Случайные разные слова для одной партии.
    static func pick<R: RandomNumberGenerator>(
        _ count: Int = CodeNamesGame.cardCount,
        language: Language = .current,
        using rng: inout R
    ) -> [String] {
        Array(Set(words(for: language)).shuffled(using: &rng).prefix(count))
    }

    static func pick(_ count: Int = CodeNamesGame.cardCount, language: Language = .current) -> [String] {
        var rng = SystemRandomNumberGenerator()
        return pick(count, language: language, using: &rng)
    }

    static let english = [
        "weather", "party", "baby", "night", "thing", "smile", "basement", "funny", "girl", "phone",
        "mental", "unwell", "cigarette", "regret", "plans", "life", "rhythm", "lover", "romance", "light",
        "record", "earrings", "heart", "bed", "ocean", "mirror", "secret", "kiss", "winter", "money",
        "dream", "coffee", "dance", "ghost", "fire", "letter", "window", "key", "storm", "moon",
        "music", "summer", "wedding", "school", "doctor", "train", "island", "garden", "crown", "shadow",
        "candle", "bridge", "camera", "pizza", "teacher", "forest", "ticket", "wolf", "glass", "ring",
        "jacket", "river", "star", "rain", "mask", "cake", "sugar", "game", "puzzle", "tattoo",
        "holiday", "border", "bottle", "piano", "rocket", "nurse", "queen", "king", "angel", "devil",
        "virus", "battery", "screen", "honey", "pillow", "blanket", "beach", "desert", "mountain", "cloud",
        "silence", "noise", "memory", "past", "future", "flower", "poison", "lie", "truth", "promise",
        "jealousy", "crush", "ex", "date", "breakfast", "midnight", "sunrise", "photo", "song", "movie",
        "hero", "villain", "spy", "detective", "prison", "castle", "museum", "library", "hospital", "airport",
        "circus", "clown", "magic", "wish", "luck", "fear", "anger", "joy", "tears", "laugh",
        "diamond", "gold", "paper", "fashion", "makeup", "perfume", "shoes", "hat", "boss", "office"
    ]

    static let russian = [
        "погода", "вечеринка", "малыш", "ночь", "вещь", "улыбка", "подвал", "шутка", "девушка", "телефон",
        "нервы", "простуда", "сигарета", "сожаление", "планы", "жизнь", "ритм", "любовник", "роман", "свет",
        "запись", "серьги", "сердце", "кровать", "океан", "зеркало", "секрет", "поцелуй", "зима", "деньги",
        "мечта", "кофе", "танец", "призрак", "огонь", "письмо", "окно", "ключ", "буря", "луна",
        "музыка", "лето", "свадьба", "школа", "врач", "поезд", "остров", "сад", "корона", "тень",
        "свеча", "мост", "камера", "пицца", "учитель", "лес", "билет", "волк", "стекло", "кольцо",
        "куртка", "река", "звезда", "дождь", "маска", "торт", "сахар", "игра", "пазл", "татуировка",
        "отпуск", "граница", "бутылка", "пианино", "ракета", "медсестра", "королева", "король", "ангел", "чёрт",
        "вирус", "батарейка", "экран", "мёд", "подушка", "одеяло", "пляж", "пустыня", "гора", "облако",
        "тишина", "шум", "память", "прошлое", "будущее", "цветок", "яд", "ложь", "правда", "обещание",
        "ревность", "симпатия", "бывший", "свидание", "завтрак", "полночь", "рассвет", "фото", "песня", "фильм",
        "герой", "злодей", "шпион", "сыщик", "тюрьма", "замок", "музей", "библиотека", "больница", "аэропорт",
        "цирк", "клоун", "магия", "желание", "удача", "страх", "злость", "радость", "слёзы", "смех",
        "бриллиант", "золото", "бумага", "мода", "макияж", "духи", "туфли", "шляпа", "начальник", "офис"
    ]
}
