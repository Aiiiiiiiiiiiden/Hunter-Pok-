//
//  JiggleButton.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 21/6/2565 BE.
//

import Foundation
import UIKit

class JigglyButton: UIButton {
    
    @IBInspectable public var hasSelectionState: Bool = false
    
    var selectionState: Bool = false {
        didSet {
            print("UpdateUI from observer")
            updateUI()
        }
    }
    @IBInspectable public var defaultBackground: UIColor = UIColor(named: "AltGray")!
    @IBInspectable public var selectedBackgroundColor: UIColor = UIColor(named: "Primary")!
    
    @IBInspectable public var defaultTextColor: UIColor = .black
    @IBInspectable public var selectedTextColor: UIColor = .white
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        updateUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        updateUI()
    }
    
//    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
//        super.touchesBegan(touches, with: event)
//        print("Began.")
//        jiggle()
//    }
    
    override func sendAction(_ action: Selector, to target: Any?, for event: UIEvent?) {
        super.sendAction(action, to: target, for: event)
        print("Send Action")
        if hasSelectionState {
            selectionState = true
        }
        jiggle()
    }
    
    private func jiggle() {
        self.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)

        UIView.animate(withDuration: 0.5,
                       delay: 0,
                       usingSpringWithDamping: CGFloat(0.4),
                       initialSpringVelocity: CGFloat(10.0),
                       options: UIView.AnimationOptions.allowUserInteraction,
                       animations: {
            self.transform = CGAffineTransform.identity

        }, completion: { Void in()  })
    }
    
    private func updateUI() {
        print("Called.")
        if selectionState {
            print("Selected.")
            backgroundColor = selectedBackgroundColor
//            titleLabel?.textColor = selectedTextColor
            tintColor = .white
//            setTitleColor(selectedTextColor, for: .normal)
//            DispatchQueue.main.async {
//                self.setTitleColor(self.selectedTextColor, for: .normal)
//                self.layoutIfNeeded()
//            }
        } else {
            print("Not Selected.")
            backgroundColor = defaultBackground
//            titleLabel?.textColor = defaultTextColor
            tintColor = .black
//            setTitleColor(defaultBackground, for: .normal)
            
//            DispatchQueue.main.async {
//                self.setTitleColor(self.defaultTextColor, for: .normal)
//                self.layoutIfNeeded()
//            }
        }
    }
}
