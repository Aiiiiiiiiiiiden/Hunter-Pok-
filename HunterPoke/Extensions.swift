//
//  My go-to using extensions for UIView, which includes - 
//    (1) Corner radius set up in storyboard,
//    (2) Round corner at specific edge,
//    (3) Rotating a view with animation,
//    (4) UIColor set up from constants (K.swift) and more.
//  
//
//  Created by Aiden on 2/4/22.
//
import Foundation
import UIKit
import os

//extension UIColor {
//    static let primary = UIColor(named: K.Colors.primary)!
//    static let primaryDark = UIColor(named: K.Colors.primaryDark)!
//    static let secondary = UIColor(named: K.Colors.secondary)!
//    static let secondaryyDark = UIColor(named: K.Colors.secondaryDark)!
//    
//    static let good = UIColor.systemGreen
//    static let medium = UIColor.systemOrange
//    static let low = UIColor.systemPink
//}

// MARK: - UIView
extension UIView {

    var heightConstraint: NSLayoutConstraint? {
        get {
            return constraints.first(where: {
                $0.firstAttribute == .height && $0.relation == .equal
            })
        }
        set { setNeedsLayout() }
    }

    var widthConstraint: NSLayoutConstraint? {
        get {
            return constraints.first(where: {
                $0.firstAttribute == .width && $0.relation == .equal
            })
        }
        set { setNeedsLayout() }
    }

}



// MARK: - Double
extension Double {
    var threeDigits: Double {
        return (self * 1000).rounded(.toNearestOrEven) / 1000
    }
    
    var twoDigits: Double {
        return (self * 100).rounded(.toNearestOrEven) / 100
    }
    
    var oneDigit: Double {
        return (self * 10).rounded(.toNearestOrEven) / 10
    }
}

// MARK: - Date
extension Date {
    
    static var yesterday: Date { return Date().dayBefore }
    static var tomorrow:  Date { return Date().dayAfter }
    
    var dayBefore: Date {
        return Calendar.current.date(byAdding: .day, value: -1, to: noon)!
    }
    var dayAfter: Date {
        return Calendar.current.date(byAdding: .day, value: 1, to: noon)!
    }
    var noon: Date {
        return Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: self)!
    }
    var month: Int {
        return Calendar.current.component(.month,  from: self)
    }
    var isLastDayOfMonth: Bool {
        return dayAfter.month != month
    }
        
    
    // Useful
    
}



// MARK: - UIStackView
extension UIStackView {
    
    func removeFully(view: UIView) {
        removeArrangedSubview(view)
        view.removeFromSuperview()
    }
    
    func removeFullyArrangedSubviews() {
        arrangedSubviews.forEach { (view) in
            removeFully(view: view)
        }
    }
}

// MARK: - CALayer
extension CALayer {
    func applySketchShadow(
        color: UIColor = .black,
        alpha: Float = 0.5,
        x: CGFloat = 0,
        y: CGFloat = 2,
        blur: CGFloat = 4,
        spread: CGFloat = 0) {
            
            masksToBounds = false
            shadowColor = color.cgColor
            shadowOpacity = alpha
            shadowOffset = CGSize(width: x, height: y)
            shadowRadius = blur / 2.0
            if spread == 0 {
              shadowPath = nil
            } else {
              let dx = -spread
              let rect = bounds.insetBy(dx: dx, dy: dx)
              shadowPath = UIBezierPath(rect: rect).cgPath
            }
    }
    
    func applyDefaultShadow() {
        self.applySketchShadow(color: .black, alpha: 0.1, x: 0, y: 2, blur: 20, spread: 0)
    }
    
    
}

// MARK: - UIViewController

extension UIViewController{
    
    open override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        view.endEditing(true)
    }

    // Global Alert
    // Define Your number of buttons, styles and completion
    public func openAlert(title: String,
                          message: String?,
                          alertStyle:UIAlertController.Style,
                          actionTitles:[String],
                          actionStyles:[UIAlertAction.Style],
                          actions: [((UIAlertAction) -> Void)]){

        let alertController = UIAlertController(title: title, message: message, preferredStyle: alertStyle)
        for(index, indexTitle) in actionTitles.enumerated(){
            let action = UIAlertAction(title: indexTitle, style: actionStyles[index], handler: actions[index])
            alertController.addAction(action)
        }
        self.present(alertController, animated: true)
    }
}

// MARK: - UIImage
extension UIImage {
    
