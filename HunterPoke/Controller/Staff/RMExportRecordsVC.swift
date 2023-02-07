//
//  RMExportRecordsVC.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 30/10/2565 BE.
//

import UIKit
import RealmSwift

class RMExportRecordsVC: UIViewController {

    @IBOutlet weak var ingredientNameTitle: UILabel!
    @IBOutlet weak var recordTypeTitle: UILabel!
    @IBOutlet weak var recordsTableView: UITableView!
    
    
    var ingredient: Ingredient!
    var defaultRealm: Realm!
    var rmExports: [RM_Export] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        prepareViews()
        prepareRealm()
        setupTable()
    }
    
    func prepareViews() {
        ingredientNameTitle.text = "\(ingredient.name)"
        recordTypeTitle.text = "Exports - Raw Material"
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
        var rmExportsResult = defaultRealm.objects(RM_Export.self).filter("ingredientId == %@", ingredient._id)
        rmExportsResult = rmExportsResult.sorted(byKeyPath: "date", ascending: false)
        self.rmExports = Array(rmExportsResult)
        recordsTableView.reloadData()
    }
    
    private func setupTable() {
        recordsTableView.separatorColor = .clear
        recordsTableView.delegate = self
        recordsTableView.dataSource = self
//        recordsTableView.register(UINib(nibName: "PreparationRecordTableViewCell", bundle: nil), forCellReuseIdentifier: PreparationRecordTableViewCell.identifier)
        recordsTableView.register(UINib(nibName: "ExportRecordTableViewCell", bundle: nil), forCellReuseIdentifier: ExportRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "WasteRecordTableViewCell", bundle: nil), forCellReuseIdentifier: WasteRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "UsageRecordTableViewCell", bundle: nil), forCellReuseIdentifier: UsageRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "ImportRecordTableViewCell", bundle: nil), forCellReuseIdentifier: ImportRecordTableViewCell.identifier)
    }
    
    @IBAction func backClicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }

}

extension RMExportRecordsVC: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return rmExports.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let exportRecordCell = tableView.dequeueReusableCell(withIdentifier: ExportRecordTableViewCell.identifier, for: indexPath) as! ExportRecordTableViewCell
//        let exportRecordCell = tableView.dequeueReusableCell(withIdentifier: ExportRecordTableViewCell.identifier, for: indexPath) as! ExportRecordTableViewCell
//        let usageRecordCell = tableView.dequeueReusableCell(withIdentifier: UsageRecordTableViewCell.identifier, for: indexPath) as! UsageRecordTableViewCell
//        let wasteRecordCell = tableView.dequeueReusableCell(withIdentifier: WasteRecordTableViewCell.identifier, for: indexPath) as! WasteRecordTableViewCell
//        let prepRecordCell = tableView.dequeueReusableCell(withIdentifier: PreparationRecordTableViewCell.identifier, for: indexPath) as! PreparationRecordTableViewCell
        
//        importRecordCell.indexPath = indexPath
//        importRecordCell.resizeDelegate = self
//        exportRecordCell.indexPath = indexPath
//        exportRecordCell.resizeDelegate = self
        let rmExport = rmExports[indexPath.row]
        let dateString = "\(MyDateFormatter.shared.getFormattedDateString(of: rmExport.date, with: .recordDate))"
        let timeString = "\(MyDateFormatter.shared.getFormattedDateString(of: rmExport.date, with: .recordTime))"
        let dateTimeString = "\(dateString) (\(timeString))"
        exportRecordCell.exportTotalLabel.text = "\(rmExport.total_amount)"
        exportRecordCell.createDateTimeLabel.text = dateTimeString
        exportRecordCell.branchLabel.text = rmExport.receiverBranch
        
        
//        wasteRecordCell.indexPath = indexPath
//        wasteRecordCell.resizeDelegate = self
//        prepRecordCell.indexPath = indexPath
//        prepRecordCell.resizeDelegate = self
        
        exportRecordCell.isExpanded = false
        return exportRecordCell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let exportRecordCell = tableView.cellForRow(at: indexPath) as! ExportRecordTableViewCell
        tableView.performBatchUpdates {
            exportRecordCell.isExpanded = !exportRecordCell.isExpanded
        }
    }
}

extension RMExportRecordsVC: ResizeTableViewCellProtocol {
    func resize(from indexPath: IndexPath) {
        let exportRecordCell = recordsTableView.cellForRow(at: indexPath) as! UsageRecordTableViewCell
        recordsTableView.performBatchUpdates {
            exportRecordCell.isExpanded = !exportRecordCell.isExpanded
        }
    }
}
