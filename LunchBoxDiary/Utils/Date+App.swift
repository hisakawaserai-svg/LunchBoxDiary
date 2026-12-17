//
//  Date+App.swift
//  LunchBoxDiary
//
//  Created by h S. on 2026/11/15.
//
import Foundation

extension Date {
    var startOfDay: Date { Calendar.app.startOfDay(for: self) }
    
    /// dateからstyleのformatに直したStringを返す
    func displayDate(_ style: DateStyle) -> String {
        let comp = Calendar.app.dateComponents([.year, .month, .day], from: self)
        let year = comp.year ?? 0
        let month = comp.month ?? 0
        let day = comp.day ?? 0
        
        switch style {
        case .dot: return String(format: "%d.%02d.%02d", year, month, day)
        case .slash: return String(format: "%d/%02d/%02d", year, month, day)
        case .kanji: return String(format: "%d年%d月%d日", year, month, day)
        }
    }
    
    /// 月日と曜日の文字列を返す。例: 12月2日(水)
    var monthDayWeekday: String {
        let formatter = DateFormatter()
        formatter.calendar = .app
        formatter.locale = Calendar.app.locale
        formatter.timeZone = Calendar.app.timeZone
        formatter.dateFormat = "M月d日(E)"

        return formatter.string(from: self)
    }
    
    /// 日付の日を返す。例: 2
    var dateDay: String {
        let dayNumber = Calendar.app.component(.day, from: self.startOfDay)
        return String(dayNumber)
    }
    
    /// 日付の月/日を返す。例: 12/4
    var dateMonthDay: String {
        let monthNumber = Calendar.app.component(.month, from: self.startOfDay)
        let dayNumber = Calendar.app.component(.day, from: self.startOfDay)
        return "\(monthNumber)/\(dayNumber)"
    }
    
    ///日付の年月を返す。例: 2026年12月
    var yearMonthText: String {
        let year = Calendar.app.component(.year, from: self)
        let month = Calendar.app.component(.month, from: self)
        return "\(year)年\(month)月"
    }
}

enum DateStyle { case dot, slash, kanji }
