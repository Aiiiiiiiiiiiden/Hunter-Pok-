//
//  CustomTextField.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 11/9/2565 BE.
//

import Foundation
import UIKit

class CustomTextField: UITextField {
    
    private var padding = UIEdgeInsets(top: 0, left: 10, bottom:  0, right: 10)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setDefaultTheme()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setDefaultTheme()
    }
    
    override func textRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: padding)
    }
    
    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: padding)
    }
    
    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: padding)
    }
    
    func changePaddingBy(top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) {
        self.padding = UIEdgeInsets(top: top, left: left, bottom: bottom, right: right)
    }
    
    func setDefaultTheme() {
        self.borderStyle = .none
        self.borderWidth = 2
        self.layer.cornerRadius = 15
        self.borderColor = UIColor(named: K.Colors.gray3)
        self.textColor = UIColor(named: K.Colors.primary)
        self.font = UIFont(name: K.Fonts.quicksand_bold, size: 24)!
    }
    
    func toggleWarning() {
        
    }
}
