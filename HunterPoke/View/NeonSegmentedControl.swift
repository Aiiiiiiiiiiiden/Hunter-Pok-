//
//  NeonSegmentedControl.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 29/9/2565 BE.
//

import Foundation
import UIKit

protocol NeonSegmentedControlDelegate {
    func changeSegment(at index: Int, title: String, _ sender: NeonSegmentedControl)
}

class NeonSegmentedControl: UIView {
    
    private var buttonTitles: [String] = []
    private var buttons: [UIButton]!
    private var selectorView: UIView!
    
    var textColor: UIColor = .black
    var selectorViewColor: UIColor = UIColor(named: K.Colors.primary)!
    var selectorTextColor: UIColor = .white
    
    var defaultBorderWidth: CGFloat = 2.0
    var defaultBorderColor: UIColor = UIColor(named: K.Colors.primary_soft)!
    var defaultFont: UIFont = UIFont(name: K.Fonts.quicksand_semibold, size: 17)!
    
    var delegate: NeonSegmentedControlDelegate!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    convenience init(frame: CGRect, buttonTitles: [String]) {
        self.init(frame: frame)
        self.buttonTitles = buttonTitles
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        updateView()
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        updateView()
    }
    
    func setButtonTitles(buttonTitles: [String]) {
        print("SetButtonTitles: \(buttonTitles.count)")
        self.buttonTitles = buttonTitles
        updateView()
    }
    
    private func updateView() {
        createButtons()
        configSelectorView()
        configStackView()
    }
    
    private func configStackView() {
        self.layer.cornerRadius = 10
        self.borderColor = defaultBorderColor
        self.borderWidth = defaultBorderWidth
        self.backgroundColor = .clear
        
        let stack = UIStackView(arrangedSubviews: buttons)
        stack.backgroundColor = .clear
        stack.axis = .horizontal
        stack.alignment = .fill
        stack.distribution = .fillEqually
        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.topAnchor.constraint(equalTo: self.topAnchor).isActive = true
        stack.bottomAnchor.constraint(equalTo: self.bottomAnchor).isActive = true
        stack.leftAnchor.constraint(equalTo: self.leftAnchor).isActive = true
        stack.rightAnchor.constraint(equalTo: self.rightAnchor).isActive = true
    }
    
    private func configSelectorView() {
        let selectorWidth = frame.width / CGFloat(self.buttonTitles.count)
        selectorView = UIView(frame: CGRect(x: 5, y: 5, width: selectorWidth - 10, height: frame.height - 10))
        selectorView.backgroundColor = selectorViewColor
        selectorView.tag = 99
        selectorView.layer.cornerRadius = 6
        addSubview(selectorView)
    }
    
    private func createButtons() {
        buttons = [UIButton]()
        subviews.forEach({$0.removeFromSuperview()})
        for buttonTitle in buttonTitles {
            let button = UIButton(type: .system)
            button.setTitle(buttonTitle, for: .normal)
            button.addTarget(self, action: #selector(buttonAction(sender:)), for: .touchUpInside)
            button.setTitleColor(textColor, for: .normal)
            button.backgroundColor = .clear
            button.titleLabel?.font = defaultFont
            buttons.append(button)
        }
        
        if (!buttons.isEmpty) {
            buttons[0].setTitleColor(selectorTextColor, for: .normal)            
        }
    }
    
    @objc func buttonAction(sender: UIButton) {
        for (buttonIndex, btn) in buttons.enumerated() {
            btn.setTitleColor(textColor, for: .normal)
            if btn == sender {
                let selectorPosition = (frame.width / CGFloat(buttonTitles.count) * CGFloat(buttonIndex)) + 5
                UIView.animate(withDuration: 0.3) {
                    self.selectorView.frame.origin.x = selectorPosition
                }
                
                btn.setTitleColor(selectorTextColor, for: .normal)
                delegate.changeSegment(at: buttonIndex, title: buttonTitles[buttonIndex], self)
            }
        }
    }
    
}
