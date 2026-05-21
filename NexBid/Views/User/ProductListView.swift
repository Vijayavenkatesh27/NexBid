import SwiftUI
import UIKit

struct ProductListView: View {
    @ObservedObject var viewModel: UserMarketplaceViewModel

    var body: some View {
        NavigationStack {
            ProductListContent(viewModel: viewModel)
            .navigationTitle("Products")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        CartView(viewModel: viewModel)
                    } label: {
                        CartToolbarIcon(count: viewModel.cartCount)
                    }
                }
            }
        }
    }
}

struct ProductListContent: View {
    @ObservedObject var viewModel: UserMarketplaceViewModel

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                ForEach(viewModel.products) { product in
                    NavigationLink {
                        ProductDetailView(product: product, viewModel: viewModel)
                    } label: {
                        ProductGridCard(product: product)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
        }
        .background(AppBackground())
    }
}

struct ProductGridCard: View {
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            RemoteProductImage(urlString: product.imageURL)
                .frame(maxWidth: .infinity)
                .frame(height: 118)
                .background(AuthTheme.fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            Text(product.title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(AuthTheme.ink)
                .lineLimit(2)
                .frame(minHeight: 38, alignment: .top)

            HStack {
                Text(product.price.currencyText)
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuthTheme.orange)
                Spacer()
                Label(String(format: "%.1f", product.rating), systemImage: "star.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuthTheme.amber)
            }

            Text(product.supplier)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: AuthTheme.blue.opacity(0.09), radius: 16, x: 0, y: 10)
    }
}

struct RemoteProductImage: View {
    let urlString: String
    @State private var image: UIImage?
    @State private var didFail = false

    var body: some View {
        ZStack {
            AuthTheme.fieldBackground

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else if didFail {
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundStyle(AuthTheme.blue)
            } else {
                ProgressView()
            }
        }
        .clipped()
        .task(id: urlString) {
            await loadImage()
        }
    }

    private func loadImage() async {
        guard image == nil, let url = URL(string: urlString) else {
            didFail = true
            return
        }

        if let cachedImage = ProductImageCache.shared.image(for: url) {
            image = cachedImage
            return
        }

        if let diskImage = ProductImageCache.shared.diskImage(for: url) {
            ProductImageCache.shared.insert(diskImage, for: url)
            image = diskImage
            return
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let downloadedImage = UIImage(data: data) else {
                didFail = true
                return
            }

            ProductImageCache.shared.insert(downloadedImage, for: url)
            ProductImageCache.shared.saveToDisk(data, for: url)
            image = downloadedImage
        } catch {
            didFail = true
        }
    }
}

final class ProductImageCache {
    static let shared = ProductImageCache()

    private let cache = NSCache<NSURL, UIImage>()
    private let directoryURL: URL

    private init() {
        cache.countLimit = 80
        cache.totalCostLimit = 60 * 1024 * 1024

        let cachesDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        directoryURL = cachesDirectory.appendingPathComponent("ProductImages", isDirectory: true)
        try? FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    }

    func image(for url: URL) -> UIImage? {
        cache.object(forKey: url as NSURL)
    }

    func insert(_ image: UIImage, for url: URL) {
        cache.setObject(image, forKey: url as NSURL)
    }

    func diskImage(for url: URL) -> UIImage? {
        let fileURL = cachedFileURL(for: url)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }

    func saveToDisk(_ data: Data, for url: URL) {
        try? data.write(to: cachedFileURL(for: url), options: [.atomic])
    }

    private func cachedFileURL(for url: URL) -> URL {
        let filename = Data(url.absoluteString.utf8)
            .base64EncodedString()
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "=", with: "")

        return directoryURL.appendingPathComponent(filename).appendingPathExtension("img")
    }
}

struct CartToolbarIcon: View {
    let count: Int

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Image(systemName: "cart.fill")
                .font(.title3)
                .foregroundStyle(AuthTheme.blue)

            if count > 0 {
                Text("\(count)")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .frame(minWidth: 20, minHeight: 20)
                    .padding(.horizontal, count > 9 ? 4 : 0)
                    .background(AuthTheme.orange)
                    .clipShape(Capsule())
                    .offset(x: 12, y: -10)
            }
        }
        .frame(width: 46, height: 38)
    }
}
