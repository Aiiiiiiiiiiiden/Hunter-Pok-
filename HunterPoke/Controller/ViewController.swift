//
//  ViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 13/5/2565 BE.
//

import UIKit

class ViewController: UIViewController {


    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var blurView: UIVisualEffectView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        blurView.roundCorners(corners: [.topLeft, .topRight, .bottomLeft, .bottomRight], radius: 20)
        blurView.backgroundColor = UIColor(white: 0.0, alpha: 0.0)
        let blur = UIBlurEffect(style: .prominent)
        blurView.effect = blur
        
    }


}

