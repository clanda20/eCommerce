//
//  ViewController.swift
//  eCommerceAdmin
//
//  Created by christian landa on 3/20/19.
//  Copyright © 2019 christian landa. All rights reserved.
//

import UIKit

class AdminHomeVC: HomeVC {

    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.leftBarButtonItem?.isEnabled = false
        
        let addCategoryBtn = UIBarButtonItem(title: "Add Category", style: .plain, target: self, action: #selector(addCategory))
        navigationItem.rightBarButtonItem = addCategoryBtn

        
    }

    @objc func addCategory(){
        performSegue(withIdentifier: Segues.ToAddEditCategory, sender: self)
    }

}

