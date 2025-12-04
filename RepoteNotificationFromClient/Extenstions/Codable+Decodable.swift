//
//  Codable+Decodable.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 15.10.2025.
//

import Foundation

extension Decodable {
    static func configure(_ from:Data?) -> Self? {
        guard let from else {
            return nil
        }
        do {
            let decoder = PropertyListDecoder()
            let decodedData = try decoder.decode(Self.self, from: from)
            return decodedData
        } catch {
            do {
                let decoder = JSONDecoder()
                return try decoder.decode(Self.self, from: from)
            } catch {
                print(error, " yhtgerfesd")
                print(String.init(data: from, encoding: .utf8))
                return nil
            }
        }
    }
}

extension Encodable {
    var decode: Data? {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        do {
            return try encoder.encode(self)
        }
        catch {
#if DEBUG
            print("error encoding db ", error)
#endif
            return nil
        }
    }
    
    var encode: Data? {
        return try? JSONEncoder().encode(self)
    }
    
    var dictionary:[String:Any]? {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(self),
           let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
            return json
        }
        return nil
    }
    
    func asQueryItems(prefix: String? = nil) throws -> [URLQueryItem] {
            let data = try JSONEncoder().encode(self)
            let dict = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]

            var items: [URLQueryItem] = []

            for (key, value) in dict {
                let fullKey = prefix != nil ? "\(prefix!)[\(key)]" : key

                if let nested = value as? [String: Any] {
                    // nested dictionary, recurse
                    let nestedData = try JSONSerialization.data(withJSONObject: nested)
                    let nestedStruct = try JSONDecoder().decode(AnyCodableWrapper.self, from: nestedData)
                    items.append(contentsOf: try nestedStruct.value.asQueryItems(prefix: fullKey))
                } else if let array = value as? [Any] {
                    // array of values
                    for v in array {
                        items.append(URLQueryItem(name: fullKey + "[]", value: "\(v)"))
                    }
                } else {
                    items.append(URLQueryItem(name: fullKey, value: "\(value)"))
                }
            }

            return items
        }
    
    func asQueryString() throws -> String {
            var components = URLComponents()
            components.queryItems = try asQueryItems()
            return components.percentEncodedQuery ?? ""
        }
    
    func queryString() throws -> String? {
        let data = try JSONEncoder().encode(self)
        let jsonObject = try JSONSerialization.jsonObject(with: data)
        let dict = (jsonObject as? [String: Any] ?? [:])
        let separator = "&"
        let string = self.dictionaryString(dict, separator: separator)
        print(dict, " hyrtgerfesdas ", string)

        return string
        
    }
    
    var string: String {
        return (try? queryString() ?? "") ?? ""
    }
    private func dictionaryString(_ dictionary: [String: Any], separator: String, keyValue: String? = nil) -> String {
        let string = dictionary.map { key, value in
            if let array = value as? NSArray,
                array.count >= 1 {
                if let keyValue {
                    return "\(keyValue)[\(key)]=\(array.map({ "\($0)" }).joined(separator: ","))"
                } else {
                    return "\(key)=\(array.map({ "\($0)" }).joined(separator: ","))"
                }

            } else if let dictionary = value as? [String:Any] {
                return self.dictionaryString(dictionary, separator: separator, keyValue: key)
            } else {
                if value as? String == "" && value as? Int == 0 {
                    return ""
                }
                if let keyValue {
                    return "\(keyValue)[\(key)]=\(value)"
                } else {
                    return "\(key)=\(value)"
                }
            }
        }.joined(separator: separator)
        return string
    }
    
    //https://mishadovhiy.com/apps/other-apps-db/messager/users/list.php?id=2
    //https://mishadovhiy.com/apps/other-apps-db/messager/message/recepients.php?userID=2&offset=0
}
struct AnyCodableWrapper: Codable {
    let value: EncodableContainer

    struct EncodableContainer: Codable {
        var dict: [String: Any] = [:]

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: DynamicKey.self)
            for key in container.allKeys {
                if let intValue = try? container.decode(Int.self, forKey: key) {
                    dict[key.stringValue] = intValue
                } else if let doubleValue = try? container.decode(Double.self, forKey: key) {
                    dict[key.stringValue] = doubleValue
                } else if let stringValue = try? container.decode(String.self, forKey: key) {
                    dict[key.stringValue] = stringValue
                } else if let boolValue = try? container.decode(Bool.self, forKey: key) {
                    dict[key.stringValue] = boolValue
                } else if let nested = try? container.decode(EncodableContainer.self, forKey: key) {
                    dict[key.stringValue] = nested
                }
            }
        }

        func encode(to encoder: Encoder) throws {}
    }

    struct DynamicKey: CodingKey {
        var stringValue: String
        init?(stringValue: String) { self.stringValue = stringValue }
        var intValue: Int? { nil }
        init?(intValue: Int) { nil }
    }

    init(from decoder: Decoder) throws {
        value = try EncodableContainer(from: decoder)
    }

    func encode(to encoder: Encoder) throws {}
}
