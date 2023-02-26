//
//  MDashboardViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 30/9/2565 BE.
//

import UIKit
import RealmSwift
import SwiftLoader

class MDashboardViewController: UIViewController {
    
    /// TAG INFORMATIONS
    /// ================
    /// MDashboardVC will have 5 main views
    ///         1. RawMat Usage
    ///         2. Prepared Usage
    ///         3. Yield
    ///         4. Preparations
    ///         5. Wastes
    /// Based on those number, corresponding views will have same number of tags (i.e., NeonSegmentControl, CollectionView)
    ///
    
    // Outlets
    // RmWaste
    @IBOutlet weak var wasteSegmentControl: NeonSegmentedControl!
    @IBOutlet weak var rmWasteCollectionView: UICollectionView!
    
    // Prepared Amounts
    @IBOutlet weak var preparationSegmentControl: NeonSegmentedControl!
    @IBOutlet weak var preparationCollectionView: UICollectionView!
    
    // Usages
    @IBOutlet weak var usageSegmentedControl: NeonSegmentedControl!
    @IBOutlet weak var usageCollectionView: UICollectionView!
    
    // Views
    @IBOutlet weak var dateLabel: UILabel!
    
    // Branch Buttons
    @IBOutlet weak var emquartierButton: JigglyButton!
    @IBOutlet weak var commonsButton: JigglyButton!
    
    // Variables
    var generalRealm: Realm!
    var commonsRealm: Realm!
    var emquartierRealm: Realm!
    
    var currentRealm: Realm!
    
    var groups: [Group] = []
    var rmWastes: [RM_Waste] = []
    var rmUsages: [RM_Usage] = []
    var prpUsages: [PRP_Usage] = []
    var preparations: [Preparation] = []
    
    
    // RMUsages + PRPUsages -> Usages
    // RMUsages
    var rmUsagesIngredientDict: [String: Double] = [:]
    
    
    // Usages
    var prpUsagesIngredientDict: [String: Double] = [:]
    
    var currentUsageIngredientDict: [String: Double] = [:]
    var currentUsageGroup: Group!
    
    // Wastes
    var rmWasteIngredientDict: [String: Double] = [:]
    var currentRMWasteGroup: Group!
    
    // Prepared Amount
    var preparationIngredientDict: [String: Double] = [:]
    var currentPreparationGroup: Group!
    
    // Others
    lazy var groupTitles: [String] = {
        
        var groupTitles: [String] = []
        for group in groups {
            groupTitles.append(group.name)
        }

        return groupTitles
    }()
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        emquartierButton.selectionState = true
        prepareCollectionViews()
        prepareBranchButtons()
        
