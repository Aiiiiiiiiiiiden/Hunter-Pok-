//
//  RMWasteRecordsVC.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 30/10/2565 BE.
//

import UIKit
import RealmSwift

class RMWasteRecordsVC: UIViewController {
    
    @IBOutlet weak var ingredientNameTitle: UILabel!
    @IBOutlet weak var recordTypeTitle: UILabel!
    @IBOutlet weak var recordsTableView: UITableView!
    
    
    var ingredient: Ingredient!
    var defaultRealm: Realm!
    var rmWastes: [RM_Waste] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        prepareViews()
        prepareRealm()
        setupTable()
    }
    
    func prepareViews() {
        ingredientNameTitle.text = "\(ingredient.name)"
        recordTypeTitle.text = "Wastes - Raw Material"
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
        var rmWastesResult = defaultRealm.objects(RM_Waste.self).filter("ingredientId == %@", ingredient._id)
        rmWastesResult = rmWastesResult.sorted(byKeyPath: "date", ascending: false)
        self.rmWastes = Array(rmWastesResult)
        print("RMWasteRecords: \(self.rmWastes)")
        recordsTableView.reloadData()
    }
    
    private func setupTable() {
        recordsTableView.separatorColor = .clear
        recordsTableView.delegate = self
        recordsTableView.dataSource = self
//        recordsTableView.register(UINib(nibName: "PreparationRecordTableViewCell", bundle: nil), forCellReuseIdentifier: PreparationRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "ExportRecordTableViewCell", bundle: nil), forCellReuseIdentifier: ExportRecordTableViewCell.identifier)
        recordsTableView.register(UINib(nibName: "WasteRecordTableViewCell", bundle: nil), forCellReuseIdentifier: WasteRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "UsageRecordTableViewCell", bundle: nil), forCellReuseIdentifier: UsageRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "ImportRecordTableViewCell", bundle: nil), forCellReuseIdentifier: ImportRecordTableViewCell.identifier)
    }
    
    @IBAction func backClicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }

}

extension RMWasteRecordsVC: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return rmWastes.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let wasteRecordCell = tableView.dequeueReusableCell(withIdentifier: WasteRecordTableViewCell.identifier, for: indexPath) as! WasteRecordTableViewCell
//        let exportRecordCell = tableView.dequeueReusableCell(withIdentifier: ExportRecordTableViewCell.identifier, for: indexPath) as! ExportRecordTableViewCell
//        let usageRecordCell = tableView.dequeueReusableCell(withIdentifier: UsageRecordTableViewCell.identifier, for: indexPath) as! UsageRecordTableViewCell
//        let wasteRecordCell = tableView.dequeueReusableCell(withIdentifier: WasteRecordTableViewCell.identifier, for: indexPath) as! WasteRecordTableViewCell
//        let prepRecordCell = tableView.dequeueReusableCell(withIdentifier: PreparationRecordTableViewCell.identifier, for: indexPath) as! PreparationRecordTableViewCell
        
//        importRecordCell.indexPath = indexPath
//        importRecordCell.resizeDelegate = self
//        exportRecordCell.indexPath = indexPath
//        exportRecordCell.resizeDelegate = self
        
        let rmWaste = rmWastes[indexPath.row]
        
        let dateString = "\(MyDateFormatter.shared.getFormattedDateString(of: rmWaste.date, with: .recordDate))"
        let timeString = "\(MyDateFormatter.shared.getFormattedDateString(of: rmWaste.date, with: .recordTime))"
        let dateTimeString = "\(dateString) (\(timeString))"
        
        wasteRecordCell.wasteTotalLabel.text = "\(rmWaste.amount)"
        wasteRecordCell.createDateTimeLabel.text = dateTimeString
        wasteRecordCell.reasonLabel.text = rmWaste.reason
        wasteRecordCell.indexPath = indexPath
        
        wasteRecordCell.isExpanded = true
        return wasteRecordCell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let wasteRecordCell = tableView.cellForRow(at: indexPath) as! WasteRecordTableViewCell
        tableView.performBatchUpdates {
            wasteRecordCell.isExpanded = !wasteRecordCell.isExpanded
        }
    }
}

extension RMWasteRecordsVC: ResizeTableViewCellProtocol {
    func resize(from indexPath: IndexPath) {
        let wasteRecordCell = recordsTableView.cellForRow(at: indexPath) as! WasteRecordTableViewCell
        recordsTableView.performBatchUpdates {
            wasteRecordCell.isExpanded = !wasteRecordCell.isExpanded
        }
    }
}
