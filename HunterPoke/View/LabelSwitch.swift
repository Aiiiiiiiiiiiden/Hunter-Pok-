//
//  LabelSwitch.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 8/6/2565 BE.
//

import Foundation
import UIKit

class LabelSwitch: UIControl {
    public var onTintColor = UIColor.systemGreen {
        didSet {
            setupUI()
        }
    }
    
    public var offTintColor = UIColor.lightGray {
        didSet {
            setupUI()
        }
    }
    
    public var parentCornerRadius: CGFloat = 0.5 {
        didSet {
            layoutSubviews()
        }
    }
    
    public var thumbTintColor = UIColor.white {
        didSet {
            setupUI()
        }
    }
    
    public var thumbCornerRadius: CGFloat = 0.5 {
        didSet {
            layoutSubviews()
        }
    }
    
    public var padding: CGFloat = 3 {
        didSet {
            layoutSubviews()
        }
    }
    
    public var labelPadding: CGFloat = 2 {
        didSet {
            layoutSubviews()
        }
    }
    
    public var onText = "On" {
        didSet {
            setupUI()
        }
    }
    public var offText = "Off" {
        didSet {
            setupUI()
        }
    }
    
    public var font = UIFont.systemFont(ofSize: 20) {
        didSet {
            setupUI()
        }
    }
    
    public var textColor = UIColor.black {
        didSet {
            setupUI()
        }
    }
    
    public var thumbSize = CGSize.zero
    public var isOn = true
    public var animationDuration: Double = 0.5
    
    fileprivate var labelSize = CGSize.zero
    fileprivate var onLabel = UILabel(frame: CGRect.zero)
    fileprivate var offLabel = UILabel(frame: CGRect.zero)
    fileprivate var thumbView = UIView(frame: CGRect.zero)
    fileprivate var onPoint = CGPoint.zero
    fileprivate var offPoint = CGPoint.zero
    fileprivate var isAnimating = false
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func clear() {
        for view in self.subviews {
            view.removeFromSuperview()
        }
    }
    
    private func setupUI() {
        clear()
        thumbView.clipsToBounds = false
        thumbView.backgroundColor = thumbTintColor
        thumbView.isUserInteractionEnabled = false
        thumbView.layer.shadowColor = UIColor.black.cgColor
        thumbView.layer.shadowRadius = 1.5
        thumbView.layer.shadowOpacity = 0.4
        thumbView.layer.shadowOffset = CGSize(width: 0.75, height: 2)
        
        onLabel.font = self.font
        offLabel.font = self.font
        onLabel.textColor = self.onTintColor
        offLabel.textColor = self.thumbTintColor
        onLabel.textAlignment = .center
        offLabel.textAlignment = .center
        self.addSubview(thumbView)
        self.addSubview(onLabel)
        self.addSubview(offLabel)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        if !isAnimating {
            self.layer.cornerRadius = self.bounds.height * parentCornerRadius
            self.backgroundColor = isOn ? onTintColor : offTintColor
        
            // Thumb
            let thumbSize = self.thumbSize != CGSize.zero ? self.thumbSize : CGSize(width: self.bounds.height - padding, height: self.bounds.height - padding)
            let yPosition = padding / 2
            
            self.onPoint = CGPoint(x: self.bounds.width - thumbSize.width - padding, y: yPosition)
            self.offPoint = CGPoint(x: self.padding, y: yPosition)
            self.thumbView.frame = CGRect(origin: isOn ? onPoint : offPoint, size: thumbSize)
            self.thumbView.layer.cornerRadius = thumbCornerRadius * thumbSize.height
            
            
            // Labels
            let labelPadding = self.labelPadding + self.padding
            let labelSize = self.labelSize != CGSize.zero ? self.labelSize : CGSize(width: thumbSize.width - labelPadding, height: thumbSize.height - labelPadding)
            let onLabelPoint = CGPoint(x: self.onPoint.x + labelPadding, y: self.onPoint.y + labelPadding)
            let offLabelPoint = CGPoint(x: labelPadding, y: self.offPoint.y + labelPadding)
            self.onLabel.frame = CGRect(origin: onLabelPoint, size: labelSize)
            self.offLabel.frame = CGRect(origin: offLabelPoint, size: labelSize)
            self.onLabel.text = onText
            self.offLabel.text = offText
            
            self.labelSize = labelSize
            self.thumbSize = thumbSize
        }
    }
    
    override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        super.beginTracking(touch, with: event)
        
        self.animate()
        return true
    }
    
    func animate() {
        self.isOn = !self.isOn
        self.isAnimating = true
        
        UIView.animate(withDuration: self.animationDuration, delay: 0, usingSpringWithDamping: 0.5,
                       initialSpringVelocity: 0.5,
                       options: [.curveEaseOut, .beginFromCurrentState]) {
            self.thumbView.frame.origin.x = self.isOn ? self.onPoint.x : self.offPoint.x
            
//            self.backgroundColor = self.isOn ? self.onTintColor : self.offTintColor
            self.onLabel.textColor = self.isOn ? self.onTintColor : self.thumbTintColor
            self.offLabel.textColor = self.isOn ? self.thumbTintColor : self.onTintColor
        } completion: { _ in
            self.isAnimating = false
            self.sendActions(for: .valueChanged)
        }

    }
}
