import SwiftUI
import SafariServices

@main
struct DnevnikVZLApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showingLoginInfo = false
    @State private var accent = Color(red: 0.68, green: 0.43, blue: 0.96)

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.035, green: 0.025, blue: 0.07),
                                    Color(red: 0.12, green: 0.055, blue: 0.19)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            TabView(selection: $selectedTab) {
                HomeView(accent: accent, showingLoginInfo: $showingLoginInfo)
                    .tabItem { Label("Главная", systemImage: "house.fill") }
                    .tag(0)
                ScheduleView(accent: accent)
                    .tabItem { Label("Уроки", systemImage: "book.closed.fill") }
                    .tag(1)
                SchoolView(accent: accent)
                    .tabItem { Label("Школа", systemImage: "building.2.fill") }
                    .tag(2)
                PortfolioView(accent: accent)
                    .tabItem { Label("Портфолио", systemImage: "trophy.fill") }
                    .tag(3)
                CustomizeView(accent: $accent)
                    .tabItem { Label("Стиль", systemImage: "paintpalette.fill") }
                    .tag(4)
            }
            .tint(accent)
        }
        .preferredColorScheme(.dark)
        .alert("Подключение mos.ru", isPresented: $showingLoginInfo) {
            Button("Открыть mos.ru") {
                if let url = URL(string: "https://www.mos.ru/") {
                    UIApplication.shared.open(url)
                }
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Откроется официальный сайт mos.ru. Демоверсия пока не получает школьные данные: для этого нужен разрешённый API МЭШ и безопасная авторизация.")
        }
    }
}

struct GlassCard<Content: View>: View {
    var content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(16)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.13), lineWidth: 1))
    }
}

struct Screen<Content: View>: View {
    let title: String
    var content: Content
    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title; self.content = content()
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) { content }
                    .padding()
            }
            .background(Color.clear)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct HomeView: View {
    let accent: Color
    @Binding var showingLoginInfo: Bool

    var body: some View {
        Screen("Дневник ВЗЛ") {
            VStack(spacing: 14) {
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(accent)
                Text("Твой школьный день")
                    .font(.title2.bold())
                Text("Расписание, звонки и достижения — в одном месте")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Button { showingLoginInfo = true } label: {
                    Label("Войти через mos.ru", systemImage: "person.crop.circle")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(accent.gradient, in: Capsule())
                        .foregroundStyle(.white)
                }
                Text("Демонстрационный режим")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Следующий звонок", systemImage: "bell.badge.fill")
                        .foregroundStyle(accent)
                    Text("Нет подключённого расписания")
                        .font(.headline)
                    Text("После появления официального доступа здесь будет время до звонка.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            GlassCard {
                Label("Быстрый доступ", systemImage: "sparkles")
                    .font(.headline)
                    .foregroundStyle(accent)
                Text("Открой вкладки ниже, чтобы посмотреть макеты разделов приложения.")
                    .foregroundStyle(.secondary)
                    .font(.subheadline)
            }
        }
    }
}

struct ScheduleView: View {
    let accent: Color
    private let lessons = [
        ("08:30", "Математика", "45 минут"),
        ("09:25", "Русский язык", "45 минут"),
        ("10:20", "История", "45 минут"),
        ("11:15", "Английский язык", "45 минут"),
        ("12:10", "Информатика", "45 минут")
    ]
    var body: some View {
        Screen("Расписание") {
            GlassCard {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Сегодня").font(.headline)
                    Text("Это пример расписания — не реальные данные школы.")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            ForEach(Array(lessons.enumerated()), id: \.offset) { index, lesson in
                HStack(spacing: 14) {
                    Text(lesson.0).font(.subheadline.monospacedDigit()).foregroundStyle(accent)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(lesson.1).font(.headline)
                        Text(lesson.2 + (index < lessons.count - 1 ? "  ·  перемена 10 минут" : ""))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                }
                .padding(15)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
            }
        }
    }
}

struct SchoolView: View {
    let accent: Color
    var body: some View {
        Screen("Школа") {
            GlassCard {
                Label("Информация о школе", systemImage: "building.2.fill")
                    .font(.headline).foregroundStyle(accent)
                Text("После подключения официального источника здесь появятся название школы, класс и другая доступная информация.")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            GlassCard {
                Label("Пока нет данных", systemImage: "info.circle")
                    .foregroundStyle(accent)
                Text("Демо-версия не запрашивает и не хранит пароль от mos.ru.")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}

struct PortfolioView: View {
    let accent: Color
    var body: some View {
        Screen("Портфолио") {
            GlassCard {
                Image(systemName: "trophy.fill").font(.largeTitle).foregroundStyle(accent)
                Text("Твои достижения").font(.title3.bold())
                Text("Раздел подготовлен для отображения достижений из официального школьного источника, когда доступ будет настроен.")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            GlassCard {
                Text("Пока портфолио пустое").font(.headline)
                Text("Здесь будут награды, проекты и результаты.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

struct CustomizeView: View {
    @Binding var accent: Color
    private let colors: [(String, Color)] = [
        ("Фиолетовый", Color(red: 0.68, green: 0.43, blue: 0.96)),
        ("Синий", .blue), ("Розовый", .pink), ("Бирюзовый", .teal),
        ("Красный", .red), ("Золотой", .orange)
    ]
    var body: some View {
        Screen("Кастомизация") {
            GlassCard {
                Text("Цвет интерфейса").font(.headline)
                ForEach(colors, id: \.0) { item in
                    Button { accent = item.1 } label: {
                        HStack {
                            Circle().fill(item.1).frame(width: 24, height: 24)
                            Text(item.0).foregroundStyle(.primary)
                            Spacer()
                            if accent == item.1 { Image(systemName: "checkmark").foregroundStyle(item.1) }
                        }
                        .padding(.vertical, 6)
                    }
                }
            }
            GlassCard {
                Text("Иконка приложения").font(.headline)
                Text("Выбор альтернативных иконок можно добавить на этапе сборки в Xcode.")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}
