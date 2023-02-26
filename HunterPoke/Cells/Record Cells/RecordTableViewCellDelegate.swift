//
//  RecordTableViewCellDelegate.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 25/2/2566 BE.
//

import UIKit

protocol RecordTableViewCellDelegate: AnyObject {
    func editRecordRM(_ sender: UITableViewCell, recordType: RecordType, indexPath: IndexPath)
    func deleteRecordRM(_ sender: UITableViewCell, recordType: RecordType, indexPath: IndexPath)
    func editRecordPRP(_ sender: UITableViewCell, recordType: RecordType, indexPath: IndexPath)
    func deleteRecordPRP(_ sender: UITableViewCell, recordType: RecordType, indexPath: IndexPath)
}
