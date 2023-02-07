//
//  Menu.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 19/11/2565 BE.
//

import Foundation
import RealmSwift

class Menu: Object, ObjectKeyIdentifiable {
    
    @Persisted (primaryKey: true) var _id: String = UUID().uuidString
    
    // PartitionValue
    @Persisted var partition: String = "General"
    
    @Persisted var name: String
    @Persisted var image: Data?
    @Persisted var date = Date()
    @Persisted var mod_date = Date()
    @Persisted var ingredientAmountDictData: Data?
    
    var ingredientAmountDict: [String: Double] {
        
        get {
            guard let dictData = ingredientAmountDictData else {
                return [String: Double]()
            }
            
            do {
                let dict = try JSONSerialization.jsonObject(with: dictData) as? [String: Double]
                return dict!
            } catch {
                print(error.localizedDescription)
                print("Error JSONSerialisng IngredientAmountDict in Menu object. (Getter)")
                return [String: Double]()
            }
        }
        
        set {
            do {
                let data = try JSONSerialization.data(withJSONObject: newValue)
                ingredientAmountDictData = data
            } catch {
                print(error.localizedDescription)
                print("Error JSONSerialising IngredientAmountDict in Menu object. (Setter)")
                ingredientAmountDictData = nil
            }
        }
        
    }
    
    convenience init(name: String) {
        self.init()
        self.name = name
    }
}
