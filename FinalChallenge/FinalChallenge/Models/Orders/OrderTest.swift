//import Foundation
//import SwiftUI
//
//struct PedidosView: View {
//    @State private var checkSolicitacaoEntrega: Bool = false
//
//    var body: some View {
//        NavigationView {
//            VStack {
//                // Picker já foi criado
//                ScrollView {
//                    VStack(alignment: .leading, spacing: 20) {
//                        // Prontos para retirada
//                        Section(header: Text("Prontos para retirada")
//                            .font(.headline)
//                            .foregroundColor(.black)
//                            .padding(.horizontal)) {
//                            Button(action: {
//                                checkSolicitacaoEntrega = true
//                            }) {
//                                PedidoRowView(iconName: "cube.box",
//                                              title: "MacBook Pro",
//                                              status: "Aguardando retirada pelo usuário",
//                                              date: "02/10/2024",
//                                              time: "16:01")
//                            }
//                            .buttonStyle(PlainButtonStyle())
//                        }
//
//                        // Aguardando confirmação
//                        Section(header: Text("Aguardando confirmação")
//                            .font(.headline)
//                            .foregroundColor(.black)
//                            .padding(.horizontal)) {
//                            
//                            PedidoRowView(iconName: "clock",
//                                          title: "AirPod Max",
//                                          status: "Aguardando confirmação",
//                                          date: "02/10/2024",
//                                          time: "16:01")
//                        }
//
//                        // Em progresso
//                        Section(header: Text("Em progresso")
//                            .font(.headline)
//                            .foregroundColor(.black)
//                            .padding(.horizontal)) {
//                            PedidoRowView(iconName: "truck.box",
//                                          title: "Nike Air Jordan",
//                                          status: "A caminho do ponto de coleta",
//                                          date: "02/10/2024",
//                                          time: "16:01")
//                            PedidoRowView(iconName: "truck.box",
//                                          title: "Nike Air Jordan",
//                                          status: "A caminho do ponto de coleta",
//                                          date: "02/10/2024",
//                                          time: "16:01")
//                        }
//                    }
//                    .padding(.horizontal)
//                }
//            }
//           // .navigationTitle("Pedidos")
//            .sheet(isPresented: $checkSolicitacaoEntrega) {
//                SolicitacaoOrderView()
//            }
//        }
//    }
//}
//
//struct PedidoRowView: View {
//    var iconName: String
//    var title: String
//    var status: String
//    var date: String
//    var time: String
//
//    var body: some View {
//        HStack(alignment: .center, spacing: 10) {
//            // Ícone e data/hora abaixo
//            VStack(alignment: .center, spacing: 8) {
//                Image(systemName: iconName)
//                    .resizable()
//                    .frame(width: 18, height: 18)
//                    .foregroundColor(.blue)
//
//                VStack(spacing: 4) {
//                    Text(date)
//                        .font(.caption2).bold()
//                        .foregroundColor(.black)
//                        .font(.system(size: 10))
//
//                    Text(time)
//                        .font(.caption2)
//                        .foregroundColor(.black)
//                }
//            }
//            .padding(.leading, -10)
//
//            // Informações do pedido
//            VStack(alignment: .leading, spacing: 6) {
//                // Título do pedido
//                Text(title)
//                    .font(.headline)
//                    .foregroundColor(.primary)
//
//                // Status do pedido
//                Text(status)
//                    .font(.subheadline)
//                    .foregroundColor(.gray)
//            }
//            Spacer()
//            // Seta para detalhamento
//            Image(systemName: "chevron.right")
//                .foregroundColor(.gray)
//        }
//        .padding()
//        .background(Color.white)
//        .cornerRadius(10)
//        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 5)
//    }
//}
//
//#Preview {
//    PedidosView()
//}
