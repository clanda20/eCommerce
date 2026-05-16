//
//  HomeView.swift
//  eCommerce
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()

    private let columns = [
        GridItem(.adaptive(minimum: 160), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(viewModel.categories, id: \.id) { category in
                    NavigationLink {
                        ProductsView(viewModel: ProductsViewModel(category: category))
                    } label: {
                        CategoryTile(category: category)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
        .background(Color(uiColor: AppColors.OffWhite).ignoresSafeArea())
        .overlay {
            if viewModel.isLoading && viewModel.categories.isEmpty {
                ProgressView()
            }
        }
        .onAppear {
            viewModel.startListening()
        }
        .onDisappear {
            viewModel.stopListening()
        }
        .alert(item: $viewModel.alert) { alert in
            Alert(title: Text(alert.title), message: Text(alert.message), dismissButton: .default(Text("OK")))
        }
    }
}

private struct CategoryTile: View {
    let category: Category

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RemoteProductImage(urlString: category.imgUrl)
                .frame(height: 220)

            LinearGradient(
                colors: [.clear, .black.opacity(0.65)],
                startPoint: .center,
                endPoint: .bottom
            )

            Text(category.name)
                .font(.system(.headline, design: .rounded))
                .foregroundColor(.white)
                .padding(14)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: 4)
    }
}
