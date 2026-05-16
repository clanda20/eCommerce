//
//  ProductDetailVC.swift
//  eCommerce
//
//  Created by christian landa on 8/7/19.
//  Copyright © 2019 christian landa. All rights reserved.
//

import UIKit
import Kingfisher

class ProductDetailVC: UIViewController {
    @IBOutlet weak var productImg: UIImageView!
    @IBOutlet weak var productTitle: UILabel!
    @IBOutlet weak var productPrice: UILabel!
    @IBOutlet weak var productDescription: UILabel!
    @IBOutlet weak var bgView: UIVisualEffectView!
    
    var product: Product!
    override func viewDidLoad() {
        super.viewDidLoad()
        
        productTitle.text = product.name
        productDescription.text = product.productDescription
        
        if let url = URL(string: product.imageUrl){
            productImg.kf.setImage(with: url)
        }
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        if let price = formatter.string(from: product.price as NSNumber){
            productPrice.text = price
        }
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissProduct(_:)))
        tap.numberOfTapsRequired = 1
        bgView.addGestureRecognizer(tap)
    }

    @objc func dismissProduct(){
        dismiss(animated: true, completion: nil)
    }
    
    
    @IBAction func addCartClicked(_ sender: Any) {
        //Add product to cart
        if UserService.isGuest{
            self.simpleAlert(title: "Hi there", msg: "This is a user only feature, please create a registerd user to take advantage of all our features.")
            return
        }
        StripeCart.addItemToCart(item: product)
        dismiss(animated: true, completion: nil)
        
    }
    @IBAction func dismissProduct(_ sender: Any) {
        dismiss(animated: true, completion: nil)
    }
    
    

}
