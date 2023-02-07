//
//  RealmManager.swift
//  HunterPoke
//
//  Created by Hein Khant Zaw on 5/10/2565 BE.
//

import Foundation
import RealmSwift

class RealmManager {
    
    static let shared = RealmManager()
    var app = App(id: "application-0-lairk")
    var user: User!
    
    var realm: Realm!
    var partition: String!
    
    var generalRealm: Realm!
    var emquartierRealm: Realm!
    var commonsRealm: Realm!
    var siamRealm: Realm!
    var managerRealm: Realm!
    
    var generalRealmConfig: Realm.Configuration!
    var emquartierRealmConfig: Realm.Configuration!
    var commonsRealmConfig: Realm.Configuration!
    var siamRealmConfig: Realm.Configuration!
    var managerRealmConfig: Realm.Configuration!
    
    // For Staff only
    var defaultRealmConfig: Realm.Configuration!
    var currentIngredient: Ingredient!
    var currentGroup: Group!
    
    var currentGroupType: GroupType {
        get { return currentGroup.groupType }
    }
    
    init() {
        setConfigs()
    }
    
    func setConfigs() {
        if app.currentUser != nil {
            self.user = app.currentUser!
            
            generalRealmConfig = user.configuration(partitionValue: PartitionRole.general.rawValue)
            emquartierRealmConfig = user.configuration(partitionValue: PartitionRole.emquartier.rawValue)
            commonsRealmConfig = user.configuration(partitionValue: PartitionRole.commons.rawValue)
            siamRealmConfig = user.configuration(partitionValue: PartitionRole.siam.rawValue)
            managerRealmConfig = user.configuration(partitionValue: PartitionRole.manager.rawValue)
        }
    }
    
    
    func initializeAllRealms() async throws {
        do {
            self.generalRealm = try await GeneralRealm()
            self.emquartierRealm = try await EmquartierRealm()
            self.commonsRealm = try await CommonsRealm()
            self.siamRealm = try await SiamRealm()
            self.managerRealm = try await ManagerRealm()
            print("Initialised all realms.")
        } catch {
            print("Erorr Initialising realms.")
            print(error.localizedDescription)
        }
    }
    
    func login(email: String, password: String) async throws -> User {
        
        let credentials = Credentials.emailPassword(email: email, password: password)
        let newUser = try await app.login(credentials: credentials)
        self.user = newUser
        setConfigs()
//        initializeAllRealms()
        
        print("Successfully logged as user: \(newUser)")
        return newUser
    }
    
    func setDefaultConfig(partition: PartitionRole) {
        print("Setting Default Config: \(partition.rawValue)")
        self.partition = partition.rawValue
        switch partition {
        case .unknown:
            defaultRealmConfig = commonsRealmConfig
        case .general:
            defaultRealmConfig = generalRealmConfig
        case .manager:
            defaultRealmConfig = managerRealmConfig
        case .emquartier:
            defaultRealmConfig = emquartierRealmConfig
        case .commons:
            defaultRealmConfig = commonsRealmConfig
        case .siam:
            defaultRealmConfig = siamRealmConfig
        }
    }
    
    func loginAnonymous() async throws -> User {
        self.user = try await app.login(credentials: Credentials.anonymous)
        
        print("Succesfully logged in as anonymouse.")
        return user
    }
    
    
    func getSyncedRealm(forPartition partition: String, setAsDefault: Bool) async throws -> Realm? {
        do {
            guard let user = user else { fatalError() }
            let syncedConfig = user.configuration(partitionValue: partition, cancelAsyncOpenOnNonFatalErrors: true)

            let syncedRealm = try await Realm(configuration: syncedConfig, downloadBeforeOpen: .always)
            
            if setAsDefault {
                self.realm = syncedRealm
                print("SyncedRealm initialised with partition value: \(partition)")
            }
            return syncedRealm
        } catch {
            print("Error getting synced relam.")
            print(error.localizedDescription)
            return nil
        }
    }
    
    func setDefaultRealm(withPartition partition: String) {
        print("Partition value set to: \(partition)")
        self.partition = partition
        if let partitionRole = PartitionRole(rawValue: partition) {
            switch partitionRole {
            case .unknown:
                // Throw Error
                realm = generalRealm
            case .general:
                realm = generalRealm
            case .manager:
                realm = managerRealm
            case .emquartier:
                realm = emquartierRealm
            case .commons:
                realm = commonsRealm
            case .siam:
                realm = siamRealm
            }
        } else {
            // Throw Error
            print("Partition value does not exist.")
        }
    }
    
    
    func GeneralRealm() async throws -> Realm? {
        do {
            guard let user = app.currentUser else { fatalError() }
            let config = user.configuration(partitionValue: PartitionRole.general.rawValue)
            return try await Realm(configuration: config, downloadBeforeOpen: .always)
        } catch {
            print("Error opening SyncRealm for partition: General")
            print(error.localizedDescription)
            return nil
        }
    }
    
    func CommonsRealm() async throws -> Realm? {
        do {
            guard let user = app.currentUser else { fatalError() }
            let config = user.configuration(partitionValue: PartitionRole.commons.rawValue)
            return try await Realm(configuration: config, downloadBeforeOpen: .always)
        } catch {
            print("Error opening SyncRealm for partition: Commons")
            print(error.localizedDescription)
            return nil
        }
    }
    
    func EmquartierRealm() async throws -> Realm? {
        do {
            guard let user = app.currentUser else { fatalError() }
            let config = user.configuration(partitionValue: PartitionRole.emquartier.rawValue)
            return try await Realm(configuration: config, downloadBeforeOpen: .once)
        } catch {
            print("Error opening SyncRealm for partition: Emquartier")
            print(error.localizedDescription)
            return nil
        }
    }
    
    func SiamRealm() async throws -> Realm? {
        do {
            guard let user = app.currentUser else { fatalError() }
            let config = user.configuration(partitionValue: PartitionRole.siam.rawValue)
            return try await Realm(configuration: config, downloadBeforeOpen: .always)
        } catch {
            print("Error opening SyncRealm for partition: Siam")
            print(error.localizedDescription)
            return nil
        }
    }
    
    func ManagerRealm() async throws -> Realm? {
        do {
            guard let user = app.currentUser else { fatalError() }
            let config = user.configuration(partitionValue: PartitionRole.manager.rawValue)
            return try await Realm(configuration: config, downloadBeforeOpen: .always)
        } catch {
            print("Error opening SyncRealm for partition: Manager")
            print(error.localizedDescription)
            return nil
        }
    }
}

