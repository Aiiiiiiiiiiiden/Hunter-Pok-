//
//  TriangleView.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 21/9/2565 BE.
//

import Foundation
import UIKit

@IBDesignable
class TriangleView: UIView {
    
    @IBInspectable var elementColor: UIColor = UIColor.black 
    
    lazy var triangle = CAShapeLayer()
    
    override func draw(_ rect: CGRect) {
        let widthHeight = self.layer.frame.size.height

        triangle.fillColor = elementColor.cgColor
        triangle.path = roundedTriangle(widthHeight: widthHeight)
        triangle.position = CGPoint(x: 0, y: 0)
        self.layer.addSublayer(triangle)
    }

    func roundedTriangle(widthHeight: CGFloat) -> CGPath {
        let point1 = CGPoint(x: widthHeight/2, y:0)
        let point2 = CGPoint(x: widthHeight , y: widthHeight)
        let point3 =  CGPoint(x: 0, y: widthHeight)

        let path = CGMutablePath()

        path.move(to: CGPoint(x: 0, y: widthHeight))
        path.addArc(tangent1End: point1, tangent2End: point2, radius: 5)
        path.addArc(tangent1End: point2, tangent2End: point3, radius: 5)
        path.addArc(tangent1End: point3, tangent2End: point1, radius: 5)
        path.closeSubpath()
        return path
    }
   }
