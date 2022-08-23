//
//  ComparisonViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 10/6/2565 BE.
//

import UIKit

class ComparisonViewController: UIViewController {
    
    @IBOutlet weak var percentGramSwitch: LabelSwitch!

    override func viewDidLoad() {
        super.viewDidLoad()

        percentGramSwitch.onTintColor = UIColor(named: "Primary")!
        percentGramSwitch.onText = "g."
        percentGramSwitch.offText = "%"
        percentGramSwitch.layoutSubviews()
    }
    
}
