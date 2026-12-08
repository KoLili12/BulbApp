//
//  TestsCatalogViewModel.swift
//  BulbApp
//

import SwiftUI

/// Каталог тестов: первая страница и поиск по названию с небольшой задержкой.
@MainActor
@Observable
final class TestsCatalogViewModel {
    enum State: Equatable {
        case loading
        case loaded
        case failed(String)
    }

    private(set) var tests: [TestSummary] = []
    private(set) var state: State = .loading
    var query = "" {
        didSet { if query != oldValue { scheduleSearch() } }
    }

    private let service: TestsService
    private var searchTask: Task<Void, Never>?
    private static let pageSize = 50

    init(service: TestsService) {
        self.service = service
    }

    func load() async {
        await fetch(query: query)
    }

    private func scheduleSearch() {
        searchTask?.cancel()
        let query = query
        searchTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            await self?.fetch(query: query)
        }
    }

    private func fetch(query: String) async {
        if tests.isEmpty { state = .loading }
        do {
            let page = try await service.search(query: query, limit: Self.pageSize, offset: 0)
            guard !Task.isCancelled, query == self.query else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                tests = page.tests
                state = .loaded
            }
        } catch is CancellationError {
        } catch {
            guard query == self.query else { return }
            state = .failed(error.localizedDescription)
        }
    }
}
