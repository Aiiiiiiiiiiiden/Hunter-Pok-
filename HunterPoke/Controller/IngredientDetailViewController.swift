//
//  IngredientDetailViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 6/6/2565 BE.
//

import UIKit
import RealmSwift

class IngredientDetailViewController: UIViewController {
    
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var ingredientNameLabel: UILabel!
    @IBOutlet weak var ingredientImage: UIImageView!
    @IBOutlet weak var updateDateLabel: UILabel!
        
    @IBOutlet weak var rawMatButton: JigglyButton!
    @IBOutlet weak var preparationButton: JigglyButton!
    @IBOutlet weak var comparisonButton: JigglyButton!
    
    @IBOutlet weak var widgetViewContainer: UIView!
    @IBOutlet weak var comparisonViewContainer: UIView!
    
    private var widgetViewController: WidgetsViewController?
    
    var flag = true
    var tabButtons = [JigglyButton]()
    
    var group: Group!
    var ingredient: Ingredient!
    

    override func viewDidLoad() {
        super.viewDidLoad()
        setUpButtons()
        
        dateLabel.text = "\(MyDateFormatter.shared.getFormattedDateString(of: Date(), with: .titleDateFormat))"
        
        ingredient = RealmManager.shared.currentIngredient
        
        ingredientNameLabel.text = "\(ingredient.name)"
        ingredientImage.image = UIImage(data: ingredient.image)
        group = RealmManager.shared.currentGroup
        
        if RealmManager.shared.currentGroupType == .ShelfLife0 {
            preparationButton.isHidden = true
        }
        
        
        self.tabClicked(rawMatButton)
    }
    
    func setUpButtons() {
        tabButtons.append(rawMatButton)
        tabButtons.append(preparationButton)
        tabButtons.append(comparisonButton)
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.navigationBar.isHidden = true
    }
    
