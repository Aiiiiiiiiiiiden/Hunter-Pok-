//
//  MyDateFormatter.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 23/10/2565 BE.
//

import Foundation

class MyDateFormatter {
    
    enum MyDateFormats: String {
        case titleDateFormat = "d MMM y"
        case modDateFormat = "dd/MM/yy HH:mm"
        case defaultJustDate = "yyyy-MM-dd"
        case justDateSlash = "dd/MM/yy"
        case recordDate = "dd MMM yyyy"
        case recordTime = "HH:mm"
        case databaseType = "yyyy-MM-dd HH:mm"
    }
    
    
    static let shared = MyDateFormatter()
    
    let dateFormatter = DateFormatter()
//    var calendar = Calendar()
    
    
    
    func getFormattedDateString(of date: Date, with dateFormat: MyDateFormats) -> String {
        
//        dateFormatter.timeZone = TimeZone(secondsFromGMT: timeZoneOffset)
        dateFormatter.dateFormat = dateFormat.rawValue
        dateFormatter.timeZone = TimeZone(abbreviation: "GMT+7")
//        dateFormatter.dateStyle = .full
//        dateFormatter.timeStyle = .full
        let dateString = dateFormatter.string(from: date)
//        print("DateFormatter Date: \(date)")
//        print("DateFormatter DateString: \(dateString)")
        
        return dateString
    }
    
    func getFormattedDate(of date: Date = Date(), with dateFormat: MyDateFormats) -> Date {
        dateFormatter.dateFormat = dateFormat.rawValue
        let dateString = dateFormatter.string(from: date)
        return dateFormatter.date(from: dateString)!
    }
    
    func getLocalDate(date: Date) -> Date {
        dateFormatter.timeZone = TimeZone(abbreviation: "GMT+7")
        
        let dateString = getFormattedDateString(of: date, with: .databaseType)
        return dateFormatter.date(from: dateString)!
    }
    
    func getStartofDay(date: Date) -> Date {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = MyDateFormats.recordDate.rawValue
//        let dateString = dateFormatter.string(from: date)
//        dateFormatter.dateStyle = .full
//        dateFormatter.timeStyle = .full
        let dateString = dateFormatter.string(from: date)
        print("DateSTring: \(dateString)")
        return dateFormatter.date(from: dateString)!
    }

    func getEndDay(date: Date) -> Date {
        let startDay = getStartofDay(date: date)
        var myDate = startDay.addingTimeInterval(86400)
        return myDate
    }
    
//    func getDateWithTimeInBracket(date: Date) {
//        let dateComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute, .seconds], from: date)
//        let year =
//    }
    
}
