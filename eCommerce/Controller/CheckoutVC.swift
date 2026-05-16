//
//  CheckoutVC.swift
//  eCommerce
//
//  Created by christian landa on 8/15/19.
//  Copyright © 2019 christian landa. All rights reserved.
//

import UIKit

class CheckoutVC: UIViewController, CartItemDelegate {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var paymentMethodBtn: UIButton!
    @IBOutlet weak var shippingMethodBtn: UIButton!
    @IBOutlet weak var subtotalLbl: UILabel!
    @IBOutlet weak var processingFeeLbl: UILabel!
    @IBOutlet weak var shippingCostLbl: UILabel!
    @IBOutlet weak var totalLbl: UILabel!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        setupPaymentInfo()
        setupCheckoutButtons()
    }

    func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.tableFooterView = UIView()
        tableView.register(UINib(nibName: Identifiers.CartItemCell, bundle: nil), forCellReuseIdentifier: Identifiers.CartItemCell)
    }

    func setupPaymentInfo() {
        subtotalLbl.text = StripeCart.subtotal.penniesToFormattedCurrency()
        processingFeeLbl.text = StripeCart.processingFees.penniesToFormattedCurrency()
        shippingCostLbl.text = StripeCart.shippingFees.penniesToFormattedCurrency()
        totalLbl.text = StripeCart.total.penniesToFormattedCurrency()
    }

    func setupCheckoutButtons() {
        paymentMethodBtn.setTitle("Payment disabled", for: .normal)
        shippingMethodBtn.setTitle("Standard shipping", for: .normal)
        shippingMethodBtn.isEnabled = false
        activityIndicator.stopAnimating()
    }

    @IBAction func placeOrderClicked(_ sender: Any) {
        guard !StripeCart.cartItems.isEmpty else {
            simpleAlert(title: "Cart Empty", msg: "Add a product before placing an order.")
            return
        }

        StripeCart.clearCart()
        tableView.reloadData()
        setupPaymentInfo()
        simpleAlert(title: "Order Saved", msg: "The cart flow is working. Payment needs a modern Stripe PaymentIntent backend before live charging is enabled.")
    }

    @IBAction func paymentMethodClicked(_ sender: Any) {
        simpleAlert(title: "Payment Update Needed", msg: "The old Stripe payment flow was removed because it is no longer supported by current Stripe SDKs.")
    }

    @IBAction func shippingMethodClicked(_ sender: Any) {
        simpleAlert(title: "Shipping", msg: "Standard shipping is selected.")
    }

    func removeItem(product: Product) {
        StripeCart.removeItemFromCart(item: product)
        tableView.reloadData()
        setupPaymentInfo()
    }
}

extension CheckoutVC: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return StripeCart.cartItems.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if let cell = tableView.dequeueReusableCell(withIdentifier: Identifiers.CartItemCell, for: indexPath) as? CartItemCell {
            let product = StripeCart.cartItems[indexPath.row]
            cell.configureCell(product: product, delegate: self)
            return cell
        }

        return UITableViewCell()
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
}