    var sfSymbolName: String? {
        guard let strSeq = "\(String(describing: self))".split(separator: ")").first else { return nil }
        let str = String(strSeq)
        guard let name = str.split(separator: ":").last else { return nil }
        return String(name)
    }
    
    static func imageWithColor(color: UIColor, size: CGSize) -> UIImage? {
        let rect = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        color.setFill()
        UIRectFill(rect)
        guard let image: UIImage = UIGraphicsGetImageFromCurrentImageContext() else {
            return nil
        }
        UIGraphicsEndImageContext()
        return image
    }
}

// MARK: - UIView-Designables
@IBDesignable extension UIView {
    
    func makeCircleShape() {
        let side = self.frame.width
        self.layer.cornerRadius = side/2
        self.updateConstraintsIfNeeded()
    }
    
    func roundCorners(corners: UIRectCorner, radius: CGFloat) {
        let path = UIBezierPath(roundedRect: bounds, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        let mask = CAShapeLayer()
        mask.path = path.cgPath
        self.layer.mask = mask
    }
    
    func roundTopCorners(radius: CGFloat = 10) {
        
       self.clipsToBounds = true
       self.layer.cornerRadius = radius
       if #available(iOS 11.0, *) {
           self.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
       } else {
           self.roundCorners(corners: [.topLeft, .topRight], radius: radius)
       }
   }
    
    func roundBottomCorners(radius: CGFloat = 10) {
        
       self.clipsToBounds = true
       self.layer.cornerRadius = radius
       if #available(iOS 11.0, *) {
           self.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
       } else {
           self.roundCorners(corners: [.bottomLeft, .bottomRight], radius: radius)
       }
   }
    
    func rotate180(withDuration duration: TimeInterval) {
        let radians: Double = atan2( Double(self.transform.b), Double(self.transform.a))
        let degrees:CGFloat = radians * (CGFloat(180) / CGFloat(Double.pi) )
        
        UIView.animate(withDuration: duration) {
            if degrees == 0.0 {
                self.transform = CGAffineTransform(rotationAngle: CGFloat(Double.pi))
            } else {
                self.transform = CGAffineTransform(rotationAngle: CGFloat(0.0))
            }
        }
    }
    
    @IBInspectable public var cornerRadius: CGFloat {
        get {
            return layer.cornerRadius
        }
        
        set(value) {
            layer.cornerRadius = value
        }
    }
    
    @IBInspectable public var borderWidth: CGFloat {
        get {
            return layer.borderWidth
        }
        
        set(value) {
            layer.borderWidth = value
        }
    }
    
    @IBInspectable public var borderColor: UIColor? {
        get {
            guard let bcolor = layer.borderColor else {
                return nil
            }
            return UIColor(cgColor: bcolor)
        }
        set(value) {
            layer.borderColor = value?.cgColor
        }
    }
    
    @IBInspectable var shadowOffset: CGSize{
            get{
                return self.layer.shadowOffset
            }
            set{
                self.layer.shadowOffset = newValue
            }
    }

    @IBInspectable var shadowColor: UIColor{
        get{
            return UIColor(cgColor: self.layer.shadowColor!)
        }
        set{
            self.layer.shadowColor = newValue.cgColor
        }
    }

    @IBInspectable var shadowRadius: CGFloat {
        get{
            return self.layer.shadowRadius
        }
        set{
            self.layer.shadowRadius = newValue
        }
    }
    
    
    @IBInspectable var shadowOpacity: Float {
        get{
            return self.layer.shadowOpacity
        }
        set{
            self.layer.shadowOpacity = newValue
        }
    }
}

// MARK: - UISwitch
@IBDesignable extension UISwitch {
    static let standardHeight: CGFloat = 31
    static let standardWidth: CGFloat = 51
    
    @IBInspectable var width: CGFloat {
        set {
            set(width: newValue, height: height)
        }
        
        get {
            frame.width
        }
    }
    
    @IBInspectable var height: CGFloat {
        set {
            set(width: width, height: newValue)
        }
        
        get {
            frame.height
        }
    }
    
    func set(width: CGFloat, height: CGFloat) {
        let heightRatio = height / UISwitch.standardHeight
        let widthRatio = width / UISwitch.standardWidth
        transform = CGAffineTransform(scaleX: widthRatio, y: heightRatio)
    }
}

// MARK: - UINavigationController
extension UINavigationController {
    
    func backToViewController(viewController: Swift.AnyClass) {

        for element in viewControllers as Array {
            if element.isKind(of: viewController) {
                self.popToViewController(element, animated: true)
                break
            }
        }
    }
}
