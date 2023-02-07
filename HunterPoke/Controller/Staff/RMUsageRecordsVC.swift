//
//  ImportRecordsViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 21/10/2565 BE.
//

import UIKit
import RealmSwift

class RMUsageRecordsVC: UIViewController {
    
    @IBOutlet weak var ingredientNameTitle: UILabel!
    @IBOutlet weak var recordTypeTitle: UILabel!
    @IBOutlet weak var recordsTableView: UITableView!
    
    
    var ingredient: Ingredient!
    var defaultRealm: Realm!
    var rmUsages: [RM_Usage] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        prepareViews()
        prepareRealm()
        setupTable()
    }
    
    func prepareViews() {
        ingredientNameTitle.text = "\(ingredient.name)"
        recordTypeTitle.text = "Usages - Raw Material"
    }
    
    func prepareRealm() {
        Task {
            do {
                let config = RealmManager.shared.defaultRealmConfig
                self.defaultRealm = try Realm(configuration: config!)
                fetchRecords()
            }
        }
    }
    
    @IBAction func deleteDuplicates(_ sender: UIButton) {
        for rmUsage in rmUsages {
            let id = rmUsage._id
            let thisDate = MyDateFormatter.shared.getFormattedDateString(of: rmUsage.date, with: .titleDateFormat)
            var count = 0
            
            do {
                try defaultRealm.write({
                    
                    for nextRmUsage in rmUsages {
                        let nextDate = MyDateFormatter.shared.getFormattedDateString(of: nextRmUsage.date, with: .titleDateFormat)
                        if nextRmUsage._id != id, nextDate == thisDate {
                            defaultRealm.delete(nextRmUsage)
                            count += 1
                        }
                    }
                    
                })
                
            } catch {
                print(error.localizedDescription)
            }
            
            print("RM_Usage for Date: \(thisDate)")
            print("Duplicates deleted: \(count)")
        }
        
        fetchRecords()
    }
    
    func fetchRecords() {
        var rmUsageResult = defaultRealm.objects(RM_Usage.self).filter("ingredientId == %@", ingredient._id)
        rmUsageResult = rmUsageResult.sorted(byKeyPath: "date", ascending: false)
        self.rmUsages = Array(rmUsageResult)
        print("RMUsageResults: \(self.rmUsages)")
        recordsTableView.reloadData()
    }
    
    private func setupTable() {
        recordsTableView.separatorColor = .clear
        recordsTableView.delegate = self
        recordsTableView.dataSource = self
        recordsTableView.register(UINib(nibName: "UsageRecordTableViewCell", bundle: nil), forCellReuseIdentifier: UsageRecordTableViewCell.identifier)
    }
    
    @IBAction func backClicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func deleteAllIngredients(_ sender: Any) {
        
    }

}

extension RMUsageRecordsVC: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return rmUsages.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let usageRecordCell = tableView.dequeueReusableCell(withIdentifier: UsageRecordTableViewCell.identifier, for: indexPath) as! UsageRecordTableViewCell

        let rmUsage = rmUsages[indexPath.row]
        
        let dateString = "\(MyDateFormatter.shared.getFormattedDateString(of: rmUsage.date, with: .recordDate))"
        let timeString = "\(MyDateFormatter.shared.getFormattedDateString(of: rmUsage.date, with: .recordTime))"
        let dateTimeString = "\(dateString) (\(timeString))"
        
        usageRecordCell.beginningBalanceLabel.text = "\(rmUsage.beginningBalance)"
        
        
        if rmUsage.endingBalance == nil {
            usageRecordCell.endingBalanceLabel.text = "--.--"
            usageRecordCell.usageLabel.text = "--.--"
        } else {
            usageRecordCell.endingBalanceLabel.text = "\(rmUsage.endingBalance!)"
            usageRecordCell.usageLabel.text = "\(rmUsage.usageAmount!)"
        }
    
        print("Usage Create Date: \(dateTimeString)")
        print("Usage Actual Date: \(rmUsage.date)")
        print("Date: \(rmUsage.date.formatted(date: .long, time: .shortened))")
        
        usageRecordCell.createDateTimeLabel.text = "\(dateTimeString)"
        usageRecordCell.indexPath = indexPath
        usageRecordCell.resizeDelegate = self
        usageRecordCell.isExpanded = false
        return usageRecordCell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let usageRecordCell = tableView.cellForRow(at: indexPath) as! UsageRecordTableViewCell
        tableView.performBatchUpdates {
            usageRecordCell.isExpanded = !usageRecordCell.isExpanded
        }
    }
}

extension RMUsageRecordsVC: ResizeTableViewCellProtocol {
    func resize(from indexPath: IndexPath) {
        let usageRecordCell = recordsTableView.cellForRow(at: indexPath) as! UsageRecordTableViewCell
        recordsTableView.performBatchUpdates {
            usageRecordCell.isExpanded = !usageRecordCell.isExpanded
        }
    }
}

