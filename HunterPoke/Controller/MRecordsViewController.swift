//
//  MRecordsViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 5/11/2565 BE.
//

import UIKit
import RealmSwift

enum RecordType: String {
    case Usage
    case Import
    case Export
    case Waste
    case Preparations
}

class MRecordsViewController: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var ingredientMenuSegmentedControl: NeonSegmentedControl!
    @IBOutlet weak var ingredientMenuCollectionView: UICollectionView!
    @IBOutlet weak var recordsTableView: UITableView!
    @IBOutlet weak var emquartierButton: JigglyButton!
    @IBOutlet weak var commonsButton: JigglyButton!
    
    
    // Variables
    var generalRealm: Realm!
    var commonsRealm: Realm!
    var emquartierRealm: Realm!
    
    var currentRealm: Realm!
    
    lazy var groups: [Group] = { return [] }()
    lazy var rmWastes: [RM_Waste] = { return [] }()
    lazy var prpWastes: [PRP_Waste] = { return [] }()
    lazy var rmUsages: [RM_Usage] = { return [] }()
    lazy var prpUsages: [PRP_Usage] = { return [] }()
    lazy var preparations: [Preparation] = { return [] }()
    
    lazy var currentRMWastes: [RM_Waste] = { return [] }()
    lazy var currentPRPWastes: [RM_Waste] = { return [] }()
    lazy var currentRMUsages: [RM_Usage] = { return [] }()
    lazy var currentPRPUsages: [PRP_Usage] = { return [] }()
    lazy var currentPRPparations: [Preparation] = { return [] }()
    
    var currentRawMatIngredientDict: [String: Double] = [:]
    var currentPrepIngredientDict: [String: Double] = [:]
    
    var currentGroup: Group!
    var recordType: RecordType!
    var inventory: InventoryType = .RawMaterial
    
    // For Records TableView
    var selectedIngredientId: String?
    var selectedIndexPath: IndexPath?
    var selection: (group: String, ingredient: String)? = nil {
        didSet {
            print("== Selected ==")
            guard let _ = selection else { print("NULL"); return }
            
            print("Group: \(selection!.group) | Ingredient: \(selection!.ingredient)")
        }
    }
    
    // Others
    lazy var groupTitles: [String] = {
        
        var groupTitles: [String] = []
        for group in groups {
            print("Group: \(group.name)")
            groupTitles.append(group.name)
        }

        return groupTitles
    }()
    
    lazy var rmUsagesIngredientDict: [String: Double] = { return [:] }()
    lazy var prpUsagesIngredientDict: [String: Double] = { return [:] }()
    lazy var currentUsageIngredientDict: [String: Double] = { return [:] }()
    
    lazy var rmWasteIngredientDict: [String: Double] = { return [:] }()
    lazy var prpWasteIngredientDict: [String: Double] = { return [:] }()
    lazy var currentWasteIngredientDict: [String: Double] = { return [:] }()
    
    lazy var preparationIngredientDict: [String: Double] = { return [:] }()
    

    override func viewDidLoad() {
        super.viewDidLoad()
        
        emquartierButton.selectionState = true
        prepareViews()
        prepareRecordsTable()
        prepareRealm()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationItem.setHidesBackButton(true, animated: true)
    }
    
    @IBAction func backButtonClicked(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func prepareRealm() {
        
        Task {
            do {
                let generalConfig = RealmManager.shared.generalRealmConfig
                let commonsConfig = RealmManager.shared.commonsRealmConfig
                let emquartierConfig = RealmManager.shared.emquartierRealmConfig
                
                self.generalRealm = try Realm(configuration: generalConfig!)
                self.commonsRealm = try Realm(configuration: commonsConfig!)
                self.emquartierRealm = try Realm(configuration: emquartierConfig!)
                
                self.currentRealm = self.emquartierRealm
                
                // Fetch Groups
                fetchGroups()
                
                // Fetch and Prepare Data
                refreshData()
                
            } catch {
                print(error.localizedDescription)
            }
        }
    }
    
    func prepareViews() {
        ingredientMenuSegmentedControl.delegate = self
        
        titleLabel.text = recordType.rawValue
        ingredientMenuCollectionView.delegate = self
        ingredientMenuCollectionView.dataSource = self
        ingredientMenuCollectionView.register(UINib(nibName: "IngredientUnitCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ingredientUnitCell")
    }
    
    func prepareRecordsTable() {
        recordsTableView.separatorColor = .clear
        recordsTableView.delegate = self
        recordsTableView.dataSource = self
        recordsTableView.register(UINib(nibName: "PreparationRecordTableViewCell", bundle: nil), forCellReuseIdentifier: PreparationRecordTableViewCell.identifier)
        recordsTableView.register(UINib(nibName: "ExportRecordTableViewCell", bundle: nil), forCellReuseIdentifier: ExportRecordTableViewCell.identifier)
        recordsTableView.register(UINib(nibName: "WasteRecordTableViewCell", bundle: nil), forCellReuseIdentifier: WasteRecordTableViewCell.identifier)
        recordsTableView.register(UINib(nibName: "UsageRecordTableViewCell", bundle: nil), forCellReuseIdentifier: UsageRecordTableViewCell.identifier)
        recordsTableView.register(UINib(nibName: "ImportRecordTableViewCell", bundle: nil), forCellReuseIdentifier: ImportRecordTableViewCell.identifier)
    }
    
    
    func refreshData() {
        switch recordType {
        case .Usage:
            
            fetchRMUsages()
            fetchPRPUsages()
            prepareUsages()
            
        case .Import:
            print("My name is Jeff")
        case .Export:
            print("My name is Jeff")
        case .Waste:
            
            fetchRMWastes()
            fetchPRPWastes()
            prepareWastes()
            
        case .Preparations:
            print("My name is Jeff")
        case .none:
            fatalError()
        }
    }
    
    func fetchGroups() {
        self.groups = Array(generalRealm.objects(Group.self))
        print("TOTAL GROUPS: \(groups.count)")
        currentGroup = groups[0]
        ingredientMenuSegmentedControl.setButtonTitles(buttonTitles: groupTitles)
    }
    
    
    @IBAction func branchSelected(_ sender: JigglyButton) {
        switch sender.tag {
        case 0:
            commonsButton.selectionState = false
            currentRealm = emquartierRealm
            print("Emquartier Branch - selected")
        case 1:
            emquartierButton.selectionState = false
            currentRealm = commonsRealm
            print("Commons Branch - selected")
        default:
            print("Commons Branch - selected")
        }
        
        refreshData()
        selection = nil
        currentRMUsages.removeAll()
        currentRMWastes.removeAll()
        currentPRPUsages.removeAll()
        currentPRPparations.removeAll()
        ingredientMenuCollectionView.reloadData()
        recordsTableView.reloadData()
    }
    
    
    // MARK: - Usages
    
    func fetchRMUsages() {
        let usages = currentRealm.objects(RM_Usage.self).sorted(byKeyPath: "ingredientId").filter(getDatePredicate(date: Date()))
        self.rmUsages = Array(usages)
        recordsTableView.reloadData()
    }
    
    func fetchPRPUsages() {
        let usages = currentRealm.objects(PRP_Usage.self).sorted(byKeyPath: "ingredientId").filter(getDatePredicate(date: Date()))
        self.prpUsages = Array(usages)
        recordsTableView.reloadData()
    }
    
    func prepareUsages() {
        
        for group in groups {
            for ingredient in group.ingredients {
                
                let id = ingredient._id
                var tempRMUsage: Double = -1
                var tempPRPUsage: Double = -1
                
                for rmUsage in rmUsages {
                    
                    if id == rmUsage.ingredientId {
                        tempRMUsage = rmUsage.usageAmount ?? 0.0
                    }

                }
                
                for prpUsage in prpUsages {
                    
                    if id == prpUsage.ingredientId {
                        tempPRPUsage = prpUsage.usageAmount ?? 0.0
                    }
                    
                }
                
                rmUsagesIngredientDict[id] = tempRMUsage
                prpUsagesIngredientDict[id] = tempPRPUsage
                
            }
        }
        
        currentUsageIngredientDict = rmUsagesIngredientDict
        ingredientMenuCollectionView.reloadData()
    }
    
    
    // MARK: - Wastes
    func fetchRMWastes() {
        let wastes = currentRealm.objects(RM_Waste.self).sorted(byKeyPath: "ingredientId").filter(getDatePredicate(date: Date()))
        self.rmWastes = Array(wastes)
    }
    
    func fetchPRPWastes() {
        let wastes = currentRealm.objects(PRP_Waste.self).sorted(byKeyPath: "ingredientId").filter(getDatePredicate(date: Date()))
        self.prpWastes = Array(wastes)
    }
    
    func prepareWastes() {
        
        rmWasteIngredientDict.removeAll()
        
        for group in groups {
            for ingredient in group.ingredients {
                
                let id = ingredient._id
                var totalRMWaste = 0.0
                var totalPRPWaste = 0.0

                
                for rmWaste in rmWastes {
                    if rmWaste.ingredientId == id {
                        totalRMWaste += rmWaste.amount
                    }
                }
                
                for prpWaste in prpWastes {
                    if prpWaste.ingredientId == id {
                        totalPRPWaste += prpWaste.amount
                    }
                }
                
                rmWasteIngredientDict[id] = totalRMWaste
                prpWasteIngredientDict[id] = totalPRPWaste
            }
        }
        
        currentWasteIngredientDict = rmWasteIngredientDict
        ingredientMenuCollectionView.reloadData()
    }
}



// MARK: - CollectionView

extension MRecordsViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {

        return currentGroup == nil ? 0 : currentGroup!.ingredients.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let ingredient = currentGroup.ingredients[indexPath.row]
        let unitIngredientCell = collectionView.dequeueReusableCell(withReuseIdentifier: "ingredientUnitCell", for: indexPath) as! IngredientUnitCollectionViewCell
        
        if recordType == .Usage {
            
            let usageValue = currentUsageIngredientDict[ingredient._id]
            
            if usageValue == -1 {
                unitIngredientCell.ingredientValue.text = "--.--"
            } else {
                unitIngredientCell.ingredientValue.text = "\(usageValue!)"
            }
            
        } else if recordType == .Preparations {
            
            unitIngredientCell.ingredientValue.text = "\(preparationIngredientDict[ingredient._id] ?? 0.0)"
            
        } else if recordType == .Waste {
            
            unitIngredientCell.ingredientValue.text = "\(currentWasteIngredientDict[ingredient._id] ?? 0.0)"
        
        }else {
            
            unitIngredientCell.ingredientValue.text = "\(rmWasteIngredientDict[ingredient._id] ?? 0.0)"
            
        }
        
        if let selection = selection,
           selection.group == currentGroup._id,
           selection.ingredient == ingredient._id {
            
            unitIngredientCell.containerView.borderColor = UIColor(named: K.Colors.primary)!
            unitIngredientCell.containerView.borderWidth = 2
        } else {
            unitIngredientCell.containerView.borderColor = UIColor(named: K.Colors.gray3)!
            unitIngredientCell.containerView.borderWidth = 1
        }
        
        unitIngredientCell.ingredientName.text = ingredient.name
        unitIngredientCell.ingredientImage.image = UIImage(data: ingredient.image)
        
        return unitIngredientCell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.frame.width - 30) / 4
        let height = (collectionView.frame.height - 10) / 2
        
        return CGSize(width: width, height: height)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    
        let groupId = currentGroup._id
        let ingredientId = currentGroup.ingredients[indexPath.row]._id
//        let unitIngredientCell = collectionView.cellForItem(at: indexPath) as! IngredientUnitCollectionViewCell
        
        self.selection = (group: groupId, ingredient: ingredientId)
        
        print(ingredientId)
        
        if recordType == .Usage {
            setCurrentRMUsages(ingredientId: ingredientId)
        } else {
            setCurrentRMWastes(ingredientId: ingredientId)
        }
        
        ingredientMenuCollectionView.reloadData()
        
    }
    
    func setCurrentRMUsages(ingredientId: String) {
        currentRMUsages = rmUsages.filter {
            return $0.ingredientId == ingredientId
        }
        
        print(#function)
        print(currentRMUsages)
        recordsTableView.reloadData()
    }
    
    func setCurrentRMWastes(ingredientId: String) {
        currentRMWastes = rmWastes.filter {
            return $0.ingredientId == ingredientId
        }
        
        print(#function)
        print(currentRMWastes)
        recordsTableView.reloadData()
    }
    
}

extension MRecordsViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
}

