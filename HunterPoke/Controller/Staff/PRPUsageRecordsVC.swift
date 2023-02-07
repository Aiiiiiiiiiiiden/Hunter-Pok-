//
//  PRPUsageRecordsVC.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 30/10/2565 BE.
//

import UIKit
import RealmSwift

class PRPUsageRecordsVC: UIViewController {

    @IBOutlet weak var ingredientNameTitle: UILabel!
    @IBOutlet weak var recordTypeTitle: UILabel!
    @IBOutlet weak var recordsTableView: UITableView!
    
    var ingredient: Ingredient!
    var defaultRealm: Realm!
    var prpUsages: [PRP_Usage] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        setupTable()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        prepareRealm()
    }
    
    func prepareViews() {
        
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
    
    func fetchRecords() {
        var prpUsageResult = defaultRealm.objects(PRP_Usage.self).filter("ingredientId == %@", ingredient._id)
        prpUsageResult = prpUsageResult.sorted(byKeyPath: "date", ascending: false)
        self.prpUsages = Array(prpUsageResult)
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

}

extension PRPUsageRecordsVC: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return prpUsages.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let usageRecordCell = tableView.dequeueReusableCell(withIdentifier: UsageRecordTableViewCell.identifier, for: indexPath) as! UsageRecordTableViewCell

        let prpUsage = prpUsages[indexPath.row]
        
        usageRecordCell.beginningBalanceLabel.text = "\(prpUsage.beginningBalance)"
        
        let dateString = "\(MyDateFormatter.shared.getFormattedDateString(of: prpUsage.date, with: .recordDate))"
        let timeString = "\(MyDateFormatter.shared.getFormattedDateString(of: prpUsage.date, with: .recordTime))"
        let dateTimeString = "\(dateString) (\(timeString))"
        
        if RealmManager.shared.currentGroupType == .ShelfLife1 {
            
            let endingString = "0.0"
            usageRecordCell.endingBalanceLabel.text = endingString
            
        } else {
            
            if prpUsage.endingBalance == nil {
                usageRecordCell.endingBalanceLabel.text = "--.--"
            }
            usageRecordCell.endingBalanceLabel.text = "\(prpUsage.endingBalance!)"
        }
        
        if prpUsage.usageAmount == nil {
            usageRecordCell.usageLabel.text = "--.--"
        } else {
            usageRecordCell.usageLabel.text = "\(prpUsage.usageAmount!)"
        }
        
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

extension PRPUsageRecordsVC: ResizeTableViewCellProtocol {
    func resize(from indexPath: IndexPath) {
        let usageRecordCell = recordsTableView.cellForRow(at: indexPath) as! UsageRecordTableViewCell
        recordsTableView.performBatchUpdates {
            usageRecordCell.isExpanded = !usageRecordCell.isExpanded
        }
    }
}

