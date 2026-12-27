//
//  ExternalLinkRow.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/27.
//

import SwiftUI

struct ExternalLinkRow: View {
    let text: String
    let iconName: String
    let action: () -> Void
    
    var body: some View {
        Button { action() } label: {
            HStack {
                Label {
                    Text(text)
                } icon: {
                    Image(systemName: iconName)
                        .foregroundStyle(Color.accentColor)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isLink)
    }
}
