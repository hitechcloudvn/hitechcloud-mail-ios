import SwiftUI

/// 08 · Settings · Composing, as on the Mac: the account new messages come from, undo send,
/// quoting, and what an answer does to its conversation.
struct ComposingSettingsView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        SettingsScreen(title: Text("Composing")) {
            GroupCard {
                let choosesFrom = app.accounts.count > 1
                if choosesFrom { SendFromRow() }
                SettingsMenuRow(
                    title: Text("Undo send"), icon: .undo, divider: choosesFrom, iconSlot: choosesFrom ? 28 : nil,
                    options: UndoSendDelay.allCases, selection: app.preference(\.undoSendSeconds, UndoSendDelay.init, \.rawValue)
                ) { Text($0.label) }
                SettingsToggleRow(
                    title: Text("Quote in replies"), icon: .quote, iconSlot: choosesFrom ? 28 : nil, isOn: app.preference(\.quoteReplies)
                )
                SettingsToggleRow(
                    title: Text("Done after reply or forward"), icon: .check, iconSlot: choosesFrom ? 28 : nil,
                    isOn: app.preference(\.doneAfterAnswer)
                )
            }
            if app.accounts.count > 1 {
                GroupFootnote("Used on All inboxes and for links from other apps. On a single account, its own address is used.")
            }
        }
    }
}
