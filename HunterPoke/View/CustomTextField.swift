//
//  CustomTextField.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 11/9/2565 BE.
//

import Foundation
import UIKit

@IBDesignable
class CustomTextField: UITextField {
    
    @IBInspectable var leftImage: UIImage? = nil
    @IBInspectable var leftPadding: CGFloat = 10
    @IBInspectable var gapPadding: CGFloat = 0

    private var textPadding: UIEdgeInsets {
        let padding: CGFloat = leftPadding + gapPadding + (leftView?.frame.width ?? 0)
        return UIEdgeInsets(top: 0, left: padding, bottom: 0, right: 10)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setDefaultTheme()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setDefaultTheme()
    }
    
    override func leftViewRect(forBounds bounds: CGRect) -> CGRect {
            var r = super.leftViewRect(forBounds: bounds)
            r.origin.x += leftPadding
            return r
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        setup()
    }
    
    
    
    private func setup() {
        
//        if let leftImage = leftImage, leftImage.isSymbolImage {
//            guard let strSeq = "\(String(describing: leftImage))".split(separator: ")").first else { return }
//            let str = String(strSeq)
//            guard let name = str.split(separator: ":").last else { return }
//
//            let config = UIImage.SymbolConfiguration(pointSize: 30, weight: .bold)
//            print("SymbolName: \(name)")
//            let imageWithConfig = UIImage(systemName: String(name), withConfiguration: config)
//
//            self.leftImage = imageWithConfig!
//        }
        
        if let image = leftImage {
            if leftView != nil { return } // critical!
            
            let im = UIImageView()
            im.tintColor = .gray
            im.contentMode = .scaleAspectFit
            im.image = image
            
            leftViewMode = UITextField.ViewMode.always
            leftView = im
            
        } else {
            leftViewMode = UITextField.ViewMode.never
            leftView = nil
        }
    }
    
    override func textRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: textPadding)
    }
    
    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: textPadding)
    }
    
    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.inset(by: textPadding)
    }
    
    func setDefaultTheme() {
        self.borderStyle = .none
        self.borderWidth = 2
        self.layer.cornerRadius = 15
        self.borderColor = UIColor(named: K.Colors.gray3)
        self.textColor = .black
//        self.font = UIFont(name: K.Fonts.quicksand_bold, size: 24)!
    }
}





