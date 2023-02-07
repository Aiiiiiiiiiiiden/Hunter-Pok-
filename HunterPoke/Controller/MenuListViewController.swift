//
//  MenuListViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 19/11/2565 BE.
//

import UIKit
import RealmSwift

class MenuListViewController: UIViewController {
    
    @IBOutlet weak var menuTableView: UITableView!
    
    var menus = [Menu]()

    override func viewDidLoad() {
        super.viewDidLoad()

        setup()
        menuTableView.refreshControl!.beginRefreshing()
        fetchMenu()
        
    }
    
    private func setup() {
        
        
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(self.pullRefresh(_:)), for: .valueChanged)
        
        menuTableView.refreshControl = refreshControl
        menuTableView.delegate = self
        menuTableView.dataSource = self
        menuTableView.separatorStyle = .none
        menuTableView.register(UINib(nibName: "MenuTableViewCell", bundle: nil), forCellReuseIdentifier: MenuTableViewCell.identifier)
    }
    
    private func fetchMenu() {
        
        Task {
            let config = RealmManager.shared.generalRealmConfig!
            let generalRealm = try await Realm(configuration: config)
            
            menus = Array(generalRealm.objects(Menu.self))
            menuTableView.reloadData()
            menuTableView.refreshControl!.endRefreshing()
        }
    }
    
    @objc func pullRefresh(_ sender: UIRefreshControl) {
        fetchMenu()
    }
    
}

extension MenuListViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return menus.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let menuCell = tableView.dequeueReusableCell(withIdentifier: MenuTableViewCell.identifier, for: indexPath) as! MenuTableViewCell
        let menu = menus[indexPath.row]
        
        
        menuCell.menuNameLabel.text = menu.name
        menuCell.menuInfoLabel.text = "Contains \(menu.ingredientAmountDict.count) ingredients."
        
        guard let imageData = menu.image,
              let image = UIImage(data: imageData) else {
            menuCell.menuImageView.image = UIImage(systemName: "photo")
            return menuCell
        }
        
        menuCell.menuImageView.image = image
        menuCell.selectionStyle = .none
        
        return menuCell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 120
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print(indexPath)
        
        let menu = menus[indexPath.row]
        let storyboard = UIStoryboard(name: "Manager", bundle: nil)
        
        guard let menuNavigator = storyboard.instantiateViewController(withIdentifier: "menuNavigator") as? UINavigationController,
              let menuDetail = menuNavigator.viewControllers.first! as? MenuDetailViewController else {
            
                  print("Cannot instantiate MenuDetailVC.")
                  return
        }
              
        
        
        menuNavigator.modalPresentationStyle = .overCurrentContext
        menuNavigator.modalTransitionStyle = .crossDissolve
        menuDetail.menu = menu
        self.tabBarController!.present(menuNavigator, animated: true)
        
    }
    
    
}
