enum OrderStatus: String, Codable {
    case pending = "Aguardando confirmação"
    case processing = "A caminho do ponto de coleta"
    case fordelivery = "Pronto pra entrega"
    case delivered = "Pedido entregue"
    case canceled = "Pedido cancelado"
}
