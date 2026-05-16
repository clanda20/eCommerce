//
//  RemoteProductImage.swift
//  eCommerce
//

import SwiftUI

struct RemoteProductImage: View {
    let urlString: String

    var body: some View {
        Group {
            if let url = URL(string: urlString), !urlString.isEmpty {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        placeholder
                    @unknown default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .background(Color(uiColor: AppColors.OffWhite))
        .clipped()
    }

    private var placeholder: some View {
        Image(AppImages.Placeholder)
            .resizable()
            .scaledToFill()
    }
}