        if generalRealm == nil {
            
            SwiftLoader.show(animated: true)
            
            Task {
                await prepareRealm()
                
                // Fetch Data
                SwiftLoader.hide()
                fetchGroups()
                branchSelected(emquartierButton)
                
                print("Done Prepare Realm/ Fetch Data/ Prepare Records")
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        dateLabel.text = "\(MyDateFormatter.shared.getFormattedDateString(of: Date(), with: .titleDateFormat))"
    }t
    
    func prepareCollectionViews() {
        
        let refreshControl = UIRefreshControl()
        
        // Preparations
        preparationCollectionView.tag = 4
        preparationCollectionView.delegate = self
        preparationCollectionView.dataSource = self
        preparationCollectionView.register(UINib(nibName: "IngredientUnitCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ingredientUnitCell")
        
        // RMWaste
        rmWasteCollectionView.tag = 5
        rmWasteCollectionView.delegate = self
        rmWasteCollectionView.dataSource = self
        rmWasteCollectionView.register(UINib(nibName: "IngredientUnitCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ingredientUnitCell")
        
        // Usages
        usageCollectionView.tag = 1
        usageCollectionView.delegate = self
        usageCollectionView.dataSource = self
        usageCollectionView.register(UINib(nibName: "IngredientUnitCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ingredientUnitCell")
    }
    
    func prepareBranchButtons() {
        emquartierButton.tag = 0
        commonsButton.tag = 1
    }
    
    func prepareRealm() async {
        do {
            let generalConfig = RealmManager.shared.generalRealmConfig
            let commonsConfig = RealmManager.shared.commonsRealmConfig
            let emquartierConfig = RealmManager.shared.emquartierRealmConfig
            
            self.generalRealm = try await Realm(configuration: generalConfig!)
            self.commonsRealm = try await Realm(configuration: commonsConfig!)
            self.emquartierRealm = try await Realm(configuration: emquartierConfig!)
            
        } catch {
            print(error.localizedDescription)
        }
    }
    
    @objc func refreshEmquartier(_ sender: UIRefreshControl) {
        
        print("Refreshing realm for Emquartier branch.")
        Task {
            
            do {
                let branchConfig = RealmManager.shared.emquartierRealmConfig
                let generalConfig = RealmManager.shared.generalRealmConfig
                
                self.generalRealm = try await Realm(configuration: generalConfig!)
                self.emquartierRealm = try await Realm(configuration: branchConfig!)
                
                
            } catch {
                print("Erorr refreshing Realm - Emquartier.")
                print(error.localizedDescription)
                
            }
            
            fetchGroups()
            fetchData()
        }
        
    }
    
    
    // Wrapper functions
    func fetchData() {
        fetchTodayRMWastes()
        fetchTodayPreparations()
        fetchRMUsages()
        fetchPRPUsages()
    }
    
    func prepareRecords() {
        prepareRMWastes()
        preparePreparations()
        prepareUsages()
    }
    
    
    // MARK: - Fetch from Realm
    
    func fetchGroups() {

        self.groups = Array(generalRealm.objects(Group.self))
        
        // Wastes
        currentPreparationGroup = groups[0]
        currentUsageGroup = groups[0]
    }
    
    func fetchTodayRMWastes() {
        let wastes = currentRealm.objects(RM_Waste.self).sorted(byKeyPath: "ingredientId").filter(getDatePredicate(date: Date()))
        self.rmWastes = Array(wastes)
    }
    
    func fetchTodayPreparations() {
        let preparations = currentRealm.objects(Preparation.self).sorted(byKeyPath: "ingredientId").filter(getDatePredicate(date: Date()))
        self.preparations = Array(preparations)
    }
    
    func fetchRMUsages() {
        let usages = currentRealm.objects(RM_Usage.self).sorted(byKeyPath: "ingredientId").filter(getDatePredicate(date: Date()))
        self.rmUsages = Array(usages)
    }
    
    func fetchPRPUsages() {
        let usages = currentRealm.objects(PRP_Usage.self).sorted(byKeyPath: "ingredientId").filter(getDatePredicate(date: Date()))
        self.prpUsages = Array(usages)
    }
    
    
    // MARK: - Prepare for CollectionView
    
    func preparePreparations() {
        
        preparationSegmentControl.setButtonTitles(buttonTitles: groupTitles)
        preparationSegmentControl.tag = 4
        preparationSegmentControl.delegate = self
        
        preparationIngredientDict.removeAll()
        
        for group in groups {
            for ingredient in group.ingredients {
                
                let id = ingredient._id
                var totalPrepared = 0.0
                
                for preparation in preparations {
                    if preparation.ingredientId == id {
                        totalPrepared += preparation.preparedAmount
                    }
                }
                
                preparationIngredientDict[id] = totalPrepared
            }
        }
        
        preparationCollectionView.reloadData()
        
    }
    
    func prepareRMWastes() {
        
        wasteSegmentControl.setButtonTitles(buttonTitles: groupTitles)
        wasteSegmentControl.tag = 5
        wasteSegmentControl.delegate = self
        
        rmWasteIngredientDict.removeAll()
        
        for group in groups {
            for ingredient in group.ingredients {
                
                let id = ingredient._id
                var totalRMWaste = 0.0
                
                for rmWaste in rmWastes {
                    if rmWaste.ingredientId == id {
                        totalRMWaste += rmWaste.amount
                    }
                }
                
                rmWasteIngredientDict[id] = totalRMWaste
            }
        }
        
        rmWasteCollectionView.reloadData()
    }
    
    /*
     DIFFERNET SCENERIO FOR 'PREPARED USAGES'
     ========================================
     
     "--.--" MEANS STAFF HASN'T EVEN CHECKED INGREDIENT YET. IT COULD BE ZERO AS WELL.
     
     "0.0" MEANS THERE IS NO USAGE.
     
     */
    func prepareUsages() {
        
        usageSegmentedControl.setButtonTitles(buttonTitles: groupTitles)
        usageSegmentedControl.tag = 1
        usageSegmentedControl.delegate = self
        
        rmUsagesIngredientDict.removeAll()
        prpUsagesIngredientDict.removeAll()
        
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
        usageCollectionView.reloadData()
    }
    
    // MARK: - IBActions
    
    @IBAction func request(_ sender: UIButton) {
        
    }
    
    @IBAction func usageSeeMore(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Manager", bundle: nil)
        let mRecordsVC = storyboard.instantiateViewController(withIdentifier: "mRecordsScene") as! MRecordsViewController
        mRecordsVC.recordType = .Usage

        self.navigationController?.pushViewController(mRecordsVC, animated: true)
    }
    
    @IBAction func wasteSeeMore(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Manager", bundle: nil)
        let mRecordsVC = storyboard.instantiateViewController(withIdentifier: "mRecordsScene") as! MRecordsViewController
        mRecordsVC.recordType = .Waste

        self.navigationController?.pushViewController(mRecordsVC, animated: true)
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
        
        fetchData()
        prepareRecords()
    }
}


// MARK: - CollectionView
extension MDashboardViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView.tag == 1 {
            return currentUsageGroup == nil ? 0 : currentUsageGroup!.ingredients.count
        } else if collectionView.tag == 4 {
            return currentPreparationGroup == nil ? 0 : currentPreparationGroup!.ingredients.count
        } else {
            return currentRMWasteGroup == nil ? 0 : currentRMWasteGroup!.ingredients.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        var ingredient: Ingredient
        let unitIngredientCell = collectionView.dequeueReusableCell(withReuseIdentifier: "ingredientUnitCell", for: indexPath) as! IngredientUnitCollectionViewCell
        
        if collectionView.tag == 1 {
            
            ingredient = currentUsageGroup.ingredients[indexPath.row]
            
            let usageValue = currentUsageIngredientDict[ingredient._id]
            
            if usageValue == -1 {
                unitIngredientCell.ingredientValue.text = "--.--"
            } else {
                unitIngredientCell.ingredientValue.text = "\(usageValue!)"
            }
            
            
        } else if collectionView.tag == 4 {
            
            ingredient = currentPreparationGroup.ingredients[indexPath.row]
            unitIngredientCell.ingredientValue.text = "\(preparationIngredientDict[ingredient._id] ?? 0.0)"
            
        } else {
            
            ingredient = currentRMWasteGroup.ingredients[indexPath.row]
            unitIngredientCell.ingredientValue.text = "\(rmWasteIngredientDict[ingredient._id] ?? 0.0)"
            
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
}

extension MDashboardViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
}

extension MDashboardViewController: NeonSegmentedControlDelegate {
    
    func changeSegment(at index: Int, title: String, _ sender: NeonSegmentedControl) {
        if sender.tag == 1 {
            currentUsageGroup = groups[index]
            usageCollectionView.reloadData()
        } else if sender.tag == 4 {
            currentPreparationGroup = groups[index]
            preparationCollectionView.reloadData()
        } else {
            currentRMWasteGroup = groups[index]
            rmWasteCollectionView.reloadData()
        }
    }
}


// MARK: - Predicate Methods
extension MDashboardViewController {
    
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



