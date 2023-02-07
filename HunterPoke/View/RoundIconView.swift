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
    
    fileprivate var topLayer: UIView = UIView(frame: CGRect.zero)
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
            topLayer.backgroundColor = mainColor
        }
    }
    
    @IBInspectable public var iconSizePercent: CGFloat = 0.7
    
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
        topLayer.translatesAutoresizingMaskIntoConstraints = false
        topLayer.backgroundColor = mainColor
        topLayer.makeCircleShape()
        
        self.addSubview(topLayer)
        topLayer.widthAnchor.constraint(equalTo: self.widthAnchor, multiplier: 0.85).isActive = true
        topLayer.heightAnchor.constraint(equalTo: self.heightAnchor, multiplier: 0.85).isActive = true
        topLayer.centerXAnchor.constraint(equalTo: self.centerXAnchor).isActive = true
        topLayer.centerYAnchor.constraint(equalTo: self.centerYAnchor).isActive = true
        
        iconImageView.image = iconImage
        iconImageView.contentMode = .scaleAspectFit
        
        topLayer.addSubview(iconImageView)
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.widthAnchor.constraint(equalTo: topLayer.widthAnchor, multiplier: iconSizePercent).isActive = true
        iconImageView.heightAnchor.constraint(equalTo: topLayer.heightAnchor, multiplier: iconSizePercent).isActive = true
        iconImageView.centerXAnchor.constraint(equalTo: topLayer.centerXAnchor).isActive = true
        iconImageView.centerYAnchor.constraint(equalTo: topLayer.centerYAnchor).isActive = true
    
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        setup()
    }
    
}



