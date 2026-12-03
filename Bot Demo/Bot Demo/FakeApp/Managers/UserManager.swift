import Foundation

@Observable
final class UserManager {
    private(set) var currentUser: ParkourUser?
    let allDemoUsers: [ParkourUser] = DemoData.allUsers

    func selectUser(_ user: ParkourUser) {
        currentUser = user
    }

    func reset() {
        currentUser = nil
    }
}
