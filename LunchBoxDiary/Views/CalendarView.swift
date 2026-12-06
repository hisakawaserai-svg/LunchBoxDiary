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
    var lunchesByDay: [Date: [LunchBox]] {
        Dictionary(grouping: allLunches) { calendar.startOfDay(for: $0.date)}
    }
    
    @State private var monthGroups: [MonthGroup] = getMonthGroups(Date(), nil)
    @State private var displayedMonth: Date = startOfMonth(Date())
    
    let calendar = Calendar.current
    
    var body: some View {
        VStack {
            HStack {
                let year = calendar.component(.year, from: displayedMonth)
                let month = calendar.component(.month, from: displayedMonth)
                Text("\(String(year))-\(String(month))")
                Spacer()
                Group {
                    Button {
                        displayedMonth = monthByAdding(displayedMonth, -1)
                        monthGroups = getMonthGroups(displayedMonth, monthGroups)
                    } label: {
                        Image(systemName: "arrowtriangle.backward")
                    }
                    Button {
                        displayedMonth = monthByAdding(displayedMonth, 1)
                        monthGroups = getMonthGroups(displayedMonth, monthGroups)
                    } label: {
                        Image(systemName: "arrowtriangle.forward")
                    }
                }
            }
            MonthCalendarView(monthGroups: $monthGroups, displayedMonth: $displayedMonth, lunchesByDay: lunchesByDay)
        }
        .padding()
    }
}

#Preview {
    CalendarView()
        .modelContainer(for: [LunchBox.self, Event.self, Who.self], inMemory: true)
}
