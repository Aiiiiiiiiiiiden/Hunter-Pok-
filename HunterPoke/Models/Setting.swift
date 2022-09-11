//
//  GroupOption.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 30/8/2565 BE.
//

import Foundation

struct GroupAnswer: Equatable {
    
    var parentOption: GroupOption
    var text: String
    var subAnswers: [GroupAnswer]?
    var isSelected: Bool = false
    var state: Bool = true
    private var maxSelectableSubAnswer: Int?
    var disableOnSelected: (GroupOption, Int)?
    
    init(parentOption: GroupOption, text: String) {
        self.parentOption = parentOption
        self.text = text
    }
    
    mutating func setSubAnswers(with subAnswers: [GroupAnswer], forMax maxSelectable: Int) {
        self.maxSelectableSubAnswer = maxSelectable
        self.subAnswers = subAnswers
    }
    
    static func == (lhs: GroupAnswer, rhs: GroupAnswer) -> Bool {
        return lhs.parentOption == rhs.parentOption && lhs.text == rhs.text
    }
}

struct GroupOption: Equatable {
    
    var text: String
    var answers: [GroupAnswer] = []
    
    init(text: String, answers: [GroupAnswer]) {
        self.text = text
        self.answers = answers
    }
    
    static func == (lhs: GroupOption, rhs: GroupOption) -> Bool {
        return lhs.text == rhs.text
    }
}

struct Setting {
    var text: String
    var answer: String 
}

struct SettingFactory {
    
}


