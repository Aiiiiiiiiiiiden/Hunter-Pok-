//
//  PropertiesViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 17/9/2565 BE.
//

import UIKit

class PropertiesViewController: UIViewController {
    
    @IBOutlet weak var groupTypeTitle: UILabel!
    @IBOutlet weak var groupTypeDescription: UILabel!
    
    var groupType: GroupType!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        groupTypeTitle.text = groupType.rawValue
        groupTypeDescription.text = groupType.description
    }
    

}
