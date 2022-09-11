//
//  GroupsViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 25/8/2565 BE.
//

import UIKit

struct TestGroup {
    var name: String = "Group XXX"
    var ingredients: [UnitIngredient] = [
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient(),
        UnitIngredient()
    ]
}

class GroupsViewController: UIViewController {
    
    @IBOutlet weak var groupsVStack: UIStackView!
    @IBOutlet weak var groupVStackHeight: NSLayoutConstraint!
    
    
    var groups: [TestGroup] = [
        TestGroup(),
        TestGroup(),
        TestGroup(),
        TestGroup()
    ] {
        didSet {
            setGroupStackHeight()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setGroupStackHeight()
        setGroupViews()
    }
    
    func setGroupStackHeight() {
        let newStackHeight = CGFloat(((groups.count) * 250) + ((groups.count - 1) * 30))
        if (groupVStackHeight.constant < newStackHeight) {
            groupVStackHeight.constant = newStackHeight
        }
        
        
    }
    
    func setGroupViews() {
        for i in groups {
            let groupView = GroupView()
            groupView.groupName.text = i.name
            groupView.unitIngredients = i.ingredients
            groupView.view.layer.applySketchShadow(color: .black
                                                   , alpha: 0.1, x: 0, y: 2, blur: 20, spread: 0)
            groupsVStack.addArrangedSubview(groupView)
        }
    }
    
    @IBAction func addNewGroup(_ sender: Any) {
        let groupView = GroupView()
        let newGroup = TestGroup()
        groups.append(newGroup)
        setGroupStackHeight()
        groupsVStack.addArrangedSubview(groupView)
        groupView.translatesAutoresizingMaskIntoConstraints = false
        groupView.heightAnchor.constraint(equalToConstant: 250).isActive = true
        groupView.widthAnchor.constraint(equalToConstant: self.view.frame.width - 60).isActive = true
        
        groupView.groupName.text = newGroup.name
        groupView.unitIngredients = newGroup.ingredients
        groupView.view.layer.applySketchShadow(color: .black, alpha: 0.1, x: 0, y: 2, blur: 10, spread: 0)
        // CollectionView set up
        //
        
    }
}