// MARK: - Predicate Methods
extension MRecordsViewController {
    
    func getDatePredicate(date: Date) -> NSPredicate {
        let startOfday = MyDateFormatter.shared.getStartofDay(date: date)
        let endOfday = MyDateFormatter.shared.getEndDay(date: date)
        
        print(#function)
        print(startOfday)
        print(endOfday)
        
        return NSPredicate(format: "date >= %@ AND date < %@", argumentArray: [startOfday, endOfday])// datePredicate
    }
    
    func getIngredientPredicate(id: String) -> NSPredicate {
        return NSPredicate(format: "ingredientId == %@", id)
    }
    
    func getDateANDIngredientPredicate(date: Date, ingredientId: String) -> NSPredicate {
        return NSCompoundPredicate(andPredicateWithSubpredicates: [getDatePredicate(date: date), getIngredientPredicate(id: ingredientId)])
    }
}


// MARK: - NeonSegmented Delegate
extension MRecordsViewController: NeonSegmentedControlDelegate {
    
    func changeSegment(at index: Int, title: String, _ sender: NeonSegmentedControl) {
        currentGroup = groups[index]
        ingredientMenuCollectionView.reloadData()
    }
}

// MARK: - Record TableView
extension MRecordsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch recordType {
        case .Usage:
            if inventory == .RawMaterial {
                return currentRMUsages.count
            } else {
                return currentPRPUsages.count
            }
        case .Import:
            return 0
        case .Export:
            return 0
        case .Waste:
            if inventory == .RawMaterial {
                return currentRMWastes.count
            } else {
                return currentPRPWastes.count
            }
        case .Preparations:
            return 0
        case .none:
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        switch recordType {
            
        case .Usage:
            
//            if inventory == .RawMaterial
            
            let usageRecordCell = tableView.dequeueReusableCell(withIdentifier: UsageRecordTableViewCell.identifier, for: indexPath) as! UsageRecordTableViewCell

            let rmUsage = currentRMUsages[indexPath.row]
            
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
            
        case .Import:
            
            let importRecordCell = tableView.dequeueReusableCell(withIdentifier: ImportRecordTableViewCell.identifier, for: indexPath) as! ImportRecordTableViewCell
            return importRecordCell
            
        case .Export:
            
            let exportRecordCell = tableView.dequeueReusableCell(withIdentifier: ExportRecordTableViewCell.identifier, for: indexPath) as! ExportRecordTableViewCell
            return exportRecordCell
            
        case .Waste:
            
            let wasteRecordCell = tableView.dequeueReusableCell(withIdentifier: WasteRecordTableViewCell.identifier, for: indexPath) as! WasteRecordTableViewCell
            
            let rmWaste = currentRMWastes[indexPath.row]
            
            let dateString = "\(MyDateFormatter.shared.getFormattedDateString(of: rmWaste.date, with: .recordDate))"
            let timeString = "\(MyDateFormatter.shared.getFormattedDateString(of: rmWaste.date, with: .recordTime))"
            let dateTimeString = "\(dateString) (\(timeString))"
            
            wasteRecordCell.wasteTotalLabel.text = "\(rmWaste.amount)"
            wasteRecordCell.createDateTimeLabel.text = dateTimeString
            wasteRecordCell.reasonLabel.text = rmWaste.reason
            wasteRecordCell.indexPath = indexPath
            
            wasteRecordCell.isExpanded = true
            
            return wasteRecordCell
            
        case .Preparations:
            
            let prepRecordCell = tableView.dequeueReusableCell(withIdentifier: PreparationRecordTableViewCell.identifier, for: indexPath) as! PreparationRecordTableViewCell
            return prepRecordCell
            
        case .none:
            
            let prepRecordCell = tableView.dequeueReusableCell(withIdentifier: PreparationRecordTableViewCell.identifier, for: indexPath) as! PreparationRecordTableViewCell
            return prepRecordCell
            
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        switch recordType {
        case .Usage:
            let usageRecordCell = recordsTableView.cellForRow(at: indexPath) as! UsageRecordTableViewCell
            recordsTableView.performBatchUpdates {
                usageRecordCell.isExpanded = !usageRecordCell.isExpanded
            }
        case .Import:
            print("My name is Jeff")
        case .Export:
            print("My name is Jeff")
        case .Waste:
            print("My name is Jeff")
        case .Preparations:
            print("My name is Jeff")
        case .none:
            fatalError()
        }
    }
}

extension MRecordsViewController: ResizeTableViewCellProtocol {
    func resize(from indexPath: IndexPath) {
        switch recordType {
        case .Usage:
            let usageRecordCell = recordsTableView.cellForRow(at: indexPath) as! UsageRecordTableViewCell
            recordsTableView.performBatchUpdates {
                usageRecordCell.isExpanded = !usageRecordCell.isExpanded
            }
        case .Import:
            print("My name is Jeff")
        case .Export:
            print("My name is Jeff")
        case .Waste:
            print("My name is Jeff")
        case .Preparations:
            print("My name is Jeff")
        case .none:
            fatalError()
        }
    }
}


