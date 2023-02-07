//
//  NewIngredientViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 18/9/2565 BE.
//

import UIKit
import RealmSwift

class NewIngredientViewController: UIViewController {
    
    @IBOutlet weak var bigContainer: UIView!
    
    @IBOutlet weak var ingredientNameTF: CustomTextField!
    @IBOutlet weak var ingredientImageView: UIImageView!
    @IBOutlet weak var removeButton: UIButton!
    
    @IBOutlet weak var groupSelectionTableView: UITableView!
    @IBOutlet weak var groupSelectionTableViewHeight: NSLayoutConstraint!
    @IBOutlet weak var shelfLifeLabel: UILabel!
    @IBOutlet weak var shelfLifeMinusButton: UIButton!
    @IBOutlet weak var shelfLifePlusButton: UIButton!
//    @IBOutlet weak var gpsLimitTF: CustomTextField!
//    @IBOutlet weak var gpsUpperLowerTF: CustomTextField!
//    @IBOutlet weak var yieldLimitTF: CustomTextField!
//    @IBOutlet weak var yieldUpperLowerTF: CustomTextField!
    
    @IBOutlet weak var beginningBalancesTableView: UITableView!
    @IBOutlet weak var beginningBalancesTableViewHeight: NSLayoutConstraint!
    
    @IBOutlet weak var preparedBBTableView: UITableView!
    @IBOutlet weak var preparedBBTableViewHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var preparedBBContainerView: UIView!
    
    var syncedRealm: Realm!
    
    var groups: [Group] = [] {
        didSet {
            groupSelectionTableView.reloadData()
            setupTables()
        }
    }
    var branches: [Branch] = [] {
        didSet {
            beginningBalancesTableView.reloadData()
            preparedBBTableView.reloadData()
            setupTables()
        }
    }
    var iconsView: IconsView!
    var iconImage: UIImage? = nil {
        didSet {
            if let iconImage = iconImage {
                removeButton.isHidden = false
                ingredientImageView.contentMode = .scaleAspectFit
                ingredientImageView.image = iconImage
            } else {
                removeButton.isHidden = true
                ingredientImageView.contentMode = .center
                ingredientImageView.image = UIImage(systemName: "plus")
            }
        }
    }
    private var shelfLife: Int = 0
    private var selectedGroup: Group?
    private var newIngredient: Ingredient?
    private var hasPreparedBalance: Bool = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
        setupTables()
        
