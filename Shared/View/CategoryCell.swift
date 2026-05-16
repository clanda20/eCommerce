//
//  CategoryCell.swift
//  eCommerce
//
//  Created by christian landa on 8/6/19.
//  Copyright © 2019 christian landa. All rights reserved.
//

import UIKit
import Kingfisher

class CategoryCell: UICollectionViewCell {

    @IBOutlet weak var categoryImg: UIImageView!
    @IBOutlet weak var categoryLbl: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        categoryImg.layer.cornerRadius = 5
        categoryImg.clipsToBounds = true
        categoryLbl.numberOfLines = 2
    }
    
    func configureCell (category: Category) {
        categoryLbl.text = category.name
        let placeholder = UIImage(named: fallbackImageName(for: category.name))
        categoryImg.image = placeholder

        if let url = URL(string: category.imgUrl) {
            let size = CGSize(width: bounds.width * UIScreen.main.scale, height: bounds.height * UIScreen.main.scale)
            let processor = ResizingImageProcessor(referenceSize: size, mode: .aspectFill)
            let options : KingfisherOptionsInfo = [
                KingfisherOptionsInfoItem.transition(.fade(0.1)),
                KingfisherOptionsInfoItem.processor(processor)
            ]
            categoryImg.kf.indicatorType = .activity
            categoryImg.kf.setImage(with: url, placeholder: placeholder, options: options)
            
        }
    }

    private func fallbackImageName(for categoryName: String) -> String {
        let name = categoryName.lowercased()

        if name.contains("aerial") {
            return "aerial_2"
        } else if name.contains("landscape") {
            return "bg_left1"
        } else if name.contains("water") {
            return "bg_right1"
        } else if name.contains("portrait") {
            return "bg_cat3"
        }

        return AppImages.Placeholder
    }

}


