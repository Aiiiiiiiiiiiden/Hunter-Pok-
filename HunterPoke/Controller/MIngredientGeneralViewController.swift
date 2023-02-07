//
//  MIngredientGeneralViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 20/9/2565 BE.
//

import UIKit

class MIngredientGeneralViewController: UIViewController {
    
    @IBOutlet weak var groupNameLabel: UILabel!
    @IBOutlet weak var createdDateLabel: UILabel!
    @IBOutlet weak var shelfLifeLabel: UILabel!
    @IBOutlet weak var yieldLabel: UILabel!
    @IBOutlet weak var gpsLabel: UILabel!
    
    var ingredient: Ingredient!

    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
    }
    
    private func setup() {
        guard let associatedGroup = ingredient.group.first else { return }
        
        groupNameLabel.text = associatedGroup.name
        
        shelfLifeLabel.text = "\(ingredient.shelf_life)"
        createdDateLabel.text = "\(MyDateFormatter.shared.getFormattedDateString(of: ingredient.date, with: .titleDateFormat))"
        yieldLabel.text = "\(ingredient.standardYield)"
//        shelfLifeLabel.text = "\(ingredient.shelf_life) days"
//        yieldLabel.text = "\(ingredient.yield_standard)% (±\(ingredient.yield_upperlower)%)"
//        gpsLabel.text = "\(ingredient.gps_standard) (±\(ingredient.gps_upperlower))"
        
    }
    
    @IBAction func deleteIngredient(_ sender: UIButton) {
        guard let parentVC = self.parent as? MIngredientDetailViewController else { fatalError() }
        parentVC.deleteIngredinet()
        
    }
}