        ingredientImageView.isUserInteractionEnabled = true
        ingredientImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(chooseIcon(_:))))
                
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        prepareRealm()
    }
    
    
    func prepareRealm() {
        Task {
            do {
                let config = RealmManager.shared.generalRealmConfig
                self.syncedRealm = try await Realm(configuration: config!)
                fetchGroups()
                fetchBranchs()
            } catch {
                print("Cannot Innitialise Realm.")
                print(error.localizedDescription)
            }
        }
    }
    
    func setupTables() {
        groupSelectionTableView.tag = 0
        beginningBalancesTableView.tag = 1
        preparedBBTableView.tag = 1
        
        groupSelectionTableView.reloadData()
        groupSelectionTableView.separatorStyle = .none
        groupSelectionTableView.delegate = self
        groupSelectionTableView.dataSource = self
        groupSelectionTableView.register(UINib(nibName: "IngredientGroupSelectionTableViewCell", bundle: nil), forCellReuseIdentifier: IngredientGroupSelectionTableViewCell.identifier)
        
        
        beginningBalancesTableView.reloadData()
        beginningBalancesTableView.separatorStyle = .none
        beginningBalancesTableView.delegate = self
        beginningBalancesTableView.dataSource = self
        beginningBalancesTableView.register(UINib(nibName: "ValueTableViewCell", bundle: nil), forCellReuseIdentifier: ValueTableViewCell.identifier)
        
        preparedBBTableView.reloadData()
        preparedBBTableView.separatorStyle = .none
        preparedBBTableView.delegate = self
        preparedBBTableView.dataSource = self
        preparedBBTableView.register(UINib(nibName: "ValueTableViewCell", bundle: nil), forCellReuseIdentifier: ValueTableViewCell.identifier)
    }
    
    
    
    @IBAction func done(_ sender: UIButton) {
        checkAndUpload()
    }
    
    @IBAction func cancel(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
    @IBAction func removeIcon(_ sender: UIButton) {
        iconImage = nil
    }
    
    func setup() {
        addIconsPicker()
        updateShelfLife()
        changeTextFieldTextColors()
    }
    
    func fetchGroups() {
        let resultGroups = syncedRealm.objects(Group.self)
        groups = Array(resultGroups)
        print("Fetched groups \(groups.count): ")
        print(groups)
        updateTableViewHeight()
        groupSelectionTableView.reloadData()
    }
    
    func fetchBranchs() {
        let resultBranches = syncedRealm.objects(Branch.self)
        branches = Array(resultBranches)
        print("Fetched Branches \(branches.count): ")
        print(branches)
        updateBalanceTableViewHeight()
        beginningBalancesTableView.reloadData()
    }
    
    func checkAndUpload() {
        
        if let ingredientName = ingredientNameTF.text,
           let iconImage = iconImage,
           let selectedGroup = selectedGroup {
            
            print("No Empty Fields")
            
            openAlert(title: "Are you sure?", message: "Ingredient named \(ingredientName) will be created in \(selectedGroup.name).", alertStyle: .alert, actionTitles: ["Cancel", "Confirm"], actionStyles: [.cancel, .default], actions: [
                {_ in
                    print("Cancel Clicked.")
                },
                {_ in
                    print("Confirm Clicked")
                    let sameIngredients = self.syncedRealm.objects(Ingredient.self).filter("name == %@", ingredientName)
                    if sameIngredients.count == 0 {
                        let ingredient = Ingredient()
                        ingredient.name = ingredientName
                        ingredient.image = iconImage.pngData()!
                        ingredient.standardYield = 0.0
                        ingredient.partition = PartitionRole.general.rawValue
                        ingredient.theoreticalThreshold = 0.0
                        ingredient.shelf_life = self.shelfLife
                        
                        do {
                            try self.syncedRealm.write({
                                self.syncedRealm.add(ingredient)
                            })
                            
                            self.syncedRealm.writeAsync {
                                selectedGroup.ingredients.append(ingredient)
                            }
                            
                            self.writeFirstUsageRecord(newIngredient: ingredient)
                            
                            self.dismiss(animated: true)
                            
                        } catch {
                            print("Error in check and upload")
                            print(error.localizedDescription)
                        }
                    }
                }
            ])
            
        } else {
            openAlert(title: "Empty Fields",
                      message: "Input ingredient name, select one of the groups or choose an icon.",
                      alertStyle: .alert,
                      actionTitles: ["Dismiss"],
                      actionStyles: [.default],
                      actions: [
                {_ in
                    
                }
            ])
        }
    }
    
    func writeFirstUsageRecord(newIngredient: Ingredient) {
        do {
            
            Task {
                async let emRealm = try Realm(configuration: RealmManager.shared.emquartierRealmConfig)
                async let cRealm = try Realm(configuration: RealmManager.shared.commonsRealmConfig)
                async let sRealm = try Realm(configuration: RealmManager.shared.siamRealmConfig)
                
//                let emquartierRealm = try await Realm(configuration: RealmManager.shared.emquartierRealmConfig)
//                let commonsRealm = try await Realm(configuration: RealmManager.shared.commonsRealmConfig)
//                let siamRealm = try await Realm(configuration: RealmManager.shared.siamRealmConfig)
                
                let emquartierRealm = try await emRealm
                let commonsRealm = try await cRealm
                let siamRealm = try await sRealm
                
                for rawmatBBCell in beginningBalancesTableView.visibleCells as! [ValueTableViewCell] {
                    let branch = PartitionRole(rawValue: rawmatBBCell.valueName)!
                    let beginningBalance = rawmatBBCell.value
                    
                    
                    // --Replacement--
                    let rawmatUsagRecord = RM_Usage()
                    rawmatUsagRecord.partition = branch.rawValue
                    rawmatUsagRecord.beginningBalance = beginningBalance
                    rawmatUsagRecord.ingredientId = newIngredient._id
                    
                    switch branch {
                    case .unknown:
                        return
                    case .general:
                        return
                    case .manager:
                        return
                    case .emquartier:
                        emquartierRealm.writeAsync({
                            emquartierRealm.add(rawmatUsagRecord)
                        })
                    case .commons:
                        commonsRealm.writeAsync({
                            commonsRealm.add(rawmatUsagRecord)
                        })
                    case .siam:
                        siamRealm.writeAsync({
                            siamRealm.add(rawmatUsagRecord)
                        })
                    }
                    
                }
                
                if hasPreparedBalance {
                    for preparedBBCell in preparedBBTableView.visibleCells as! [ValueTableViewCell] {
                        let branch = PartitionRole(rawValue: preparedBBCell.valueName)!
                        let preparedBB = preparedBBCell.value
                        
                        
                        let prpUsageRecord = PRP_Usage()
                        prpUsageRecord.partition = branch.rawValue
                        prpUsageRecord.beginningBalance = preparedBB
                        prpUsageRecord.ingredientId = newIngredient._id
                        
                        switch branch {
                        case .unknown:
                            return
                        case .general:
                            return
                        case .manager:
                            return
                        case .emquartier:
                            emquartierRealm.writeAsync({
                                emquartierRealm.add(prpUsageRecord)
                            })
                        case .commons:
                            commonsRealm.writeAsync({
                                commonsRealm.add(prpUsageRecord)
                            })
                        case .siam:
                            siamRealm.writeAsync({
                                siamRealm.add(prpUsageRecord)
                            })
                        }

                    }
                }
            }
            
            
            
            
            
        } catch {
            print("Error writing new beginning balance")
            print(error.localizedDescription)
        }
    }
    
    func checkInputValues(completionHandler: (Bool, String) -> Void) {
        var warningMessage = ""
        if let ingredientName = ingredientNameTF.text, ingredientName.isEmpty {
            ingredientNameTF.borderColor = .red
            warningMessage = "Give a name to the ingredient."
        }
        
        if ingredientImageView.image == nil {
            warningMessage = "No image for the ingredient yet."
        }
        
        if selectedGroup == nil {
            warningMessage = "Assign a group to the ingredient."
        }
        
        if iconImage == nil {
            warningMessage = "Pick an image for the ingredient."
            ingredientImageView.borderColor = .red
        }
        
//        if let gpsLimit = gpsLimitTF.text, gpsLimit.isEmpty {
//            warningMessage = "No gram per sales standard limit value yet."
//            gpsLimitTF.borderColor = .red
//        }
//
//        if let gpsUpperLower = gpsUpperLowerTF.text, gpsUpperLower.isEmpty {
//            warningMessage = "No gram per sales upper/lower limit value yet."
//            gpsUpperLowerTF.borderColor = .red
//        }
//
//        if let yieldLimit = yieldLimitTF.text, yieldLimit.isEmpty {
//            warningMessage = "No yield standard limit value yet."
//            yieldLimitTF.borderColor = .red
//        }
//
//        if let yieldUpperLower = yieldUpperLowerTF.text, yieldUpperLower.isEmpty  {
//            warningMessage = "No yield upper/lower limit value yet."
//            yieldUpperLowerTF.borderColor = .red
//        }
//
        if warningMessage.isEmpty {
            warningMessage = """
            Ingredient name: \(ingredientNameTF.text!)
            Ingredient group: \(selectedGroup!.name)
            """
            completionHandler(true, warningMessage)
        } else {
            completionHandler(false, warningMessage)
        }
    }
    
    func updateTableViewHeight() {
        let newGroupHeight = CGFloat((60 * groups.count) + (7 * (groups.count - 1)))
        groupSelectionTableViewHeight.constant = newGroupHeight
    }
    
    func updateBalanceTableViewHeight() {
        let newBranchHeight = CGFloat((100 * branches.count) + (7 * (branches.count - 1)))
        beginningBalancesTableViewHeight.constant = newBranchHeight
        preparedBBTableViewHeightConstraint.constant = newBranchHeight
    }
    
    func deselectAll() {
        for selectionCell in groupSelectionTableView.visibleCells {
            guard let selectionCell = selectionCell as? IngredientGroupSelectionTableViewCell else { return }
            selectionCell.deselect()
        }
    }
    
    @objc func chooseIcon(_ sender: UIGestureRecognizer) {
//        if iconsView.isHidden {
//            UIView.animate(withDuration: 0.3, delay: 0, options: .transitionCrossDissolve) {
//                self.iconsView.alpha = 1
//            } completion: { _ in
//                self.iconsView.isHidden = false
//            }
//
//        } else {
//            iconsView.isHidden = true
//            UIView.animate(withDuration: 0.3, delay: 0, options: .transitionCrossDissolve) {
//                self.iconsView.alpha = 0
//            }
//        }
        UIView.transition(with: iconsView, duration: 0.2, options: .transitionCrossDissolve) {
            self.iconsView.isHidden = !self.iconsView.isHidden
        } completion: { _ in
            
        }

    }

}

