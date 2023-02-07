//
//  NewGroupViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 11/9/2565 BE.
//

import UIKit
import RealmSwift

class NewGroupViewController: UIViewController {
    
    @IBOutlet weak var groupnameTextField: CustomTextField!
    
    @IBOutlet weak var firstTypeView: UIView!
    @IBOutlet weak var secondTypeView: UIView!
    @IBOutlet weak var thirdTypeView: UIView!
    
    @IBOutlet weak var firstTypeTitle: UILabel!
    @IBOutlet weak var firstTypeDescription: UILabel!
    
    @IBOutlet weak var secondTypeTitle: UILabel!
    @IBOutlet weak var secondTypeDescription: UILabel!
    
    @IBOutlet weak var thirdTypeTitle: UILabel!
    @IBOutlet weak var thirdTypeDescription: UILabel!
    
    let groupTypes: [GroupType] = [
        .ShelfLife1,
        .NoPreparationWaste,
        .ShelfLife0
    ]
    
    var tapGesture = UITapGestureRecognizer()
    var syncedRealm: Realm!
    var group: Group!
    private var selectedGroupType: GroupType? {
        didSet {
            print(selectedGroupType!.rawValue)
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupViews()
        
        prepareRealm()
        
        group = Group()
        groupnameTextField.delegate = self
    }
    
    func prepareRealm() {
        Task {
            do {
                let config = RealmManager.shared.generalRealmConfig
                self.syncedRealm = try Realm(configuration: config!)
            }
        }
    }
    
    func checkAndUpload() {
        if let _ = syncedRealm {
            print(#function)
            print("SyncedRealm is not nil.")
        }
        if let groupname = groupnameTextField.text,
           let selectedGroupType = selectedGroupType,
           !groupname.isEmpty {
            
            let sameGroups = self.syncedRealm.objects(Group.self).filter("name == %@", groupname)
            if sameGroups.count == 0 {
                let group = Group()
                group.name = groupname
                group.groupType = selectedGroupType
                group.partition = PartitionRole.general.rawValue
                
                print("ABOUT TO ADD TO REALM...")
                do {
                    
                    try syncedRealm.write{
                        syncedRealm.add(group)
                    }
                    print("New Group \(group)")
                    print(group)
                    self.dismiss(animated: true)
                } catch {
                    print("Error creating new group.")
                    print(error.localizedDescription)
                }
            } else {
                openAlert(title: "Similar group exists",
                          message: nil,
                          alertStyle: .alert,
                          actionTitles: ["Dismiss"],
                          actionStyles: [.default],
                          actions: [
                    {_ in
                        
                    }
                ])
            }
        } else {
            openAlert(title: "Empty Fields",
                      message: "Input name or Select one of group types.",
                      alertStyle: .alert,
                      actionTitles: ["Dismiss"],
                      actionStyles: [.default],
                      actions: [
                {_ in
                    
                }
            ])
        }
    }
    
    @IBAction func clickedDone(_ sender: Any) {
        checkAndUpload()
    }
    
    @IBAction func clickedCancel(_ sender: Any) {
        self.dismiss(animated: true)
    }
}

extension NewGroupViewController: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField.text!.count == 1 {
            textField.borderColor = UIColor(named: K.Colors.border)
        }
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if string.count == 1 && textField.borderColor != UIColor(named: K.Colors.border) {
            textField.borderColor = UIColor(named: K.Colors.border)
        }
        return true
    }
}


// MARK: - UICode
extension NewGroupViewController {
    func setupViews() {
        firstTypeView.tag = 0
        firstTypeTitle.text = groupTypes[0].rawValue
        firstTypeDescription.text = groupTypes[0].description
        firstTypeView.isUserInteractionEnabled = true
        
        secondTypeView.tag = 1
        secondTypeTitle.text = groupTypes[1].rawValue
        secondTypeDescription.text = groupTypes[1].description
        
        thirdTypeView.tag = 2
        thirdTypeTitle.text = groupTypes[2].rawValue
        thirdTypeDescription.text = groupTypes[2].description
        
        
        // Set up tap gestures
        firstTypeView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.selectGroupType(_:))))
        secondTypeView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.selectGroupType(_:))))
        thirdTypeView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.selectGroupType(_:))))
            
        
    }
    
    @objc func selectGroupType(_ sender: UITapGestureRecognizer) {
        deselectViews()
        let borderColor = UIColor(named: K.Colors.primary)
        
        var tag = -1
        
        switch sender.view {
        case firstTypeView:
            firstTypeView.borderColor = borderColor
            tag = firstTypeView.tag
        case secondTypeView:
            secondTypeView.borderColor = borderColor
            tag = secondTypeView.tag
        case thirdTypeView:
            thirdTypeView.borderColor = borderColor
            tag = thirdTypeView.tag
        default:
            return
        }
        
        self.selectedGroupType = groupTypes[tag]

    }
    
    func deselectViews() {
        let borderColor = UIColor(named: K.Colors.border)
        firstTypeView.borderColor = borderColor
        secondTypeView.borderColor = borderColor
        thirdTypeView.borderColor = borderColor
    }
}
