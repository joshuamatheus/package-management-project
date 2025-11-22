import PassKit

class PaymentHandler: NSObject, PKPaymentAuthorizationControllerDelegate {
    var paymentController: PKPaymentAuthorizationController?
    var completionHandler: ((Bool) -> Void)?

    func startPayment(completion: @escaping (Bool) -> Void) {
        let paymentRequest = PKPaymentRequest()
        paymentRequest.merchantIdentifier = "merchant.br.com.TheFinalChallenge.Joshua"
        paymentRequest.supportedNetworks = [.visa, .masterCard, .amex]
        paymentRequest.merchantCapabilities = .threeDSecure
        paymentRequest.countryCode = "BR"
        paymentRequest.currencyCode = "BRL"
        paymentRequest.paymentSummaryItems = [
            PKPaymentSummaryItem(label: "Token de entrega", amount: NSDecimalNumber(value: 10.00))
        ]
        
        self.completionHandler = completion
        paymentController = PKPaymentAuthorizationController(paymentRequest: paymentRequest)
        paymentController?.delegate = self
        paymentController?.present(completion: { (presented: Bool) in
            if !presented {
                completion(false)
            }
        })
    }
    
    func paymentAuthorizationController(_ controller: PKPaymentAuthorizationController, didAuthorizePayment payment: PKPayment, handler completion: @escaping (PKPaymentAuthorizationResult) -> Void) {
        let status = PKPaymentAuthorizationStatus.success
        completion(PKPaymentAuthorizationResult(status: status, errors: nil))
        self.completionHandler?(status == .success)
    }
    
    func paymentAuthorizationControllerDidFinish(_ controller: PKPaymentAuthorizationController) {
        controller.dismiss {
            self.completionHandler?(true)
        }
    }
}
