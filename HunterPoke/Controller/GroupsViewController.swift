//
//  GroupsViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 25/8/2565 BE.
//

import UIKit
import RealmSwift

class GroupsViewController: UIViewController {
    
//    @IBOutlet weak var groupsVStack: UIStackView!
//    @IBOutlet weak var groupVStackHeight: NSLayoutConstraint!
    
    
    @IBOutlet weak var groupsTableView: UITableView!
    var syncedRealm: Realm!
    
    var groups: [Group] = [] {
        didSet {
            print("Got Groups")
            print(groups)
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        
        groupsTableView.allowsSelection = false
        groupsTableView.separatorStyle = .none
        groupsTableView.delegate = self
        groupsTableView.dataSource = self
        groupsTableView.register(UINib(nibName: "GroupTableViewCell", bundle: nil), forCellReuseIdentifier: "groupCell")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        navigationController?.navigationBar.isHidden = true
        prepareRealm()
    }
    
    func prepareRealm() {
        Task {
            do {
                let config = RealmManager.shared.generalRealmConfig
                self.syncedRealm = try await Realm(configuration: config!)
                fetchGroups()
            } catch {
                print("Cannot Innitialise Realm.")
                print(error.localizedDescription)
            }
        }
    }
    
    @IBAction func checkRealm(_ sender: UIButton) {
        if self.syncedRealm == nil {
            print("SyncedRealm is nil.")
        } else {
            print("SyncedRealm is not nil.")
        }
    }
  
    
    @IBAction func backToParent(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

// Realm
extension GroupsViewController {

    func fetchGroups() {
        let resultGroups = syncedRealm.objects(Group.self)
        groups = Array(resultGroups)
        print("Fetched groups \(groups.count): ")
        print(groups)
        groupsTableView.reloadData()
    }
}

extension GroupsViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return groups.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let groupCell = tableView.dequeueReusableCell(withIdentifier: "groupCell") as! GroupTableViewCell
        let group = groups[indexPath.row]
        groupCell.groupNameLabel.text = group.name
        groupCell.ingredients = group.ingredients
        groupCell.index = indexPath.row
        groupCell.delegate = self
        
        return groupCell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 260
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 30
    }
    
    func goToGroupDetails(_ group: Group) {
        let storyboard = UIStoryboard(name: "Manager", bundle: nil)
        guard let groupsDetailVC = storyboard.instantiateViewController(withIdentifier: "GroupDetailsVC") as? GroupDetailViewController else { return }
        groupsDetailVC.group = group
        self.navigationController?.pushViewController(groupsDetailVC, animated: true)
    }
    

}

extension GroupsViewController: GroupCellDelegate {
    func tapped(at index: Int) {
        let group = groups[index]
        goToGroupDetails(group)
    }
}
