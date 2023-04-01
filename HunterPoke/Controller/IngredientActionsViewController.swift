//
//  IngredientActionsViewController.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 13/6/2565 BE.
//

import UIKit

@objc enum IngredientType: Int {
    case RawMaterial, Preparation
}

class IngredientActionsViewController: UIViewController {
    
    @IBOutlet var backgroundView: UIView!
    @IBOutlet weak var ingredientImageView: UIImageView!
    @IBOutlet weak var ingredientName: UILabel!
    @IBOutlet weak var averageYieldLabel: UILabel!
//    @IBOutlet weak var seeDetailsButton: UIButton!
    @IBOutlet weak var importView: UIView!
    @IBOutlet weak var exportView: UIView!
//    @IBOutlet weak var preparationButton: UIButton!
//    @IBOutlet weak var endingBalanceButton: UIButton!
    
    var navigationDelegate: NavigationDelegate!
    var ingredient: Ingredient!
    private var actionViewHeight: CGFloat = 100
    private var actionViewHeightExpand: CGFloat = 160

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
    }
    
    func setupViews() {
        self.ingredientName.text = ingredient.name
        self.ingredientImageView.image = UIImage(data: ingredient.image)!
        self.view.layer.cornerRadius = 20
        
        importView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.contractActionView(_:))))

//        guard let backgroundView = backgroundView else { return }
//        let importTap = UITapGestureRecognizer(target: self, action: #selector(touchesBackgroundView(_:)))
//        backgroundView.addGestureRecognizer(importTap)
        
        addVariations(to: importView)
        importView.subviews.forEach { subView in
            if subView.tag == 10 || subView.tag == 11 {
                subView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.navigateToImport(_:))))
            }
        }

    }
    
    private func addVariations(to actionView: UIView) {
        
        print("ActionView Width (Before): \(actionView.frame.width)")
        let buttonWidth = (actionView.frame.width/2) - 60
        print("ActionView Width: \(buttonWidth)")
        let buttonHeight: CGFloat = 50
        let buttonTextSize: CGFloat = 20
        
        let rmButton = UIButton()
        rmButton.translatesAutoresizingMaskIntoConstraints = false
        rmButton.setTitle("Raw Material", for: .normal)
        rmButton.setTitleColor(.black, for: .normal)
        rmButton.titleLabel?.font = UIFont(name: K.Fonts.quicksand_semibold, size: buttonTextSize)
        rmButton.backgroundColor = UIColor(named: K.Colors.border)
        rmButton.layer.cornerRadius = 10
        rmButton.tag = 10
        let prepButton = UIButton()
        prepButton.translatesAutoresizingMaskIntoConstraints = false
        prepButton.setTitle("Preparation", for: .normal)
        prepButton.setTitleColor(.black, for: .normal)
        prepButton.backgroundColor = UIColor(named: K.Colors.border)
        prepButton.titleLabel?.font = UIFont(name: K.Fonts.quicksand_semibold, size: buttonTextSize)
        prepButton.layer.cornerRadius = 10
        prepButton.tag = 11
        
        rmButton.isHidden = true
        prepButton.isHidden = true
        actionView.addSubview(rmButton)
        actionView.addSubview(prepButton)

        NSLayoutConstraint.activate([
            rmButton.leadingAnchor.constraint(equalTo: actionView.leadingAnchor, constant: 20),
            rmButton.bottomAnchor.constraint(equalTo: actionView.bottomAnchor, constant: -20),
            rmButton.heightAnchor.constraint(equalToConstant: buttonHeight),
            rmButton.trailingAnchor.constraint(equalTo: prepButton.leadingAnchor, constant: -20),
            rmButton.widthAnchor.constraint(equalTo: prepButton.widthAnchor)
        ])

        NSLayoutConstraint.activate([
            prepButton.trailingAnchor.constraint(equalTo: actionView.trailingAnchor, constant: -20),
            prepButton.bottomAnchor.constraint(equalTo: actionView.bottomAnchor, constant: -20),
            prepButton.heightAnchor.constraint(equalToConstant: buttonHeight)
        ])
        
        self.view.layoutIfNeeded()
    }
    
    @objc func navigateToImport(_ sender: UITapGestureRecognizer) {
        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
        guard let senderView = sender.view,
              let importScene = storyboard.instantiateViewController(withIdentifier: ImportActionViewController.identifier) as? ImportActionViewController else { fatalError() }
        
        if senderView.tag == 10 {
            importScene.ingredientType = .RawMaterial
        } else {
            importScene.ingredientType = .Preparation
        }
        
        self.navigationController?.pushViewController(importScene, animated: true)
    }
    
    // Export
//    @objc func navigateToExport(_ sender: UITapGestureRecognizer) {
//        let storyboard = UIStoryboard(name: "Staff", bundle: nil)
//        guard let senderView = sender.view,
//              let exportScene = storyboard.instantiateViewController(withIdentifier: ExportActionViewController.identifier) as? ExportActionViewController else { return }
//        if senderView.tag == 10 {
//            exportScene.ingredientType = .RawMaterial
//        } else {
//            exportScene.ingredientType = .Preparation
//        }
//
//        self.navigationController?.pushViewController(exportScene, animated: true)
//    }
    
    @objc func contractActionView(_ sender: UITapGestureRecognizer) {
        guard let actionView = sender.view else { return }
        let hidden = actionView.heightConstraint?.constant == actionViewHeight
        
//        let chevron = actionView.subviews.filter({ $0 is UIImageView })[0]
        var rmButton: UIButton?
        var prepButton: UIButton?
        var chevronImage: UIImageView?
        
        actionView.subviews.forEach { subView in
            if let subView = subView as? UIButton, subView.tag == 10 {
                rmButton = subView
            } else if let subView = subView as? UIButton, subView.tag == 11 {
                prepButton = subView
            } else {
                if let subView = subView as? UIImageView {
                    chevronImage = subView
                }
            }
        }
        
        guard let rmButton = rmButton,
                let prepButton = prepButton,
                let chevronImage = chevronImage else { return }
        
        if hidden {
            chevronImage.rotate180(withDuration: 0.2)
            UIView.animate(withDuration: 0.2) {
                actionView.heightConstraint?.constant = self.actionViewHeightExpand
                self.view.layoutIfNeeded()
            } completion: { _ in
                rmButton.isHidden = false
                prepButton.isHidden = false
//                actionView.subviews.forEach { subView in
//                    if subView is UIButton {
//                        subView.isHidden = false
//                    }
//
//                    if subView is UIImageView {
//                        subView.rotate180(withDuration: 0.1)
//                    }
//                }
            }
            
        } else {
            chevronImage.rotate180(withDuration: 0.2    )
            UIView.animate(withDuration: 0.2) {
                actionView.heightConstraint?.constant = self.actionViewHeight
                rmButton.isHidden = true
                prepButton.isHidden = true
                self.view.layoutIfNeeded()
            } completion: { _ in
                
            }
        }

        
        
    }
    
    @objc func navigateToExportRM(_ sender: Any) {
        
    }
    
   
    
    @IBAction func dismiss(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
    @IBAction func tappedSeeDetails(_ sender: Any) {
        navigationDelegate.navigateToDetails()
    }

    @objc func touchesBackgroundView(_ sender: Any) {
//        self.dismiss(animated: true)
    }

}
