import SwiftUI

// MARK: - Environment

private struct SyzygyThemeKey: EnvironmentKey {
    static let defaultValue = SyzygyTheme.default
}

private struct SyzygySystemThemesKey: EnvironmentKey {
    static let defaultValue = SyzygySystemThemes()
}

/// The themes used while following the system appearance.
struct SyzygySystemThemes: Equatable, Sendable {
    var light = SyzygyTheme.light
    var dark = SyzygyTheme.dark

    /// Turns a theme that follows the system into the one to draw with.
    /// Any other theme is returned unchanged.
    func resolve(_ theme: SyzygyTheme, for scheme: ColorScheme) -> SyzygyTheme {
        guard theme.colors == .default else { return theme }
        let system = scheme == .dark ? dark : light
        return theme == .default ? system : theme.with(colors: system.colors)
    }
}

extension EnvironmentValues {
    var syzygySystemThemes: SyzygySystemThemes {
        get { self[SyzygySystemThemesKey.self] }
        set { self[SyzygySystemThemesKey.self] = newValue }
    }
}

public extension EnvironmentValues {
    /// The current theme. When no theme is provided it follows the system
    /// appearance, using the provider's `lightTheme` and `darkTheme`.
    var syzygyTheme: SyzygyTheme {
        get { syzygySystemThemes.resolve(self[SyzygyThemeKey.self], for: colorScheme) }
        set { self[SyzygyThemeKey.self] = newValue }
    }
}

// MARK: - Provider

/// Injects a `SyzygyTheme` into the component tree.
///
/// By default components follow the system appearance, live, between
/// `lightTheme` and `darkTheme` (the brand themes unless you pass your own).
/// A single `theme` other than `.default` always wins.
///
/// ```swift
/// SyzygyThemeProvider(lightTheme: myLight, darkTheme: myDark) { $theme in
///     ContentView()
///     Button("Always dark") { theme = .dark }
///     Button("Follow system") { theme = .default }
/// }
/// ```
///
/// Passing a different `theme` replaces any choice made through the binding.
public struct SyzygyThemeProvider<Content: View>: View {
    private let theme: SyzygyTheme
    private let lightTheme: SyzygyTheme?
    private let darkTheme: SyzygyTheme?
    private let content: (Binding<SyzygyTheme>) -> Content
    @State private var chosen: SyzygyTheme?

    public init(
        theme: SyzygyTheme = .default,
        lightTheme: SyzygyTheme? = nil,
        darkTheme: SyzygyTheme? = nil,
        @ViewBuilder content: @escaping (Binding<SyzygyTheme>) -> Content
    ) {
        self.theme = theme
        self.lightTheme = lightTheme
        self.darkTheme = darkTheme
        self.content = content
    }

    public var body: some View {
        content(Binding(get: { chosen ?? theme }, set: { chosen = $0 }))
            .environment(\.syzygyTheme, chosen ?? theme)
            .transformEnvironment(\.syzygySystemThemes) { themes in
                // Only what was passed, so a nested provider keeps the outer themes.
                if let lightTheme { themes.light = lightTheme }
                if let darkTheme { themes.dark = darkTheme }
            }
            .onChange(of: theme) { _, _ in chosen = nil }
    }
}

// MARK: - Component-level override modifier

public extension View {
    /// Overrides the `SyzygyTheme` for this view and all its children.
    func syzygyTheme(_ theme: SyzygyTheme) -> some View {
        environment(\.syzygyTheme, theme)
    }
}
