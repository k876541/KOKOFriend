import Foundation

struct APIResponse<Value: Decodable>: Decodable {
    let response: [Value]
}
