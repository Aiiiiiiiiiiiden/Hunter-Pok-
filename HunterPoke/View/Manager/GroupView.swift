//
//  GroupView.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 25/8/2565 BE.
//

import UIKit

struct UnitIngredient {
    var image: UIImage = UIImage(named: "Icon_fish")!
    var name: String = "Edamame"
    var value: String?
}

class GroupView: UIView {
    
    @IBOutlet weak var view: UIView!
    @IBOutlet weak var groupName: UILabel!
    @IBOutlet weak var unitIngredientsCollectionView: UICollectionView!
    
    var unitIngredients = [UnitIngredient]() {
        didSet {
            unitIngredientsCollectionView.reloadData()
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        view = loadViewFromNib(nibName: "GroupView")
        view.frame = self.bounds
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.addSubview(view)
        unitIngredientsCollectionView.delegate = self
        unitIngredientsCollectionView.dataSource = self
        unitIngredientsCollectionView.register(UINib(nibName: "IngredientUnitCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ingredientUnitCell")
    }
    
    func loadViewFromNib(nibName: String) -> UIView {
        let bundle = Bundle(for: type(of: self))
        let nib = UINib(nibName: "GroupView", bundle: bundle)
        let view = nib.instantiate(withOwner: self, options: nil)[0] as! UIView
        
        return view
    }

    @IBAction func clickedMoreInfo(_ sender: Any) {
    }
}

extension GroupView: UICollectionViewDataSource, UICollectionViewDelegate {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return unitIngredients.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let unitIngredientCell = collectionView.dequeueReusableCell(withReuseIdentifier: "ingredientUnitCell", for: indexPath) as! IngredientUnitCollectionViewCell
        let unitIngredient = unitIngredients[indexPath.row]
        unitIngredientCell.ingredientName.text = unitIngredient.name
        unitIngredientCell.ingredientImage.image = unitIngredient.image
        
        guard let ingredientValue = unitIngredient.value else {
            unitIngredientCell.ingredientValue.isHidden = true
            unitIngredientCell.ingredientName.numberOfLines = 2
            return unitIngredientCell
        }
        unitIngredientCell.ingredientValue.text = ingredientValue
        
        return unitIngredientCell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.frame.width - 30) / 4
        let height = (collectionView.frame.height - 10) / 2
        
        return CGSize(width: width, height: height)
    }
}

extension GroupView: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
}