extension NewIngredientViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView.tag == 0 {
            return groups.count
        } 
        return branches.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView.tag == 0 {
            
            // Groups
            let groupSelectionCell = tableView.dequeueReusableCell(withIdentifier: IngredientGroupSelectionTableViewCell.identifier) as! IngredientGroupSelectionTableViewCell
            let group = groups[indexPath.row]
            groupSelectionCell.groupNameLabel.text = group.name
            groupSelectionCell.deselect()
            groupSelectionCell.selectionStyle = .none
            return groupSelectionCell
        } else{
            
            // Branches
            let valueCell = tableView.dequeueReusableCell(withIdentifier: ValueTableViewCell.identifier) as! ValueTableViewCell
            let branch = branches[indexPath.row]
            if let imageData = branch.image {
                valueCell.valueImage = UIImage(data: imageData)
            }
            valueCell.valueImage = nil
            valueCell.valueName = branch.name
            valueCell.value = 0
            valueCell.selectionStyle = .none
            return valueCell
        }
        
        
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if tableView.tag == 0 {
            deselectAll()
            let selectedCell = tableView.cellForRow(at: indexPath) as! IngredientGroupSelectionTableViewCell
            selectedCell.chosen = true
            self.selectedGroup = groups[indexPath.row]
            
            if selectedGroup!.groupType == .ShelfLife0 {
                shelfLife = 0
                shelfLifeLabel.text = "0"
                disableShelfLifeButtons()
                preparedBBContainerView.isHidden = true
                hasPreparedBalance = false
            } else if selectedGroup!.groupType == .ShelfLife1 {
                shelfLifeLabel.text = "1"
                shelfLife = 1
                disableShelfLifeButtons()
                preparedBBContainerView.isHidden = false
                preparedBBTableView.isUserInteractionEnabled = false
                hasPreparedBalance = true
            } else {
                enableShelfLifeButton()
                preparedBBContainerView.isHidden = false
                hasPreparedBalance = true
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if tableView.tag == 0 {
            return 60
        }
        return 100
    }
    
    func tableView(_ tableView: UITableView, selectionFollowsFocusForRowAt indexPath: IndexPath) -> Bool {
        return false
    }
}


