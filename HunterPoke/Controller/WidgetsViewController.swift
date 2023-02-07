//
//  WidgetViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 10/6/2565 BE.
//

/*
    Check Raw Material Usage
    ======================
 
    
    
 */

import UIKit
import RealmSwift

enum InventoryType: String {
    case RawMaterial = "Raw Material"
    case Prepared = "Prepared"
}

protocol RecordDelegate {
    func addWaste(type: InventoryType)
    func addImport(type: InventoryType)
    func addExport(type: InventoryType)
    func addPreparation()
    func editEndingBalance(type: InventoryType)
}

protocol ViewRecordsDelegate {
    func viewRmUsages()
    func viewPrpUsages()
    func viewPreparations()
    func viewRmImports()
    func viewRmExports()
    func viewPrpImports()
    func viewPrpExports()
}

class WidgetsViewController: UIViewController {
    
    @IBOutlet weak var bbContainerView: UIView!
    @IBOutlet weak var rmContainerView: UIView!
    @IBOutlet weak var rmBeginningBalance: UILabel!
    @IBOutlet weak var rmEndingBalance: UILabel!
    @IBOutlet weak var rmUsage: UILabel!
    @IBOutlet weak var rmWaste: UILabel!
    @IBOutlet weak var rmImport: UILabel!
    @IBOutlet weak var rmExport: UILabel!
    
    @IBOutlet weak var prpContainerView: UIView!
    
    @IBOutlet weak var prpBeginningBalance: UILabel!
    @IBOutlet weak var prpEndingBalance: UILabel!
    @IBOutlet weak var prpPreparation: UILabel!
    @IBOutlet weak var prpWaste: UILabel!
    @IBOutlet weak var prpImport: UILabel!
    @IBOutlet weak var prpExport: UILabel!
    
    @IBOutlet weak var prpEndingBalanceButton: UIButton!
    
    @IBOutlet weak var prpBalanceStack: UIStackView!
    
    @IBOutlet weak var rmUsageContainer: UIView!
    @IBOutlet weak var rmImportContainer: UIView!
    @IBOutlet weak var rmExportContainer: UIView!
    @IBOutlet weak var rmWasteContainer: UIView!
    @IBOutlet weak var prpPreparationContainer: UIView!
    @IBOutlet weak var prpEndingContainer: UIView!
    @IBOutlet weak var prpImportContainer: UIView!
    @IBOutlet weak var prpExportContainer: UIView!
    
    @IBOutlet weak var widgetCollectionView: UICollectionView!
    
    var defaultRealm: Realm!
    var rmUsages: [RM_Usage]!
    var rmWastes: [RM_Waste]!
    var rmImports: [RM_Import]!
    var rmExports: [RM_Export]!
    
    var prpUsages: [PRP_Usage]!
    var prpWastes: [PRP_Waste]!
    var prpImports: [PRP_Import]!
    var prpExports: [PRP_Export]!
    var preparations: [Preparation]!
    
    var ingredientDetailVC: IngredientDetailViewController!
    var recordDelegate: RecordDelegate!
    
    var group: Group!
    var ingredient: Ingredient!
    
    var hasPreparedBalance: Bool = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        showRawMaterial(true)
        addGesturesToWidgets()
        
        RealmManager.shared.currentIngredient = ingredient
        RealmManager.shared.currentGroup = group
        
//        currentWidgets = rawMatWidgets
//        widgetCollectionView.delegate = self
//        widgetCollectionView.dataSource = self
//        widgetCollectionView.register(UINib(nibName: "WidgetCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "widgetCell")
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        print("WidgetsVC")
        
        if defaultRealm != nil {
            prepareViews()
            prepareRecords()
            refresh()
        } else {
            prepareViews()
            prepareRealm()
        }
        
