//
//  MainHeroCarousel.swift
//  BulbApp
//
//  Created by Николай Жирнов on 22.09.2026.
//

import SwiftUI

/// Слайд шапки главной: картинка на всю ширину и заголовок поверх неё.
struct MainHeroSlide: Identifiable {
    let id: Int
    let image: ImageResource
    let title: String
    var titleFont: Font
    var titleShadow: Color?
    var titleWidth: CGFloat
    /// Кроп картинки из макета: масштаб поверх `scaledToFill` и сдвиг по вертикали.
    var imageScale: CGFloat = 1
    var imageOffsetY: CGFloat = 0

    static let all: [MainHeroSlide] = [
        MainHeroSlide(
            id: 0,
            image: .mainImage1,
            title: "What's your\nvillain era rating?",
            titleFont: .heroDisplay(size: 26),
            titleShadow: Color(hex: "C40042"),
            titleWidth: 365,
            imageScale: 1.06,
            imageOffsetY: 41
        ),
        MainHeroSlide(
            id: 1,
            image: .mainImage2,
            title: "What is the likelihood that you will be replaced by AI?",
            titleFont: .system(size: 24, weight: .bold),
            titleShadow: nil,
            titleWidth: 314,
            imageScale: 1.34,
            imageOffsetY: -51
        )
    ]
}

extension Font {
    /// Дисплейный шрифт заголовка. В макете это Benzin-Bold — пока файл шрифта
    /// не добавлен в проект, подставляем ближайший системный.
    static func heroDisplay(size: CGFloat) -> Font {
        UIFont(name: "Benzin-Bold", size: size) != nil
            ? .custom("Benzin-Bold", size: size, relativeTo: .title2)
            : .system(size: size, weight: .heavy, design: .rounded)
    }
}

/// Карусель шапки главной: слайды сменяются сами раз в `slideDuration`,
/// индикатор снизу заполняется по мере показа текущего слайда.
struct MainHeroCarousel: View {
    let slides: [MainHeroSlide]
    var slideDuration: TimeInterval = 3
    /// На сколько пунктов картинка уходит под белую подложку —
    /// в макете её скруглённые углы вырезаны прямо из фото.
    var bottomOverlap: CGFloat = 0

    @State private var currentIndex = 0
    @State private var fill: CGFloat = 0

    /// Отступ индикатора от низа картинки (без учёта перекрытия подложкой).
    private let indicatorBottomInset: CGFloat = 14
    private let indicatorHeight: CGFloat = 7
    private let titleSpacing: CGFloat = 7

    var body: some View {
        ZStack(alignment: .bottom) {
            GeometryReader { proxy in
                ScrollView(.horizontal) {
                    HStack(spacing: 0) {
                        ForEach(Array(slides.enumerated()), id: \.element.id) { index, slide in
                            slideView(slide)
                                .frame(width: proxy.size.width, height: proxy.size.height)
                                .id(index)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollIndicators(.hidden)
                .scrollTargetBehavior(.paging)
                .scrollPosition(id: Binding(
                    get: { currentIndex },
                    set: { if let index = $0 { currentIndex = index } }
                ))
            }

            HeroPageIndicator(pageCount: slides.count, currentIndex: currentIndex, fill: fill)
                .padding(.bottom, indicatorBottomInset + bottomOverlap)
                .allowsHitTesting(false)
        }
        .clipped()
        .task(id: currentIndex) {
            guard slides.count > 1 else { return }

            var reset = Transaction()
            reset.disablesAnimations = true
            withTransaction(reset) { fill = 0 }
            withAnimation(.linear(duration: slideDuration)) { fill = 1 }

            try? await Task.sleep(for: .seconds(slideDuration))
            guard !Task.isCancelled else { return }

            withAnimation { currentIndex = (currentIndex + 1) % slides.count }
        }
    }

    /// Один слайд: картинка, затемнение, размытие низа и заголовок —
    /// всё едет вместе при листании.
    private func slideView(_ slide: MainHeroSlide) -> some View {
        ZStack(alignment: .bottom) {
            // Картинка лежит в overlay, иначе её натуральный размер растянул бы
            // ZStack и утащил заголовок с индикатором вниз за пределы экрана.
            Color.clear
                .overlay {
                    Image(slide.image)
                        .resizable()
                        .scaledToFill()
                        .scaleEffect(slide.imageScale)
                        .offset(y: slide.imageOffsetY)
                }
                .clipped()

            // Затемнение под заголовком: в макете градиент высотой 233,
            // нижние 44 пункта уходят под белую подложку.
            LinearGradient(
                colors: [.black.opacity(0), .black.opacity(0.9)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 233)
            .offset(y: 44 - bottomOverlap)

            // Размытие нижней части картинки (backdrop-blur в макете).
            Rectangle()
                .fill(.ultraThinMaterial)
                .mask(
                    LinearGradient(
                        colors: [.black.opacity(0), .black],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: 200)
                .offset(y: 38 - bottomOverlap)

            Text(slide.title)
                .font(slide.titleFont)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .frame(width: slide.titleWidth)
                .shadow(color: slide.titleShadow ?? .clear, radius: 0, x: 2, y: 2)
                .padding(.bottom, indicatorBottomInset + indicatorHeight + titleSpacing + bottomOverlap)
        }
        .clipped()
        .allowsHitTesting(false)
    }
}

/// Индикатор слайдов: активный — «пузырь», который заполняется белым,
/// остальные — полупрозрачные точки.
struct HeroPageIndicator: View {
    let pageCount: Int
    let currentIndex: Int
    let fill: CGFloat

    private let dotSize: CGFloat = 7
    private let activeWidth: CGFloat = 19

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<pageCount, id: \.self) { index in
                if index == currentIndex {
                    ZStack(alignment: .leading) {
                        Capsule().fill(.white.opacity(0.4))
                        Capsule()
                            .fill(.white)
                            .frame(width: activeWidth * min(max(fill, 0), 1))
                    }
                    .frame(width: activeWidth, height: dotSize)
                } else {
                    Circle()
                        .fill(.white.opacity(0.4))
                        .frame(width: dotSize, height: dotSize)
                }
            }
        }
    }
}

#Preview {
    MainHeroCarousel(slides: MainHeroSlide.all)
        .frame(height: 485)
        .ignoresSafeArea(edges: .top)
}
