//
//  MailButtonView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/27.
//

import SwiftUI

struct MailButtonView: View {
    @Environment(\.openURL) private var openURL
    @State private var showMailErrorAlert: Bool = false
    
    var body: some View {
        Button {
            openMail()
        } label: {
            Label {
                Text("サポートメール")
            } icon: {
                Image(systemName: "envelope")
                    .foregroundStyle(.tint)
            }
        }
        .buttonStyle(.plain)
        .alert("メールアプリを開けません", isPresented: $showMailErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("メールアプリがインストールされているか確認してください。")
        }
    }
    
    private func openMail() {
        let appName = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "アプリ名"
        let appVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "バージョン"
        let osName = UIDevice.current.systemName    // 例: "iOS"
        let osVersion = UIDevice.current.systemVersion  // 例: "18.0"
        let deviceModel = UIDevice.current.model    // 例: "iPhone"
        
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = SupportInfo.email
        let subject = "【\(appName)】お問い合わせ"
        let body = """
            お問い合わせ内容をご記入ください。


            -----【端末の情報】-----
            アプリ: \(appName) ver\(appVersion)
            \(osName): \(osVersion)
            機種: \(deviceModel)
            """
        components.queryItems = [
            URLQueryItem(name: "body", value: body),
            URLQueryItem(name: "subject", value: subject)
        ]
        
        guard let url = components.url else { return }
        openURL(url) { accepted in
            if !accepted {
                showMailErrorAlert = true
            }
        }
    }
}

#Preview {
    MailButtonView()
}
