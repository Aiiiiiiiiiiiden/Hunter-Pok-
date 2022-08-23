//
//  IngredientTapActionsViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 26/5/2565 BE.
//

import UIKit

struct IngredientAction {
    var name: String
    var image: UIImage
}

class IngredientTapActionsViewController: UIViewController {

    @IBOutlet weak var actionTableView: UITableView!
    
    var actions: [IngredientAction] = [
        IngredientAction(name: "Import", image: UIImage(named: "dodge")!),
        IngredientAction(name: "Export", image: UIImage(named: "dodge")!),
        IngredientAction(name: "Preparation", image: UIImage(named: "dodge")!),
        IngredientAction(name: "Ending Balance", image: UIImage(named: "dodge")!)
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        actionTableView.delegate = self
        actionTableView.dataSource = self
        actionTableView.separatorStyle = .none
        actionTableView.register(UINib(nibName: "ActionTableViewCell", bundle: nil), forCellReuseIdentifier: "actionCell")
    }
}

extension IngredientTapActionsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return actions.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let actionCell = tableView.dequeueReusableCell(withIdentifier: "actionCell", for: indexPath) as! ActionTableViewCell
        let action = actions[indexPath.row]
        actionCell.actionTitle.text = action.name
        actionCell.actionImageView.image = action.image
        actionCell.selectionStyle = .none

        return actionCell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
    
    func tableView(_ tableView: UITableView, indentationLevelForRowAt indexPath: IndexPath) -> Int {
        return 30
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let actionCell = tableView.cellForRow(at: indexPath) as! ActionTableViewCell
        print(actionCell.containerView.backgroundColor)
        
        
        UIView.animate(withDuration: 0.1) {
            actionCell.containerView.backgroundColor = .systemGray5
        } completion: { _ in
            actionCell.containerView.backgroundColor = UIColor(named: "Background Color")!
        }


//        UIView.animate(withDuration: 0.1, delay: 0, options: .curveEaseOut) {
//            actionCell.containerView.backgroundColor = .systemGray5
//        } completion: { _ in
//            actionCell.containerView.backgroundColor = UIColor(named: "Background Color")!
//        }

        
    }
}
