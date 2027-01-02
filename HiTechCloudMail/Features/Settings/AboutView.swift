import HiTechCloudMailCore
import SwiftUI

/// 08 · Settings · Backup and About: the app and engine versions, the settings backup, the
/// website, privacy and terms.
struct AboutView: View {
    var body: some View {
        SettingsScreen(title: Text("Backup and About")) {
            VStack(spacing: 8) {
                Image(.appIconPreview)
                    .resizable()
                    .frame(width: 88, height: 88)
                    .clipShape(.rect(cornerRadius: 19.766))
                    .padding(.bottom, 4)
                    .accessibilityHidden(true)
                Text(verbatim: "HiTechCloud Mail")
                    .hitechcloudmailText(.title)
                    .foregroundStyle(Color.textPrimary)
                Text("Version \(Bundle.main.version) · Engine \(coreVersion())")
                    .hitechcloudmailText(.footnote)
                    .foregroundStyle(Color.textTertiary)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
            .padding(.bottom, 16)
            .accessibilityElement(children: .combine)

            BackupGroup()

            Color.clear.frame(height: 8)
            GroupCard {
                link(Text("Visit website"), icon: .link, to: "https://hitechcloud.vn", value: "hitechcloud.vn", divider: false)
                link(Text("Privacy"), icon: .lock, to: "https://hitechcloud.vn/chinh-sach-bao-mat/")
                link(Text("Terms"), icon: .file, to: "https://hitechcloud.vn/tos/")
            }
        }
    }

    private func link(_ title: Text, icon: HiTechCloudMailIcon, to address: String, value: String? = nil, divider: Bool = true) -> some View {
        Link(destination: URL(string: address)!) {
            ListRow(title, icon: icon, divider: divider) {
                if let value { ListRowValue(Text(verbatim: value)) }
                ListRowChevron()
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isLink)
    }
}
