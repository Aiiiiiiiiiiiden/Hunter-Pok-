//
//  RMImportRecordsVC.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 30/10/2565 BE.
//

import UIKit
import RealmSwift

class RMImportRecordsVC: UIViewController {

    @IBOutlet weak var ingredientNameTitle: UILabel!
    @IBOutlet weak var recordTypeTitle: UILabel!
    @IBOutlet weak var recordsTableView: UITableView!
    
    
    var ingredient: Ingredient!
    var defaultRealm: Realm!
    var rmImports: [RM_Import] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        prepareViews()
        prepareRealm()
        setupTable()
    }
    
    func prepareViews() {
        ingredientNameTitle.text = "\(ingredient.name)"
        recordTypeTitle.text = "Imports - Raw Material"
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
        var rmImportsResult = defaultRealm.objects(RM_Import.self).filter("ingredientId == %@", ingredient._id)
        rmImportsResult = rmImportsResult.sorted(byKeyPath: "date", ascending: false)
        self.rmImports = Array(rmImportsResult)
        recordsTableView.reloadData()
    }
    
    private func setupTable() {
        recordsTableView.separatorColor = .clear
        recordsTableView.delegate = self
        recordsTableView.dataSource = self
//        recordsTableView.register(UINib(nibName: "PreparationRecordTableViewCell", bundle: nil), forCellReuseIdentifier: PreparationRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "ExportRecordTableViewCell", bundle: nil), forCellReuseIdentifier: ExportRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "WasteRecordTableViewCell", bundle: nil), forCellReuseIdentifier: WasteRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "UsageRecordTableViewCell", bundle: nil), forCellReuseIdentifier: UsageRecordTableViewCell.identifier)
        recordsTableView.register(UINib(nibName: "ImportRecordTableViewCell", bundle: nil), forCellReuseIdentifier: ImportRecordTableViewCell.identifier)
    }
    
    @IBAction func backClicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }

}

extension RMImportRecordsVC: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return rmImports.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let importRecordCell = tableView.dequeueReusableCell(withIdentifier: ImportRecordTableViewCell.identifier, for: indexPath) as! ImportRecordTableViewCell
//        let exportRecordCell = tableView.dequeueReusableCell(withIdentifier: ExportRecordTableViewCell.identifier, for: indexPath) as! ExportRecordTableViewCell
//        let usageRecordCell = tableView.dequeueReusableCell(withIdentifier: UsageRecordTableViewCell.identifier, for: indexPath) as! UsageRecordTableViewCell
//        let wasteRecordCell = tableView.dequeueReusableCell(withIdentifier: WasteRecordTableViewCell.identifier, for: indexPath) as! WasteRecordTableViewCell
//        let prepRecordCell = tableView.dequeueReusableCell(withIdentifier: PreparationRecordTableViewCell.identifier, for: indexPath) as! PreparationRecordTableViewCell
        
//        importRecordCell.indexPath = indexPath
//        importRecordCell.resizeDelegate = self
//        exportRecordCell.indexPath = indexPath
//        exportRecordCell.resizeDelegate = self
        let rmImport = rmImports[indexPath.row]
        let dateString = "\(MyDateFormatter.shared.getFormattedDateString(of: rmImport.date, with: .recordDate))"
        let timeString = "\(MyDateFormatter.shared.getFormattedDateString(of: rmImport.date, with: .recordTime))"
        let dateTimeString = "\(dateString) (\(timeString))"
        importRecordCell.importTotalLabel.text = "\(rmImport.total_amount)"
        importRecordCell.createDateTimeLabel.text = dateTimeString
        
        
//        wasteRecordCell.indexPath = indexPath
//        wasteRecordCell.resizeDelegate = self
//        prepRecordCell.indexPath = indexPath
//        prepRecordCell.resizeDelegate = self
        
        importRecordCell.isExpanded = false
        return importRecordCell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let importRecordCell = tableView.cellForRow(at: indexPath) as! ImportRecordTableViewCell
        tableView.performBatchUpdates {
            importRecordCell.isExpanded = !importRecordCell.isExpanded
        }
    }
}

extension RMImportRecordsVC: ResizeTableViewCellProtocol {
    func resize(from indexPath: IndexPath) {
        let importRecordCell = recordsTableView.cellForRow(at: indexPath) as! UsageRecordTableViewCell
        recordsTableView.performBatchUpdates {
            importRecordCell.isExpanded = !importRecordCell.isExpanded
        }
    }
}
