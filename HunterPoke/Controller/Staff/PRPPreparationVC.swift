//
//  PRPPreparationVC.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 30/10/2565 BE.
//

import UIKit
import RealmSwift

class PRPPreparationVC: UIViewController {

    @IBOutlet weak var recordsTableView: UITableView!
    @IBOutlet weak var todayDateLabel: UILabel!
    @IBOutlet weak var refreshedDateLabel: UILabel!
    
    var defaultRealm: Realm!
    var preparations: [Preparation] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        setupTable()
        let dateString = MyDateFormatter.shared.getFormattedDateString(of: Date(), with: .titleDateFormat)
        todayDateLabel.text = dateString
        refreshedDateLabel.text = dateString
    }
    
    override func viewWillAppear(_ animated: Bool) {
        prepareRealm()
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
        let preparationsResult = defaultRealm.objects(Preparation.self).sorted(byKeyPath: "date", ascending: false).where {
            $0.ingredientId == RealmManager.shared.currentIngredient._id
        }
        self.preparations = Array(preparationsResult)
        recordsTableView.reloadData()
    }
    
    private func setupTable() {
        recordsTableView.separatorColor = .clear
        recordsTableView.delegate = self
        recordsTableView.dataSource = self
        recordsTableView.register(UINib(nibName: "PreparationRecordTableViewCell", bundle: nil), forCellReuseIdentifier: PreparationRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "ExportRecordTableViewCell", bundle: nil), forCellReuseIdentifier: ExportRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "WasteRecordTableViewCell", bundle: nil), forCellReuseIdentifier: WasteRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "UsageRecordTableViewCell", bundle: nil), forCellReuseIdentifier: UsageRecordTableViewCell.identifier)
//        recordsTableView.register(UINib(nibName: "ImportRecordTableViewCell", bundle: nil), forCellReuseIdentifier: ImportRecordTableViewCell.identifier)
    }
    
    @IBAction func backClicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    

}

extension PRPPreparationVC: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return preparations.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        let importRecordCell = tableView.dequeueReusableCell(withIdentifier: ImportRecordTableViewCell.identifier, for: indexPath) as! ImportRecordTableViewCell
//        let exportRecordCell = tableView.dequeueReusableCell(withIdentifier: ExportRecordTableViewCell.identifier, for: indexPath) as! ExportRecordTableViewCell
//        let prepRecordCell = tableView.dequeueReusableCell(withIdentifier: UsageRecordTableViewCell.identifier, for: indexPath) as! UsageRecordTableViewCell
//        let wasteRecordCell = tableView.dequeueReusableCell(withIdentifier: WasteRecordTableViewCell.identifier, for: indexPath) as! WasteRecordTableViewCell
        let prepRecordCell = tableView.dequeueReusableCell(withIdentifier: PreparationRecordTableViewCell.identifier, for: indexPath) as! PreparationRecordTableViewCell
        
//        importRecordCell.indexPath = indexPath
//        importRecordCell.resizeDelegate = self
//        exportRecordCell.indexPath = indexPath
//        exportRecordCell.resizeDelegate = self
        let preparation = preparations[indexPath.row]
        let preparedAmount = preparation.preparedAmount
        let wasteAmount = preparation.wasteAmount
        
        if let yield = preparation.yield {
            prepRecordCell.yieldContainer.isHidden = false
            prepRecordCell.yieldLabel.text = "\(yield)%"
        } else {
            prepRecordCell.yieldContainer.isHidden = true
        }
        
        prepRecordCell.indexPath = indexPath
        prepRecordCell.resizeDelegate = self
        prepRecordCell.totalPreparationLabel.text = "\(preparedAmount)"
        
        if RealmManager.shared.currentGroupType == .NoPreparationWaste {
            prepRecordCell.wasteLabel.text = "--.--"
        } else {
            prepRecordCell.wasteLabel.text = "\(preparation.wasteAmount!)"
        }
        
        let createDate = MyDateFormatter.shared.getFormattedDateString(of: preparation.date, with: .recordDate)
        let createTime = MyDateFormatter.shared.getFormattedDateString(of: preparation.date, with: .recordTime)
        let modDate = MyDateFormatter.shared.getFormattedDateString(of: preparation.modified_date ?? preparation.date, with: .recordDate)
        let modTime = MyDateFormatter.shared.getFormattedDateString(of: preparation.modified_date ?? preparation.date, with: .recordTime)
        
        prepRecordCell.expirationLabel.text = MyDateFormatter.shared.getFormattedDateString(of: preparation.expire_date, with: .justDateSlash)
        prepRecordCell.createDateLabel.text = createDate + " (\(createTime))"
        prepRecordCell.modDateLabel.text = modDate + " (\(modTime))"
        
        
        
//        wasteRecordCell.indexPath = indexPath
//        wasteRecordCell.resizeDelegate = self
//        prepRecordCell.indexPath = indexPath
//        prepRecordCell.resizeDelegate = self
        
        prepRecordCell.isExpanded = false
        return prepRecordCell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let prepRecordCell = tableView.cellForRow(at: indexPath) as! PreparationRecordTableViewCell
        tableView.performBatchUpdates {
            prepRecordCell.isExpanded = !prepRecordCell.isExpanded
        }
    }
}

extension PRPPreparationVC: ResizeTableViewCellProtocol {
    func resize(from indexPath: IndexPath) {
        let prepRecordCell = recordsTableView.cellForRow(at: indexPath) as! PreparationRecordTableViewCell
        recordsTableView.performBatchUpdates {
            prepRecordCell.isExpanded = !prepRecordCell.isExpanded
        }
    }
}

