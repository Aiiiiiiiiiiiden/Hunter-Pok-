//
//  TransparentSearchBar.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 23/5/2565 BE.
//

import UIKit

class TransaparentSearchBar: UISearchBar {
    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        makeTransparentBackground()
        self.searchTextField.heightAnchor.constraint(equalToConstant: self.frame.height - 5).isActive = true
    }

    private func makeTransparentBackground() {
        for view in self.subviews {
            view.backgroundColor = UIColor.clear
            for subview in view.subviews {
                if let imageview = subview as? UIImageView {
                    imageview.image = nil
                }
            }
        }
    }

}
