//
//  MonthCalendarView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/05.
//

import SwiftUI

struct MonthCalendarView: View {
    @Binding var monthGroups: [MonthGroup]
    @Binding var displayedMonth: Date
    let lunchesByDay: [Date: [LunchBox]]
    
    let calendar = Calendar.app
    let columns = Array(repeatElement(GridItem(.flexible()), count: 7))
    
    var body: some View {
        VStack {
            LazyVGrid(columns: columns) {
                ForEach(calendar.shortWeekdaySymbols, id: \.self) { symbol in
                    Text("\(symbol)")
                }
            }
            .padding(.bottom)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(.black)
                    .frame(height: 1)
            }

            TabView(selection: $displayedMonth){
                ForEach(monthGroups) { monthGroup in
                    let weeks = monthGroup.cells.chunked(into: 7)
                    VStack {
                        ForEach(weeks, id: \.self) { week in
                            HStack {
                                ForEach(week, id: \.self) { cell in
                                    DayView(cell: cell, lunchesByDay: lunchesByDay)
                                }
                            }
                            .overlay(alignment: .bottom) {
                                Rectangle()
                                    .fill(.gray)
                                    .frame(height: 1)
                            }
                        }
                    }
                }
            }
            .tabViewStyle(.page)
        }
    }
}

// MARK: - カレンダーの日

struct DayView: View {
    @State var cell: DayCell
    @State var selectedLunch: LunchBox?
    
    let lunchesByDay: [Date: [LunchBox]]
    let calendar = Calendar.current
    
    var firstLunch: LunchBox? {
        guard let date = cell.date else { return nil }
        return lunchesByDay[date]?.first
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Button {
                selectedLunch = firstLunch
            } label: {
                if let date = cell.date {
                    Text("\(calendar.component(.day, from: date))")
                    
                    if let lunches = lunchesByDay[date] {
                        if let lunch = lunches.first {
                            Text(lunch.title ?? defaultTitle)
                            
                            if let thumb = UIImage(data: lunches[0].thumbnail) {
                                Image(uiImage: thumb)
                                    .resizable()
                                    .scaledToFit()
                            }
                        }
                    }
                    
                } else { Text("") }
                Group {
                    
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(item: $selectedLunch) { lunch in
            DetailView(lunches: lunchesByDay.values.flatMap { $0 }, startID: lunch.id)
        }
    }
}
