import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case badResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Некорректный адрес запроса"
        case .badResponse:
            return "Не удалось загрузить данные с сервера"
        }
    }
}

final class NetworkService {

    static let shared = NetworkService()

    private init() {}

    func fetchProducts(limit: Int, skip: Int) async throws -> [Product] {
        guard let url = URL(string: "https://dummyjson.com/products?limit=\(limit)&skip=\(skip)") else {
            throw NetworkError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.badResponse
        }

        let decoded = try JSONDecoder().decode(ProductsResponse.self, from: data)
        return decoded.products
    }
}
