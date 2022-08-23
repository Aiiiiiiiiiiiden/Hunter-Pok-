//
//  WidgetViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 10/6/2565 BE.
//

import UIKit

class WidgetsViewController: UIViewController {
    
    @IBOutlet weak var widgetCollectionView: UICollectionView!
    
    var ingredientDetailVC: IngredientDetailViewController!
    
    var rawMatWidgets = [
        Widget(
            iconImage: UIImage(named: K.Symbols.parcelArrowIn),
            name: "Beginning Balance (g.)",
            value: 12000,
            themeColor: .systemGreen,
            hasAddButton: false),
        Widget(
            iconImage: UIImage(named: K.Symbols.parcel),
            name: "Ending Balance (g.)",
            value: 3000,
            themeColor: .systemOrange,
            hasAddButton: true),
        Widget(
            iconImage: UIImage(named: K.Symbols.parcelArrowOut),
            name: "Total Usage (g.)",
            value: 1000,
            themeColor: .systemRed,
            hasAddButton: false),
        Widget(
            iconImage: UIImage(named: K.Symbols.bin),
            name: "Waste (g.)",
            value: 200,
            themeColor: .systemGray3,
            hasAddButton: true),
        Widget(
            iconImage: UIImage(named: K.Symbols.deliveryTruck),
            name: "Last Import (g.)",
            value: 100,
            themeColor: .systemBlue,
            hasAddButton: true),
        Widget(
            iconImage: UIImage(named: K.Symbols.shop),
            name: "Last Export (g.)",
            value: 50,
            themeColor: .systemPurple,
            hasAddButton: true)
    ]
    var preparationWidgets = [
        Widget(
            iconImage: UIImage(named: K.Symbols.knife),
            name: "Last Preparation",
            value: 2700,
            themeColor: .systemRed,
            hasAddButton: true),
        Widget(
            iconImage: UIImage(named: K.Symbols.bin),
            name: "Waste (g.)",
            value: 200,
            themeColor: .systemGray3,
            hasAddButton: true),
        Widget(
            iconImage: UIImage(named: K.Symbols.deliveryTruck),
            name: "Last Import (g.)",
            value: 100,
            themeColor: .systemBlue,
            hasAddButton: true),
        Widget(
            iconImage: UIImage(named: K.Symbols.shop),
            name: "Last Export (g.)",
            value: 50,
            themeColor: .systemPurple,
            hasAddButton: true)
    ]
    var currentWidgets = [Widget]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        currentWidgets = rawMatWidgets
        widgetCollectionView.delegate = self
        widgetCollectionView.dataSource = self
        widgetCollectionView.register(UINib(nibName: "WidgetCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "widgetCell")
        
    }
    
    func switchToRawMat(flag: Bool) {
        if flag {
            currentWidgets = rawMatWidgets
        } else {
            currentWidgets = preparationWidgets
        }
    
        widgetCollectionView.reloadData()
    }
    
    private func makeAlert() {
        let alertController = UIAlertController(title: "From Cell", message: "This alert is for calling from cell only.", preferredStyle: .alert)
        let alertAction = UIAlertAction(title: "Dismiss", style: .destructive)
        alertController.addAction(alertAction)
        present(alertController, animated: true)
    }
    
}

// MARK: CollectionView Delegate, DataSource
extension WidgetsViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    
    func numberOfSections(
        in collectionView: UICollectionView) -> Int {
            return 1
        }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return currentWidgets.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let widgetCell = collectionView.dequeueReusableCell(withReuseIdentifier: "widgetCell", for: indexPath) as! WidgetCollectionViewCell
        let widget = currentWidgets[indexPath.row]
        
        widgetCell.iconView.iconImage = widget.iconImage
        widgetCell.widgetThemeColor = widget.themeColor
        widgetCell.titleLabel.text = widget.name
        widgetCell.numberLabel.text = "\(widget.value)"
        
        if indexPath.row % 2 == 0 {
            widgetCell.leadingPaddingConstraint.constant = 30
            widgetCell.trailingPaddingConstraint.constant = 10
        } else {
            widgetCell.leadingPaddingConstraint.constant = 10
            widgetCell.trailingPaddingConstraint.constant = 30
        }
        //
        //        widgetCell.leadingPaddingConstraint.constant = 0
        //        widgetCell.trailingPaddingConstraint.constant = 0
        
        widgetCell.widgetViewControllerProtocolDelegate = ingredientDetailVC
        if widget.hasAddButton {
            widgetCell.addButton.isHidden = false
        } else {
            widgetCell.addButton.isHidden = true
        }
        
        return widgetCell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
}

extension WidgetsViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        print("WidgetCollectionVeiw Size: \(widgetCollectionView.frame.width) , \(widgetCollectionView.frame.height)")
        return CGSize(width: (widgetCollectionView.frame.width/2), height: 200)
    }
}
//
//extension WidgetViewController: WidgetViewControllerProtocol {
//    func showRecordView(ofType inventoryType: InventoryType, forRecord recordType: RecordType) {
//        
//    }
//}
