//
//  SettingsView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/26.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @AppStorage(StorageKey.defaultFrameTheme) private var defaultTheme: FrameTheme = .def
    
    let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
    let shortVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("管理") {
                    NavigationLink {
                        WhoManageView()
                    } label: {
                        Label("誰に", systemImage: "person")
                    }
                    NavigationLink {
                        EventManageView()
                    } label: {
                        Label("イベント", systemImage: "flag")
                    }
                }
                .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
                
                Section("フレーム") {
                    NavigationLink {
                        // フレームブランチで作成予定
                    } label: {
                        HStack {
                            Label("デフォルトのフレーム", systemImage: "photo.artframe")
                            Spacer()
                            Text(defaultTheme.displayName)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                Section("サポート") {
                    NavigationLink {
                        // サポートブランチで作成予定
                    } label: {
                        Label("使い方", systemImage: "questionmark.circle")
                    }
                    MailButtonView()
                    if let url = SupportInfo.reviewURL {
                        ExternalLinkRow(text: "レビューを書く", iconName: "star") {
                            openURL(url)
                        }
                    }
                    if let url = SupportInfo.privacyPolicyURL {
                        ExternalLinkRow(text: "プライバシーポリシー", iconName: "hand.raised") {
                            openURL(url)
                        }
                    }
                    if let url = SupportInfo.supportURL {
                        ExternalLinkRow(text: "サポートページ", iconName: "globe") {
                            openURL(url)
                        }
                    }
                }
                .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
                
                Section("このアプリについて") {
                    NavigationLink {
                        // バージョンブランチで作成予定
                    } label: {
                        LabeledContent {
                            Text("\(shortVersion) (\(version))")
                        } label: {
                            Label("バージョン", systemImage: "info.circle")
                        }
                    }
                }
            }
            .navigationTitle("設定")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完了") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