        if rmEndingBalance.text != nil {
            
        }
    }
    
    
    func prepareViews() {
        guard let group = group else { return }
        
        
        if group.groupType == .ShelfLife1 {
            prpBeginningBalance.text = "0.0"
            prpEndingBalance.text = "0.0"
            prpEndingBalanceButton.isHidden = true
        }
        
        if group.groupType == .ShelfLife0 {
            prpContainerView.isHidden = true
            hasPreparedBalance = false
        }
        
        
    }
    
    func prepareRealm() {
        Task {
            let config = RealmManager.shared.defaultRealmConfig
            self.defaultRealm = try await Realm(configuration: config!)
            print("Default Realm: \(defaultRealm.debugDescription)")
            prepareRecords()
            refresh()
        }
    }
    
    func prepareRecords() {
        
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [getDatePredicate(date: Date()), getIngredientPredicate(id: ingredient._id)])
        
        self.rmUsages = Array(defaultRealm.objects(RM_Usage.self).filter(predicate))
        self.rmWastes = Array(defaultRealm.objects(RM_Waste.self).filter(predicate))
        self.rmImports = Array(defaultRealm.objects(RM_Import.self).filter(predicate))
        self.rmExports = Array(defaultRealm.objects(RM_Export.self).filter(predicate))
        
        print("==========================")
        print("Fetched Records\n")
        print("RM_Usages: \(rmUsages.count)")
        print("RM_Wasetes: \(rmWastes.count)")
        print("RM_Imports: \(rmImports.count)")
        print("RM_Exports: \(rmExports.count)")
        print("==========================")
        
        guard let group = group else { return }
        if group.groupType != .ShelfLife0 {
            self.prpUsages = Array(defaultRealm.objects(PRP_Usage.self).filter(predicate))
            self.prpWastes = Array(defaultRealm.objects(PRP_Waste.self).filter(predicate))
            self.prpImports = Array(defaultRealm.objects(PRP_Import.self).filter(predicate))
            self.prpExports = Array(defaultRealm.objects(PRP_Export.self).filter(predicate))
            self.preparations = Array(defaultRealm.objects(Preparation.self).filter(predicate))
        }
    }
    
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
    
    
    func showRawMaterial(_ state: Bool) {
        if state {
            rmContainerView.alpha = 1
            prpContainerView.alpha = 0
            
            rmContainerView.isHidden = false
            prpContainerView.isHidden = true
            
            rmContainerView.isUserInteractionEnabled = true
            prpContainerView.isUserInteractionEnabled = false
        } else {
            rmContainerView.alpha = 0
            prpContainerView.alpha = 1
            
            rmContainerView.isHidden = true
            prpContainerView.isHidden = false
            
            rmContainerView.isUserInteractionEnabled = false
            prpContainerView.isUserInteractionEnabled = true
        }
    }
    
    func refresh() {
        
        refreshRMUsages(usages: rmUsages)
        refreshRMWastes(wastes: rmWastes)
        refreshRMImports(imports: rmImports)
        refreshRMExports(exports: rmExports)
        
        if hasPreparedBalance {
            refreshPRPUsages(usages: prpUsages)
            refreshPRPWastes(wastes: prpWastes)
            refreshPRPImports(imports: prpImports)
            refreshPRPExports(exports: prpExports)
            refreshPreparations(preparations: preparations)
        }
    }
    
    // MARK: - Raw Material
    
    func refreshRMUsages(usages: [RM_Usage]) {
        
        if !usages.isEmpty {
            
            let rmUsage = usages.first!
            
            print("================")
            print("Today RM_Usage:")
            print("Beginning Balance: \(rmUsage.beginningBalance)")
            print("Created Date: \(MyDateFormatter.shared.getFormattedDateString(of: rmUsage.date, with: .databaseType))")
            print("================")
            
            let beginning = rmUsage.beginningBalance
            let ending = rmUsage.endingBalance
            
            DispatchQueue.main.async {
                
                self.rmBeginningBalance.text = "\(beginning)"
                
                if let ending = ending {
                    self.rmEndingBalance.text = "\(ending)"
                } else {
                    self.rmEndingBalance.text = "--.--"
                }
                
                self.rmUsage.text = "\(rmUsage.usageAmount ?? 0.0)"
            }
            
        } else {
            
            let oldRMUsages = defaultRealm.objects(RM_Usage.self).filter(getIngredientPredicate(id: ingredient._id))
            let recentRMUsage = oldRMUsages.sorted(byKeyPath: "date", ascending: false).first!
            let newRMUsage = RM_Usage()
            
            newRMUsage.ingredientId = ingredient._id
            newRMUsage.partition = RealmManager.shared.partition
            
            if recentRMUsage.endingBalance == nil {
                
                newRMUsage.beginningBalance = recentRMUsage.beginningBalance
                
            } else {
                
                newRMUsage.beginningBalance = recentRMUsage.endingBalance!
                
            }
            
            do {
                try defaultRealm.write {
                    defaultRealm.add(newRMUsage)
                }
                
                refreshRMUsages(usages: [newRMUsage])
                
            } catch {
                print("Error adding new rm_usage")
                print(error.localizedDescription)
            }
        }
    }
    
    func refreshRMWastes(wastes: [RM_Waste]) {
        var totalWaste = 0.0
        for waste in wastes {
            totalWaste += waste.amount
        }
        rmWaste.text = "\(totalWaste)"
    }
    
    func refreshRMImports(imports: [RM_Import]) {
        var totalImport = 0.0
        for myImport in imports {
            totalImport += myImport.total_amount
        }
        rmImport.text = "\(totalImport)"
    }
    
    func refreshRMExports(exports: [RM_Export]) {
        var totalExport = 0.0
        for export in exports {
            totalExport += export.total_amount
        }
        rmExport.text = "\(totalExport)"
    }
    
    // MARK: - Preparartion
    
    func refreshPRPUsages(usages: [PRP_Usage]) {
        
        if !usages.isEmpty {
            let prpUsage = usages.first!
            print("Today RM_Usage:")
            print(prpUsage)
            let beginning = prpUsage.beginningBalance
            let ending = prpUsage.endingBalance
            
            self.prpBeginningBalance.text = "\(beginning)"
            
            if let ending = ending {
                
                self.prpEndingBalance.text = "\(ending)"
                
            } else {
                
                if RealmManager.shared.currentGroupType == .ShelfLife1 {
                    prpEndingBalance.isHidden = true
                    do {
                        
                        try defaultRealm.write {
                            prpUsage.endingBalance = 0.0
                        }
                        
                    } catch {
                        print(error.localizedDescription)
                    }
                    
                    self.prpEndingBalance.text = "0.0"
                    
                    
                } else {
                    self.rmEndingBalance.text = "--.--"
                }
            }
            
        } else {
            
            do {
                let oldPRPUsages = defaultRealm.objects(PRP_Usage.self).filter(getIngredientPredicate(id: ingredient._id))
                let recentPRPUsage = oldPRPUsages.sorted(byKeyPath: "date", ascending: false).first!
                let newPRPUsage = PRP_Usage()
                newPRPUsage.ingredientId = ingredient._id
                newPRPUsage.partition = RealmManager.shared.partition
                
                if group.groupType == .ShelfLife1 {
                    
                    newPRPUsage.beginningBalance = 0.0
                    newPRPUsage.endingBalance = 0.0
                    
                } else {
                    
                    newPRPUsage.beginningBalance = recentPRPUsage.endingBalance ?? recentPRPUsage.beginningBalance
                }
                
                try defaultRealm.write({
                    
                    defaultRealm.add(newPRPUsage)
                    
                })
                   
                prpBeginningBalance.text = "\(newPRPUsage.beginningBalance)"
                prpEndingBalance.text = "\(0.0)"
                prpPreparation.text = "\(0.0)"
                
            } catch {
                print("Error fetching old prepared usages.")
            }
            
        }
    }
    
    func refreshPRPWastes(wastes: [PRP_Waste]) {
        var totalWaste = 0.0
        for waste in wastes {
            totalWaste += waste.amount
        }
        prpWaste.text = "\(totalWaste)"
    }
    
    func refreshPRPImports(imports: [PRP_Import]) {
        var totalImport = 0.0
        for myImport in imports {
            totalImport += myImport.total_amount
        }
        prpImport.text = "\(totalImport)"
    }
    
    func refreshPRPExports(exports: [PRP_Export]) {
        var totalExport = 0.0
        for export in exports {
            totalExport += export.total_amount
        }
        prpExport.text = "\(totalExport)"
    }
    
    func refreshPreparations(preparations: [Preparation]) {
        var totalPrep = 0.0
        for preparation in preparations {
            totalPrep += preparation.preparedAmount
        }
        
        prpPreparation.text = "\(totalPrep)"
    }
    
    
    
    
    
}

