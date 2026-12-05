//
//  CalendarView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/05.
//

import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LunchBox.date) private var allLunches: [LunchBox]
    var LunchesByDay: [Date: [LunchBox]] {
        Dictionary(grouping: allLunches) { calendar.startOfDay(for: $0.date)}
    }
    
    @State private var months: [MonthGroup] = getMonthGroups(Date(), nil)
    @State private var selectedMonth: Date = firstDate(Date())
    
    let calendar = Calendar.current
    
    var body: some View {
        VStack {
            HStack {
                let year = calendar.component(.year, from: selectedMonth)
                let month = calendar.component(.month, from: selectedMonth)
                Text("\(String(year))-\(String(month))")
                Spacer()
                Group {
                    Button {
                        selectedMonth = getDestMonth(selectedMonth, -1)
                        months = getMonthGroups(selectedMonth, months)
                    } label: {
                        Image(systemName: "arrowtriangle.backward")
                    }
                    Button {
                        selectedMonth = getDestMonth(selectedMonth, 1)
                        months = getMonthGroups(selectedMonth, months)
                    } label: {
                        Image(systemName: "arrowtriangle.forward")
                    }
                }
            }
            MonthCalendarView(months: $months, selectedMonth: $selectedMonth, LunchesByDay: LunchesByDay)
        }
        .padding()
    }
}

#Preview {
    CalendarView()
        .modelContainer(for: [LunchBox.self, Event.self, Who.self], inMemory: true)
}
