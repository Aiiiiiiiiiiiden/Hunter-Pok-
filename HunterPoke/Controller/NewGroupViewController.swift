//
//  NewGroupViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 11/9/2565 BE.
//

import UIKit

class NewGroupViewController: UIViewController {
    
    @IBOutlet weak var groupnameTextField: CustomTextField!
    
    @IBOutlet weak var yes_rcpreparedebImageView: UIImageView!
    @IBOutlet weak var no_rcpreparedebImageView: UIImageView!
    
    @IBOutlet weak var no_rceachprepareImageView: UIImageView!
    @IBOutlet weak var yes_rceachprepareImageView: UIImageView!
    @IBOutlet weak var prepwaste_rceachprepareImageView: UIImageView!
    @IBOutlet weak var beforeprep_rceachprepareImageView: UIImageView!
    @IBOutlet weak var prepwaste_rceachprepareLabel: UILabel!
    @IBOutlet weak var beforeprep_rceachprepareLabel: UILabel!
    
    @IBOutlet weak var fromPrepRecord_prepwasteImageView: UIImageView!
    @IBOutlet weak var fromUsages_prepwasteImageView: UIImageView!
    
    @IBOutlet weak var prepeb_PrepUsage: UIImageView!
    @IBOutlet weak var pos_PrepUsage: UIImageView!
    
    @IBOutlet weak var fromPrepRecord_prepwasteLabel: UILabel!
    @IBOutlet weak var prepeb_prepusageLabel: UILabel!
    
    private var toggle_rceachprep: Bool = false

    

    override func viewDidLoad() {
        super.viewDidLoad()
        
        choicesSetup()
        
//        newgroupNameTextField.borderStyle = .none
//        newgroupNameTextField.layer.sublayerTransform = CATransform3DMakeTranslation(10, 0, 10)
//        newgroupNameTextField.selectedTextRange = newgroupNameTextField.textRange(from: newgroupNameTextField.beginningOfDocument, to: newgroupNameTextField.endOfDocument)
//        newgroupNameTextField.setLeft
    }
    
