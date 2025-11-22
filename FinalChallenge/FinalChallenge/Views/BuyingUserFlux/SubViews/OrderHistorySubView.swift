//
//import SwiftUI
//
//struct OrderHistorySubView: View {
//    // Dados de exemplo para o histórico
//    let historyItems: [HistoryItem] = [
//        HistoryItem(date: "02/10/2024", time: "16:01", message: "Ponto de coleta aceitou a solicitação de entrega da encomenda."),
//        HistoryItem(date: "02/10/2024", time: "16:01", message: "Ponto de coleta confirmou a disponibilidade do locker."),
//        HistoryItem(date: "02/10/2024", time: "16:01", message: "Ponto de coleta confirmou a disponibilidade do locker.")
//    ]
//    
//    var body: some View {
//        VStack(alignment: .leading, spacing: 8) {
//            Text("Histórico")
//                .font(.headline)
//                .padding(.horizontal)
//            
//            List(historyItems) { item in
//                HStack(alignment: .center) {
//                    VStack(alignment: .center) {
//                        Text(item.date)
//                            .font(.subheadline).bold()
//                        Text(item.time)
//                            .font(.subheadline)
//                    }
//                    VStack {
//                        Image(systemName: "truck.box") // Ícone do caminhão
//                            .foregroundColor(.blue)
//                            .font(.system(size: 22))
//                    }
//                    Spacer()
//                    VStack(alignment: .leading) {
//                        Text(item.message)
//                            .font(.body)
//                            .foregroundColor(.black)
//                    }
//                }
//                .padding(.vertical, 8)
//            }
//            .scrollDisabled(true)
//            .listStyle(PlainListStyle())
//            
////            .fixedSize(horizontal: false, vertical: false)
////            .background(Color.white)
//        }
//        .frame(maxHeight: .infinity)
////                            List() {
////                                ForEach(historyItems) { item in
////                                    HStack(alignment: .center) {
////                                        VStack(alignment: .center) {
////                                            Text(item.date )
////                                                .font(.subheadline).bold()
////                                            Text(item.time)
////                                                .font(.subheadline)
////                                        }
////                                        VStack {
////                                            Image(systemName: "truck.box") // Ícone do caminhão
////                                                .foregroundColor(.blue)
////                                                .font(.system(size: 22))
////                                        }
////                                        VStack(alignment: .center, spacing: 8) {
////                                            Text(item.message)
////                                                .font(.body)
////                                                .foregroundColor(.black)
////                                        }
////                                        .padding(.leading, 8)
////                                        .padding(.trailing, 8)
////                                        .padding(.vertical, 8)
////                                    }
////                                }
////                          }
////
//        ////                        }
//        //            }
//        
//    }
//}
//
//struct HistoryItem: Identifiable {
//    let id = UUID()
//    let date: String
//    let time: String
//    let message: String
//}
//
//struct HistoryView_Previews: PreviewProvider {
//    static var previews: some View {
//        OrderHistorySubView()
//    }
//}
