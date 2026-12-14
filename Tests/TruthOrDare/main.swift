// swiftc BulbApp/Models/{Card,CardType,TouchChallenge}.swift Tests/TruthOrDare/main.swift -o /tmp/tod-check && /tmp/tod-check
import Foundation

let decoder = JSONDecoder()
decoder.keyDecodingStrategy = .convertFromSnakeCase

func challenge(seconds: Int?, image: Bool) throws -> TouchChallenge {
    var payload: [String: Any] = [
        "id": UUID().uuidString, "type": 2, "text": "Test card", "intensity": 1
    ]
    if let seconds { payload["duration"] = seconds }
    if image { payload["media_url"] = "https://example.org/photo.jpg" }
    let data = try JSONSerialization.data(withJSONObject: payload)
    return TouchChallenge(card: try decoder.decode(Card.self, from: data))
}

for seconds: Int? in [nil, 0, 1, 17, 75, 65535] {
    for image in [true, false] {
        let item = try challenge(seconds: seconds, image: image)
        precondition(item.duration == (seconds ?? 0))
        precondition((item.image != nil) == image)
    }
}
for invalid in [-1, 65536] {
    do {
        _ = try challenge(seconds: invalid, image: false)
        fatalError("Invalid duration accepted")
    } catch is DecodingError {}
}
print("PASS: Truth or Dare timer and photo combinations")
