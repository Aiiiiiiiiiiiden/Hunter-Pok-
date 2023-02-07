//
//  RealmErrors.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 17/10/2565 BE.
//

import Foundation

enum RealmError: Error {
    case duplicateDocument
}

extension RealmError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .duplicateDocument:
            return NSLocalizedString("Duplicate document with same name found in synced realm.", comment: "Duplicate Document.")
        }
    }
}
