//
//  CharCountRow.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/29.
//

import SwiftUI

struct CharCountRow: View {
    let count: Int
    let maxLength: Int
    let errorMessage: String?
    
    var body: some View {
        HStack {
            if let errorMessage {
                Text(errorMessage).foregroundStyle(.red)
            } else {
                Text("全角は2文字分").foregroundColor(.secondary)
            }
            Spacer()
            Text("\(count) / \(maxLength)")
                .foregroundColor(count > maxLength ? .red : .secondary)
        }
        .font(.caption)
    }
}
