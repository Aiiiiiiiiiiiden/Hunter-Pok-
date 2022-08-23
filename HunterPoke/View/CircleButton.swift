//
//  CircleButton.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 11/6/2565 BE.
//

import Foundation
import UIKit

class CircleButton: UIButton {
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    private func setupUI() {
        self.layer.cornerRadius = self.layer.frame.width * 0.5
    }
}