// MARK: - Add Records Buttons

extension WidgetsViewController {
    
    @IBAction func addWaste(sender: Any) {
        if rmContainerView.isHidden {
            recordDelegate.addWaste(type: .Prepared)
        } else {
            recordDelegate.addWaste(type: .RawMaterial)
        }
        
    }
    
    @IBAction func addPreparation(sender: Any) {
        recordDelegate.addPreparation()
    }
    
    @IBAction func addImport(sender: Any) {
        if rmContainerView.isHidden {
            recordDelegate.addImport(type: .Prepared)
        } else {
            recordDelegate.addImport(type: .RawMaterial)
        }
    }
    
    @IBAction func addExport(sender: Any) {
        if rmContainerView.isHidden {
            recordDelegate.addExport(type: .Prepared)
        } else {
            recordDelegate.addExport(type: .RawMaterial)
        }
    }
    
    @IBAction func editRMEndingBalance(sender: Any) {
        recordDelegate.editEndingBalance(type: .RawMaterial)
    }
    
    @IBAction func editPRPEndingBalance(sender: Any) {
        recordDelegate.editEndingBalance(type: .Prepared)
    }
}


// MARK: - Widgets Tapped

extension WidgetsViewController {
    
    func addGesturesToWidgets() {
        rmUsageContainer.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.rmUsageTapped(_:))))
        prpEndingContainer.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.prpEndingTapped(_:))))
        prpPreparationContainer.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.prpPreparationTapped(_:))))
        rmImportContainer.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.rmImportTapped(_:))))
        rmWasteContainer.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(rmWasteTapped(_:))))
        rmExportContainer.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(rmExportTapped(_:))))

    }
    
    @objc func rmUsageTapped(_ sender: UITapGestureRecognizer) {
        print(#function)
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        let rmUsageRecordsVC = storyboard.instantiateViewController(withIdentifier: "rmUsageRecordsScene") as! RMUsageRecordsVC
        rmUsageRecordsVC.modalPresentationStyle = .fullScreen
        rmUsageRecordsVC.ingredient = ingredient
        self.navigationController?.pushViewController(rmUsageRecordsVC, animated: true)
    }
    
    @objc func rmWasteTapped(_ sender: UITapGestureRecognizer) {
        print(#function)
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        let rmWasteRecordsVC = storyboard.instantiateViewController(withIdentifier: "rmWasteRecordsVC") as! RMWasteRecordsVC
        rmWasteRecordsVC.ingredient = ingredient
        rmWasteRecordsVC.modalPresentationStyle = .fullScreen
        self.navigationController?.pushViewController(rmWasteRecordsVC, animated: true)
    }
    
    @objc func rmExportTapped(_ sender: UITapGestureRecognizer) {
        print(#function)
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        let rmWasteRecordsVC = storyboard.instantiateViewController(withIdentifier: "rmExportRecordsVC") as! RMExportRecordsVC
        rmWasteRecordsVC.ingredient = ingredient
        rmWasteRecordsVC.modalPresentationStyle = .fullScreen
        self.navigationController?.pushViewController(rmWasteRecordsVC, animated: true)
    }
    
    
    
    @objc func prpEndingTapped(_ sender: UITapGestureRecognizer) {
        print(#function)
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        let prpUsageRecordsVC = storyboard.instantiateViewController(withIdentifier: "prpUsageRecordsScene") as! PRPUsageRecordsVC
        prpUsageRecordsVC.ingredient = ingredient
        prpUsageRecordsVC.modalPresentationStyle = .fullScreen
        self.navigationController?.pushViewController(prpUsageRecordsVC, animated: true)
    }
    
    @objc func prpPreparationTapped(_ sender: UITapGestureRecognizer) {
        print(#function)
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        let prpPreparationVC = storyboard.instantiateViewController(withIdentifier: "prpPreparationRecordsScene") as! PRPPreparationVC
        prpPreparationVC.modalPresentationStyle = .fullScreen
        self.navigationController?.pushViewController(prpPreparationVC, animated: true)
    }
    
    @objc func prpImportTapped(_ sender: UITapGestureRecognizer) {
        print(#function)
    }
    
    @objc func rmImportTapped(_ sender: UITapGestureRecognizer) {
        print(#function)
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        let rmImportVC = storyboard.instantiateViewController(withIdentifier: "rmImportRecordsVC") as! RMImportRecordsVC
        rmImportVC.ingredient = ingredient
        rmImportVC.modalPresentationStyle = .fullScreen
        self.navigationController?.pushViewController(rmImportVC, animated: true)
    }
    
}



// MARK: CollectionView Delegate, DataSource
//extension WidgetsViewController: UICollectionViewDelegate, UICollectionViewDataSource {
//
//    func numberOfSections(
//        in collectionView: UICollectionView) -> Int {
//            return 1
//        }
//
//    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
//        return currentWidgets.count
//    }
//
//    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
//        let widgetCell = collectionView.dequeueReusableCell(withReuseIdentifier: "widgetCell", for: indexPath) as! WidgetCollectionViewCell
//        let widget = currentWidgets[indexPath.row]
//
//        widgetCell.iconView.iconImage = widget.iconImage
//        widgetCell.widgetThemeColor = widget.themeColor
//        widgetCell.titleLabel.text = widget.name
//        widgetCell.numberLabel.text = "\(widget.value)"
//
//        if indexPath.row % 2 == 0 {
//            widgetCell.leadingPaddingConstraint.constant = 30
//            widgetCell.trailingPaddingConstraint.constant = 10
//        } else {
//            widgetCell.leadingPaddingConstraint.constant = 10
//            widgetCell.trailingPaddingConstraint.constant = 30
//        }
//        //
//        //        widgetCell.leadingPaddingConstraint.constant = 0
//        //        widgetCell.trailingPaddingConstraint.constant = 0
//
//        widgetCell.widgetViewControllerProtocolDelegate = ingredientDetailVC
//        if widget.hasAddButton {
//            widgetCell.addButton.isHidden = false
//        } else {
//            widgetCell.addButton.isHidden = true
//        }
//
//        return widgetCell
//    }
//
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
//        return 0
//    }
//
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
//        return 0
//    }
//}
//
//extension WidgetsViewController: UICollectionViewDelegateFlowLayout {
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//        print("WidgetCollectionVeiw Size: \(widgetCollectionView.frame.width) , \(widgetCollectionView.frame.height)")
//        return CGSize(width: (widgetCollectionView.frame.width/2), height: 200)
//    }
//}
//
//extension WidgetViewController: WidgetViewControllerProtocol {
//    func showRecordView(ofType inventoryType: InventoryType, forRecord recordType: RecordType) {
//        
//    }
//}
