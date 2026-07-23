import SwiftUI
import Playgrounds

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            NestedPageTabDemo()
                .tabItem {
                    Label("Nested", systemImage: "rectangle.stack")
                }
            // Uncomment this to try to fix the bug
//                .ignoresSafeArea()

            DirectScrollDemo()
                .tabItem {
                    Label("Direct", systemImage: "rectangle")
                }

            NotesView()
                .tabItem {
                    Label("Notes", systemImage: "doc.text")
                }
        }
    }
}

private struct NestedPageTabDemo: View {
    @State private var pageIndex = 0

    private let pages = DemoPage.samplePages

    var body: some View {
        TabView(selection: $pageIndex) {
            ForEach(pages) { page in
                DemoScrollPage(page: page, titlePrefix: "Nested page")
                    .tag(page.index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .overlay(alignment: .bottom) {
            PageIndexControl(pageIndex: $pageIndex, pageCount: pages.count)
                .padding(.bottom, 18)
        }
        .navigationTitle("Nested")
    }
}

private struct DirectScrollDemo: View {
    var body: some View {
        DemoScrollPage(page: DemoPage.direct, titlePrefix: "Direct child")
    }
}

private struct DemoScrollPage: View {
    let page: DemoPage
    let titlePrefix: String

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HeaderBlock(page: page, titlePrefix: titlePrefix)

                ForEach(1...12, id: \.self) { item in
                    ContentBlock(index: item, color: page.color)
                }

                VStack(spacing: 10) {
                    Image(systemName: "arrow.down.to.line.compact")
                        .font(.system(size: 28, weight: .semibold))
                    Text("Bottom marker")
                        .font(.headline)
                    Text("In the direct tab this area can pass behind the root tab bar. In the nested page TabView case it exposes the clipping behavior.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .background(page.color.opacity(0.18), in: RoundedRectangle(cornerRadius: 8))
            }
            .padding(.horizontal, 20)
            .padding(.top, 28)
            .padding(.bottom, 110)
        }
        .scrollIndicators(.visible)
        .background(page.backgroundGradient)
    }
}

private struct HeaderBlock: View {
    let page: DemoPage
    let titlePrefix: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\(titlePrefix) \(page.displayIndex)")
                .font(.largeTitle.weight(.bold))
            Text(page.description)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct ContentBlock: View {
    let index: Int
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            Text("\(index)")
                .font(.headline.monospacedDigit())
                .frame(width: 42, height: 42)
                .background(color.opacity(0.22), in: Circle())

            VStack(alignment: .leading, spacing: 6) {
                Text("Scrollable row")
                    .font(.headline)
                Text("This row is part of tall ScrollView content used to verify how the root tab bar intersects with nested pages.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(.separator.opacity(0.45), lineWidth: 1)
        }
    }
}

private struct PageIndexControl: View {
    @Binding var pageIndex: Int
    let pageCount: Int

    var body: some View {
        HStack(spacing: 10) {
            Button {
                pageIndex = max(pageIndex - 1, 0)
            } label: {
                Image(systemName: "chevron.left")
            }
            .disabled(pageIndex == 0)

            HStack(spacing: 7) {
                ForEach(0..<pageCount, id: \.self) { index in
                    Circle()
                        .fill(index == pageIndex ? Color.primary : Color.secondary.opacity(0.35))
                        .frame(width: index == pageIndex ? 10 : 8, height: index == pageIndex ? 10 : 8)
                        .accessibilityLabel("Page \(index + 1)")
                }
            }
            .frame(width: 74)

            Button {
                pageIndex = min(pageIndex + 1, pageCount - 1)
            } label: {
                Image(systemName: "chevron.right")
            }
            .disabled(pageIndex == pageCount - 1)
        }
        .buttonStyle(.bordered)
        .padding(10)
        .background(.ultraThinMaterial, in: Capsule())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Page \(pageIndex + 1) of \(pageCount)")
    }
}

private struct NotesView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Reproduction Notes")
                    .font(.largeTitle.weight(.bold))

                NoteBlock(
                    title: "Nested tab hierarchy",
                    text: "Root TabView -> Nested tab -> page style TabView -> ScrollView. This is the path where the ScrollView content is clipped by the root tab bar area."
                )

                NoteBlock(
                    title: "Expected baseline",
                    text: "Root TabView -> Direct tab -> ScrollView. This shows the behavior expected from scroll content that can visually continue behind the root tab bar."
                )

                NoteBlock(
                    title: "Secondary symptom",
                    text: "Applying ignoresSafeArea to the page style TabView can introduce separate issues with the page selection binding and the custom page index overlay. This sample keeps the default layout so the clipping difference is isolated."
                )
            }
            .padding(20)
            .padding(.bottom, 80)
        }
    }
}

private struct NoteBlock: View {
    let title: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            Text(text)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct DemoPage: Identifiable {
    let index: Int
    let name: String
    let description: String
    let color: Color

    var id: Int { index }
    var displayIndex: Int { index + 1 }

    var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [color.opacity(0.22), .clear, color.opacity(0.12)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static let samplePages = [
        DemoPage(
            index: 0,
            name: "A",
            description: "Swipe horizontally or use the custom index control. Then scroll vertically to the bottom marker.",
            color: .teal
        ),
        DemoPage(
            index: 1,
            name: "B",
            description: "This page uses the same ScrollView structure so the nested page TabView is the meaningful difference.",
            color: .indigo
        ),
        DemoPage(
            index: 2,
            name: "C",
            description: "The bottom padding makes the tab bar intersection visible when comparing against the direct tab.",
            color: .pink
        )
    ]

    static let direct = DemoPage(
        index: 0,
        name: "Direct",
        description: "This ScrollView is placed directly inside the root TabView tab and serves as the expected behavior baseline.",
        color: .green
    )
}

#Preview {
    ContentView()
}

#Playground {
    _ = 1 + 2
}
