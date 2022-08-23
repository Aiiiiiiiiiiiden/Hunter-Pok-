//
//  IngredientDetailViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 6/6/2565 BE.
//

import UIKit

struct Widget {
    var iconImage: UIImage!
    var name: String
    var value: Int
    var themeColor: UIColor = .systemGreen
    var hasAddButton: Bool = true
}

class IngredientDetailViewController: UIViewController {
        
    @IBOutlet weak var rawMatButton: JigglyButton!
    @IBOutlet weak var preparationButton: JigglyButton!
    @IBOutlet weak var comparisonButton: JigglyButton!
    
    @IBOutlet weak var widgetViewContainer: UIView!
    @IBOutlet weak var comparisonViewContainer: UIView!
    
    private var widgetViewController: WidgetsViewController?
    
    var flag = true
    var tabButtons = [JigglyButton]()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setUpButtons()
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
                widgetViewController.switchToRawMat(flag: true)
            }
        case 1:
            widgetViewContainer.isHidden = false
            comparisonViewContainer.isHidden = true
            if let widgetViewController = widgetViewController {
                widgetViewController.switchToRawMat(flag: false)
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

    func showRecordView(ofType inventoryType: InventoryType, forRecord recordType: RecordType) {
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


