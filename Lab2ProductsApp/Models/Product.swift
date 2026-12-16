import Foundation

struct ProductsResponse: Decodable {
    let products: [Product]
}

struct Product: Decodable {
    let id: Int
    let title: String
    let price: Double
    let category: String
}
