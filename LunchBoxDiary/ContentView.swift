//
//  ContentView.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/11.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LunchBox.date, order: .reverse) private var lunchBoxes: [LunchBox]
    
    @State private var isShowCreate: Bool = false
    @State private var selectedLunch: LunchBox?

    var body: some View {
        VStack {
            CalendarView()
            // 仮
            /*
            List {
                ForEach(lunchBoxes) { lunch in
                    Button {
                        selectedLunch = lunch
                    } label: {
                        VStack(alignment: .leading) {
                            HStack {
                                Text(lunch.title ?? defaultTitle)
                                Text(lunch.date, format: .dateTime.year().month(.twoDigits).day(.twoDigits))
                            }
                            if let events = lunch.events {
                                HStack {
                                    Text("イベント：")
                                    ForEach(events) { event in
                                        Text(event.name)
                                    }
                                }
                            }
                            if let w = lunch.who {
                                HStack {
                                    Text("誰に：")
                                    Text("\(w.name)")
                                }
                            }
                            Text(lunch.frame.color)
                        }
                    }
                }
            }
            */
        }
        .overlay(alignment: .bottomTrailing) {
            Button {
                isShowCreate.toggle()
            } label: {
                Image(systemName: "plus")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.accentColor, in: .circle)
            }
            .shadow(color: .black.opacity(0.12), radius: 1, y: 1)
            .padding()
            .accessibilityLabel("記録を作成")
        }
        .frame(maxWidth: .infinity)
        .fullScreenCover(isPresented: $isShowCreate) {
            CreateView()
        }
        .sheet(item: $selectedLunch) { lunch in
            DetailView(lunches: lunchBoxes, startID: lunch.id)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [LunchBox.self, Event.self, Who.self])
}
