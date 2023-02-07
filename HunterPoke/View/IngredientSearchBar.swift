//
//  IngredientSearchBar.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 13/6/2565 BE.
//

import Foundation
import UIKit

class IngredientSearchBar: UISearchBar {
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    private func commonInit() {
        self.searchTextField.font = UIFont(name: K.Fonts.quicksand_semibold, size: 20)!
    }
    
    func updateHeight(height: CGFloat, radius: CGFloat = 12.0) {
        let image: UIImage? = UIImage.imageWithColor(color: UIColor(named: K.Colors.altGray)!, size: CGSize(width: 1, height: height))
        setSearchFieldBackgroundImage(image, for: .normal)
        for subview in self.subviews {
            for subSubViews in subview.subviews {
                if #available(iOS 13.0, *) {
                    for child in subSubViews.subviews {
                        if let textField = child as? UISearchTextField {
                            textField.layer.cornerRadius = radius
                            textField.clipsToBounds = true
                        }
                    }
                    continue
                }
                if let textField = subSubViews as? UITextField {
                    textField.layer.cornerRadius = radius
                    textField.clipsToBounds = true
                }
            }
        }
    }
}
