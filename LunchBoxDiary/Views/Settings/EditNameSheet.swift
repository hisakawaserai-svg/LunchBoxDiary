//
//  EditNameSheet.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/29.
//

import SwiftUI

struct EditNameSheet: View {
    let otherNames: [String]
    let onSave: (String) -> Void
    init(initialName: String, otherNames: [String], onSave: @escaping (String) -> Void) {
        self.otherNames = otherNames
        self.onSave = onSave
        _name = State(initialValue: initialName)
    }
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @ScaledMetric private var sheetHeight = 160
    @ScaledMetric private var textFieldHeight = 44
    
    private var trimmed: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    private var check: NameCheckResult {
        NameCheckResult.checkName(trimmed, existing: otherNames)
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                TextField("名前", text: $name, prompt: Text("名前を入力してください"))
                    .padding(12)
                    .frame(height: textFieldHeight)
                    .overlay {
                        RoundedRectangle(cornerSize: CGSize(width: 8, height: 8))
                            .stroke(check == .ok ? Color.accentColor : .red, lineWidth: 1)
                    }
                CharCountRow(
                    count: validChar(trimmed),
                    maxLength: nameMaxLength,
                    errorMessage: check == .tooLong ? NameCheckResult.tooLong.message : nil
                )
            }
            .padding(.horizontal)
            .navigationTitle("名前の編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        onSave(trimmed)
                        dismiss()
                    }
                    .disabled(check != .ok)
                }
            }
        }
        .presentationDetents([.height(sheetHeight)])
    }
}
