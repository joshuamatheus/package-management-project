import SwiftUI
import Foundation
import DesignSystem_Final



struct ProfileTypeSelectionView: View {
    
    @Environment(\.modelContext) var modelContext
    @EnvironmentObject var router: Router
    @EnvironmentObject var profileType: ProfileType
    
    var body: some View {
        NavigationStack(path: $router.path) {
            ZStack {
                GlobalVariables.defaultsecondarybackgroundColor
                    .ignoresSafeArea()
                
                VStack {
                    HStack(spacing: 8) {
                        
                        ProfileCardView(profileType: .comprador, isSelected: profileType.selectedProfileType == .comprador)
                            .onTapGesture {
                                profileType.selectedProfileType = .comprador
                               
                            }
                        
                        ProfileCardView(profileType: .pontoColeta, isSelected: profileType.selectedProfileType == .pontoColeta)
                            .onTapGesture {
                                profileType.selectedProfileType = .pontoColeta

                            }
                    }
                    .padding(.top, 24)
                    .padding(.horizontal, 16)
                    
                    Text("O tipo de usuário selecionado pode ser alterado depois nos ajustes do aplicativo.")
                        .font(.footnote)
                        .foregroundColor(.gray)
                        .padding(.top, 16)
                        .padding(.horizontal, 24)
                    
                    Spacer()
                }
                .navigationTitle("Escolha de Perfil")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            if let selectedProfile = profileType.selectedProfileType {
                                switch profileType.selectedProfileType! {
                                case .comprador:
                                    router.add(destination: ActivitiesBuyingUserView())
                                case .pontoColeta:
                                    router.add(destination: CollectionPointActivitiesView())
                                }
                            }
                        }) {
                            Text("Selecionar")
                                .font(.headline)
                        }
                        .disabled(profileType.selectedProfileType == nil)
                        .foregroundColor(.accentColor)
                    }
                }
            }
            .transition(.move(edge: .trailing))
            .navigationDestination(for: RouterData.self) { data in
                data.view
            }
        }
        .navigationBarBackButtonHidden(true)
        .environmentObject(router)
    }
    
    
    
}






struct ProfileCardView: View {
    var profileType: ProfileTypeOptions
    var isSelected: Bool
    var cardBackgroundColor = Color(Cores.primaryBackground.color)
    
    var body: some View {
        ZStack{
            cardBackgroundColor
                .cornerRadius(10)
            VStack(alignment: .center) {
                
                Spacer()
                
                Image(systemName: profileType.image)
                    .font(.system(size: 96))
                    .foregroundColor(.black)
                
                Spacer()
                
                Text(profileType.title)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.black)
                    .padding(.bottom, 16)
                    .font(
                        Tipografias.shared.headlineBold
                    .weight(.medium)
                    )
                                
                Circle()
                    .fill(isSelected ? Color.accentColor : Color.gray.opacity(0.2))
                    .frame(width: 34, height: 34)
                    .overlay(
                            Image(systemName: "checkmark")
                                .foregroundColor(.white)
                                .opacity(isSelected ? 1 : 0)
                        )
                    .padding(.bottom, 24)

            }
        }
        .frame(height: GlobalVariables.screenHeight*0.28)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .stroke(isSelected ? Color.accentColor : Color.gray, lineWidth: 1)
        )
    }
}


