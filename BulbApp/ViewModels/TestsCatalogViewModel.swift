//
//  TestsCatalogViewModel.swift
//  BulbApp
//

import SwiftUI

/// Каталог тестов: постраничная загрузка и поиск по названию с небольшой задержкой.
@MainActor
@Observable
final class TestsCatalogViewModel {
    enum State: Equatable {
        case loading
        case loaded
        /// `kind` — если ошибку можно показать отдельным экраном (нет сети, 404, регион).
        case failed(String, kind: ErrorScreenKind?)
    }

    private(set) var tests: [TestSummary] = []
    private(set) var state: State = .loading
    private(set) var nextOffset: Int?
    private(set) var pageError: String?
    var query = ""

    private let service: TestsService
    private var generation = 0
    private var loadingPage = false
    private var language = TestLanguage()
    private var loadedQuery = ""
    private static let pageSize = 20

    init(service: TestsService) {
        self.service = service
    }

    func load(language: TestLanguage = TestLanguage(), debounce: Bool = false) async {
        generation += 1
        let request = generation
        let search = query
        self.language = language
        nextOffset = nil
        pageError = nil
        loadingPage = false
        if tests.isEmpty || state != .loaded { state = .loading }
        do {
            if debounce { try await Task.sleep(for: .milliseconds(300)) }
            let page = try await service.search(query: search, limit: Self.pageSize, offset: 0, language: language)
            guard request == generation, !Task.isCancelled, search == query else { return }
            loadedQuery = search
            withAnimation(.easeOut(duration: 0.2)) {
                tests = []
                append(page, offset: 0)
                state = .loaded
            }
        } catch {
            guard request == generation, !Task.isCancelled, search == query else { return }
            state = .failed(error.localizedDescription, kind: ErrorScreenKind(error: error))
        }
    }

    func loadMore() async {
        guard let offset = nextOffset, !loadingPage, query == loadedQuery else { return }
        let request = generation
        loadingPage = true
        defer { if request == generation { loadingPage = false } }
        do {
            let page = try await service.search(query: loadedQuery, limit: Self.pageSize, offset: offset, language: language)
            guard request == generation, !Task.isCancelled else { return }
            pageError = nil
            append(page, offset: offset)
        } catch {
            guard request == generation, !Task.isCancelled else { return }
            pageError = error.localizedDescription
        }
    }

    private func append(_ page: TestsPage, offset: Int) {
        var ids = Set(tests.map(\.id))
        tests.append(contentsOf: page.tests.filter { ids.insert($0.id).inserted })
        let end = offset + page.tests.count
        nextOffset = !page.tests.isEmpty && end < page.total ? end : nil
    }
}
