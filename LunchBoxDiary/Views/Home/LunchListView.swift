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
    @State private var selectedLunch: LunchBox?
    
    let calendar = Calendar.app
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading) {
                    ForEach(sections) { section in
                        VStack(alignment: .leading) {
                            Section {
                                ForEach(section.lunches) { lunch in
                                    Button {
                                        selectedLunch = lunch
                                    } label: {
                                        HStack(spacing: 12) {
                                            LunchMiniCard(lunch: lunch)
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(lunch.title ?? defaultTitle)
                                                Text(lunch.date.monthDayWeekday)
                                                    .font(.subheadline)
                                                    .foregroundStyle(.secondary)
                                                HStack(spacing: 12) {
                                                    if let who = lunch.who {
                                                        Label(who.name, systemImage: "person")
                                                            .lineLimit(1)
                                                    }
                                                    if !lunch.eventNames.isEmpty {
                                                        Label(lunch.eventNames, systemImage: "flag")
                                                            .lineLimit(1)
                                                    }
                                                }
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.footnote.weight(.semibold))
                                                .foregroundStyle(.tertiary)
                                                .accessibilityHidden(true)
                                        }
                                        .padding(.vertical, 8)
                                        .contentShape(.rect)
                                    }
                                    .buttonStyle(.plain)
                                    if section.lunches.last?.id != lunch.id {
                                        Divider()
                                    }
                                }
                            } header: {
                                Text(section.month.yearMonthText)
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 16).padding(.vertical, 6)
                                    .background(Color(.systemGray6))
                                    .accessibilityAddTraits(.isHeader)
                            }
                        }
                        .padding(.horizontal, 8)
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.bottom, 88, for: .scrollContent)
            .scrollPosition(id: $scrolledMonth, anchor: .top)
            .onAppear {
                if let month = scrolledMonth {
                    proxy.scrollTo(month, anchor: .top)
                    displayedMonth = month
                }
            }
            .onChange(of: scrolledMonth) {
                if let month = scrolledMonth, month != displayedMonth {
                    displayedMonth = month
                }
            }
            .onChange(of: displayedMonth) {
                guard let month = sections.nearestMonth(to: displayedMonth) else { return }
                if month != displayedMonth { displayedMonth = month }
                guard month != scrolledMonth else { return }
                scrolledMonth = month
                proxy.scrollTo(month, anchor: .top)
            }
            .onChange(of: lunches) {
                guard let near = sections.nearestMonth(to: displayedMonth) else { return }
                if near != displayedMonth { displayedMonth = near }
                scrolledMonth = near
                Task {
                    try? await Task.sleep(for: .seconds(AppAnimation.filterDuration))
                    proxy.scrollTo(near, anchor: .top)
                }
            }
            .sheet(item: $selectedLunch) { lunch in
                DetailView(lunches: lunches, startID: lunch.id)
            }
        }
    }
}
