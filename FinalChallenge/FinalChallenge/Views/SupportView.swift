import SwiftUI

struct SupportView: View {
    
    @State private var inputText: String = ""
    
    @EnvironmentObject var router: Router
//    @State private var navigate = false
    @State private var characterLimit: Int = 1000

    var characterCount: Int {
        inputText.count
    }
    
    var body: some View {
        VStack(alignment: .leading){
            Form{
                Section{
                    
                    ZStack(alignment: .topLeading) {
                        TextEditor(text: $inputText)
                                    .onChange(of: inputText) { newValue in
                                        if newValue.count > characterLimit {
                                            inputText = String(newValue.prefix(characterLimit))
                                        }
                                    }
                                    .frame(minHeight: 200, alignment: .top)
                                    .foregroundColor(.primary)
                                    .multilineTextAlignment(.leading)
                                    .disableAutocorrection(true)
                        
                        if inputText.isEmpty {
                            Text("Conte-nos o que aconteceu")
                                .foregroundColor(.gray)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 8)
                        }
                    }

                }
       //         .listRowInsets(EdgeInsets(top: 4, leading: 8, bottom: 0, trailing: 0))

                
                Section {
                    HStack {
                        Spacer()
                        Text("\(characterCount) / \(characterLimit) caracteres")
                            .font(.subheadline)
                            .foregroundColor(characterCount <= characterLimit ? .gray : .red)
                    }
                    .listRowBackground(Color.clear)
           //         .listRowInsets(EdgeInsets(top: -36, leading: 0, bottom: 0, trailing: 0))

                }
                
            }
            .navigationBarItems(trailing: Button(action: {
                inputText = " "
            }) {
                Text("Enviar")
            })
            
        }
        .navigationTitle("Suporte")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .navigationDestination(for: RouterData.self) { data in
            data.view
        }
        .navigationBarItems(
            leading: Button(action: {
                router.goBack()
            }) {
                HStack {
                    Image(systemName: "chevron.backward")
                    Text("Ajustes")
                }
            }
        )
//        .navigationDestination(isPresented: $navigate) {
//            router.currentDestination
//        }
//        .navigationBarItems(leading: Button(action: {
//            router.goBack()
//            navigate = true
//
//        }) {
//            Image(systemName: "chevron.backward")
//            Text("Ajustes")
//        })
    }
    
  
}

#Preview {
    SupportView()
    
}
