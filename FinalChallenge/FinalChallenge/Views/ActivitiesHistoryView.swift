import SwiftUI
import DesignSystem_Final


struct ActivitiesHistoryView: View {
    
    let defaultBackgroundColor = Color(Cores.secondaryBackground.color)
    @ObservedObject var router: Router
    @State private var selectedSegment: Int = 0
    let segments = ["Em andamento","Finalizados"]
    @State private var searchText: String = ""
    @State private var navigate: Bool = false
   
    var body: some View {
        ZStack{
            defaultBackgroundColor
                .ignoresSafeArea()
            VStack {
                HStack {
                    TextField("      Busca", text: $searchText)
                        .padding(10)
                        .background(Color(.systemGray5))
                        .foregroundColor(.gray)
                        .cornerRadius(10)
                        .frame(height: 36)
                        .overlay(
                            HStack {
                                Image(systemName: "magnifyingglass")
                                    .foregroundColor(.gray)
                                    .padding(.leading, 10)
                                Spacer()
//                                Image(systemName: "mic.fill")
//                                    .foregroundColor(.gray)
//                                    .padding(.trailing, 10)
//                                
                            }
                        )
                        .padding(.horizontal)
                }
                Picker("Selecione", selection: $selectedSegment) {
                    ForEach(0..<segments.count) { index in
                        Text(segments[index]).tag(index)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                Spacer()
                
                if selectedSegment == 0 {
                    
                    Text("Clique em + para realizar uma solicitação de entrega")
                        .font(Font.custom("SF Pro", size: 18))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.gray)
                        .frame(width: 200, alignment: .center)
                    
                    
                } else {
                    Text("Clique em + para realizar uma solicitação de entrega")
                        .font(Font.custom("SF Pro", size: 18))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.gray)
                        .frame(width: 200, alignment: .center)
                }
                
                Spacer()
            }
            
            
            .navigationTitle("Pedidos")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button(action: {
                //ação para sconfigurações
                
            }) {
                Image(systemName: "gear")
            }, trailing: Button(action: {
                //router.add(destination: AnyView(NewSolicitationView(router: router)))
                navigate = true
            }) {
                Image(systemName: "plus")
            })
        }
        .navigationDestination(isPresented: $navigate) {
            //$router.currentView
        }
        .navigationBarBackButtonHidden(true)
    }
    
}