    @IBAction func backToParent(_sender: UIButton) {
        if self.navigationController != nil {
            print("Navigation Controller exists.")
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    @IBAction func tabClicked(_ sender: JigglyButton) {
        print("Helo")
        tabButtons.forEach { button in
            if button.tag == sender.tag {
//                sender.backgroundColor = UIColor(named: "Primary")!
//                DispatchQueue.main.async {
//                    sender.titleLabel!.textColor = UIColor.white
//                    self.view.layoutIfNeeded()
//                }
                button.selectionState = true
                print("Sender Button.")
            } else {
//                button.backgroundColor = UIColor(named: "AltGray")!
//                DispatchQueue.main.async {
//                    button.titleLabel!.textColor = .black
//                    self.view.layoutIfNeeded()
//                }
                print("Other Button.")
                button.selectionState = false
            }
        }
        
        switch sender.tag {
        case 0:
            widgetViewContainer.isHidden = false
            comparisonViewContainer.isHidden = true
            if let widgetViewController = widgetViewController {
                widgetViewController.showRawMaterial(true)
            }
        case 1:
            widgetViewContainer.isHidden = false
            comparisonViewContainer.isHidden = true
            if let widgetViewController = widgetViewController {
                widgetViewController.showRawMaterial(false)
            }
        case 2:
            widgetViewContainer.isHidden = true
            comparisonViewContainer.isHidden = false
        default:
            widgetViewContainer.isHidden = false
            comparisonViewContainer.isHidden = true
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == K.Segues.toWidgetScene {
            print("WidgetScene")
            guard let widgetVC = segue.destination as? WidgetsViewController else { fatalError() }
            widgetVC.ingredientDetailVC = self
            self.widgetViewController = widgetVC
            self.widgetViewController!.recordDelegate = self
            self.widgetViewController!.group = self.group
            self.widgetViewController!.ingredient = self.ingredient
            
            if group.groupType == .ShelfLife0 {
                self.widgetViewController?.hasPreparedBalance = false
            }
        }
//        else if segue.identifier == K.Segues.toComparisonScene {
//            guard let comparisonVC = segue.destination as? ComparisonViewController else { fatalError() }
//
//        }
    }
    
    func makeAlert() {
        let alertController = UIAlertController(title: "From Cell", message: "This alert is for calling from cell only.", preferredStyle: .alert)
        let alertAction = UIAlertAction(title: "Dismiss", style: .destructive)
        alertController.addAction(alertAction)
        present(alertController, animated: true)
    }
    
    

    
}

extension IngredientDetailViewController: WidgetViewControllerProtocol {

    func showRecordView(ofType inventoryType: InventoryType, forRecord recordType: RandomType) {
//        let addPrepVC = AddPreparationViewController()
//        let addPrepView = UINib(nibName: "AddPreparationViewController", bundle: nil).instantiate(withOwner: addPrepVC)[0] as! UIView
//        self.view.addSubview(addPrepView)
//        self.addChild(addPrepVC)
//        addPrepView.translatesAutoresizingMaskIntoConstraints = false
//        addPrepView.heightAnchor.constraint(equalToConstant: self.view.frame.height).isActive = true
//        addPrepView.widthAnchor.constraint(equalToConstant: self.view.frame.width).isActive = true
        let storyboard = UIStoryboard(name: "Staff", bundle: Bundle.main)
        let addVC = storyboard.instantiateViewController(withIdentifier: "addScene") as! AddViewController
        addVC.view.backgroundColor = UIColor(named: "Transparent Gray Color")!
        addVC.modalTransitionStyle = .crossDissolve
        addVC.modalPresentationStyle = .overCurrentContext
        self.present(addVC, animated: true)
    }


}

extension IngredientDetailViewController: RecordDelegate {
    
    func addWaste(type: InventoryType) {
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        let addWasteVC = storyboard.instantiateViewController(withIdentifier: "addWasteScene") as! AddWasteViewController
        addWasteVC.type = type
        addWasteVC.ingredient = ingredient
        addWasteVC.ingredientId = ingredient._id
        addWasteVC.modalPresentationStyle = .overCurrentContext
        addWasteVC.modalTransitionStyle = .crossDissolve
        self.present(addWasteVC, animated: true)
    }
    
    func addPreparation() {
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        let addPreparationVC = storyboard.instantiateViewController(withIdentifier: "addPreparationScene") as! AddPreparationViewController
        addPreparationVC.ingredientId = ingredient._id
        addPreparationVC.modalPresentationStyle = .overCurrentContext
        addPreparationVC.modalTransitionStyle = .crossDissolve
        self.present(addPreparationVC, animated: true)
        
    }
    
    func addImport(type: InventoryType) {
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        let addImportVC = storyboard.instantiateViewController(withIdentifier: "addImportScene") as! AddImportViewController
        addImportVC.ingredient = ingredient
        addImportVC.ingredientId = ingredient._id
        addImportVC.type = type
        addImportVC.modalPresentationStyle = .overCurrentContext
        addImportVC.modalTransitionStyle = .crossDissolve
        self.present(addImportVC, animated: true)
    }
    
    func addExport(type: InventoryType) {
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        let addExportVC = storyboard.instantiateViewController(withIdentifier: "addExportScene") as! AddExportViewController
        addExportVC.ingredient = ingredient
        addExportVC.ingredientId = ingredient._id
        addExportVC.type = type
        addExportVC.modalPresentationStyle = .overCurrentContext
        addExportVC.modalTransitionStyle = .crossDissolve
        self.present(addExportVC, animated: true)

    }
    
    func editEndingBalance(type: InventoryType) {
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        let editEndingVC = storyboard.instantiateViewController(withIdentifier: "editEndingScene") as! EditEndingBalanceViewController
        editEndingVC.ingredient = ingredient
        editEndingVC.ingredientId = ingredient._id
        editEndingVC.type = type
        editEndingVC.modalPresentationStyle = .overCurrentContext
        editEndingVC.modalTransitionStyle = .crossDissolve
        self.present(editEndingVC, animated: true)
    }
    
}




