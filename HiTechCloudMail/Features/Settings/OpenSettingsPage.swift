import SwiftUI

/// Opens a page of Settings from a row a `NavigationLink` does not work in: a list whose
/// handles are always there turns its links off.
struct OpenSettingsPage {
    let path: Binding<[SettingsRoute]>

    func callAsFunction(_ route: SettingsRoute) {
        path.wrappedValue.append(route)
    }
}

extension EnvironmentValues {
    /// Set by Settings' sheet; nil outside it.
    @Entry var openSettingsPage: OpenSettingsPage?
}
