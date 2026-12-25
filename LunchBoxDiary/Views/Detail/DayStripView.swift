//
//  DayStripView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/12/03.
//

import SwiftUI

struct DayStripView: View {
    let days: [LunchDay]
    let currentIndex: Int
    let dayIndexByID: [UUID: Int]
    @Binding var currentID: UUID?
    
    @ScaledMetric(relativeTo: .caption) private var labelHeight: CGFloat = 16
    
    var body: some View {
        GeometryReader { geo in
            ScrollViewReader { proxy in
                ScrollView(.horizontal) {
                    LazyHStack(alignment: .bottom, spacing: 0) {
                        ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                            let distance = abs(currentIndex - (dayIndexByID[day.lunches[0].id] ?? 0))
                            let bell = exp(-pow(Double(distance), 2) / 2.4) // 0日=1.0 から、離れるほど 0 に近づく
                            let isMonthStart = index == 0 || !Calendar.app.isDate(day.day, equalTo: days[index - 1].day, toGranularity: .month)
                            
                            VStack(spacing: 3) {
                                HStack(spacing: 3) {
                                    ForEach(distance == 0 ? day.lunches : Array(day.lunches.prefix(1))) { lunch in
                                        Button {
                                            withAnimation { currentID = lunch.id }
                                        } label: {
                                            StackedMiniCard(lunch: lunch, count: distance == 0 ? 1 : day.lunches.count, currentID: currentID, distance: distance, bell: bell)
                                        }
                                        .buttonStyle(.plain)
                                        .transition(.identity)
                                        .accessibilityLabel("\(day.day.dateMonthDay)、\(lunch.title ?? defaultTitle)")
                                        .accessibilityAddTraits(currentID == lunch.id ? .isSelected : [])
                                    }
                                }
                                
                                .padding(3).background(distance == 0 && day.lunches.count > 1 ? Color(.tertiarySystemFill) : Color.clear, in: .rect(cornerRadius: 10))
                                Text(isMonthStart ? "\(day.day.dateMonthDay)" : "\(day.day.dateDay)")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(distance == 0 ? .primary : .secondary)
                            }
                        }
                    }
                    .animation(.smooth(duration: 0.3), value: currentIndex)
                }
                .scrollIndicators(.hidden)
                .contentMargins(.horizontal, (geo.size.width - 52) / 2)
                .onChange(of: currentIndex, initial: true) {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        if days.indices.contains(currentIndex) {
                            proxy.scrollTo(days[currentIndex].id, anchor: .center)
                        }
                    }
                }
            }
        }
        .frame(height: 87 + labelHeight)
    }
}
