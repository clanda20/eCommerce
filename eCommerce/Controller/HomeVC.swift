//
//  ViewController.swift
//  eCommerce
//
//  Created by christian landa on 3/20/19.
//  Copyright © 2019 christian landa. All rights reserved.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore

class HomeVC: UIViewController {

    //outlets
    
    @IBOutlet weak var loginOutBtn: UIBarButtonItem!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
   // variables
    
    var categories = [Category]()
    var selectedCategory: Category!
    var db : Firestore!
    var listener : ListenerRegistration?
    private var isShowingFallbackCategories = false
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        db = Firestore.firestore()
        setupCollectionView()
        setupInitialAnonymousUser()
        setupNavigationBar()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        collectionView.collectionViewLayout.invalidateLayout()
    }

    func setupNavigationBar(){
        guard let font = UIFont(name: "futura", size: 25) else { return }
        navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
    }
    
    func setupCollectionView(){
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.contentInset = UIEdgeInsets(top: 16, left: 0, bottom: 24, right: 0)
        collectionView.register(UINib(nibName: Identifiers.CategoryCell, bundle: nil), forCellWithReuseIdentifier: Identifiers.CategoryCell)
    }
    
    func setupInitialAnonymousUser(){
        if Auth.auth().currentUser == nil {
            Auth.auth().signInAnonymously {(result, error) in
                if let error = error {
                    Auth.auth().handleFireAuthError(error: error, vc: self)
                    debugPrint(error)
                    
                }
            }
        }
    }

    
    override func viewDidAppear(_ animated: Bool) {
        // fetchDocument()
        //fetchCollections()
        setCategoriesListener()
        if let user = Auth.auth().currentUser, !user.isAnonymous {
            // We are logged in
            loginOutBtn.title = "Logout"
            if UserService.userListener == nil {
                UserService.getCurrent()
            }
        } else  {
            loginOutBtn.title = "Login"
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        listener?.remove()
        listener = nil
        categories.removeAll()
        collectionView.reloadData()
    }
    
    func setCategoriesListener(){
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            if self.categories.isEmpty {
                self.showFallbackCategories()
            }
        }

        listener = db.categories.addSnapshotListener({ (snap, error) in
            
            if let error = error {
                debugPrint(error.localizedDescription)
                self.showFallbackCategories()
                return
            }

            guard let snap = snap else {
                self.showFallbackCategories()
                return
            }

            if snap.documents.isEmpty {
                self.showFallbackCategories()
                return
            }

            self.isShowingFallbackCategories = false
            self.categories = snap.documents.map { Category(data: $0.data()) }
            self.collectionView.reloadData()
        })
    }

    private func showFallbackCategories() {
        guard categories.isEmpty || isShowingFallbackCategories else { return }

        isShowingFallbackCategories = true
        categories = [
            Category(name: "Portraits", id: "portraits", imgUrl: "", timeStamp: Timestamp()),
            Category(name: "Landscape View", id: "landscape", imgUrl: "", timeStamp: Timestamp()),
            Category(name: "Water", id: "water", imgUrl: "", timeStamp: Timestamp()),
            Category(name: "Aerial", id: "aerial", imgUrl: "", timeStamp: Timestamp())
        ]
        collectionView.reloadData()
    }
    
    fileprivate func presentLoginController() {
        let storyboard = UIStoryboard(name: Storyboard.LoginStoryboard, bundle: nil)
        let controller = storyboard.instantiateViewController(withIdentifier: StoryboardId.LoginVC)
        present(controller, animated: true, completion: nil)
    }
    
    @IBAction func favoritesClicked(_ sender: Any) {
        if UserService.isGuest{
            self.simpleAlert(title: "Hi there", msg: "This is a user only feature, please create a registerd user to take advantage of all our features.")
            return
        }
        
        performSegue(withIdentifier: Segues.ToFavorites, sender: self)
    }
    
    
    @IBAction func loginOutClicked(_ sender: Any) {
        
        guard let user = Auth.auth().currentUser else { return}
        if user.isAnonymous {
            presentLoginController()
        } else {
            do{
                try Auth.auth().signOut()
                UserService.logoutUser()
                Auth.auth().signInAnonymously { (result, error) in
                    if let error = error {
                        Auth.auth().handleFireAuthError(error: error, vc: self)
                        debugPrint(error)
                    }
                     self.presentLoginController()
                }
            } catch {
                Auth.auth().handleFireAuthError(error: error, vc: self)
                debugPrint(error)
                
            }
        }

    }
}

extension HomeVC : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return categories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Identifiers.CategoryCell, for: indexPath) as? CategoryCell {
            
            cell.configureCell(category: categories[indexPath.item])
            return cell
        }
        return UICollectionViewCell()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let minimumCellWidth: CGFloat = UIDevice.current.userInterfaceIdiom == .pad ? 220 : 160
        let spacing: CGFloat = 12
        let availableWidth = collectionView.bounds.width - collectionView.adjustedContentInset.left - collectionView.adjustedContentInset.right
        let columns = max(2, floor((availableWidth + spacing) / (minimumCellWidth + spacing)))
        let cellWidth = floor((availableWidth - ((columns - 1) * spacing)) / columns)
        let cellHeight = UIDevice.current.userInterfaceIdiom == .pad ? cellWidth * 1.2 : cellWidth * 1.35
        
        return CGSize(width: cellWidth, height: cellHeight)
        
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedCategory = categories[indexPath.item]
        performSegue(withIdentifier: Segues.ToProducts, sender: self)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == Segues.ToProducts {
            if let destination = segue.destination as? ProductsVC {
                destination.category = selectedCategory
            }
        } else if segue.identifier == Segues.ToFavorites {
            if let destination = segue.destination as? ProductsVC{
                destination.category = selectedCategory
                destination.showFavorites = true 
            }
            
        }
    }
}


// this is prior code, left for reference
//    func fetchDocument(){
//        let docRef = db.collection("categories").document("h2VkJfTzOu1XytFe9hCe")
//
//        docRef.addSnapshotListener { (snap, error) in
//            self.categories.removeAll()
//            guard let data = snap?.data() else {return}
//            let newCategory = Category.init(data: data)
//            self.categories.append(newCategory)
//            self.collectionView.reloadData()
//        }

//        docRef.getDocument { (snap, error) in
//            guard let data = snap?.data() else {return}
//
//            let newCategory = Category.init(data: data)
//            self.categories.append(newCategory)
//            self.collectionView.reloadData()
//
//
//
//        }
//    }

//    func fetchCollections() {
//        let collectionReference = db.collection("categories")
//
//        listener = collectionReference.addSnapshotListener { (snap, error) in
//            guard let documents = snap?.documents else { return }
//
//            snap?.documentChanges
//            print(snap?.documentChanges.count)
//
//            self.categories.removeAll()
//            for document in documents {
//                let data = document.data()
//                let newCategory = Category.init(data: data)
//                self.categories.append(newCategory)
//            }
//            self.collectionView.reloadData()
//
//        }
//
//        collectionReference.getDocuments { (snap, error) in
//            guard let documents = snap?.documents else { return }
//            for document in documents {
//                let data = document.data()
//                let newCategory = Category.init(data: data)
//                self.categories.append(newCategory)
//            }
//            self.collectionView.reloadData()
//        }
//   }
