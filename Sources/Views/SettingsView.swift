import SwiftUI

struct SettingsView: View {
    @State private var backgroundRefresh = true
    @State private var blockRemoteImages = true
    @State private var faceIDLock = false

    var body: some View {
        NavigationStack {
            Form {
                Section("同步") {
                    Toggle("后台收取新邮件", isOn: $backgroundRefresh)
                    Toggle("默认拦截远程图片", isOn: $blockRemoteImages)
                }

                Section("隐私") {
                    Toggle("用面容 ID 锁定", isOn: $faceIDLock)
                }

                Section("关于") {
                    LabeledContent("版本", value: "0.1.0 (M0)")
                    LabeledContent("邮件引擎", value: MailEngine.engineName)
                    LabeledContent("引擎能力", value: "\(MailEngine.capabilities.count) 项")
                }

                Section {
                    ForEach(MailEngine.capabilities, id: \.self) { capability in
                        Text(capability)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("协议支持")
                }
            }
            .navigationTitle("设置")
        }
    }
}

#Preview {
    SettingsView()
}