// MARK: - Shelf Life
extension NewIngredientViewController {
    
    @IBAction func decreaseShelfLife(_ sender: UIButton) {
        guard shelfLife != 0 else { return }
        let newShelfLife = shelfLife - 1
        
        
        if let selectedGroup = selectedGroup {
            if selectedGroup.groupType == .NoPreparationWaste {
                if newShelfLife >= 2 {
                    self.shelfLife = newShelfLife
                    updateShelfLife()
                }
            }
        }
        
        
    }
    
    @IBAction func increaseShelfLife(_ sender: UIButton) {
        shelfLife += 1
        updateShelfLife()
    }
    
    func updateShelfLife() {
        shelfLifeLabel.text = "\(shelfLife)"
    }
    
    func disableShelfLifeButtons() {
        
        shelfLifeMinusButton.alpha = 0
        shelfLifeMinusButton.isUserInteractionEnabled = false
        
        shelfLifePlusButton.alpha = 0
        shelfLifePlusButton.isUserInteractionEnabled = false
    }
    
    func enableShelfLifeButton() {
        shelfLifeLabel.text = "2"
        shelfLifeMinusButton.alpha = 1
        shelfLifeMinusButton.isUserInteractionEnabled = true
        
        shelfLifePlusButton.alpha = 1
        shelfLifePlusButton.isUserInteractionEnabled = true
    }
}

extension NewIngredientViewController {
    
    func changeTextFieldTextColors() {
//        gpsLimitTF.textColor = UIColor(named: K.Colors.primary)!
//        gpsUpperLowerTF.textColor = UIColor(named: K.Colors.primary)!
//        yieldLimitTF.textColor = UIColor(named: K.Colors.primary)!
//        yieldUpperLowerTF.textColor = UIColor(named: K.Colors.primary)!
    }
}

extension NewIngredientViewController: IconsPickerDelegate {
    func pickedIconImage(_ image: UIImage) {
        self.iconImage = image
    }
    
    func removePickedImage() {
        self.iconImage = nil
    }
}

// MARK: - UI
extension NewIngredientViewController {
    func addIconsPicker() {
        let yPos = ingredientImageView.frame.maxY + (ingredientImageView.frame.height/2) - 10
        let xPos = ingredientImageView.frame.minX
        let origin = CGPoint(x: xPos, y: yPos)
        let size = CGSize(width: bigContainer.frame.width - 20, height: 320)
        
        if iconImage == nil {
            self.removeButton.isHidden = true
        } else {
            self.removeButton.isHidden = false
        }
        iconsView = IconsView(frame: CGRect(origin: origin, size: size))
        iconsView.arrowLeadingAnchor.constant = ingredientImageView.frame.midX - 20
        iconsView.isHidden = true
        iconsView.delegate = self
        self.view.addSubview(iconsView)
    }
}
