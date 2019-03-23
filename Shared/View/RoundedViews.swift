//
//  RoundedViews.swift
//  eCommerce
//
//  Created by christian landa on 3/23/19.
//  Copyright © 2019 christian landa. All rights reserved.
//

import UIKit

class RoundedButton : UIButton {
    override func awakeFromNib() {
        layer.cornerRadius = 5
        
    }
}

class RoundedShadowView : UIView {
    override func awakeFromNib() {
        layer.cornerRadius = 5
        layer.shadowColor = AppColors.Blue.cgColor
        layer.shadowOpacity = 0.4
        layer.shadowOffset = CGSize.zero
        layer.shadowRadius = 3
        
    }
}

class RoundedImageView : UIImageView {
    override func awakeFromNib() {
        super.awakeFromNib()
        layer.cornerRadius = 5
    }
}
