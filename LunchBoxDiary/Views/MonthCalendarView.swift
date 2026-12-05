//
//  MonthCalendarView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/05.
//

import SwiftUI

struct MonthCalendarView: View {
    @Binding var months: [MonthGroup]
    @Binding var selectedMonth: Date
    let LunchesByDay: [Date: [LunchBox]]
    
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

            TabView(selection: $selectedMonth){
                ForEach(months) { month in
                    let weeks = month.dates.chunked(into: 7)
                    VStack {
                        ForEach(weeks, id: \.self) { week in
                            HStack {
                                ForEach(week, id: \.self) { day in
                                    DayView(day: day, LunchesByDay: LunchesByDay)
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
    @State var day: DateItem
    @State var selectedLunch: LunchBox?
    
    let LunchesByDay: [Date: [LunchBox]]
    let calendar = Calendar.current
    
    var firstLunch: LunchBox? {
        guard let d = day.date else { return nil }
        return LunchesByDay[d]?.first
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Button {
                selectedLunch = firstLunch
            } label: {
                if let d = day.date {
                    Text("\(calendar.component(.day, from: d))")
                    
                    if let lunches = LunchesByDay[d] {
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
            DetailView(lunches: LunchesByDay.values.flatMap { $0 }, startID: lunch.id)
        }
    }
}