    func choicesSetup() {
        yes_rcpreparedebImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(choice_rcpreparedeb(gesture:))))
        no_rcpreparedebImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(choice_rcpreparedeb(gesture:))))
        yes_rcpreparedebImageView.isUserInteractionEnabled = true
        no_rcpreparedebImageView.isUserInteractionEnabled = true
        
        yes_rceachprepareImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(choice_rcEachPrep(gesture:))))
        no_rceachprepareImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(choice_rcEachPrep(gesture:))))
        yes_rceachprepareImageView.isUserInteractionEnabled = true
        no_rceachprepareImageView.isUserInteractionEnabled = true
        
        fromPrepRecord_prepwasteImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(choice_prepWaste(gesture:))))
        fromUsages_prepwasteImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(choice_prepWaste(gesture:))))
        fromPrepRecord_prepwasteImageView.isUserInteractionEnabled = true
        fromUsages_prepwasteImageView.isUserInteractionEnabled = true
        
        prepeb_PrepUsage.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(choice_prepUsage(gesture:))))
        pos_PrepUsage.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(choice_prepUsage(gesture:))))
        prepeb_PrepUsage.isUserInteractionEnabled = true
        pos_PrepUsage.isUserInteractionEnabled = true

        toggleEachPrepChoices()
    }
    
    @objc func choice_rcpreparedeb(gesture: UIGestureRecognizer) {
        print("Tapped.")
        if let sender = gesture.view as? UIImageView {
            if sender.tag == 0 {
                print("NO Selected.")
                changeSymbolState(imageView: no_rcpreparedebImageView, state: true)
                changeSymbolState(imageView: yes_rcpreparedebImageView, state: false)
                
                grayOut(imageView: prepeb_PrepUsage, label: prepeb_prepusageLabel)
                // Data Gathering code here...
                //
            } else {
                print("YES Selected.")
                changeSymbolState(imageView: no_rcpreparedebImageView, state: false)
                changeSymbolState(imageView: yes_rcpreparedebImageView, state: true)
                
                degrayOut(imageView: prepeb_PrepUsage, label: prepeb_prepusageLabel)
                // Data Gathering code here...
                //
            }
        }
    }
    
    func toggleEachPrepChoices() {
        if toggle_rceachprep {
            prepwaste_rceachprepareLabel.textColor = UIColor.black
            prepwaste_rceachprepareImageView.tintColor = UIColor(named: K.Colors.primary)
            
            beforeprep_rceachprepareLabel.textColor = UIColor.black
            beforeprep_rceachprepareImageView.tintColor = UIColor(named: K.Colors.primary)
            
            beforeprep_rceachprepareImageView.isUserInteractionEnabled = true
        } else {
            prepwaste_rceachprepareLabel.textColor = UIColor(named: K.Colors.gray1)
            prepwaste_rceachprepareImageView.tintColor = UIColor(named: K.Colors.gray1)
            
            beforeprep_rceachprepareLabel.textColor = UIColor(named: K.Colors.gray1)
            beforeprep_rceachprepareImageView.tintColor = UIColor(named: K.Colors.gray1)
            
            beforeprep_rceachprepareImageView.isUserInteractionEnabled = false
        }
        
    }
    
    @objc func choice_rcEachPrep(gesture: UIGestureRecognizer) {
        if let sender = gesture.view as? UIImageView {
            if sender.tag == 0 {
                print("NO Selected.")
                changeSymbolState(imageView: yes_rceachprepareImageView, state: false)
                changeSymbolState(imageView: no_rceachprepareImageView, state: true)
                toggle_rceachprep = false
                
                grayOut(imageView: fromPrepRecord_prepwasteImageView, label: fromPrepRecord_prepwasteLabel)
                // Data Gathering code here...
                //
            } else {
                print("YES Selected.")
                changeSymbolState(imageView: yes_rceachprepareImageView, state: true)
                changeSymbolState(imageView: no_rceachprepareImageView, state: false)
                toggle_rceachprep = true
                
                degrayOut(imageView: fromPrepRecord_prepwasteImageView, label: fromPrepRecord_prepwasteLabel)
                // Data Gathering code here...
                //
            }
        }
        
        toggleEachPrepChoices()
    }
    
    @objc func choice_prepWaste(gesture: UIGestureRecognizer) {
        if let sender = gesture.view as? UIImageView {
            if sender.tag == 0 {
                changeSymbolState(imageView: fromPrepRecord_prepwasteImageView, state: true)
                changeSymbolState(imageView: fromUsages_prepwasteImageView, state: false)
                
                
                // Data Gathering code here...
                //
            } else {
                changeSymbolState(imageView: fromPrepRecord_prepwasteImageView, state: false)
                changeSymbolState(imageView: fromUsages_prepwasteImageView, state: true)
                
                // Data Gathering code here...
                //
            }
        }
        
    }
    
    @objc func choice_prepUsage(gesture: UIGestureRecognizer) {
        if let sender = gesture.view as? UIImageView {
            if sender.tag == 0 {
                changeSymbolState(imageView: prepeb_PrepUsage, state: true)
                changeSymbolState(imageView: pos_PrepUsage, state: false)
                
                
                // Data Gathering code here...
                //
            } else {
                changeSymbolState(imageView: prepeb_PrepUsage, state: false)
                changeSymbolState(imageView: pos_PrepUsage, state: true)
                
                // Data Gathering code here...
                //
            }
        }
        
    }
    
    func changeSymbolState(imageView: UIImageView, state: Bool) {
        if state {
            imageView.image = UIImage(systemName: K.Icons.selected)
        } else {
            imageView.image = UIImage(systemName: K.Icons.unselected)
        }
    }
    
    func grayOut(imageView: UIImageView, label: UILabel) {
        imageView.image = UIImage(systemName: K.Icons.unselected)
        imageView.tintColor = UIColor(named: K.Colors.gray1)
        label.textColor = UIColor(named: K.Colors.gray1)
        imageView.isUserInteractionEnabled = false
    }
    
    func degrayOut(imageView: UIImageView, label: UILabel) {
        imageView.tintColor = UIColor(named: K.Colors.primary)
        label.textColor = UIColor.black
        imageView.isUserInteractionEnabled = true
    }
    
    func togglePreparationUsage() {
        changeSymbolState(imageView: prepeb_PrepUsage, state: false)
        
    }
    
}
