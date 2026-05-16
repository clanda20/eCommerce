//
//  ProductsVC.swift
//  eCommerce
//
//  Created by christian landa on 8/6/19.
//  Copyright © 2019 christian landa. All rights reserved.
//

import UIKit
import FirebaseFirestore

class ProductsVC: UIViewController, ProductCellDelegate{

    
    //OUtlets
    
    @IBOutlet weak var tableView: UITableView!
    
    //variables
    
    var products = [Product]()
    var category: Category!
    var db: Firestore!
    var listener: ListenerRegistration?
    var showFavorites = false 
    private lazy var emptyStateLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont(name: "Futura-Medium", size: 18)
        label.textColor = AppColors.Blue
        return label
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        db = Firestore.firestore()
        title = showFavorites ? "Favorites" : category.name
        tableView.delegate = self
        tableView.dataSource = self
        tableView.tableFooterView = UIView()
        tableView.backgroundView = emptyStateLabel
        updateEmptyState()
        
        tableView.register(UINib(nibName: Identifiers.ProductCell, bundle: nil), forCellReuseIdentifier: Identifiers.ProductCell)
        setProductsListener()

        
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        listener?.remove()
    }
    

    
    func setProductsListener(){
        
        var ref: Query!
        if showFavorites {
            ref = db.collection("users").document(UserService.user.id).collection("favorites")
        }else {
            ref = db.products(category: category.id)
        }

        listener = ref.addSnapshotListener({ (snap, error) in
            if let error = error {
                debugPrint(error.localizedDescription)
                self.updateEmptyState()
                return
            }

            self.products = snap?.documents.map { Product(data: $0.data()) } ?? []
            self.tableView.reloadData()
            self.updateEmptyState()
        })
    }

    private func updateEmptyState() {
        if showFavorites {
            emptyStateLabel.text = "No favorites yet."
        } else {
            let categoryName = category?.name ?? "this category"
            emptyStateLabel.text = "No products in \(categoryName) yet."
        }

        emptyStateLabel.isHidden = !products.isEmpty
    }
    func productFavorited(product: Product) {
        
        if UserService.isGuest{
            self.simpleAlert(title: "Hi there", msg: "This is a user only feature, please create a registerd user to take advantage of all our features.")
            return
        }
        
         UserService.favoriteSelected(product: product)
        guard let index = products.firstIndex(of: product) else { return }
        tableView.reloadRows(at: [IndexPath(row: index, section: 0)], with: .automatic)
    }
    
    func productAddToCart(product: Product) {
        
        if UserService.isGuest{
            self.simpleAlert(title: "Hi there", msg: "This is a user only feature, please create a registerd user to take advantage of all our features.")
            return
        }
        
        StripeCart.addItemToCart(item: product)
    }
    
}

extension ProductsVC: UITableViewDelegate, UITableViewDataSource{
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return products.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if let cell = tableView.dequeueReusableCell(withIdentifier: Identifiers.ProductCell, for: indexPath) as? ProductCell{
            
            cell.configureCell(product: products[indexPath.row], delegate: self)
            return cell
        }
        
        return UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let vc = ProductDetailVC()
        let selectedProduct = products[indexPath.row]
        vc.product = selectedProduct
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        present(vc, animated: true, completion:  nil)
    }
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 200
    }
}
