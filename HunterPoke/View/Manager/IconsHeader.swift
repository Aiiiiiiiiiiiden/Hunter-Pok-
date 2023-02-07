//
//  IconsHeader.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 25/9/2565 BE.
//

import UIKit

class IconsHeader: UICollectionReusableView {
    
    static let identifier = "IconsHeader"
    
    
    var headerTitle: String = "" {
        didSet {
            label.text = headerTitle
            layoutSubviews()
        }
    }
    var label: UILabel = {
        let label = UILabel()
        label.text = ""
        label.font = UIFont(name: K.Fonts.quicksand_bold, size: 20)
        label.textColor = UIColor(named: K.Colors.primary)
        return label
    }()
    
    public func configure() {
        backgroundColor = .clear
        addSubview(label)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        label.frame = bounds
    }
        
}
