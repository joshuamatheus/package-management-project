import SwiftUI
import Foundation


class Router: ObservableObject {
    @Published var path: [RouterData] = []
    
    func add<V: View>(destination: V) {
        let data = RouterData(view: destination)
        path.append(data)
    }
    
    func goBack() {
        guard !path.isEmpty else { return }
        withAnimation {
            path.removeLast()
        }
    }
    
    func goToRoot() {
        withAnimation {
            path.removeAll()
        }
    }
}


//class Router: ObservableObject {
//
//    @Published var path: [AnyView] = []
//    @Published var currentDestination: AnyView?
//    
//    func add(destination: AnyView) {
//        path.append(destination)
//        currentDestination = path.last
//    }
//    
//    func goBack() {
//        print("path", path)
//        withAnimation {
//            path.removeLast()
//        }
//        currentDestination = path.last
//    }
//
//    func goToRoot() {
//        path = []
//        currentDestination = AnyView(ProfileTypeSelectionView())
//    }
//}

class RouterData: Identifiable, Hashable {
    let id = UUID()
    let view: AnyView
    
    init<V: View>(view: V) {
        self.view = AnyView(view)
    }
    
    static func == (lhs: RouterData, rhs: RouterData) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}


//class RouterData: Identifiable, Hashable {
//    let id = UUID() // Identificador único
//    let view: AnyView
//    
//    init<V: View>(view: V) {
//        self.view = AnyView(view)
//    }
//    
//    static func == (lhs: RouterData, rhs: RouterData) -> Bool {
//        lhs.id == rhs.id
//    }
//    
//    func hash(into hasher: inout Hasher) {
//        hasher.combine(id)
//    }
//}

