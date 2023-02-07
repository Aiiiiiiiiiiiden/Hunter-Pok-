//
//  RecordWidgetTableViewCell.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 30/9/2565 BE.
//

import UIKit
import RealmSwift

class RecordWidgetTableViewCell: UITableViewCell {

    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var widgetTitle: UILabel!
    @IBOutlet weak var segmentedControl: NeonSegmentedControl!
    @IBOutlet weak var noticeLabel: UILabel!
    @IBOutlet weak var ingredientsCollectionView: UICollectionView!
    
    static let identifier = "recordWidgetCell"
    var segmentTitles: [String] = []
    var currentIngredients: List<Ingredient>! {
        didSet {
            ingredientsCollectionView.reloadData()
        }
    }
    
    var groups: Results<Group>! {
        didSet {
            segmentTitles = []
            for group in groups {
                print("GroupResults: \(group.name)")
                segmentTitles.append(group.name)
            }
            
            segmentedControl.setButtonTitles(buttonTitles: segmentTitles)
            currentIngredients = groups[0].ingredients
        }
    }
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        containerView.layer.applyDefaultShadow()
        
        segmentedControl.delegate = self
        ingredientsCollectionView.delegate = self
        ingredientsCollectionView.dataSource = self
        ingredientsCollectionView.register(UINib(nibName: "IngredientUnitCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: IngredientUnitCollectionViewCell.identifier)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}

extension RecordWidgetTableViewCell: NeonSegmentedControlDelegate {
    func changeSegment(at index: Int, title: String, _ sender: NeonSegmentedControl) {
        currentIngredients = groups[index].ingredients
    }
}

extension RecordWidgetTableViewCell: UICollectionViewDataSource, UICollectionViewDelegate {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return currentIngredients.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let unitIngredientCell = collectionView.dequeueReusableCell(withReuseIdentifier: IngredientUnitCollectionViewCell.identifier, for: indexPath) as! IngredientUnitCollectionViewCell
        let ingredient = currentIngredients[indexPath.row]
        unitIngredientCell.ingredientName.text = ingredient.name
        unitIngredientCell.ingredientValue.isHidden = true
        unitIngredientCell.ingredientImage.image = UIImage(data: ingredient.image)
        
        
        return unitIngredientCell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.frame.width - 30) / 4
        let height = (collectionView.frame.height - 10) / 2
        
        return CGSize(width: width, height: height)
    }
}

extension RecordWidgetTableViewCell: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
}

