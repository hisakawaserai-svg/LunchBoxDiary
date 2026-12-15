//
//  LunchListView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/14.
//

import SwiftUI

struct LunchListView: View {
    let lunches: [LunchBox]
    let sections: [MonthSection]
    @Binding var displayedMonth: Date
    init(lunches: [LunchBox], displayedMonth: Binding<Date>) {
        self.lunches = lunches
        let sections = MonthSection.make(from: lunches)
        self.sections = sections
        _displayedMonth = displayedMonth
        _scrolledMonth = State(initialValue: sections.nearestMonth(to: displayedMonth.wrappedValue))
    }
    
    @State private var scrolledMonth: Date?
    
    let calendar = Calendar.app
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading) {
                    ForEach(sections) { section in
                        VStack(alignment: .leading) {
                            let year = calendar.component(.year, from: section.month)
                            let month = calendar.component(.month, from: section.month)
                            Text("\(year)年 \(month)月")
                            ForEach(section.lunches) { lunch in
                                Text(lunch.title ?? defaultTitle)
                                    .padding()
                            }
                        }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollPosition(id: $scrolledMonth, anchor: .top)
            .onAppear {
                if let month = scrolledMonth { proxy.scrollTo(month, anchor: .top) }
            }
            .onChange(of: displayedMonth) {
                let month = sections.nearestMonth(to: displayedMonth)
                scrolledMonth = month
                if let month { proxy.scrollTo(month, anchor: .top) }
            }
        }
    }
}
