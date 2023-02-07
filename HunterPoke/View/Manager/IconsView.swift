//
//  IconsViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 21/9/2565 BE.
//

import UIKit

protocol IconsPickerDelegate {
    func pickedIconImage(_ image: UIImage)
}

class IconsView: UIView {
    
    @IBOutlet weak var view: UIView!
    @IBOutlet weak var iconsCollectionView: UICollectionView!
    @IBOutlet weak var arrowLeadingAnchor: NSLayoutConstraint!
    
    var delegate: IconsPickerDelegate!
    var icons = [
        [
            "Icon_Salmon",
            "Icon_Fish"
        ],
        [
            "Icon_Beans",
            "Icon_BlackOlives",
            "Icon_Peas",
            "Icon_Tomato",
            "Icon_Potato"
        ],
        [
            "Icon_Salmon",
            "Icon_Fish"
        ],
        [
            "Icon_Beans",
            "Icon_BlackOlives",
            "Icon_Peas",
            "Icon_Tomato",
            "Icon_Potato"
        ],
        [
            "Icon_Salmon",
            "Icon_Fish"
        ],
        [
            "Icon_Beans",
            "Icon_BlackOlives",
            "Icon_Peas",
            "Icon_Tomato",
            "Icon_Potato"
        ],    ]
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        view = loadViewFromNib(nibName: "IconsView")
        view.frame = self.bounds
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.addSubview(view)
        
        
        iconsCollectionView.collectionViewLayout = createLayout()
        iconsCollectionView.delegate = self
        iconsCollectionView.dataSource = self
        iconsCollectionView.backgroundColor = .clear
    
//        iconsCollectionView.register(UINib(nibName: "IconsHeaderView", bundle: nil), forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: IconsHeaderView.identifier)
        iconsCollectionView.register(IconsHeader.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: IconsHeader.identifier)
        iconsCollectionView.register(UINib(nibName: "IconCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: IconCollectionViewCell.identifier)
    }
    
    func loadViewFromNib(nibName: String) -> UIView {
        let bundle = Bundle(for: type(of: self))
        let nib = UINib(nibName: nibName, bundle: bundle)
        let view = nib.instantiate(withOwner: self, options: nil)[0] as! UIView
        
        return view
    }
    
    private func createLayout() -> HorizontalLayout {
        // Not flow layout, but our custom layout
        let customLayout = HorizontalLayout()
        customLayout.itemSpacing = 10
        customLayout.sectionSpacing = 50
        customLayout.itemSize = CGSize(width: 60, height: 60)
        
        return customLayout
    }

}

extension IconsView: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return icons.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return icons[section].count
    }

    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let iconName = icons[indexPath.section][indexPath.row]
        let iconImage = UIImage(named: iconName)!
        let iconCollectionCell = collectionView.dequeueReusableCell(withReuseIdentifier: IconCollectionViewCell.identifier, for: indexPath) as! IconCollectionViewCell
        
        iconCollectionCell.iconImageView.image = iconImage
        
        return iconCollectionCell
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        var headerText = ""
        switch indexPath.section {
            case 0: headerText = "Meat"
            case 1: headerText = "Vegetable"
            default: headerText = "VegetableVegetable"
        }

//        let iconsHeaderView = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: IconsHeaderView.identifier, for: indexPath) as! IconsHeaderView
//        iconsHeaderView.iconsHeaderLabel.text = headerText
        
        let iconsHeader = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: IconsHeader.identifier, for: indexPath) as! IconsHeader
        iconsHeader.configure()
        iconsHeader.label.textColor = UIColor(named: K.Colors.primary_softer)
        iconsHeader.headerTitle = headerText
        return iconsHeader
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        return CGSize(width: 60, height: 60)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 15
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 15
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        let widthConstant = Double(icons[section].count/2).rounded(.toNearestOrEven)
        let headerWidth = (widthConstant * 60) + ((widthConstant - 1) * 15)
        return CGSize(width: headerWidth, height: 30)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let pickedIcon = icons[indexPath.section][indexPath.row]
        self.delegate.pickedIconImage(UIImage(named: pickedIcon)!)
        self.isHidden = true
    }
    
}

