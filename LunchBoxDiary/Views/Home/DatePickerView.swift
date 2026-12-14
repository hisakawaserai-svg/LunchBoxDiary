//
//  DatePickerView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/11.
//

import SwiftUI

struct DatePickerView: View {
    @Binding var displayedMonth: Date
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedYear: Int
    @State private var selectedMonth: Int
    
    init(displayedMonth: Binding<Date>) {
        _displayedMonth = displayedMonth
        let date = displayedMonth.wrappedValue
        _selectedYear = State(initialValue: Calendar.app.component(.year, from: date))
        _selectedMonth = State(initialValue: Calendar.app.component(.month, from: date))
    }
    
    private var years: ClosedRange<Int> {
        let thisYear = Calendar.app.component(.year, from: Date())
        return min(thisYear - 20, selectedYear)...max(thisYear + 20, selectedYear)
    }
    
    var body: some View {
        NavigationStack {
            HStack(spacing: 0) {
                Picker("年", selection: $selectedYear) {
                    ForEach(years, id: \.self) { year in
                        Text("\(String(year))")
                    }
                }
                .pickerStyle(.wheel)
                Picker("月", selection: $selectedMonth) {
                    ForEach(1...12, id: \.self) { month in
                        Text("\(month)")
                    }
                }
                .pickerStyle(.wheel)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("今日") {
                        let today = Calendar.app.dateComponents([.year, .month], from: Date())
                        withAnimation {
                            selectedYear = today.year ?? 2020
                            selectedMonth = today.month ?? 1
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完了") {
                        let components = DateComponents(year: selectedYear, month: selectedMonth)
                        if let date = Calendar.app.date(from: components) {
                            displayedMonth = date
                        }
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var date = Date()
    DatePickerView(displayedMonth: $date)
}
