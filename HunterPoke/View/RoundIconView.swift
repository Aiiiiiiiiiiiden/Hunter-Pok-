//
//  CircleView.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 21/6/2565 BE.
//

import Foundation
import UIKit

@IBDesignable
class RoundIconView: UIView {
    
    fileprivate var secondLayer: UIView = UIView(frame: CGRect.zero)
    fileprivate var iconImageView: UIImageView = UIImageView(frame: CGRect.zero)
    
    @IBInspectable public var iconImage: UIImage = UIImage(systemName: "questionmark")! {
        didSet {
            // Do something
            iconImageView.image = iconImage
        }
    }
    
    @IBInspectable public var mainColor: UIColor = UIColor.blue {
        didSet {
            softColor = mainColor.withAlphaComponent(mainColor.cgColor.alpha / 2)
            backgroundColor = softColor
            secondLayer.backgroundColor = mainColor
        }
    }
    
    private var softColor: UIColor!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        self.makeCircleShape()
        self.backgroundColor = softColor
        secondLayer.translatesAutoresizingMaskIntoConstraints = false
        secondLayer.backgroundColor = mainColor
        secondLayer.makeCircleShape()
        
        self.addSubview(secondLayer)
        secondLayer.widthAnchor.constraint(equalTo: self.widthAnchor, multiplier: 0.85).isActive = true
        secondLayer.heightAnchor.constraint(equalTo: self.heightAnchor, multiplier: 0.85).isActive = true
        secondLayer.centerXAnchor.constraint(equalTo: self.centerXAnchor).isActive = true
        secondLayer.centerYAnchor.constraint(equalTo: self.centerYAnchor).isActive = true
        
        iconImageView.image = iconImage
        iconImageView.contentMode = .scaleAspectFit
        secondLayer.addSubview(iconImageView)
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.widthAnchor.constraint(equalTo: secondLayer.widthAnchor, multiplier: 0.7).isActive = true
        iconImageView.heightAnchor.constraint(equalTo: secondLayer.heightAnchor, multiplier: 0.7).isActive = true
        iconImageView.centerXAnchor.constraint(equalTo: secondLayer.centerXAnchor).isActive = true
        iconImageView.centerYAnchor.constraint(equalTo: secondLayer.centerYAnchor).isActive = true
    
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        setup()
    }
    
}



